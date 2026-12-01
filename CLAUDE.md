# Projekt: AI podpora obchodování s akciemi a komoditami

## O co jde

Systém, který z cen, fundamentů, makrodat a zpráv sestavuje pořadí titulů a navrhuje diverzifikované portfolio. Majitel je soukromý investor a obchoduje vlastní peníze. Horizont je dny až týdny, pracuje se s denními daty. Rychlé obchodování není cílem.

Realistická výhoda nad trhem je malá a většina nápadů poctivým testem neprojde. Proto má v tomto projektu poctivost testování a bezpečnost provozu vždy přednost před hezkým výsledkem nebo rychlostí vývoje.

## Aktuální stav

Projekt je ve **fázi 0** (infrastruktura a data). Zadání je v `docs/faze-0.md`. Průběh, otevřené otázky a hotové kroky zapisuj do `docs/STAV.md`, aby na ně další sezení mohlo navázat.

## Rozhodnutí, která platí

| Oblast | Rozhodnutí |
|---|---|
| Co model dělá | Řadí tituly od nejslibnějšího po nejhorší, nepředpovídá konkrétní cenu |
| Okruh titulů | Velké americké a evropské akcie, komodity přes burzovní produkty bez páky, pasivní jádro z evropských fondů. Seznam: `config/universe.yaml` |
| Vynecháno | Malé firmy, CFD, opce, krypto, páka, krátké pozice |
| Data | Na začátku pouze zdroje zdarma, přehled v `docs/zdroje-dat.md` |
| Broker | Interactive Brokers (papírový i ostrý účet). Vrstva pro pokyny musí jít vyměnit za jiného brokera |
| Provoz | Vlastní VPS, vše v kontejnerech, návod v `docs/vps-setup.md` |
| Poměr | Pasivní jádro 90 %, část řízená AI 10 %. Navyšuje se jen podle kritérií v `docs/pravidla-rizika.md` |
| Rozhodování | Nejdřív ručně, později částečně automaticky s mantinely a schvalováním |
| Jazykový model na zprávy | Volá se přes API, na serveru se neprovozuje |

## Fáze projektu

| Fáze | Obsah | Podmínka postupu |
|---|---|---|
| 0 | VPS, úložiště, sběr dat, ověření API | Aktualizace běží týden bez zásahu, chyba dorazí jako upozornění, obnova ze zálohy funguje |
| 1 | Signály, model, test na historii | Po nákladech poráží pasivní srovnání ve většině období, výsledek je stabilní při malé změně nastavení |
| 2 | Nanečisto, ručně (3 až 6 měsíců) | Aspoň 100 obchodů, výsledky v pásmu z testu, žádný nepovšimnutý výpadek dat |
| 3 | Malý reálný kapitál, ručně | Reálné náklady odpovídají předpokladům, odchylky od návrhů jsou v deníku |
| 4 | Částečná automatizace | Mantinely a pojistky ověřené na papírovém účtu |

Nepředbíhej. Kód pro pozdější fázi piš až ve chvíli, kdy je předchozí fáze uzavřená, pokud majitel neřekne jinak.

## Zásady, které se neporušují

1. **Žádný pohled do budoucnosti.** Každý záznam má čas, kdy byl skutečně k dispozici (`published_at`, `filed_at`, `fetched_at`). Signál pro den D smí použít jen to, co bylo známé před rozhodnutím v den D. Jediná chyba tohoto druhu znehodnotí celý test, a přitom se z výsledků nepozná.

2. **Surová data se nepřepisují.** Tabulky se surovými daty jsou jen pro přidávání. Oprava znamená nový řádek s novým `fetched_at`. Jinak nejde zpětně zjistit, co systém v danou chvíli věděl.

3. **Při chybě se nic neposílá.** Když chybí data, selže výpočet nebo nesedí pozice s brokerem, úloha skončí chybou, pošle upozornění a žádný pokyn nevznikne. Tiché pokračování s neúplnými daty je horší než vynechaný den.

4. **Papírové a ostré prostředí jsou oddělené.** Výchozí je vždy papírové. Ostré vyžaduje samostatnou konfiguraci, samostatné přihlašovací údaje a výslovný přepínač `TRADING_ENV=live`. Claude Code nikdy nespouští nic proti ostrému účtu, ani pro čtení. To dělá pouze majitel.

5. **Tajemství nepatří do gitu.** Klíče a hesla jsou jen v `.env` na serveru (práva 600) a v repozitáři je pouze `.env.example` bez hodnot. Před každým commitem zkontroluj, že se do něj nedostalo nic citlivého.

6. **Rozhoduje člověk.** Systém navrhuje, majitel schvaluje. Automatické pokyny přijdou až ve fázi 4 a jen v mezích z `docs/pravidla-rizika.md`. Tato pravidla Claude Code nemění, jen je implementuje.

7. **Výsledky se nepřikrášlují.** U každého testu uveď i to, co nevyšlo, kolik variant se zkoušelo a jaké náklady se započítaly. Nastavení se neladí na testovacích datech. Když výsledek vypadá příliš dobře, hledej nejdřív chybu.

## Jak v repozitáři pracovat

- **Jazyk:** kód, názvy, komentáře a commity anglicky. Dokumentace v `docs/` a komunikace s majitelem česky.
- **Technologie:** Python 3.12+, PostgreSQL, Docker Compose, pytest, ruff. Zvolený správce závislostí zapiš do `docs/STAV.md` a drž se ho.
- **Vnější služby:** před psaním integrace si ověř aktuální dokumentaci (Interactive Brokers API a jeho Python knihovny, Yahoo Finance, Stooq, FRED, SEC EDGAR, GDELT). Rozhraní a podmínky se mění, na paměť nespoléhej. Co zjistíš, zapiš do `docs/zdroje-dat.md`.
- **Úlohy:** každá je idempotentní (opakované spuštění nic nerozbije ani nezdvojí), zapisuje svůj běh do tabulky `job_runs` a při chybě končí nenulovým kódem. Všechny časy v UTC.
- **Testy:** ke každé úloze testy, které běží bez sítě (uložené ukázkové odpovědi). Kontroly kvality dat jsou samostatné úlohy, ne testy.
- **Commity:** malé a popsané. Žádné generované soubory, data ani `.env`.
- **Zeptej se předem,** pokud jde o: změnu schématu, která maže nebo přepisuje data, cokoli kolem pokynů, novou placenou službu, změnu pravidel rizika nebo seznamu titulů.
- **Na konci sezení** aktualizuj `docs/STAV.md`: co je hotové, co zbývá, co je potřeba od majitele.

## Struktura repozitáře

```
CLAUDE.md              tento soubor
README.md
config/universe.yaml   seznam titulů a jejich označení u jednotlivých zdrojů
db/schema.sql          výchozí schéma databáze
db/migrations/         další změny schématu
docs/                  zadání fází, pravidla rizika, zdroje dat, návod na VPS, STAV.md
src/tradingai/
  ingest/              stahování cen, makra, výkazů, zpráv
  quality/             kontroly kvality dat
  broker/              rozhraní brokera a implementace pro Interactive Brokers
  journal/             deník návrhů, rozhodnutí a pokynů
  notify/              upozornění a hlídání běhu
  jobs/                vstupní body plánovaných úloh
tests/
deploy/                docker-compose, plánovač, zálohy
```

Složky `signals/`, `model/`, `portfolio/` a `backtest/` vzniknou až ve fázi 1.

## Příkazy

Doplň sem příkazy pro spuštění testů, migrací a jednotlivých úloh, jakmile budou existovat, aby je další sezení nemuselo hledat.
