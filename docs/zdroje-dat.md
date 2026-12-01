# Zdroje dat (zdarma)

Přehled vychází z obecné znalosti, ne z aktuálního ověření. U každého zdroje je před implementací potřeba zkontrolovat, zda stále funguje, jaké má limity a co dovolují jeho podmínky použití. Zjištění doplňuj do sloupce Stav.

## Ceny

| Zdroj | Co nabízí | Na co pozor | Stav |
|---|---|---|---|
| Yahoo Finance (neoficiální knihovny) | Denní ceny, dividendy, štěpení, široké pokrytí | Není oficiální rozhraní, může se bez varování změnit nebo omezit. Upravené ceny se zpětně mění | ověřit |
| Stooq | Denní ceny ke stažení jako soubory | Ověřit způsob přístupu a pokrytí evropských titulů. Vhodné jako druhý zdroj pro kontrolu | ověřit |
| Interactive Brokers | Historické ceny přes API | Vyžaduje účet a předplatné tržních dat pro některé burzy, má limity dotazů | ověřit po otevření účtu |

## Makro a kurzy

| Zdroj | Co nabízí | Na co pozor | Stav |
|---|---|---|---|
| FRED | Americké a světové makrořady, sazby, výnosy, ceny komodit | Klíč zdarma. Hodnoty se revidují. Historii revizí nabízí sesterská služba ALFRED, tu použít pro testy | ověřit |
| ECB | Sazby, kurzy, inflace eurozóny | | ověřit |
| ČNB | Kurzy koruny, sazby | | ověřit |

Výchozí sada řad: základní sazby (Fed, ECB, ČNB), výnosy státních dluhopisů 2 a 10 let (USA, Německo), inflace, nezaměstnanost, index dolaru, index volatility, cena ropy a zlata.

## Výkazy firem

| Zdroj | Co nabízí | Na co pozor | Stav |
|---|---|---|---|
| SEC EDGAR | Výkazy amerických firem ve strukturované podobě, s datem podání | Vyžaduje identifikaci v hlavičce dotazu a dodržování limitu rychlosti | ověřit |
| Evropské firmy | Zdarma jen omezeně | Pro fázi 1 počítat s tím, že fundamenty budou jen pro americké tituly | zjistit |

## Zprávy

| Zdroj | Co nabízí | Na co pozor | Stav |
|---|---|---|---|
| SEC EDGAR, mimořádná hlášení | Oficiální oznámení amerických firem s přesným časem | Nejspolehlivější časové razítko ze všech zdrojů | ověřit |
| Kanály RSS | Tiskové zprávy firem, centrálních bank, statistických úřadů, zpravodajské weby | Každý kanál má jiný formát času. Podmínky použití se liší | vybrat a ověřit |
| GDELT | Rozsáhlá databáze světových zpráv s historií | Hodně šumu, je potřeba filtrovat podle zdroje a tématu | ověřit |

## Známá omezení volných dat

- **Chybí zaniklé firmy.** Seznam titulů obsahuje jen dnešní velké firmy, takže test na historii vychází lépe než realita. Při vyhodnocení fáze 1 s tím počítat a výsledek brát s rezervou.
- **Upravené ceny se mění.** Po každé dividendě zdroj přepočítá historii. Proto se ukládají i neupravené ceny a firemní události zvlášť.
- **Historie zpráv je chudá.** Signál ze zpráv se spolehlivě ověří až na datech, která systém sám nasbírá.
- **Čas zveřejnění bývá nepřesný.** Rozhoduje `fetched_at`, tedy kdy jsme zprávu skutečně měli.
- **Podmínky použití.** Data jsou pro osobní potřebu. Před případným sdílením výstupů ověřit licence.
