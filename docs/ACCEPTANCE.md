# Akseptansematrise • intern test 23.12.2026

Status gjelder det konkrete omfanget i beviskolonnen. Ingen rad er endelig godkjent. For full kravtekst se [BRIEF §15](BRIEF.md). Avhengigheten for hver milepæl er først den foregående fasen. Delkontroller er kjørt selv om sluttesten for fasen fortsatt er åpen.

| ID | Status | Bevis | Gjenstår før godkjenning |
|---|---|---|---|
| A01 | LOKALT TESTET | tools/resume.sh, server/tests/domain.cjs og client/tests/flow.gd, 100 XP, 836 mynter | Faktisk prosessdrap på mobil ved hvert steg, begge familier |
| A02 | LOKALT TESTET | Tre Q-verdier, 100 000 ugyldige kombinasjoner av fire sperrer | Varierte familiedata og reelle 100 000 tilfeldige frø |
| A03 | LOKALT TESTET | Tvungne avslag, runde fire. Par reserveres og flyttes samlet, server/tests/residents.cjs | Egen ID per dyr i paret |
| A04 | LOKALT TESTET | Skuddår, senior, 30 dagers fravær med gulv på 55, uendret saldo og helse. Uhell uten varig skade, helsepass og hjelp også uten penger i server/tests/health.cjs og client/tests/clinic.gd | Individuelle faglige grenser |
| A05 | LOKALT TESTET | Tom konto uten trekk. Fullt senter, partnerplass, avvist sak uten trekk og automatisk innflytting. client/tests/yard.gd mot ekte server. Plass etter nivå, tilfeldig ankomst og redningstur i server/tests/room.cjs og client/tests/room.gd | Eget valg om overføring ved mottak |
| A06 | LOKALT TESTET | Dobbelt dag- og ukekrav avvist, serverens UTC | Klokkeendring og gammel klient på enhet |
| A07 | LOKALT TESTET | server/tests/network.mjs, 100 bekreftelser, én betaling. Lokalt ordreforsøk 100 ganger sekvensielt | Parallelle butikkbevis med plattformvalidering |
| A08 | IMPLEMENTERT | Vedvarende kø for ett uavklart kall. Offline-test uten utdeling | Systematisk nettbrudd før og etter hvert skriv |
| A09 | LOKALT TESTET | 0, 0, 1, 4, 16 og 76. Dobbel ferdigstilling avvist | Tidtaking over appbakgrunn på mobil |
| A10 | LOKALT TESTET | Isolert lokal test av feil miljø, eier, pris, venting og refusjon. Betalt levering skjer nøyaktig én gang også når lagringen svikter, server/tests/shop.cjs med etterlignede butikker. Uten nøkler gis ingenting, server/tests/accounts.mjs | Begge sandkasser, omstart og flere enheter |
| A11 | LOKALT TESTET | server/tests/community.mjs, bare tillatte felt (innredning, figur og flagg, uten lager og saldo), blokkering i to retninger, unike navn. Rapportering og fjerning av navn i server/tests/community.mjs og client/tests/safety.gd. Sletting av konto i server/tests/accounts.mjs. Topplister med navn bare etter ja, venner og besøk i server/tests/boards.mjs og client/tests/heart.gd | Cache ved åpent besøk, og hvem som leser rapportene |
| A12 | IMPLEMENTERT | 120 raser og 27 blandinger med egne modeller og 558 pelsfarger, client/tests/figures.gd og ages.gd går gjennom alle, client/tests/zoo.gd lager kontaktark. Unger vokser og får utseende etter foreldrene, server/tests/nest.cjs og client/tests/nest.gd | Tre lysforhold, alle klær på alle profiler, faglig kontroll |
| A13 | BLOKKERT | Simulatorene kjører første scene og tunet. Mac M1 med 48 dyr og alt bygd: p95 under 14 ms, client/tests/speed.gd. Ingen fysiske målinger | Fysiske enheter og full belastningsscene |
| A14 | LOKALT TESTET | docs/test-results.txt og docs/restore.txt | Separat ren klynge og langvarig blandet last |
| A15 | BLOKKERT | Ingen eksterne testspillere | Fem nye testspillere etter avklart målgruppe |
| A16 | LOKALT TESTET | Fem nye områder med gangveier og nivåkrav i client/tests/west.gd. 120 nivåer, automatisk gjennomspilling til 104 500 XP, målt virkning av 48 bygg, server/tests/buildings.cjs. Dagsarbeid, salg, ro og mål i server/tests/farm.cjs. Øyer og diamantting i server/tests/ground.cjs. Påminnelser i client/tests/remind.gd. Stell, hendelser, familier, hovedhus og høytider i server/tests/life.cjs. Guidet start i server/tests/tour.cjs og client/tests/tour.gd. Flagg og egen figur i client/tests/nation.gd og me.gd. Innredning med 14 avslag, server/tests/ground.cjs og client/tests/plan.gd | Virkning for bygg 4, liga, alle mål og sammenligning av ukespoeng |

## Oppgaveindeks mot masterprompten

Se [TASKS.tsv](TASKS.tsv). Hver kravlinje og tabellrad er referert med seksjon og uendret linjenummer. PLANLAGT betyr at full verifikasjon ikke er registrert. Test-resultater er lokale, inneholder ingen reelle kjøp og er ikke brukerdata.
