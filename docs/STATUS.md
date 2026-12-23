# Paw Rescue • 23.12.2026, økt 7

Lukket test for eieren. Appen er ikke lansert, og ingen ekte kjøp er gjort. Startet av Codex, fullført av Claude.

## På nett og til TestFlight (Codex og Claude)

- **Testserver på nett:** https://paw-rescue-sandbox.onrender.com, gratis hos Render i Frankfurt. Databasen er gratis hos Neon i Frankfurt. Serveren sovner etter et kvarter uten spillere og bruker opptil et minutt på å våkne. Appen venter på den ved oppstart.
- **TestFlight:** signerte bygg er lastet opp, bare for intern testing. Eieren er lagt inn som tester. `bash tools/testflight.sh build` og deretter `upload` lager neste.
- **Diamanter:** alle seks pakkene finnes i App Store Connect med pris, norsk og engelsk tekst og bilde. De er bare åpne for Norge.
- **Innlogging:** Apple er slått på. Google har egne ID-er for iPhone, Android og server i prosjektet paw-rescue-518616, i testmodus.
- **Vilkår og personvern** ligger på tolojensentech.no og må godtas i appen før serveren slipper noen inn.
- **«Vink farvel» virker.** Knappen gjorde ingenting, og stoppet alle adopsjoner. Rettet i TestFlight-bygg 202612231722. Lagret spill fortsetter der det stoppet.
- **Android:** første bygg (0.9.0, 29967454) er sluppet til intern testing i Google Play, bare for eierens Play-konto. Alle seks diamantpakkene er aktive for Norge med samme priser som i App Store. Serveren kan sjekke kvitteringer fra Google. `bash tools/play.sh build` og `upload` lager neste.
- **Andel til dyresenter:** `node tools/shelter-share.mjs` regner ut månedens beløp fra rapportene til Apple og Google. [Brev](shelter/epost-dyrebeskyttelsen-bergen.md) og [avtaleutkast](shelter/avtale-utkast.docx) til Dyrebeskyttelsen Bergen er klare, men ikke sendt. Ingen penger flyttes av seg selv.
- **Annonser mot diamanter:** tre filmer gir 2 diamanter. Så er det fire timers pause, og høyst tre runder i døgnet. Det gir høyst 6 diamanter per døgn, fra nivå 3. Serveren teller. For ekte annonser gjelder bare Googles signerte melding, men øvingsannonser sender ingen, så testserveren stoler på appen. Raden ligger i diamantbutikken. Spillet er for alle aldre, uten aldersspørsmål, så annonsene er merket for barn og aldri personlige. Testappene viser Googles øvingsannonser, så ingen inntekt ennå.
- **Nyeste bygg med annonser:** TestFlight 202612231845 og Google Play intern testing 29967522. Eldre bygg slipper ikke inn på testserveren lenger, fordi vilkårene er oppdatert.
- **AdMob:** eieren har fullført betalingsprofilen 23.12.2026. Google går gjennom kontoen, vanligvis på et døgn, men det kan ta to uker. Appene kan først godkjennes når de har en offentlig butikkside å lenke til.
- **Næringsdrivende:** erklært i Play Console 23.12.2026, etter at eieren bekreftet enkeltpersonforetak. Kollekt arver statusen.
- Se [beslutning 125–151](DECISIONS.md) og [OPERATIONS](OPERATIONS.md).

**Testet:** `make test` besto med 63 PASS ([testloggen](test-results.txt)), også en ny test som spiller hele den første historien, «Vink farvel» medregnet. `tools/sandbox-check.mjs` besto mot serveren på nett: standardnøkler avvises, vilkårene må godtas først, fremgang lagres, og falske kvitteringer fra både Apple og Google avvises. Google kjenner igjen appen og produktene når serverens konto spør. Det første bygget til hver plattform er gjennomsøkt, og ingen av serverens hemmeligheter ligger i dem. Annonsedelen er testet med regler på serveren, falske og endrede meldinger, og skjermbilder på tre språk. Google har selv prøvd adressen med en ekte signatur, og den ble godkjent for begge appene.
**Ikke testet:** ingen annonse er vist på en telefon. Android-bygget er aldri startet, fordi det ikke finnes en Android-telefon eller plass til en emulator her. Det gjelder også innlogging med Apple og Google, et testkjøp fra start til slutt på noen av plattformene, og månedsregningen på ekte rapporter.
**Eieren må gjøre:** sende brevet til dyresenteret og signere avtalen, og ta kopi av ~/.paw-rescue.

# Historikk • Paw Rescue • 23.12.2026, økt 6

Lokalt utviklingsbygg. Ingen publisering eller reelle kjøp. Se [trygghetssidene](../art/previews/safety.png), [nye dyr og plasser](../art/previews/arrivals.png), [skjelteret før og etter oppgraderinger](../art/previews/luxury.png), [stjerner og stil](../art/previews/style.png), [barnestua](../art/previews/nursery.png), [oppdragene](../art/previews/tasks.png) og [de 27 nye blandingene](../art/previews/crosses.png).

## Trygghet, tall og et fullere tun (Claude)

- **Fullere tun.** Nye dyr bor på senteret i dager eller uker, ikke fire timer. Når husene er tre fjerdedeler fulle, kommer familiene raskere. Høyst seks til tretten dyr ønsker seg noe samtidig.
- **Hvor nye spillere stopper.** En anonym teller som bare virker etter et ja. `node tools/insight.mjs steps` viser stegene. Ingenting i spillet er fjernet eller skjult.
- **Feilmeldinger** fra spillet, også når det lukkes uten varsel. Samme ja, egen server.
- **For voksne.** Et gangestykke før kjøp, og en grense per måned som serveren holder. 700 kroner fra start.
- **Meld fra** om en spiller. Dere skilles med en gang, og eieren kan ta bort et navn.
- **Større tekst og vibrasjon** i innstillingene.
- **Andel til et ekte dyresenter.** 10 % av det som er igjen av hver betaling, settes av i et eget regnskap. Spillerne ser ingenting før en avtale er signert.
- **Lydene** er målt, og fem er justert. Ingen har hørt på dem med dette for øye.
- **Til testing:** [veiledning for testspillere](TESTERS.md), [hva som lagres og telles](PRIVACY.md) og `bash tools/phone.sh`, som lager et signert testbygg for iPhone.
- Se [beslutning 109–124](DECISIONS.md).

**Testet:** server/tests/safety.cjs og client/tests/safety.gd, og hele `make test` på nytt i økt 7.
**Ikke testet:** fysiske telefoner, og om ekte spillere forstår sidene for voksne.

## Et drømmested for dyr (Claude)

- **Alle bygg er for dyrene.** 23 bynavn er byttet ut, for eksempel Havnekennelen, Lesestua og Redningskaia. Alle 50 bygg sier hva dyrene får.
- **Dyrene bruker byggene,** og ansatte hjelpere går rundt og hilser på dem.
- **Plass etter nivå.** Fra 3 dyr på nivå 1 til 40 på nivå 110. Rom, hovedhus og hunde- og kattehus fyller plassene. Neste hus koster mer enn det forrige.
- **Nye dyr kommer tilfeldig,** én til fire timer fra hverandre. Høyst tre venter på brygga, og aldri flere enn det er ledige plasser til. Er det fullt, kommer ingen.
- **Kull.** Et kull kan bare planlegges når det er plass. Opptil tre plasser holdes av, og de små sover hos mor til de er store nok.
- **Redningstur.** Fra nivå 5 kan man betale for en tur etter en hund, en katt eller den som trenger det mest.
- **Hjelpere.** Sju hjelpere med én jobb hver. To er frivillige, og fem får lønn per vakt. Spilleren starter vakten, så ingenting går av seg selv.
- **Mer liv.** Røyk fra pipene, vann i fontenene og vind i blomstene i alle utgaver av husene.
- Se [beslutning 93–108](DECISIONS.md).

**Testet:** server/tests/room.cjs og shifts.cjs, og client/tests/room.gd mot ekte lokal server på bokmål, engelsk og polsk. `make test` besto (PASS). Tegning med 48 dyr på Mac M1: rundt 8 ms per bilde, p95 under 14. Simulering med 600 kontoer i 90 dager og 48 i hver gruppe i to år besto. Ingen står fast, og inntekt og nivåer er nesten som før. Bygg for Android, iPhone, iPad og simulator lyktes.
**Ikke testet:** fysiske telefoner, og om ekte spillere synes ventetiden på nye dyr er passe. De simulerte spillerne finner hjem til dyrene så raskt at få bor der samtidig, så simuleringen viser ikke hvor fullt et ekte senter blir.

## Priser, flere av samme og finere bygg (Claude)

- **Flere av samme.** 86 stasjoner mot 31. De fleste kan bygges i to eller tre eksemplarer, hvert på sitt nivå og til sin pris. Fôrkjøkkenet kommer på nivå 1, 18 og 39.
- **Stjerner.** Hver stasjon kan få fem stjerner. De gir 5 % kortere tid per stjerne og flere plasser eller varer på den tredje og femte. Bygg i høyere trinn gjør en bestemt stasjon raskere, og oppgavene der betaler mer.
- **Finere utseende.** Alle bygg og stasjoner har tre utgaver: som ny, pusset opp og som et lite hotell med balkong, kuppel, gull og rød løper. Stiene blir til brostein og heller når hovedhuset vokser.
- **Eget utseende.** Tolv veggfarger, tolv takfarger og tre stiler (hage, kyst, hotell) per bygg, med levende bilde før man betaler. Farger som ikke er åpnet, kan også prøves. Venner ser det.
- **Mer eksklusivt.** Varme veggfarger i skyggen, skinnende gull, markiser i takets farge, tilhugget stein og paneler på det fineste trinnet, og heller med rett kant og messing.
- **Egne tall henger sammen.** En varig køplass koster 6 til 24 diamanter, og sene oppskrifter er alltid verdt mer. En dags inntekt og et døgns ventetid koster omtrent det samme i diamanter.
- **Hjelp.** Tre nye sider i hjelpeboka: stjerner, utseende og barnestua. «Vis meg» på de nye målene åpner riktig vindu.
- **Priser.** Alt er regnet i dager med inntekt. Alt i spillet koster rundt 36 millioner mynter. Etter to år med tre økter om dagen er 49 av 250 trinn på byggene kjøpt. Se [BALANCE.md](BALANCE.md) og [beslutning 81–87](DECISIONS.md).

**Testet:** `make test` bestått ([49 PASS-linjer](test-results.txt)), med client/tests/estate.gd på bokmål. Samme test er kjørt i vindu på engelsk og polsk, og bildene er sett på. Simulering med 600 kontoer i 90 dager og 48 i hver gruppe i to år besto: ingen står fast, og ingen blir rike. På Mac M1 bruker det fineste tunet rundt 8 ms per bilde (p95 under 14), men vid visning tegner opptil 2,0 millioner trekanter. Det må måles på telefoner. `bash tools/build-all.sh` besto for begge Android-bygg, usignert iOS og simulator, og [kontrollsummene](checksums.txt) stemmer. Android-appen er nå 287 MB, mot 258 før, på grunn av de finere modellene.
**Ikke testet:** fysiske telefoner, om prisene føles rettferdige for ekte spillere, og om polsk er godt språk.

## Hverdag, små og søvn (Claude)

- **Oppdrag.** Fire ulike hver dag og tre korte som alltid ligger klare. En ny kort kommer tjue minutter etter at en er hentet. Alt som gis, kan gjøres med en gang. Dagens og ukens kiste, et tema for hver ukedag og et funn om dagen kommer i tillegg.
- **Hendelser.** 65, mot 38 før. 14 har to valg med hver sin fortelling, og 8 løses ved å stelle, høste eller sende.
- **Kull.** Spilleren kan velge to som passer sammen, eller få en overraskelse. Gjester fra bygda gir nye muligheter hver dag. Boka har 28 blandinger. De små ligger hos mor i to døgn og flytter så inn som vanlige dyr.
- **Alder.** En måned per døgn til ett år, deretter en uke per døgn. Dyrene vokser synlig.
- **Søvn.** Dyrene sover i økter hele døgnet, mest om natten. De går til en seng, og man kan bre et teppe over dem.
- **Mål og merker.** 127 mål (98 før) og 63 merker med tre trinn (54 før).
- Se [beslutning 63–75](DECISIONS.md) og [ny simulering](BALANCE.md).

**Testet:** server/tests/nest.cjs og client/tests/nest.gd på engelsk og bokmål mot ekte lokal server, og `make test` og simuleringen over.
**Ikke testet:** fysiske telefoner, om ekte spillere kommer tilbake hver dag, og faglig kontroll av reglene for kull.

## Polsk (Claude)

- **Polsk er det tredje språket.** Rundt 2650 tekster er oversatt: menyer, guide, historier, varer, mål, hendelser, raser, land og påminnelser. Dyrene har polske navn.
- **Engelsk er standard** for nye spillere, uansett språket på telefonen. English, Norsk og Polski ligger med flagg øverst til høyre på startskjermen, og et trykk bytter alt med en gang. Språket kan også byttes i innstillingene. Den som allerede har valgt norsk, beholder det.
- Nye tekster trenger en rad i content/polish.json. `python3 tools/polish.py missing` viser hva som mangler, og `make content-check` stopper hvis noe mangler. Se [beslutning 76–79](DECISIONS.md).
- **Kontrollert den gangen:** alle tekster har polsk, plassholderne stemmer, og klienten kompilerer. **Ikke kjørt, etter ønske fra eieren:** selve appen, skjermtestene og nye bygg. Lengden på de polske tekstene i knapper og vinduer ble derfor ikke sett på skjerm da. Siden er stasjoner, butikk og stilsiden sett på polsk, ikke resten. En som har polsk som morsmål bør lese gjennom før lansering.

## Historikk • Paw Rescue • 23.12.2026, økt 5

Lokalt utviklingsbygg. Ingen publisering eller reelle kjøp. Se [startskjermen](../art/previews/paw-rescue.png), [lasteskjermen](../art/previews/loading.png), [de åtte nye dyrene](../art/previews/new-animals.png), [vestkysten](../art/previews/west.png) og [hele kartet](../art/previews/coast.png).

- Paw Rescue er navnet på begge språk. Lagringsmappe, pakke-ID-er og byggnavn er beholdt. Guiden har kortere tekster, tolv oppdaterte klipp og en forsinket ring. Vi har gått gjennom starten på engelsk og bokmål.
- 68 dyremodeller fordelt på 40 hunder og 28 katter. Eldre dyr beholder rasen også ved besøk. Nye pelsvarianter, myke skygger, hilsener og endringer i gange og rutevalg. Planter beveger seg i vinden. Det kommer damp og røyk fra kjøkken og piper.
- 492 gjenstander med 245 flagg. Hold inne og dra for å flytte. Fem nye områder og fem tilhørende ting åpnes på nivå 55, 70, 85, 100 og 120. Områdene åpnes gratis. Se [beslutningene](DECISIONS.md) og [ny diamantbalanse](BALANCE.md).
- `make test` bestått. Se [testloggen](test-results.txt). 100 samtidige bekreftelser ga én utbetaling. Ingen feil ved 100 samtidige førstegangsinnlastinger, p95 på 1491 ms mens byggene kjørte.
- På M1 med 1152 × 648, nivå 120 og 24 dyr målte vi p95 på 13,0 ms i tunet, 4,2 ms i vid visning og 12,5 ms i oversikten. Kort test med 120 bilder per utsnitt og vsync av.
- `bash tools/build-all.sh` bestått for begge Android-bygg, usignert iOS og simulator. [Kontrollsummer](checksums.txt) stemmer. 34 ressurser sammenlignet byte for byte mellom begge APK-ene og iOS-pakken.
- Gjenstår blant annet fysiske telefoner, langtidstest av rutene i tett innredede tun, full økonomisimulering, gjennomgang av alle animasjoner, språk og klær samt ekstern brukertest. Tidligere tall og navn nedenfor gjelder den gamle versjonen.

## Historikk • Potehavn / Paw Harbor • 23.12.2026, økt 4

Internt utviklingsbygg. Ingen publisering, ingen ekte kjøp. Les også BRIEF, ACCEPTANCE, DECISIONS og rotens README. Ikke regn innholdstabeller som godkjente funksjoner. Økt 1 ble gjort av Codex, økt 2–4 av Claude. Grafikk, logo, figurer, farger og historier er videreført.

Økt 4 fulgte eierens to ønskelister, se [PLAN](PLAN.md). Der eierens ønsker er uenige med BRIEF, gjelder ønskene (DECISIONS 36–40). Det eieren selv må gjøre før lansering, står i [LAUNCH](LAUNCH.md).

## Siste grønne bygg

Kjørt 23.12.2026 på økt 4, alle bestått: `make test` (alle regler, skjermtester og 100 samtidige innlastinger), `bash tools/restore-test.sh`, `bash tools/build-all.sh` (Android, iOS-enhet uten signering og iOS-simulator). `make simulate` besto med 10 000 kontoer før de siste rettelsene i mål. Den nye kjøringen ble stoppet og gjenstår, se BALANCE. `bash tools/clean-check.sh` besto samme natt, før de siste små endringene i mål, lastelinje og butikkbilder. Filmen `bash tools/reel.sh` er tatt opp på nytt.

Spillet startet i iPhone 17 Pro- og iPad A16-simulatorene. Der er bare startskjermen sett, for simulatoren tegner svært sakte. iPad-simulatoren står i høyformat og viser svarte felt. Kontrollsummer i checksums.txt, testutskrift i test-results.txt.

## Nytt i økt 4

| Del | Hva som finnes nå |
|---|---|
| Start | Ny startskjerm. Ada viser rundt med lys på det man skal trykke på. Tre ting er gratis og settes ut selv. Egen figur og navn til slutt |
| Omsorg | Sult, tørst, bad, pels, klør, kulde, varme og vaksiner over tid, vist over dyret. Eget stellerom i 3D. Felles skåler, fløyte, egne navn |
| Innhold | 80 slags mat og drikke, 45 leker, 57 klær til dyr, 9 frisyrer, 60 dyremodeller, 28 mennesker, 487 ting i katalogen (245 av dem flagg), 179 varer, 31 verksteder og stasjoner |
| Folk | Besøkende går rundt og ser på dyrene. Familier adopterer én, sjelden to eller tre, når stellet er godt |
| Hendelser | 38 ulike, noen timer mellom hver, noen bare i en årstid eller høytid |
| Vekst | 120 nivåer, hovedhus i 12 trinn, 98 mål, 54 merker, 7 byggere og hjelpere, land som ryddes |
| Årstider og høytider | Følger kalenderen. Ti høytider med pynt, egne varer og en liten gave |
| Venner | Unikt brukernavn, søk, besøk, hjerter, gaver, flagg og egen figur |
| Egen figur | 84 deler. Går rundt i eget dyresenter og tar imot venner på besøk |
| Konto og kjøp | Google, Apple, sletting av konto og seks diamantpakker er bygd inn, men ikke prøvd med ekte nøkler |

## Milepæler

- **M0 LOKALT TESTET.** Bygging fra en kopi uten .godot og node_modules består (tools/clean-check.sh). CI-filen er ikke kjørt på GitHub.
- **M1 LOKALT TESTET.** Samme dyr etter omstart. Lokal identifikator ligger i klartekst i appens område og må til Keychain/Keystore før ekte kontoer.
- **M2 LOKALT TESTET på Mac.** Hele introduksjonen, 100 XP og 836 mynter. Birk får egen katteplass og kan parkeres og hentes igjen. Hele introduksjonen er ikke spilt på mobil, bare første scene i simulator.
- **M3 LOKALT TESTET delvis.** Hele øya er tegnet på nytt som et dyresenter: egne modeller, malte skygger, tre synlige byggetrinn på alle bygg. 60 dyremodeller med gange, trav og poser. Brygga, klinikken og hjemmet er 3D-rom med Ada, familien og verktøy man bruker selv. Endelig visuell godkjenning gjenstår.
- **M4 LOKALT TESTET delvis.** Parallelle saker, plasser, partnerplass, behov over tid og virkning av bygg. **Innred**: alle bygg kan flyttes og snus, 242 ting og 245 flagg (34 ting bare for diamanter) kan kjøpes, plasseres, snus og legges i boden. Ni øyer med hver sin natur. Øya utvides på nivå 10, 20, 30 og 40. Bygg 4 har ingen egen virkning (vennekode er åpen uansett).
- **M5 LOKALT TESTET delvis.** To økter, 100 samtidige bekreftelser. Varig kontokobling og systematiske nettbrudd gjenstår.
- **M6 LOKALT TESTET delvis.** 40 saker, 36 hunde- og 24 katteprofiler (kandidater). Alle 50 bygg har tomt på kartet, og 48 har en målt virkning. Timeoppdrag, gjenforening, foster, varig omsorg og minnebok er egne grener på serveren.
- **M7 LOKALT TESTET delvis.** Besøk viser vennens dyr, innredning, figur og flagg (ikke lager eller saldo). Kontoen kan slettes i spillet. Rapportering gjenstår.
- **M8–M11** se ACCEPTANCE. Fysisk enhet, marked, målgruppe, støtteadresse, navn og rettigheter, faglig og juridisk gjennomgang, butikkontoer, sandkasser og distribusjonssignering er åpne.

## Dagsrytmen

| Tid | Hva spilleren kan gjøre |
|---|---|
| 2–10 min | Så og høste, lage mos og kjeks, oppfylle ønsker, sende pakker, ta imot gjester |
| 20–60 min | Fisk, drivved og ull, leker, såpe og pledd, nye dyr som finner seg til rette |
| 2 t til flere dager | Bygg, hovedhuset, sene vekster, bakst og klær, ferja |
| Hver dag og uke | Dagspakke, ukemål, timeoppdrag, postkort |

98 mål i rekkefølge, 54 merker i tre trinn, 179 varer, 31 verksteder og stasjoner. Regler i server/farm.ts, tall i tools/goods.py, simulering i BALANCE.md.

## Øya som dyresenter

| Område | Åpner | Formål |
|---|---:|---|
| Tunet | 1 | Velkomst, luftegård, kattehjørne, «Hjem søkes»-tavle |
| Havna øst | 10 | Stell og ro |
| Sørenga | 20 | Aktivitetspark for hunder |
| Fjordlia | 30 | Rolig skog, dam og små hus |
| Nordstranda | 40 | Møteplass for familier og dyr |

Kilden er tools/ground.py. Dyrene går over hele den åpne øya og bruker det spilleren setter ut: hviler i hundehus, klorer på stolpen, spiser ved skålene.

## Kjente avvik

- Ytelse er bare målt på Mac M1 (24 dyr, alt bygd): median 3–9 ms per bilde, p95 under 14 ms, 96–399 tegnekall. Telefoner og nettbrett er ikke målt. Kjør client/tests/speed.gd for å gjenta.
- Den enkle tegneren (OpenGL, brukes av simulatoren og eldre telefoner) har ikke levende skygger. Dyrene får en myk flekk under seg. Simulatoren tegner alt på prosessoren, så farten der sier ingenting om en ekte telefon.
- Spillet er låst til liggende visning begge veier på iPhone, iPad og Android. Holdes en iPad på høykant, viser iPadOS 26 spillet liggende med svarte felt over og under. Vi dreide simulatorene til venstre, høyre og opp igjen: på iPad og iPhone snur bildet og fyller hele skjermen begge veier. Gjenta med `bash tools/turn.sh iPad=<simulator-id> iPhone=<simulator-id>`. Fysiske enheter er ikke prøvd.
- Dra og slipp er prøvd med musehendelser, ikke med fingre på en ekte skjerm.
- Påminnelser: iOS-simulatoren viser spørsmålet om lov. At varselet faktisk kommer, er ikke prøvd på noen telefon. Android-delen er bare kompilert. Planlagte varsler på Android forsvinner hvis telefonen startes på nytt.
- Balansen er simulert med spillere som aldri nøler. Ekte spillere er ikke prøvd.
- Pakker sendes, varer lages og dyr stelles på serveren. Uten nett virker bare øving.
- Ada og verktøyene er spill, ikke veterinærråd. Ingen fagperson har sett på dem.
- Steget «Ta imot» kan ikke avvises til partner som eget valg.
- Google- og Apple-innlogging og kjøp har nå ekte nøkler på testserveren, men er ikke prøvd på en telefon ennå.
- Lydene er målt og kontrollert for klipping, men ingen har lyttet til dem. Eieren må høre om de er gode nok.
- Månenyttår er lagt inn til og med 2040, så lenge listen i tools/feast.py rekker.
- Etter to år er en vanlig spiller på nivå 94 av 120. Tallet gjelder simulerte spillere.

## Neste konkrete steg

1. Eieren åpner TestFlight på iPhone, spiller ti minutter og prøver dra og slipp, lyd og en påminnelse (A13).
2. Prøv innlogging med Apple og Google, og ett kjøp i sandkassen. TestFlight tar ikke betalt.
3. La fem nye personer spille den første halvtimen (A15). Testere utenfor eierens egen konto krever Apples betagjennomgang.
4. Google Play-konto, hvis Android skal prøves med kjøp.
5. Avtale med et dyresenter før noe om andelen vises i spillet.
6. Kjør `make simulate` og `python3 tools/balance.py` med de rettede målene.
