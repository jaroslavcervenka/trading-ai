# Fáze 0: infrastruktura a data

Cílem je mít server, úložiště a sběr dat, které běží samy a spolehlivě. Žádné signály ani modely, ty patří do fáze 1.

Kroky 1 (účet u brokera) a 2 (pravidla rizika) dělá majitel. Zde jsou kroky pro vývoj. Dělej je v uvedeném pořadí, sběr zpráv má přednost před historií cen, protože zprávy nejdou zpětně doplnit.

## Krok A: základ repozitáře

- Struktura složek podle `CLAUDE.md`, balíček `tradingai`, správa závislostí.
- `ruff`, `pytest`, kontrola před commitem včetně hledání tajemství.
- `.env.example` se všemi proměnnými bez hodnot.
- `deploy/docker-compose.yml` se službami: databáze, aplikace (úlohy), plánovač. Dvě sady konfigurace: `paper` a `live`, ostrá zatím prázdná.
- Načítání konfigurace na jednom místě. `TRADING_ENV` má výchozí hodnotu `paper`.

**Hotovo, když:** testy projdou na čistém stroji jedním příkazem a ten je zapsaný v `CLAUDE.md`.

## Krok B: server (původní krok 3)

- Postup je v `docs/vps-setup.md`. Zřízení provádí majitel, Claude Code připraví skripty a soubory v `deploy/`.
- Nasazení jedním příkazem (stažení repozitáře, sestavení, spuštění).

**Hotovo, když:** kontejnery po restartu serveru samy naběhnou a zvenčí není dostupný žádný port kromě SSH.

## Krok C: úložiště (původní krok 4)

- Nasadit `db/schema.sql`, další změny přes číslované migrace v `db/migrations/`.
- Tři databázové role: vlastník (migrace), aplikace (čtení a přidávání), čtenář (analýzy). Aplikační role nemá u surových tabulek právo měnit ani mazat.
- Načtení `config/universe.yaml` do tabulky `instruments`. Úloha je opakovatelná a tituly nikdy nemaže, jen ukončuje platnost (`active_to`).

**Hotovo, když:** pokus aplikační role o `UPDATE` nebo `DELETE` nad surovou tabulkou selže a test to ověřuje.

## Krok D: sběr zpráv (původní krok 5)

- Zdroje podle `docs/zdroje-dat.md`. Před implementací ověřit jejich aktuální dostupnost a podmínky použití.
- Ukládat do `news_raw`: zdroj, adresu, titulek, perex, `published_at` (jak uvádí zdroj), `fetched_at` (kdy jsme záznam získali) a celou surovou odpověď.
- Zdvojení řešit otiskem adresy. Stejná zpráva z jiného zdroje je samostatný záznam.
- Přiřazení k titulům (`news_instrument`) zatím jednoduše: podle označení ve zdroji nebo podle názvu firmy. Metodu vždy uložit.
- Interval sběru 15 až 30 minut, ohleduplně k limitům zdrojů.
- Hodnocení zpráv jazykovým modelem se teď nedělá. Tabulka `news_scores` je připravená pro fázi 2.

**Hotovo, když:** sběr běží 7 dní bez zásahu a denní počet zpráv podle zdroje je vidět v přehledu.

## Krok E: historie (původní krok 6)

- **Ceny:** denní data za co nejdelší období (cíl 10+ let) pro všechny tituly z `universe.yaml`. Ukládat neupravené ceny i ceny upravené zdrojem a zvlášť dividendy a štěpení akcií (`corporate_actions`).
- **Druhý zdroj:** pro vzorek aspoň 20 titulů stáhnout ceny i z druhého zdroje kvůli porovnání.
- **Makro:** řady podle `docs/zdroje-dat.md`. Kde zdroj nabízí historii revizí, ukládat datum zveřejnění každé hodnoty.
- **Výkazy:** pro americké firmy ze SEC EDGAR včetně data podání (`filed_at`). Pro evropské firmy zatím jen zjistit, co je zdarma dostupné, a zapsat to.
- **Měnové kurzy:** denní kurzy měn, ve kterých se tituly obchodují, vůči EUR, USD a CZK.

**Hotovo, když:** pro každý titul existuje záznam o prvním a posledním dostupném dni a seznam titulů, u kterých stažení selhalo, je v `docs/STAV.md`.

## Krok F: kontrola kvality (původní krok 7)

Samostatná úloha, výsledky do `data_quality_issues`. Kontroly:

- chybějící obchodní dny podle kalendáře příslušné burzy,
- denní změna větší než 25 % bez odpovídajícího štěpení nebo dividendy,
- nulový nebo záporný objem či cena,
- rozdíl mezi dvěma zdroji větší než 1 %,
- změna už uložené historické hodnoty při novém stažení,
- londýnské tituly: jednotka ceny (pence proti librám),
- zpráva s `published_at` v budoucnosti nebo výrazně po `fetched_at`.

Nalezené problémy se neopravují potichu. Každý má stav (otevřený, vysvětlený, opravený novým záznamem) a popis řešení.

**Hotovo, když:** existuje přehled otevřených problémů a žádný titul nemá nevysvětlenou mezeru delší než 5 obchodních dní.

## Krok G: automatizace a hlídání (původní krok 8)

- Plánovač: ceny a kurzy denně po uzavření trhů, makro denně, výkazy denně, zprávy průběžně, kontrola kvality po každém stažení.
- Každý běh se zapisuje do `job_runs` (začátek, konec, stav, počet záznamů, chyba).
- Upozornění na telefon při chybě úlohy. Kanál zvolí majitel.
- Hlídání zvenčí: každá úloha po úspěchu ohlásí běh vnější službě, která upozorní, když hlášení nepřijde. Tím se odhalí i výpadek celého serveru.
- Denní souhrn: co proběhlo, kolik záznamů přibylo, otevřené problémy kvality.

**Hotovo, když:** schválně vyvolaná chyba dorazí jako upozornění do 15 minut a zastavení kontejneru s plánovačem ohlásí vnější hlídání.

## Krok H: ověření API brokera (původní krok 9)

- Nejdřív ověřit aktuální dokumentaci Interactive Brokers: jaké rozhraní je pro soukromý účet vhodné, jak se brána přihlašuje a jak často vyžaduje ověření, které Python knihovny jsou udržované. Zjištění zapsat do `docs/STAV.md` a navrhnout variantu majiteli.
- Brána v kontejneru, port jen na místní adrese, pouze papírový účet.
- Rozhraní `Broker` (načtení účtu, pozic, zadání, zrušení a stav pokynu) a jeho implementace. Zbytek systému zná jen toto rozhraní.
- Zkušební skript: načíst zůstatek a pozice, zadat limitní pokyn daleko od trhu, ověřit jeho stav, zrušit ho.
- Doplnit v `instruments` označení titulů u brokera a uvést, které tituly u něj nejsou dostupné.

Skript při spuštění ověří, že je připojen k papírovému účtu, a jinak skončí. Nic dalšího kolem pokynů se v této fázi nestaví.

**Hotovo, když:** zkušební skript projde třikrát po sobě v různé dny a je popsané, co se stane při odhlášení brány.

## Krok I: zálohy a deník (původní krok 10)

- Denní záloha databáze, šifrovaná, uložená mimo server. Uchovávat 7 denních, 4 týdenní a 12 měsíčních.
- Skript pro obnovu a jeho vyzkoušení na čistém stroji.
- Deník: tabulky `proposals`, `decisions`, `orders`, `fills`, `position_snapshots` jsou ve schématu. V této fázi stačí jednoduchý nástroj pro ruční zápis rozhodnutí a výpis deníku.

**Hotovo, když:** obnova ze zálohy na jiném stroji proběhla a počty řádků souhlasí.

## Uzavření fáze

Fáze 0 končí, když platí všechna tři kritéria:

1. Všechny úlohy běžely 7 dní po sobě bez ručního zásahu.
2. Vyvolaná chyba i výpadek plánovače dorazily jako upozornění.
3. Obnova ze zálohy byla vyzkoušena.

Na závěr sepiš do `docs/STAV.md` shrnutí: pokrytí dat podle titulů, otevřené problémy kvality, známá omezení volných zdrojů a doporučení pro fázi 1.
