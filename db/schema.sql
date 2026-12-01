-- Výchozí schéma databáze (PostgreSQL).
-- Zásady:
--   * všechny časy jsou timestamptz v UTC
--   * tabulky *_raw a pozorování jsou jen pro přidávání: aplikační role
--     nesmí mít UPDATE ani DELETE (viz konec souboru)
--   * každý záznam nese fetched_at = kdy jsme ho získali

BEGIN;

-- ---------------------------------------------------------------- tituly

CREATE TABLE instruments (
    id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    symbol        text NOT NULL UNIQUE,          -- interní označení (z universe.yaml)
    name          text NOT NULL,
    role          text NOT NULL CHECK (role IN ('alpha', 'commodity', 'core', 'signal')),
    asset_class   text NOT NULL CHECK (asset_class IN ('equity', 'etf', 'etc', 'future', 'fx')),
    sector        text,
    commodity     text,
    currency      text NOT NULL,
    price_unit    text,                          -- např. GBp = cena v pencích
    exchange      text,
    isin          text,
    yahoo_symbol  text,
    stooq_symbol  text,
    sec_cik       text,                          -- identifikátor u SEC EDGAR
    ibkr_conid    bigint,                        -- identifikátor u brokera
    ibkr_symbol   text,
    ibkr_exchange text,
    active_from   date NOT NULL DEFAULT CURRENT_DATE,
    active_to     date,                          -- titul se nemaže, jen ukončí
    created_at    timestamptz NOT NULL DEFAULT now()
);

-- ------------------------------------------------------------------ ceny

CREATE TABLE prices_raw (
    instrument_id bigint NOT NULL REFERENCES instruments (id),
    source        text NOT NULL,
    price_date    date NOT NULL,
    open          numeric,
    high          numeric,
    low           numeric,
    close         numeric,                       -- neupravená cena
    adj_close     numeric,                       -- cena upravená zdrojem
    volume        numeric,
    fetched_at    timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (instrument_id, source, price_date, fetched_at)
);

-- Poslední známá verze každého dne. Pro testy na historii se místo toho
-- filtruje podle fetched_at.
CREATE VIEW prices_latest AS
SELECT DISTINCT ON (instrument_id, source, price_date) *
FROM prices_raw
ORDER BY instrument_id, source, price_date, fetched_at DESC;

CREATE TABLE corporate_actions (
    instrument_id bigint NOT NULL REFERENCES instruments (id),
    source        text NOT NULL,
    action_date   date NOT NULL,
    action_type   text NOT NULL CHECK (action_type IN ('dividend', 'split')),
    value         numeric NOT NULL,              -- dividenda na akcii nebo poměr štěpení
    currency      text,
    fetched_at    timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (instrument_id, source, action_date, action_type, fetched_at)
);

CREATE TABLE fx_rates_raw (
    base_currency  text NOT NULL,
    quote_currency text NOT NULL,
    source         text NOT NULL,
    rate_date      date NOT NULL,
    rate           numeric NOT NULL,
    fetched_at     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (base_currency, quote_currency, source, rate_date, fetched_at)
);

-- ----------------------------------------------------------------- makro

CREATE TABLE macro_series (
    id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source      text NOT NULL,
    source_code text NOT NULL,
    name        text NOT NULL,
    frequency   text,
    unit        text,
    UNIQUE (source, source_code)
);

CREATE TABLE macro_observations (
    series_id    bigint NOT NULL REFERENCES macro_series (id),
    obs_date     date NOT NULL,                  -- období, ke kterému hodnota patří
    value        numeric,
    published_at date,                           -- kdy byla hodnota zveřejněna (revize)
    fetched_at   timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (series_id, obs_date, fetched_at)
);

-- --------------------------------------------------------------- výkazy

CREATE TABLE fundamentals_raw (
    instrument_id bigint NOT NULL REFERENCES instruments (id),
    source        text NOT NULL,
    metric        text NOT NULL,
    period_end    date NOT NULL,
    period_type   text,                          -- čtvrtletí, rok
    value         numeric,
    unit          text,
    filed_at      timestamptz,                   -- kdy byl výkaz podán = odkdy je známý
    filing_ref    text,
    fetched_at    timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (instrument_id, source, metric, period_end, fetched_at)
);

-- ---------------------------------------------------------------- zprávy

CREATE TABLE news_raw (
    id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source       text NOT NULL,
    url          text NOT NULL,
    url_hash     text NOT NULL,
    title        text NOT NULL,
    summary      text,
    language     text,
    published_at timestamptz,                    -- podle zdroje, může být nepřesné
    fetched_at   timestamptz NOT NULL DEFAULT now(),
    raw          jsonb,
    UNIQUE (source, url_hash)
);

CREATE INDEX news_raw_fetched_idx ON news_raw (fetched_at);

CREATE TABLE news_instrument (
    news_id       bigint NOT NULL REFERENCES news_raw (id),
    instrument_id bigint NOT NULL REFERENCES instruments (id),
    method        text NOT NULL,                 -- jak bylo přiřazení určeno
    created_at    timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (news_id, instrument_id, method)
);

-- Připraveno pro fázi 2, zatím se neplní.
CREATE TABLE news_scores (
    news_id        bigint NOT NULL REFERENCES news_raw (id),
    model          text NOT NULL,
    prompt_version text NOT NULL,
    sentiment      numeric,
    relevance      numeric,
    event_type     text,
    detail         jsonb,
    scored_at      timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (news_id, model, prompt_version)
);

-- ---------------------------------------------------------------- provoz

CREATE TABLE job_runs (
    id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job         text NOT NULL,
    started_at  timestamptz NOT NULL DEFAULT now(),
    finished_at timestamptz,
    status      text NOT NULL DEFAULT 'running'
                CHECK (status IN ('running', 'ok', 'failed')),
    rows_added  bigint,
    message     text
);

CREATE INDEX job_runs_job_idx ON job_runs (job, started_at DESC);

CREATE TABLE data_quality_issues (
    id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    detected_at   timestamptz NOT NULL DEFAULT now(),
    check_name    text NOT NULL,
    instrument_id bigint REFERENCES instruments (id),
    source        text,
    issue_date    date,
    detail        jsonb,
    status        text NOT NULL DEFAULT 'open'
                  CHECK (status IN ('open', 'explained', 'fixed')),
    resolution    text,
    resolved_at   timestamptz
);

-- ----------------------------------------------------------------- deník
-- env odlišuje papírové a ostré prostředí. Obě mají i vlastní databázi,
-- sloupec je druhá pojistka proti záměně.

CREATE TABLE proposals (
    id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    created_at     timestamptz NOT NULL DEFAULT now(),
    env            text NOT NULL CHECK (env IN ('paper', 'live')),
    run_ref        text NOT NULL,                -- společné označení jednoho návrhu portfolia
    model_version  text NOT NULL,
    data_cutoff    timestamptz NOT NULL,         -- do kdy systém při návrhu viděl data
    instrument_id  bigint NOT NULL REFERENCES instruments (id),
    current_weight numeric NOT NULL,
    target_weight  numeric NOT NULL,
    rationale      jsonb                         -- které signály za návrhem stojí
);

CREATE TABLE decisions (
    id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    proposal_id  bigint NOT NULL REFERENCES proposals (id),
    decided_at   timestamptz NOT NULL DEFAULT now(),
    decided_by   text NOT NULL,                  -- člověk nebo automat
    decision     text NOT NULL CHECK (decision IN ('accepted', 'modified', 'rejected')),
    final_weight numeric,
    reason       text                            -- povinné při změně nebo zamítnutí
);

CREATE TABLE orders (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    decision_id     bigint REFERENCES decisions (id),
    env             text NOT NULL CHECK (env IN ('paper', 'live')),
    broker          text NOT NULL,
    broker_order_id text,
    client_ref      text NOT NULL UNIQUE,        -- brání dvojímu odeslání téhož pokynu
    instrument_id   bigint NOT NULL REFERENCES instruments (id),
    side            text NOT NULL CHECK (side IN ('buy', 'sell')),
    quantity        numeric NOT NULL CHECK (quantity > 0),
    order_type      text NOT NULL,
    limit_price     numeric,
    status          text NOT NULL,
    submitted_at    timestamptz,
    updated_at      timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE fills (
    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id   bigint NOT NULL REFERENCES orders (id),
    filled_at  timestamptz NOT NULL,
    quantity   numeric NOT NULL,
    price      numeric NOT NULL,
    commission numeric,
    currency   text NOT NULL
);

CREATE TABLE position_snapshots (
    taken_at      timestamptz NOT NULL DEFAULT now(),
    env           text NOT NULL CHECK (env IN ('paper', 'live')),
    origin        text NOT NULL CHECK (origin IN ('broker', 'internal')),
    instrument_id bigint NOT NULL REFERENCES instruments (id),
    quantity      numeric NOT NULL,
    avg_cost      numeric,
    market_value  numeric,
    currency      text,
    PRIMARY KEY (taken_at, env, origin, instrument_id)
);

COMMIT;

-- ------------------------------------------------------------------ role
-- Spustit jako vlastník po vytvoření rolí app_rw a app_ro.
-- Aplikace smí surová data jen číst a přidávat.
--
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_ro;
-- GRANT SELECT, INSERT ON ALL TABLES IN SCHEMA public TO app_rw;
-- GRANT UPDATE ON instruments, job_runs, data_quality_issues, orders TO app_rw;
