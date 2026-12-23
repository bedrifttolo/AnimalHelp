# Økonomi i Paw Rescue

`bash tools/simulate.sh 221226 600` spiller 90 dager med de ekte serverreglene: 600 kontoer i grunnscenarioet og 30 i hver av seks varianter (±25 % i kostnad, inntekt og tid), og to hele år med 48 kontoer i hver gruppe. Hver konto har egne terninger, så resultatet kan gjentas. Ingen ekte brukere eller betalinger inngår. Tall i docs/economy.csv og docs/economy-years.csv. Tabellene fylles av `python3 tools/balance.py`.

Fra økt 6 henter de simulerte spillerne også dagens oppgaver, hasteoppgaver, kister og funn, tar valg i hendelser og venter på kull i barnestua. Tidligere kjøringer hentet aldri dagens kiste, så diamantene var for lave der. Den eldre målingen etter økt 5 ligger i [paw-rescue-90d.csv](paw-rescue-90d.csv).

## Hva kjøringene i økt 6 førte til

| Funn | Endring |
|---|---|
| Dagens kiste ga opptil 90 diamanter ekstra på 90 dager | Den gir en byggedel. Ukens kiste gir tre diamanter |
| Aktive spillere nådde nivå 120 på under et år, mot to år før | Omtrent halv erfaring for oppgaver |
| Målet om å følge en liten til den er voksen stoppet mållisten for dem som finner hjem raskt | Finnes nå bare som merke |
| De siste målene for hele blandingsboka kunne stoppe listen i over et år | Målene slutter på fem. Resten er et merke |
| Å ordne 150 hendelser tok et halvt år alene | 40 hendelser |
| Tunet sto nesten tomt: median 11 til 21 % av plassene i bruk | Dyrene bor der i dager og uker, familier kommer raskere når det fylles, og Ada kan ta mottaket når spilleren har tatt seg av ti dyr |
| Med opptil 40 dyr gikk all tiden til bad og børsting | Samlet stell blir ikke mer enn for seks dyr |

## Hva ting koster, sammenlignet med Hay Day

Prisene er regnet i dager med inntekt for en spiller med tre økter om dagen. Inntekten er målt i simuleringen:

<!-- income -->
| Mynter om dagen på nivå | 10–19 | 20–29 | 30–39 | 50–59 | 70–79 | 90–99 |
|---|---:|---:|---:|---:|---:|---:|
| Kort, 3 min om dagen | 725 | 999 | 1 300 | 1 172 | 1 495 | – |
| Tre økter à 7 min | 2 483 | 3 406 | 3 902 | 5 465 | 6 912 | 6 907 |
| Åtte økter à 7 min | 6 036 | 8 814 | 9 688 | 12 172 | 14 960 | 19 558 |
| Helg | 791 | 1 023 | 1 165 | 1 548 | 1 676 | – |
| Langt fravær | 232 | 3 431 | 3 941 | 5 409 | 6 819 | 7 139 |
| Kjøpende kontroll | 2 448 | 3 384 | 3 868 | 5 217 | 6 731 | 7 082 |
<!-- /income -->

- **Alt i spillet koster rundt 36 millioner mynter** (stasjoner, stjerner, bygg i seks trinn og hovedhuset, uten pynt). Det er omtrent ti år med tre økter om dagen og fire med åtte. Etter en måned har en svært aktiv spiller tjent under én prosent av dette. server/tests/estate.cjs stopper en endring som gjør alt mulig å kjøpe på under tre år.
- **Hva som er igjen etter to år.** Med tre økter om dagen: 50 av 55 ekstra stasjoner, 240 av 344 nye stjerner og 49 av 250 trinn på byggene. Med åtte økter: 54, 340 og 137, og alle 127 målene er nådd. Stasjoner og stjerner er altså nesten ferdige etter to år for dem som spiller mest, mens byggene varer mye lenger.
- **Flere av samme stasjon.** 86 stasjoner i stedet for 31. Fôrkjøkkenet kan bygges på nivå 1, 18 og 39, hønene på 13, 24 og 35. I Hay Day kommer hønsehusene på nivå 1, 12 og 23 og fôrkvern nummer to på nivå 12. Nummer to koster minst halvannen dags inntekt og nummer tre minst tre og en halv.
- **Fem stjerner per stasjon.** Hver stjerne gir 5 % kortere tid, og den tredje og femte én plass til i køen eller én vare til. En stjerne koster fra en halv til åtte dagers inntekt og tar fra ti minutter til tre døgn. I Hay Day gir full mestring 15 %, og det tar flere hundre timer med produksjon.
- **Finere bygg hjelper.** Hvert trinn etter det første gjør én bestemt stasjon 1 % raskere, og oppgavene i bygget betaler mer.
- **Byggerne deles.** Hus, hovedhus og stjerner bruker de samme byggerne, så man må velge.
- **Pynt** fra nivå 6 og opp koster 1,1 til 5,5 ganger så mye som før. På høyt nivå var den nesten gratis: tre til sju prosent av én dags inntekt.
- **Diamanter.** Å gjøre ferdig én time koster 16, ett døgn 76 og to uker 284. En normal spiller får rundt 215 gratis på 90 dager.
- **Plass til flere dyr.** Et hundehus gir én plass og koster 60 mynter, men prisen stiger med hvert kjøp: nummer fem koster rundt 2 000 og nummer femten rundt 23 500. Nivået setter taket.
- **Hvor mange det er plass til.** Simulerte spillere med tre økter om dagen har 28 plasser etter 90 dager og 40 etter to år. Med tre minutter om dagen: 18 og 32.
- **Redningstur.** 280 mynter på nivå 20 for en hund eller katt og 140 for den som trenger det mest. Det er opptil sju prosent av én dags inntekt.
- **Uendret:** nivåkurven, byggetider, diamantpakkene og vaksiner, helse og tillit, som aldri koster ekte penger.

Vi fant ingen pålitelig tabell over erfaring per nivå, priser på plasser i køen eller formelen for diamanter i Hay Day. Der er vår egen simulering brukt, ikke en sammenligning. Kilder: [Feed Mill](https://hayday.fandom.com/wiki/Feed_Mill), [Chicken](https://hayday.fandom.com/wiki/Chicken), [Cow Pasture](https://hayday.fandom.com/wiki/Cow_Pasture), [produksjonsbygg og mestring](https://www.gameskinny.com/tips/hay-day-guides-the-production-buildings-on-the-farm/).

## Henger våre egne tall sammen?

Hay Day oppgir ikke disse tallene, så her er de prøvd mot hverandre. server/tests/estate.cjs stopper en endring som bryter dem.

| Spørsmål | Svar |
|---|---|
| Er tid og penger verdt det samme? | Ja. Én dags inntekt tilsvarer 33 diamanter på nivå 10–19 og 77 på nivå 90–99. Å hoppe over ett døgn koster 76 |
| Er noe varig billigere enn å hoppe over litt ventetid? | Ikke nå. Den første ekstra køplassen kostet 3, mens én time kostet 16. Plassene koster nå 6, 12, 18 og 24 |
| Lønner nye oppskrifter seg? | Ja. Med samme tid gir en vare på høyt nivå mer enn en på lavt. Før var flere varer fra nivå 77–92 verdt mindre enn varer fra nivå 26–50 |
| Går det jevnt saktere å stige i nivå? | Ja. Med tre økter om dagen tar nivå 10–19 rundt 8 dager, 50–59 rundt 43 og 100–109 rundt 143 |
| Kan noen kjøpe alt med ekte penger? | I teorien for rundt 118 000 diamanter, cirka 16 500 kroner. Nivåkravene må likevel spilles fram |

## De første 90 dagene

<!-- base -->
| Grunnscenario | Hjem p10 | p50 | p90 | Dag for nivå 10 | Nivå dag 90 | Hovedhus | Bygd og oppgradert | Mål nådd | Mynter igjen | Diamanter |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Kort, 3 min om dagen | 25 | 29 | 35 | 11 | 31 | 3 | 17 | 25 | 6 198 | 100 |
| Tre økter à 7 min | 174 | 185 | 194 | 3 | 52 | 5 | 39 | 68 | 5 324 | 250 |
| Åtte økter à 7 min | 523 | 538 | 556 | 2 | 72 | 6 | 60 | 81 | 11 916 | 376 |
| Helg | 55 | 60 | 66 | 13 | 31 | 3 | 20 | 38 | 2 126 | 115 |
| Langt fravær | 33 | 37 | 41 | 3 | 25 | 3 | 15 | 33 | 2 270 | 96 |
| Kjøpende kontroll | 173 | 183 | 193 | 3 | 52 | 5 | 37 | 68 | 5 812 | 35 |
<!-- /base -->

## To år

<!-- years -->
| Nivå etter | 1 dag | 7 | 30 | 90 | 180 | 1 år | 1,5 år | 2 år | Hovedhus | Mål nådd | Familier | Stjerner | Ekstra stasjoner | Bygg oppgradert |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Kort, 3 min om dagen | 2 | 7 | 18 | 31 | 43 | 54 | 63 | 70 | 6 | 57 | 86 | 55 | 17 | 3 |
| Tre økter à 7 min | 6 | 17 | 33 | 52 | 70 | 92 | 107 | 120 | 9 | 113 | 571 | 208 | 44 | 31 |
| Åtte økter à 7 min | 9 | 24 | 46 | 72 | 96 | 120 | 120 | 120 | 11 | 124 | 1 630 | 340 | 54 | 86 |
| Helg | 2 | 9 | 18 | 31 | 42 | 57 | 67 | 75 | 6 | 78 | 230 | 69 | 15 | 7 |
| Langt fravær | 6 | 11 | 11 | 25 | 56 | 84 | 102 | 116 | 9 | 113 | 540 | 190 | 44 | 31 |
| Kjøpende kontroll | 6 | 17 | 33 | 52 | 69 | 92 | 107 | 120 | 9 | 113 | 576 | 208 | 44 | 29 |
<!-- /years -->

## Hvis tallene bommer med en fjerdedel

<!-- vary -->
| Nivå dag 90 | Grunn | Billigere | Dyrere | Mindre inntekt | Mer inntekt | Kortere økter | Lengre økter |
|---|---:|---:|---:|---:|---:|---:|---:|
| Kort, 3 min om dagen | 31 | 30 | 31 | 32 | 31 | 27 | 33 |
| Tre økter à 7 min | 52 | 53 | 52 | 53 | 53 | 48 | 54 |
| Åtte økter à 7 min | 72 | 72 | 71 | 72 | 72 | 69 | 73 |
| Helg | 31 | 31 | 31 | 31 | 31 | 30 | 32 |
| Langt fravær | 25 | 26 | 25 | 25 | 25 | 24 | 26 |
| Kjøpende kontroll | 52 | 52 | 52 | 52 | 52 | 48 | 53 |
<!-- /vary -->

## Kan man bli stående uten vei videre?

<!-- safe -->
`stuck_visits` og `poor_days` er 0 i p90 for alle grupper, varianter og begge lengder.
<!-- /safe -->

Et besøk teller som fastlåst når senteret ikke har noe dyr å hjelpe. En dag teller som fattig når spilleren har under 30 mynter, tomt forråd og ingenting i bedene.

## Hva v5 viste, og hva som ble endret

| Funn | Endring | Etterpå |
|---|---|---|
| Målet «Gi et dyr en vaksine» stoppet mållisten. Dyrene kom med første dose, og neste var tre dager unna. Mange hadde fått et hjem før det | Første dose hos Ada teller | Vanlig konto kom til mål 56 på 90 dager, mot 16 |
| Målet «Kjøp 2 leker» ble oppfylt av seg selv, for alle starter med to | Nå «Ha 4 ulike leker» | Man må velge to nye |
| Simulerte spillere ventet på en billig oppgradering de ikke ville betale, og bygde nesten ikke | Simuleringen velger det den har råd til, og det målet ber om først | Vanlig konto hadde 31 ulike bygg etter 90 dager |

De to første var feil i spillet, den siste bare i simuleringen.

## Diamanter fra annonser

| | Diamanter i døgnet |
|---|---:|
| Vanlig spill, uten å betale | rundt 2,4 |
| Annonser, høyst (ni filmer) | 6 |
| Den minste pakken, 19 kr | 80 på en gang |

Én diamant er verdt omtrent 0,13 kr etter mva. og butikkens andel. Kilder på nett oppgir 5–12 dollar per tusen belønnede filmer i Vest-Europa. Da betaler tre filmer for omtrent 1–3 diamanter, og 2 er midt i. Tallene gjelder vanlige annonser. Våre er laget for barn og aldri personlige, så inntekten blir trolig lavere. Vi fant ingen tall for Norge. Simuleringen er ikke kjørt med annonser. Se på de ekte tallene i AdMob etter noen uker, og juster `adDeal` i server/ads.ts.

## Begrensninger

Simulerte spillere nøler aldri og ser alltid hva som er klart. Ekte spillere vil bruke lengre tid, trolig merkbart. Åtte økter om dagen hver dag i to år er en ytterkant. De kjøper ikke diamantting, høytidsvarer eller klær til seg selv, og de gir ikke gaver til venner. Tallene sier ikke noe om hva spillere liker.
