# Pravidla rizika a kritéria přechodu

**Stav: NÁVRH.** Hodnoty jsou výchozí bod k úpravě. Rozhoduje majitel podle svého kapitálu a toho, jakou ztrátu unese. Nejde o investiční doporučení. Po potvrzení se pravidla mění jen vědomě, s datem a důvodem v tabulce na konci, a nikdy uprostřed ztrátového období.

## Rozdělení kapitálu

| Část | Podíl | Pravidlo |
|---|---|---|
| Pasivní jádro | 90 % | Drží se, systém do něj nezasahuje |
| Část řízená AI | 10 % | Platí pro ni vše níže |

Podíl AI se zvyšuje nejvýš o 5 procentních bodů najednou, nejdřív po 6 měsících reálného obchodování ve shodě s testem.

## Limity části řízené AI

| Pravidlo | Návrh |
|---|---|
| Největší jedna pozice | 5 % |
| Největší podíl jednoho sektoru | 25 % |
| Největší podíl komodit celkem | 30 % |
| Nejmenší počet pozic | 15 |
| Páka | žádná |
| Krátké pozice | žádné |
| Hotovost | 0 až 100 %, systém nemusí být plně zainvestován |
| Úprava portfolia | jednou týdně |
| Největší týdenní obrat | 30 % |

## Pravidlo zastavení

- Pokles části řízené AI o **15 %** od jejího maxima: nové nákupy se zastaví, následuje revize strategie. Obnovení jen rozhodnutím majitele po sepsané revizi.
- Pokles o **10 %**: upozornění a mimořádná kontrola, obchodování pokračuje.
- Zaostání za pasivním srovnáním o více než 10 procentních bodů za 12 měsíců: revize, zda strategie vůbec má smysl.

## Mantinely automatizace (fáze 4)

| Pravidlo | Návrh |
|---|---|
| Pokyn bez schválení | do 2 % části řízené AI |
| Denní obrat bez schválení | do 10 % |
| Povolené tituly | jen ze schváleného seznamu |
| Typ pokynu | limitní |
| Schválení vyžaduje | vše nad limity, první nákup nového titulu, jakýkoli pokyn po upozornění |

Automatické pokyny se vypnou, když: chybí dnešní data, nesedí pozice systému s brokerem, signál je mimo obvyklé rozpětí, došlo k upozornění na pokles nebo brána brokera není přihlášená.

## Kritéria přechodu mezi fázemi

| Přechod | Podmínky |
|---|---|
| 0 → 1 | Aktualizace běží 7 dní bez zásahu, chyba dorazí jako upozornění, obnova ze zálohy funguje |
| 1 → 2 | Strategie po nákladech poráží pasivní srovnání ve většině testovaných období, výsledek je stabilní při malé změně nastavení, počet zkoušených variant je zaznamenán |
| 2 → 3 | Aspoň 3 měsíce a 100 obchodů nanečisto, výsledky v pásmu z testu, žádný nepovšimnutý výpadek dat |
| 3 → 4 | Aspoň 3 měsíce s reálným kapitálem, skutečné náklady odpovídají předpokladům, odchylky od návrhů jsou v deníku |

Nesplněné kritérium znamená návrat k práci, ne posun s výhradou.

## Náklady započítávané v testech

Doplnit podle skutečného sazebníku brokera: poplatek za pokyn, odhad skluzu, měnová konverze, srážková daň z dividend. V testu raději nadsadit.

## Pasivní srovnání

Doplnit konkrétní složení (například světový akciový fond a dluhopisový fond v pevném poměru). Všechny výsledky strategie se uvádějí vedle něj.

## Změny pravidel

| Datum | Změna | Důvod |
|---|---|---|
| | | |
