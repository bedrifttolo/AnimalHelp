# Tekniske valg
1. Potehavn på bokmål, Paw Harbor på engelsk. Navn er arbeidstitler. Ingen varemerkeklarering. Dyr og familier har lokale visningsnavn. Private navn er en lokal overstyring. Saker bruker samme identitet uavhengig av språk.
2. Original Blender-geometri og original illustrasjon. Fast bakgrunn i nærbilder, ortografisk 3D i havna. Ingen av referansebildene følger med. Leveransen bruker ikke generativ AI i drift.
3. Nakama HTTP direkte via Godot HTTPRequest for et lite RPC-grensesnitt. TypeScript er eneste autoritet for tid, formidling og saldo. En privat lagringspost per konto med CAS. En gammel revisjon kan ikke betale på nytt. De siste 64 ID-ene gir gjenkjennelig gjentakelse, eldre avvises ved foreldet revisjon. Oppdeling av store album og varig hendelseskø gjenstår.
4. Kun lokal test. Docker binder til 127.0.0.1. Android-emulator bruker 10.0.2.2. Serverens standard testnøkkel er offentlig. Ikke eksponer dette på Internett. Ingen ekte betaling. Ingen analyse-SDK. Ingen produksjonsmodus.
5. Innhold fra docs/BRIEF.md genererer nivådata. Serveren runder opp diamanttiden og ned hver inntektskomponent. Oppgradering avrundes til nærmeste 10. Aktiv kansellering gir halvparten tilbake, ventende full refusjon.
6. Parallelle saker (server/residents.ts). Saken spilleren arbeider med beholder feltene sine på toppnivå. Alle andre ligger i `residents` med samme felter. `harbor` parkerer, `open:<nr>` henter frem og `next` tar imot. Gamle lagringer trenger ingen migrering, `seq` utledes fra siste sak. Reservasjon, kapasitet og betaling skjer i samme CAS-skriving.
7. Plasser. Start med én hund og én katt. Nivå 3 og 5 gir én artsplass. Nivå 10, 14, 20, 30, 39 og 48 gir valgfrie plasser. Fullt senter gir én partnerplass, også til et par, og partnergjester flytter inn automatisk når det blir plass. Er også partnerplassen opptatt, venter neste sak uten trekk.
8. Behov over tid regnes fra lagret tidspunkt etter én rolig time. Per time faller mat 2, hygiene 1, hvile 1,5 og aktivitet 2, aldri under 55. Helse og trygghet faller ikke. Introduksjonen er unntatt. «Kort stell» er gratis, gir ingen XP og løfter til 75. Tallene er hypoteser.
9. Bygg på nivå 2, 6, 7, 8 og 9 øker riktig omsorgsverdi for riktig art, +2 per ekstra trinn. Øvrige bygg står i punkt 13. Byggemenyen viser virkningen når den finnes.
10. (Avløst av punkt 25.) Raseprofiler var formvarianter av to modeller. content/breeds.json merker alle som CANDIDATE. Ikke omtal dem som godkjente raser før faglig og registermessig kontroll.
11. Dyr bruker prosedyrebevegelser på leddene fra Blender (client/views/animal.gd, tidligere pet_motion.gd). Steglengden følger farten, så poten står stille i bakken. Stier bruker samme rutenett som serverens plasseringsregler.
12. Verktøylinjen i havna er én rad og oppgavelisten ligger på venstre side, slik briefen ber om. Farger, knapper, logo og kort er uendret.
13. tools/buildings.py er eneste kilde for byggenes navn, form og virkning. Timeoppdrag (server/offers.ts), minnebok, foster og gjenforening avgjøres på serveren.
14. Øya skal leses som et dyresenter, ikke en landsby. Hvert område har ett formål, og husene har luftegårder, hundehus og poteskilt. Kvaliteten sikter mot Hay Day, men modeller, kart og grensesnitt er egne.
15. tools/ground.py er eneste kilde for kyst, områder, veier, tomter, ting og startoppsett. Samme regler finnes i server/ground.ts og client/domain/ground.gd. En plan avvises når noe står i sjøen, på vei, oppå noe annet eller sperrer en dør. Hele planen lagres samlet, så en avvist plan endrer ingenting.
16. (Endret i punkt 27.) Ting til øya kjøpes for mynter, aldri penger, og gir ingen fordel i spillet. Kjøpte ting forsvinner ikke, de legges i boden. Et nytt område åpner ferdig møblert, og spilleren eier møblene. Grense 360 ting.
17. Den gamle plasseringen av fire hus (`layout`) flyttes over til den nye planen når spilleren laster. server/layout.ts er fjernet.
18. Alle modeller på øya lages av tools/blender/kit.py og village.py. Flater det faste kameraet aldri ser, er fjernet. Skygger fra hus og trær males én gang i en tekstur, bare dyrene kaster levende skygge. Dyredeler mindre enn noen få piksler tegnes ikke på avstand (1 693 til 383 tegnekall for hele øya).
19. Den enkle tegneren venter skjermfarger fra egne shadere og legger lys med skygge oppå ferdige farger. Shaderne regner derfor om selv, og levende skygger er av der. Begge tegnere gir nå samme uttrykk.
20. Bakken og sjøen er delt i små ruter. Simulatorens tegner mister trekanter som strekker seg langt utenfor bildet, og svake grafikkbrikker kan gjøre det samme.
21. Knappene følger skjermens trygge område, så kamerahull og hjemlinje ikke dekker dem (`keep_clear` i client/views/harbor.gd).
22. Simulatormotoren bygges med få moduler. Nye motorfunksjoner må slås på i tools/arm-sim.sh. tools/mobile-qa.sh feiler nå når spillet ikke vises. Før lagret den bare et tomt bilde.
23. Eieren ba om en spilløkt som i Hay Day: dyrk, lag, lever, tjen, bygg. Vi bruker de kjente vanene (nivåstjerne oppe til venstre, saldo oppe til høyre, butikk nede til venstre, dra varer og sigd over bed, tidtakere, pakketavle, ferje). Alle figurer, ikoner, vinduer og tekster er egne. Oppgavene handler om dyrene: fôr, leker, såpe, pledd og hus til fosterhjem og gjester. tools/goods.py er eneste kilde for varer, verksteder, mål og merker, server/farm.ts for reglene.
24. Ventetidene følger en trapp fra 2 minutter (gulrot) til 12 timer (tindved), ferja går hver tiende time og gjester kommer hvert tiende minutt. Slik er det noe å gjøre både på to minutter og etter en natt. Ingenting visner, ingen dyr blir verre, og ingenting går tapt ved fravær.
25. 60 egne dyremodeller (36 hunder, 24 katter) fra tools/pets.py. Alle er CANDIDATE i content/breeds.json. Ingen er omtalt som godkjent rase.
26. Klinikken, brygga og det nye hjemmet er ekte 3D-rom i full størrelse. Spilleren bruker teppe, skanner, lupe, stetoskop, termometer, bandasje, håndkle og børste direkte på dyret. Et trykk på verktøyet lar Ada gjøre det, så ingen trenger presis berøring.
27. (Utvidet i punkt 44 og 46.) 152 ting til øya. 21 er sjeldne og koster diamanter, resten mynter. (Endret i punkt 36.) Sjeldne ting er pynt og gir ingen fordel. Ny ting på hvert av de 50 nivåene. Grensen er 480 ting satt ut, men det man eier utover det, ligger i boden.
28. (Endret i punkt 38.) Ni øyer. Naturen skiftes, planen og reglene er de samme, så ingen må bygge på nytt. Sju koster mynter, to koster diamanter. Venner ser øya når de besøker.
29. Nye dyr trenger ro før første lek: 0 minutter for de to første, så 10 minutter mer per dyr, høyst fire timer. Hvert oppfylt ønske gjør resten en femtedel kortere. Kan ikke kjøpes bort, fordi diamanter aldri skal gjelde trygghet. Grunnen er simuleringen: uten dette sto senteret nesten alltid tomt.
30. Varer til overs kan selges fra forrådet for 40 % av verdien. Simuleringen viste at forrådet ellers kunne fylles med varer ingen spurte etter.
31. Erfaring fra varer vokser med kvadratroten av verdien over 20. Ellers ville varer alene ført en aktiv spiller til nivå 50 på 34 dager.
32. (Antall og tekst er erstattet av 183–186.) Påminnelser er av til spilleren slår dem på. Høyst én om dagen, bare mellom 9 og 20, bare gode nyheter (client/domain/reminders.gd). De planlegges på telefonen, uten server. Den innebygde delen er mobile/ios/Reminders.m og mobile/android/Reminders.java. APK-en fra Godot alene har ikke den Android-delen, Gradle-bygget har den.
33. Fargene som settes per øy, må regnes om i den enkle tegneren (`paint` i shaderne). Uten det blir bakken utvasket på eldre telefoner.
34. Tiril.glb, Birk.glb, clinic.png, home.png, dock.png og pet_motion.gd brukes ikke lenger i spillet. De er beholdt i prosjektet og holdt utenfor mobilbyggene. Eieren avgjør om de skal slettes.
35. Når innloggingen løper ut (Nakama gir 60 sekunder som standard), logger klienten inn på nytt og sender samme kommando én gang til. Kommando-ID-en gjør det trygt. Før viste spillet «Frakoblet» for ett trykk.
36. Eieren har bestemt at diamanter kan selges for ekte penger. Det går gjennom Apples og Googles egne kjøpssystemer, som begge butikker krever for digitale varer. Kunden kan betale med Apple Pay-kortet sitt i Apples eget vindu. Serveren deler bare ut diamanter etter at butikken har bekreftet kvitteringen, og samme kvittering virker én gang (server/online.ts). Helse, vaksiner og trygghet kan aldri kjøpes eller sperres av betaling.
37. Google- og Apple-innlogging kobles til gjestekontoen, så ingen mister noe ved å vente. Brukernavnet er unikt uten hensyn til store og små bokstaver, og kan endres én gang i måneden. Kontoen kan slettes i spillet, som begge butikker krever. Uten nøkler sier knappene ærlig at det ikke er koblet til.
38. Årstidene følger kalenderen. Øyene er utvidelser med egen natur, ikke årstider. Høytider har egne datoer (tools/feast.py), også påske og månenyttår, som flytter seg hvert år.
39. Hovedhuset har 12 trinn og styrer hvor langt resten kan bygges. Nivåene går til 120. Byggetidene vokser fra minutter til dager. Alt som tar tid, kan kortes ned med diamanter.
40. Sju byggere og hjelpere. De første koster mynter, de siste koster flere diamanter enn man rekker å tjene. Det er eierens valg. Simuleringen viser at man kommer like langt uten, bare saktere.
41. Behov vises over dyret: sulten, tørst, skitten, lang pels, lange klør, kald, varm og vaksine. De stopper på et trygt gulv, så fravær gir ventende stell og aldri sykdom eller død. Felles skåler gjør at dyrene klarer seg selv en stund.
42. Hendelser kommer sjelden og aldri en av de fem siste om igjen. De gir noe ekstra å gjøre, men tar aldri fra spilleren mynter eller dyr.
43. Ada viser rundt i starten (server/tour.ts, client/views/guide.gd). Tre ting er gratis og settes ut av spilleren selv, og eget utseende og navn velges til slutt. Turen husker hvor man var. Den som hopper over, får tingene i boden. Spillere fra før ser den ikke.
44. Høytidsvarer selges bare i sin høytid, og serveren avviser kjøp utenfor. Det man har kjøpt, beholder man og kan bruke hele året. Butikken viser hvor mange dager som er igjen, og hva som kommer neste gang. En liten gave gis én gang per høytid.
45. Pynt på hus, dører, folk og menyer i høytiden kommer av seg selv og koster ingenting.
46. 245 flagg fra pakken flag-icons (MIT). Listen inneholder også områder som ikke er egne land, og spillet tar ikke stilling til det. Det første flagget er gratis. Å vise land er frivillig, og venner ser det.
47. Egen figur (tools/robe.py, 84 deler). Grunnutvalget er gratis og åpent for alle, uten spørsmål om kjønn. Klær er pynt og gir ingen fordel. Serveren sjekker at man eier det man har på. Venner ser figuren i listen og på besøk.
48. Besøk viser bare en fast liste felter. Figur og flagg ble lagt til med vilje 23.12.2026. Testen feiler hvis noe annet slipper ut.
49. Lyd av dyr er ekte opptak med fri lisens (CC0 eller offentlig eie), beskåret og filtrert. Musikk og effekter lages av tools/audio.py. Kilder i THIRD_PARTY_NOTICES.
50. Serveren fører egen liste over leverte kvitteringer (`receipts`), lagret i samme skriving som diamantene. Før avgjorde Nakamas `seenBefore`, og da kunne en spiller betale uten å få noe hvis lagringen sviktet rett etter kontrollen. Ukjente varer svarer `RECEIPT`, ikke `USED`, så telefonen ikke melder dem som levert (server/tests/shop.cjs).
51. Dyrene på kartet og i rommene er de samme modellene. Rommet starter derfor på nytt når man kommer fra kartet. Før gikk dyret inn fra et sted bak kameraet.
52. Utsikten fra rommene følger årstiden. Bryggeplankene får bare et tynt snølag, ellers ble de helt hvite.
53. Første vaksine hos Ada teller for mål og merker. Simuleringen viste at målet ellers stoppet mållisten for raske spillere. Målet om leker er nå å ha fire, siden alle starter med to.
54. Simuleringen er delt i skiver som kan gjenopptas (tools/simulate.sh, tools/simulation/merge.cjs). Hele og oppdelte kjøringer ga identisk tabell for 24 kontoer. De simulerte spillerne følger nå alle mål.
55. Lastelinjen følger klokka, ikke antall bilder, så en treg telefon ikke venter lenger enn nødvendig.

## 23.12.2026 • Paw Rescue

56. Begge språk viser Paw Rescue. Vi beholdt pakkene, varenummer, den gamle lagringsmappen og interne filnavn for å ta vare på lokal fremdrift og koblingen til eksisterende kontoer.
57. Vestkysten åpnes gjennom spill. Kløverenga åpner på nivå 55, Humlebakken på 70, Kattekrattet på 85, Solgløtt på 100 og Vestpynten på 120. Hvert område har en ny gjenstand for mynter. Vi beholdt koordinatene og numrene til trær og steiner som kunne ryddes før utvidelsen.
58. Spilleren kan holde inne og dra et bygg. Kartet glir ved kanten. Den kostbare kontrollen av gangveiene skjer når spilleren slipper. Vi fjernet pilene og gjorde flagg med stang 18 prosent mindre.
59. Ada får kortere replikker på begge språk. En diskret ring etter en pause erstatter hånden. Vi beholdt skrifter og vinduer, og brukte den eksisterende lasteskjermen til den nye logoen og tipsene.
60. Dyr og folk får en myk skygge ved bakken også utenfor området med detaljerte skygger. Veivalg oppdateres etter flytting. Vind, røyk og damp tar hensyn til redusert bevegelse.
61. De 40 første historiene beholder dyrene sine. På eldre kontoer setter serveren breedFrom etter neste dyr på brygga. Besøkende får bare numrene til synlige dyr som trenger gammel raserekkefølge i classicPets. Vi testet begge rekkefølgene i samme tun.
62. Startsaldoen er fortsatt 15 diamanter. Opplæringen gir tre, hver femte nivåøkning én, ukespremien to og merkene én, én og to. Hver femte omplassering gir høyst én per dag. Første fulle ferge og deretter hver tredje fulle ferge gir én. Vi beholder tidligere opptjent saldo. Se BALANCE for en avgrenset simulering.

## 23.12.2026 • Økt 6: små i barnestua, søvn, alder og nye dager

63. Eieren ønsket kull, både som tilfeldig hendelse og planlagt av spilleren. Reglene ligger i server/nest.ts. Begge foreldre må være voksne, friske, vaksinerte og uten slektskap. Mor hviler i to uker etterpå. To med brettede ører, uten hale eller med svært korte bein kan ikke pares med hverandre. Par som kom sammen, og dyr med eier, er unntatt. Dette er spillregler og ikke avlsråd. En fagperson må lese dem før lansering.
64. Kull gir aldri mer penger enn andre dyr, og en blanding er ikke mer verdt enn en annen. Boka med 28 blandinger er en samling, ikke en prisliste. Kryss med kjente helseproblemer er utelatt. 27 har egen modell, og snøskokatten fantes fra før. Alle er kandidater (CANDIDATE).
65. Foreldre i boka gir ny blanding i omtrent seks av ti unger. Ellers ligner ungen på en av foreldrene og kalles «A × B». Fire gjester fra bygda kommer innom hver dag, oftere en som passer til noe spilleren mangler.
66. Overraskelseskull kan slås av. Planlagte kull bestemmer spilleren alltid selv.
67. Unger vokser en måned per døgn til de er ett år. Deretter eldes dyr en uke per døgn, og de stopper på en høy alder. Spillet forteller aldri om død. Dyr fra før begynner å eldes fra i dag, så ingen hopper i alder.
68. Dyr sover i økter på 45 minutter, mest om natten etter telefonens klokke. Unge, gamle og katter sover mest. Søvn sperrer aldri for stell. Telefonens tidssone styrer bare søvn og gir ingen belønning.
69. Dagens oppgaver er fire ulike, trukket for hver konto. I tillegg ligger tre hasteoppgaver klare hele tiden, og en ny kommer tjue minutter etter at en er hentet. Serveren gir bare oppgaver som kan gjøres med en gang. En hasteoppgave kan byttes, og det tar fem minutter.
70. Dagens kiste gir en byggedel i stedet for en diamant, og ukens kiste gir tre diamanter i stedet for to. Den gamle simuleringen hentet aldri dagens kiste, så gratis diamanter var høyere enn tallene viste.
71. Hver ukedag har sitt tema, og hver dag finner ett av dyrene noe. Ingen mister noe ved å være borte.
72. 65 hendelser. 14 har to valg med hver sin fortelling. Ingen valg er feil. De siste 12 kommer ikke igjen.
73. Nye mål ligger mellom de gamle. Spillere fra før fortsetter på målet de hadde.
74. Besøk viser alder og utseende på synlige dyr (`folk`), men ikke foreldre. Testen feiler fortsatt hvis noe annet slipper ut.
75. Et dyr som har flyttet inn, etterlater en kopi på undersøkelsesbordet til neste kommer. Den kopien telte først som et ekstra voksent dyr og ga XP to ganger. Funnet av testen og rettet før bygg.

## 23.12.2026 • Polsk

76. Eieren ønsket polsk, med engelsk som standard. Spillet følger derfor ikke lenger språket på telefonen. Tidligere valg av norsk beholdes.
77. Norsk og engelsk står fortsatt sammen der teksten brukes. Polsk slås opp med den engelske teksten i content/polish.json (client/domain/lang.gd). Der samme engelske ord har to betydninger, som Play, skiller den norske teksten dem. Mangler en polsk tekst, vises den engelske.
78. Polsk har tre former etter tall. De skrives {dom|domy|domów} og velges av Lang.fit. Setninger med dyrenavn er skrevet slik at navnet ikke må bøyes.
79. Lilita One mangler sju polske bokstaver, store og små. tools/title_font.py setter dem sammen av skriftens egne former. Lisensen krever nytt navn på en endret skrift, så den heter Paw Title.

## 23.12.2026 • Bare liggende

80. Eieren vil at spillet bare skal vises liggende på iPhone og iPad, og at det skal kunne snu begge veier. Det var allerede satt opp slik (`window/handheld/orientation=4`, og bare LandscapeLeft og LandscapeRight i Info.plist). Vi beholder `UIRequiresFullScreen`. Apple har varslet at nøkkelen ikke lenger hindrer endring av vindusstørrelse for apper bygget med iOS 27 SDK (TN3192), så dette må vurderes på nytt før et slikt bygg.

## 23.12.2026 • Flere av samme, stjerner og stil (økt 6, andre del)

81. Eieren vil at ingen skal bli rik fort, at man skal kunne ha én, så to og tre av samme ting på høyere nivå, og at hver oppgradering skal gi både finere utseende og mer fart. Priser settes i dager med inntekt, målt av simuleringen. Se [BALANCE.md](BALANCE.md).
82. Hver stasjon finnes i opptil tre eksemplarer (`oven`, `oven2`, `oven3` i content/goods.json, feltet `of` peker på den første). De lager det samme. Stasjoner fra nivå 61 og opp finnes i to, og kopier som først ville åpnet over nivå 116, finnes ikke.
83. Stasjoner får stjerner fra én til fem i stedet for mestring som teller timer. Et tydelig kjøp med pris og tid passer bedre for barn og korte økter, og stasjonen virker mens den blir oppgradert.
84. Bygg, hovedhus og stjerner deler byggerne. Da betyr en ny bygger noe, og det blir et valg hva som skal bli ferdig først.
85. Alle bygg og stasjoner har tre utgaver av modellen: som ny, pusset opp og som et lite hotell. De lages av de samme skriptene med ett ekstra tall (`LUX` i tools/blender/village.py), så formen, skiltet og stilen er den samme. Hovedhuset har fortsatt sine tolv modeller. Stiene følger hovedhuset: jord, brostein fra nivå 4 og lyse heller fra nivå 8.
86. Spilleren velger farge på vegger og tak og en stil rundt huset: hage, kyst eller hotell. Fargen legges på i skyggeleggeren (vegger og tak er merket i fargens fjerde tall), så det trengs ingen egne modeller. De fineste fargene krever et finere bygg. Venner ser det samme når de er på besøk.
87. Snøen ligger nå flekkvis på takene, ellers så ingen fargen de hadde betalt for om vinteren.
88. Eieren spurte om våre egne tall for erfaring, diamanter og køplasser henger sammen, siden Hay Day ikke har pålitelige tall. Én dags inntekt tilsvarer 33 til 77 diamanter og ett døgns ventetid 76, så tid og penger veier likt. To ting hang ikke sammen og er rettet: en varig plass i køen koster nå 6, 12, 18 og 24 (før 3, 6, 9 og 12, mindre enn å hoppe over én time), og verksteder legger mer til varene jo høyere nivå oppskriften har.
89. Fasadene står i skyggen, så lyse farger ble grå. Vegger får nå varmt lys fra bakken i skyggeleggeren. Det fineste trinnet har glatte paneler med hvite lister, og steinhus får tilhugget stein i jevne rader i stedet for bar puss.
90. Gull og messing speiler himmelen og sola. Gulltaket skinner, og irret kobber har en svak glans. Markisene følger takfargen.
91. Brostein og heller har rett kant med kantstein. De lyse hellene har en tynn stripe messing. Bare jordstien går ujevnt over i gresset.
92. Farger som ikke er åpnet, vises med lås og kan prøves på huset slik det blir på det trinnet. De har ingen pris før de er åpnet.

## 23.12.2026 • Et drømmested for dyr, ikke en by (økt 6, tredje del)

93. Eieren spurte om alle bygg har en hensikt, eller om noe bare ser ut som en by. Alle 50 bygg hadde en virkning i reglene, men 23 hadde navn eller tekst som kunne stått i en hvilken som helst by. De har fått navn etter hva dyrene gjør der, og alle 50 har én setning om nytten for dyrene. Utseendet er det samme. Navnene i BRIEF er ikke endret. Listen ligger i tools/levels.py.
94. Dyrene bruker byggene. De hviler foran rommene, leker ved lekeplassene og sitter ved kjøkkenet. Før brukte de bare pynt og skåler.
95. Hjelperne spilleren har ansatt, går rundt på tunet og setter seg ned hos dyrene når de ikke bygger.
96. Plass til dyr følger nivået: 3 på nivå 1, 5 på 5, 7 på 8, 10 på 10, 12 på 14, 16 på 20, 20 på 30, 24 på 39, 28 på 48, 32 på 64, 36 på 85 og 40 på 110. Rommene og hovedhuset gir de første plassene. Hunde- og kattehus som står på tunet, gir resten. Hus i lageret teller ikke, og husene som følger med et nytt område, er allerede regnet med.
97. Neste hus koster grunnprisen pluss 120 mynter per plass ganget med kvadratet av plassene man har kjøpt. De første er billige, og nummer femten koster rundt 23 500.
98. Dyrene kommer tilfeldig, én til fire timer fra hverandre, og høyst tre venter på brygga. De fire første kommer med en gang. Spilleren kan ta imot en annen enn den som står først. Ingen forsvinner når noen går foran.
99. Fra nivå 5 kan man sende redningsbilen etter en hund, en katt eller den som trenger det mest. Man betaler for turen, aldri for dyret. Prisen er lik for hund og katt og for alle raser, og den som trenger det mest, koster halvparten. Turen tar 45 minutter. Redningsbilen og båthuset gjør den 25 minutter kortere, og fyret får flere til å finne fram selv.
100. Alle hus med pipe har røyk i alle utgaver, fontener har sprutende vann, og blader og blomster på husene rører seg i vinden. Redusert bevegelse stopper alt.
101. Juletrær og annen høytidspynt sto oppå fontenene ved de fineste husene. De står nå ved siden av, og tar plassen til blomsterkrukkene på enklere hus.
102. Eieren: det skal aldri komme flere dyr enn det er plass til. Høyst så mange venter på brygga som det er ledige plasser, og aldri flere enn tre. Bare dyr som får plass, dukker opp. Når det er fullt, kommer ingen, og etter at en plass blir ledig, går det noen timer. Blir en plass brukt til noe annet, venter det siste dyret et annet sted, beholder nummeret sitt og er det neste som blir spurt. Unntak: de fire første vennene og dyr fra en hendelse kan bo hos et partnersenter når det er fullt.
103. Et kull trenger ledige plasser før det planlegges. Opptil tre plasser holdes av, og kullet blir aldri større enn det. De små sover hos mor og flytter til sine egne plasser når de er store nok. Når de er født, frigis plassene som ble til overs. Overraskelseskull og en mor utenfra kommer bare når det er plass. Setter man bort et hus etterpå, blir de små hos mor til det er plass.
104. Redningsbilen kan bare sendes når det er en ledig plass. Plassen holdes av til dyret er tatt imot.
105. Eieren: hjelperne skal bare hjelpe med bestemte ting, så spillet aldri går av seg selv. Hver hjelper har én egen jobb: Leif bygger, Tuva fyller vann, Olav høster, Minh fyller matskåler fra lageret, Selma børster, Magne henter egg, ull og melk, og Aisha ringer familier. De sår ikke, lager ikke mat, sender ikke pakker, går ikke til veterinæren, leker ikke, tar ikke imot dyr og velger ikke hjem.
106. Spilleren ber hver hjelper komme på vakt. En vakt er fire timer, én gang om dagen, med tre til seks små oppgaver. Arbeidet gir ingen erfaring og teller ikke i oppdrag. En måned borte gir høyst én vakt hver.
107. Leif og Tuva er frivillige. De fem andre får lønn per vakt: 20 mynter pluss 3 til 5 per nivå. Uten lønn har de fri, og det blir aldri gjeld. Er det ingenting å gjøre hele vakten, kommer lønna tilbake. Alle bygger fortsatt én ting hver uten lønn, for det er betalt når de blir ansatt. Tuva kostet 400 mynter og er nå gratis.
108. Leif hadde ansiktet til et barn på tunet. Han har nå samme voksne figur som bygger på husene.

## 23.12.2026 • Trygghet, tall og et fullere tun (økt 6, fjerde del)

109. Tunet ble stående nesten tomt fordi nye dyr var klare for en familie etter høyst fire timer. Nå gjelder de korte tidene bare de åtte første. Fra det niende bor et dyr på senteret i opptil ett døgn per plass, høyst fire uker, og tiden er svært ulik fra dyr til dyr. Hvert oppfylte ønske tar bort en femdel, men høyst en halv time. Tiden kan fortsatt ikke kjøpes bort.
110. Når husene er tre fjerdedeler fulle, eller det ikke er plass til den neste, blir den som har vært der lengst klar for en familie. Én om gangen. Da står ingen fast, og de som spiller mye, må ikke vente i uker.
    Simuleringen viste først at tunet likevel ble tomt på høyt nivå: hver ankomst tok flere minutter, og dagens arbeid tok all tiden. Derfor kan Ada gjøre mottaket når spilleren har tatt seg av ti dyr. Helsesjekk, papirer, vaksine, bad, mat og seng er de samme, og omsorgspakken koster det samme. Det gir ingen erfaring. Spilleren må fortsatt trykke for hvert dyr, så ingenting går av seg selv. En familie kan også velge et dyr som har funnet seg til rette, uten at spilleren har lekt med det først.
111. Når det bor flere enn seks dyr på tunet, blir samlet bading, børsting, klipp av klør og varme ikke mer enn for seks. Ellers brukte den som spiller tre minutter om dagen, 92 % av tiden på stell. De steller hverandre. Mat og vann er som før. Dessuten: høyst seks dyr ønsker seg noe samtidig, og ett mer for hvert femtende nivå. Ellers ville et fullt tun bli en plikt og gi for mye penger. Den som har ventet lengst, er neste.
112. Kosen et fint bad eller soverom gir, forsvinner ikke mens dyret bor på senteret. Ellers hadde byggene mistet hensikten nå som dyrene bor der i dager.
113. Eieren: ikke fjern eller skjul noe for å gjøre starten enklere, bare legg inn en lovlig teller, så det kan justeres senere. Alt er der som før.
114. Telling og feilmeldinger skjer bare etter et ja. Spørsmålet kommer én gang per oppstart til det er besvart. Ja og nei er like store, og å lukke vinduet er ikke et ja. Serveren lagrer bare summer per dag, uten konto, enhet eller adresse. Derfor kan ikke én spillers tall finnes igjen. Se [PRIVACY.md](PRIVACY.md). Ingen utenforstående tjeneste er brukt.
115. `node tools/insight.mjs steps` viser hvor nye spillere stopper de første ti minuttene. Bare de som har svart ja, er med, så tallene viser ikke alle.
116. Kjøp og grensesiden krever at noen svarer på et gangestykke. Tre feil stenger i fem minutter. Ett svar gjelder ett kjøp. Et barn som kan gange, kommer forbi, så telefonens egen kjøpssperre er nevnt på siden for voksne.
117. Grensen er 700 kroner i måneden til en voksen velger noe annet: 0, 200, 700, 1500 eller 5000. Lavere gjelder med en gang, høyere etter et døgn. Den største pakken til 1399 kroner krever altså at noen har hevet grensen dagen før. Serveren svarer på om kjøpet får plass før butikken åpnes. Det som først er betalt, blir alltid levert.
118. Å melde fra om en spiller blokkerer med en gang. Meldingen ligger hos den det gjelder og forsvinner med kontoen. Hvem som meldte fra, lagres bare som et omregnet tall. Eieren leser dem med `node tools/insight.mjs reports` og kan ta bort et navn.
119. Andel til et ekte dyresenter: hver betaling setter av 10 % av det som er igjen etter mva. (25 %) og butikkens andel (30 %), altså 78 kroner av 1399. Beløpet lagres sammen med diamantene og strykes hvis betalingen blir refundert. Tallene står i content/partner.json og er anslag. Ingen penger flyttes av seg selv.
120. Spillet sier ingenting om et dyresenter før en avtale er signert og `active` er satt. Da vises navnet, prosenten, det som faktisk er utbetalt, og dyrene som søker hjem, med lenke til senterets egen side.
121. Refusjoner fra Apple og Google tar tilbake diamantene som er igjen, aldri under null.
122. Større tekst gjør de små bokstavene størst. Overskriftene er like. Vibrasjon er på fra start og kan slås av.
123. Lydene er målt, ikke hørt. Ingen klipper. Lyden for nei stoppet brått og var for mørk for en telefonhøyttaler, og er laget på nytt. Saks, hammer, børste og høsting lå under musikken og er hevet.
124. Venner ser opptil 40 dyr på besøk, mot 24 før, siden senteret nå kan ha så mange.

## 23.12.2026 • På nett og til TestFlight (økt 7)

125. Eieren ba om innlogging, gratis database, kjøp og et bygg på egen telefon. Det går foran «ingen publisering» for nettsiden, testserveren og intern TestFlight. Appen lanseres ikke, og ingen ekte kjøp gjøres.
126. Diamanter kjøpes gjennom Apples egen butikk, ikke med en egen Apple Pay-knapp. Apple krever det for digitale varer.
127. Neon har databasen og Render kjører serveren. Begge er gratis og ligger i Frankfurt. Prisen er at serveren sovner, så appen venter på den i opptil 100 sekunder ved oppstart.
128. GitHub-lageret AnimalHelp er offentlig. Spillet er derfor ikke sendt dit. Render leser et eget privat lager, paw-rescue-server, med bare serverkoden. `bash tools/server-repo.sh` lager innholdet og stopper hvis en hemmelig verdi har blitt med.
129. Nakama hentes fra Docker Hub i stedet for leverandørens eget register, som avviste Render med for mange forespørsler. Kontrollsummene er like.
130. TestFlight har egen fil, `.env.testflight`. Den lokale utgaven fortsetter å bruke den lokale serveren.
131. Apple-nøkkelen som lå på Mac-en, er laget for RevenueCat i et annet prosjekt og er ikke brukt. Signering og opplasting går gjennom Xcode.
132. Diamantpakkene er bare åpne for Norge til flere land er avklart.
133. Google-innloggingen har et eget prosjekt, så den ikke deler navn og testere med en annen app. Googles vilkår for bruk av innlogging er godtatt på vegne av eieren.
134. Andelen til et dyresenter regnes av det Apple og Google faktisk betaler ut. Sandkassekjøp teller aldri. Utbetaling skjer for hånd etter en signert avtale.

## 23.12.2026 • Farvel, Google Play og dyresenteret (økt 7, del 2)

135. «Vink farvel» gjorde ingenting, fordi knappen og «Plasser her» brukte samme kommando. Den gjelder nå bare plassering når noe faktisk plasseres. En ny test, client/tests/story.gd, spiller hele den første historien med de samme knappene som spilleren. Den gamle testen hoppet over dette steget.
136. Android bygges i to deler, appen først og spillinnholdet etterpå. Det gamle opplegget trengte over 2,5 GB ledig plass, det nye rundt 1,6 GB.
137. To kontoer mot Google, begge bare for Paw Rescue. Serverens konto kan bare lese kjøp. Opplastingskontoen kan bare lage utkast og testutgaver, og nøkkelen ligger bare på denne Mac-en. Den fikk ikke lage produkter, fordi Google da også gir den lov til å levere juridiske erklæringer.
138. Prisene i Play er satt før merverdiavgift, slik at de blir de samme som i App Store. Produktene er bare åpne for Norge.
139. Serveren skriver i eierens logg hvorfor en kvittering ble avvist. Før så en feil nøkkel og en falsk kvittering like ut.
140. Forslaget til mottaker er Dyrebeskyttelsen Bergen: samme by, stiftet i 1862, registrert i Frivillighetsregisteret og med eget hjelpesenter. Alternativet er Dyrebeskyttelsen Norge. Brev og avtaleutkast ligger i docs/shelter. Ingenting er sendt.
141. Månedens andel regnes nå rett fra rapportene til Apple og Google. Andre apper på samme konto holdes utenfor. Betalingen gjør eieren selv i banken.

## 23.12.2026 • Annonser mot diamanter (økt 7, del 3)

142. Eieren ba om belønnede annonser. Det går foran rådet i BRIEF om å unngå annonser. Spilleren velger selv hver film, ingen annonser dukker opp av seg selv, og ingenting i spillet krever dem.
143. Tre filmer gir 2 diamanter, med fire timers pause og høyst tre runder i et rullerende døgn, fra nivå 3. Vanlig spill gir rundt 2,4 diamanter om dagen, så annonser kan høyst gi litt over det dobbelte i tillegg. Den minste pakken på 80 diamanter tar to uker med alle ni filmene hver dag. Kjøp er derfor fortsatt verdt det.
144. Antallet og belønningen står før hver film. Googles regler krever det når flere filmer hører sammen.
145. Serveren teller, ikke telefonen. Hver film har en billett som bare kan brukes én gang, og i en ekte utgave gjelder bare Googles signerte melding. En port foran spillserveren (tools/ad-gate.mjs) kontrollerer signaturen, fordi Nakama ikke kan det selv.
146. Testbygg viser Googles øvingsannonser. Å se egne ekte annonser kan stenge AdMob-kontoen. Øvingsannonser sender ingen signert melding, så testserveren stoler på appen. En ekte server gjør ikke det.
147. Google får ingenting før spilleren trykker på en film. Appen ber ikke om sporing på iPhone. Se 150 for barn.
148. Porten avviste først Googles egen adressekontroll, som bruker det oppdiktede annonsenummeret 1234567890. Den får nå ja, men aldri diamanter. Porten skriver i loggen hvorfor en melding ble avvist.
149. Status som næringsdrivende gjelder hele Play-kontoen, også Kollekt. Eieren trodde først nei, men har enkeltpersonforetak og selger diamanter. Telefon, adresse og e-post var allerede synlige gjennom Kollekt. D-U-N-S-nummeret er nytt.
150. Eieren vil at barn skal kunne spille, så kravet om 18 år er tatt bort i appen, på serveren og i vilkårene. Vi spør ikke om alder. Alle spillere får derfor annonsene som er laget for barn: Googles innstilling CHILD, merket G, aldri personlige, og ingen annonserings-ID på Android. Google viser ikke samtykkevindu til barn, så «Reklamevalg» er fjernet og meldingen i AdMob brukes ikke av appen. Slike annonser gir trolig lavere inntekt.
151. Kjøp ligger fortsatt bak spørsmålet for voksne og grensen per måned. Spillet har ikke fri prat. Spillet skal ikke markedsføres som «for barn» i App Store og ikke ligge i kategorien Kids, for der er slike annonser i praksis ikke tillatt.
## 23.12.2026 • Etter eierens prøvespilling (økt 8)

152. Spillet spilles med fingeren. Knapper brukes til å velge ting, ikke til å utføre dem. Hjelpeknappen vises etter omtrent 20 sekunder uten fremgang, og alltid med rolige bevegelser på.
153. Den første hunden vaskes i badekaret på steg 5. Før ble den ren av seg selv.
154. Lekekroken på steg 9 vises som under bygging og gjøres ferdig gratis. Byttet til Basil midt i historien er tatt bort, fordi det så ut som en feil.
155. En familie beskrives med jobb, hjem, husstand og hverdag. Prosenten bygger på energi, selskap, barn, andre dyr, hage og ro. Serveren regner den ut, og spilleren ser de viktigste grunnene.
156. Omtrent ett av tre familiebesøk er et valg mellom beste hjem og mest penger. Den dårlige familien gir 1,5 til 2,3 ganger så mye. Pengene går til redningsarbeidet, aldri for dyret.
157. Passer det under 59 prosent, kan dyret komme tilbake etter 20 til 40 timer. Det har det bra og får prøve igjen. Ingen straff i mynter.
158. Man kan be hver familie om mer én gang. Ingen familie går på grunn av det.
159. Alt som settes ut får byggetid, bortsett fra stier, flagg og små ting på én rute. Gaver er alltid gratis å gjøre ferdig. De seks første ventetidene i omvisningen også.
160. Eldre apper kan fortsatt følge den gamle omvisningen på 13 stopp. Serveren kjenner begge.
161. Dyr og folk er sirkler som skyver hverandre bort. En full fysikkmotor ville gitt mer hakking på telefoner og mindre forutsigbare dyr.
162. Appen holder én linje åpen til serveren. Hver kommando har fortsatt et eget nummer, så ingenting teller to ganger. Tid der telefonen står stille mens den laster, regnes ikke som ventetid på serveren.
163. Nye dilemmaer ligger i familiebesøkene. De 65 hendelsene på øya er ikke utvidet i denne runden.
164. Et trykk på et bed, en stubbe eller en ting viser valg med verktøy. Verktøyet dras over målet. Et vanlig trykk på verktøyet gjør det samme, for dem som ikke kan eller vil sveipe.
165. Frø over et modent bed høster og planter i samme sveip. Serveren får høstingen først og såingen etterpå.
166. Vannkannen tar en tidel av veksttiden, én gang per avling. Det belønner den som er innom, uten å gjøre diamantene overflødige. Gamle apper merker ingenting.
167. Rydding betales først når ringen er full. Slipper man før, står tingen der og ingenting er trukket. Diamanter brukes bare med knappen, som spør først.
168. Bedene er fortsatt én tegning hver. De deles i seks eller ni planter bare mens noe skjer, så øya ikke blir tyngre å tegne.
169. Å riste trær, vanne pynt og plaske gir ingen belønning. Det er til for moro, og skal ikke bli en plikt.
170. Verktøyene er tegnet for dette spillet, med trehåndtak, blågrønn ring og hjerte. Ideen med å velge verktøy er vanlig i sjangeren; utseendet er vårt.
171. Dyr spilleren adopterer selv, står utenfor plassene til hjelpetrengende dyr og kan aldri hentes av en familie. Serveren passer på det. Man får ingen mynter for det.
172. TestFlight-bygget og testserveren sendes ut sammen når serverreglene er endret. Lagrede spill fra den gamle serveren prøves på den nye først.
173. Testere utenfor teamet får bygg gjennom gruppen External testers, uten offentlig lenke. Slike bygg lastes opp med `bash tools/testflight.sh upload external` og må godkjennes av Apple først.
174. Høsting og rydding skjer bare når fingeren drar. Dette erstatter siste del av beslutning 164 for bed og rydding, etter ønske fra eieren. Drahint viser bevegelsen og kan slås av.
175. Spilleren velger hvilket hus et dyr bor i. Serveren passer på at huset er bygd, passer arten og har plass. Fløyta sender våkne dyr dit. Dyr som sover eller passer unger, får være i fred.
176. Møtes to dyr i en trang passasje, venter det med lavest rang, og det andre går utenom to ganger. Deretter stiller det seg til side. Uten rang snudde begge og møttes igjen på den andre siden av huset.
177. Et dyr som er sendt hjem eller til hinderløypa, husker det og prøver igjen hvis noen sto i veien. Fløyta eller en ny beskjed avbryter.
178. Hinderløypa er to ruter bred og ligger der bakken er åpen og kameraet ser den. Den er ikke noe spilleren eier eller betaler for, og den gir ingen belønning. Uten plass til den løper dyrene mellom lekene.
179. Ingen stopper i porter eller passasjer som er én rute brede. Besøkende står langs gjerdet.
180. Butikken viser det som kan kjøpes, de tre neste og et kort med antallet som kommer senere. Ingenting er fjernet, og det spilleren eier vises alltid.
181. Rommene inne får møbler og gulv etter trinnet på bygget utenfor. Det følger av bygget og lagres ikke for seg.
182. Høyst ti slags varer flyr over skjermen på én gang. Ellers ville et stort senter som åpnes på en ny telefon, dekke skjermen i mange sekunder.
183. Varsler planlegges fortsatt på telefonen, uten server, Firebase eller nøkler hos Apple. Alt det sies fra om, vet spillet når spilleren går. Varsler om det andre spillere gjør, for eksempel gaver, ville krevd en server som sender, og at vi lagrer en adresse til hver telefon. Det er ikke laget.
184. Høyst to om dagen med minst fem timer mellom, mellom 9 og 20. De som har kommet, teller med selv om spilleren har vært innom. Etter 14 dager er det stille.
185. Tekstene sier bare det som er sant når varselet kommer. Ingen dyr savner, venter forgjeves eller har det vondt, fordi barn spiller.
186. Spørsmålet i spillet kommer før telefonens eget, for iPhone spør bare én gang.
187. «Tolo (Owner)» er ett åpent hus som alle kan besøke uten å være venner. Hvilken konto det er, står i en rad bare serveren kan skrive. Navnet alene åpner ingenting. Alle andre dyresentre er fortsatt bare for venner.
188. Det åpne huset tar ikke imot venneforespørsler, hjerter eller gaver fra fremmede. Tolo kan selv be noen om å bli venn, og da virker alt som ellers.
189. Pynten skiftes av reglene, ikke av en person: 37 faste plasser får ting etter dagens årstid og høytid. Det eieren selv flytter eller setter ut, blir stående. En ting som ville stått foran en dør, blir utelatt.
190. Innlogging med passord gjelder bare kontoer laget fra eierens side. Ingen kan registrere seg med e-post, så spillet samler fortsatt ikke inn adresser. Dette er også en vei inn for dem som skal vurdere appen for Apple og Google.
191. Et dyresenter åpnet med passord får egen nøkkel og egne filer på telefonen. Spillerens eget røres ikke, og det er alltid det egne som åpnes når appen startes på nytt. Der kan man heller ikke koble til Apple eller Google, eller slette kontoen.
192. Navnet Tolo og navn som ligner «Tolo Owner» kan ikke velges av andre. Serverprogrammet lot også en tuklet app endre det viste navnet direkte, forbi reglene for navn. Den veien er stengt for alle.
193. På besøk kan man gå rundt, zoome og trykke på ting for å se hva de heter og fra hvilket nivå man kan få dem. Det gjelder alle besøk, også hos venner. Besøk viser nå også hva som vokser i bedene, som tillegg til feltene i beslutning 48.
194. Et dyr tar imot mat og vann til det er 85 prosent mett, og tre godbiter om dagen. Stell har hviletid. Et ønske fra dyret selv kan alltid oppfylles. Nei koster ingenting, og spillet sier når dyret vil igjen.
195. Grensene står på serveren. Appen kjenner de samme reglene, så spilleren får svaret med en gang og ingenting sendes.
196. Hver handling har en grense, en pris eller en hviletid. `server/tests/actions.cjs` er listen over alle. En ny handling skal inn der, ellers stopper testen.
197. Det samme tallet skrevet på en annen måte er det samme. Serveren regner om til tall før den ser etter om noe er hentet før.
198. Det som er betalt med diamanter, gir ingen mynter tilbake når det avbestilles. Det gjelder nå også hovedhuset.
199. En åpen knapp skal aldri føre til nei fra serveren. Mangler noe, er knappen grå og sier hva når man trykker. client/tests/monkey.gd prøver det.
200. Nye ting fordeles på nivåene, ikke i en bunke, og prisen følger en kurve etter nivå. De passer til et hjem for dyr og er tegnet som resten. Listen ligger i `tools/more.py`.
201. Besøkende kan gå ut på brygga, for det er der de kommer fra. Alt annet som gjelder gange, er som i beslutning 176 og 179.
202. Bygg uten pris kommer med nivået og tilbys aldri som noe man må bygge.
203. Et dyr som kommer tilbake, begynner på nytt med familiebesøk. Den fjerde familien på besøk sier alltid ja, så ingen dyr blir stående uten et hjem å vente på.
204. `make test` spiller 30 oppdiktede kontoer i 90 dager. Feil som bare viser seg etter uker, ble ikke funnet av noen annen test.
205. Appen sier hvilken runde med ting den har tegninger av (`KNOWS`). Serveren utelater nyere ting når den viser andres dyresenter og figur. Uten det sluttet en eldre app å tegne øya på besøk hos noen med nye ting. En ny samling får neste tall i `SINCE` i `tools/more.py`, og `KNOWS` må økes; innholdskontrollen stopper ellers.
206. Alt som handler om hvor et dyr skal bo, skjer i ett vindu (client/views/matching.gd): familie på besøk, valget i historien, eieren som er funnet, varig omsorg og å adoptere selv. Kortene er like: hvem, fire opplysninger, prosent, det som taler for, det som taler mot, mynter og valg. Et nytt sted i spillet som spør om det samme, åpner det samme vinduet.
207. Spilleren har sitt eget kort og måles med samme regel som familiene. Øya teller som et hjem med hage, andre dyr og noen til stede hele dagen, men uten ro. Derfor passer ikke alle best hos spilleren. `client/tests/match.gd` sammenligner 400 dyr med svaret fra serveren.
208. Å adoptere selv og å si ja til en familie på besøk spør om man er sikker. I historien er det avskjedsscenen som er angreretten.
209. Valper og kattunger er ikke små voksne. Hodet, øynene og magen er store, beina og snuten korte og ørene myke, og det jevner seg ut måned for måned til de er voksne. En måned i spillet er en dag. De gamle blir grå om snuten, blekere i pelsen, litt lavere i hodet og roligere. Raser og farger er som før.
210. Småbildet av et dyr følger alderen: liten, voksen eller grå. Stellerommet sier hvor mange dager det er til det er voksent.
211. Hvert nytt bygg til TestFlight legges også i gruppen External testers og sendes til Apples testkontroll. Eieren har sagt ja til dette for alle bygg 24.12.2026. Det gjøres med `bash tools/share.sh <byggnummer>`. Beslutning 173 gjelder ellers. Utgivelse i App Store krever fortsatt et eget ja.
212. Folk er laget om fra grunnen, med ett skjelett og en kropp som formes av tall (`tools/avatar`). Målene på hode, øyne, nese, munn og hals er tatt fra Bitmoji-stilen eieren viste, men ingenting derfra er kopiert inn: alle former, frisyrer og klær er regnet ut av vår egen kode.
213. En kvinne, en mann og et barn har hvert sitt ansikt (`HERS`, `HIS`, `KIDS` i client/domain/face.gd). Alle former, frisyrer, plagg og farger kan likevel velges av alle. Hodet er litt mindre og står høyere, så halsen synes.
214. Hår er rolige, samlede flater med noen få bretter, ikke mange løse lokker. Rufsete hår er én hud som er dratt ut i tykke lokker, så ingen lokk begynner i lufta. Bare tett krøllet hår bygges av kuler.
215. Dyrlegen heter Daria. Eieren har valgt utseendet: platinablondt, langt hår med utsvingte lag, blå øyne, lange vipper og rosa lepper, i turkis arbeidstøy, legefrakk, tresko og stetoskop. Det endres ikke uten at eieren ber om det. Hun får ikke høytidshatt.
216. Garderoben har 1294 deler og 56 hele antrekk. De fleste kjøpes med mynter, 153 med diamanter, og 40 er gratis. Alt ansiktet består av, er gratis å endre.
217. Dyr har pelsfarger som finnes hos rasen i virkeligheten. Nye raser er med i `content/breeds.json` og vises ikke for apper som er eldre enn dem.
218. Hunder peser bare når de er varme eller har løpt. Ellers er munnen lukket.
219. Leker, skåler og annet dyrene bruker, får samme lys og de samme myke kantene som dyrene.
220. En hatt trykker håret inn til hodet over kanten, og det måles mot hodet selv (`SCALP` i client/domain/face.gd). Da synes verken bar hud under hatten eller hår gjennom den.
221. Folk tegnes med færre flater på avstand (`meshes/generate_lods` på alle modeller i client/art/avatar). Uten det kostet folk omtrent dobbelt så mange flater på øya. Nye modeller må ha det samme på.
222. Folk løfter hodet litt når kameraet ser ned på dem, og de som står i ro, smiler åpent en gang iblant. Ellers ser man bare hår fra øya.
223. Dyrebilder i menyer ligger på felles ark i client/art/kin, og klær på ark i client/art/robe. De har ingen egen fil, så `Look.has(navn)` svarer på om et bilde finnes, ikke `ResourceLoader.exists`. De 285 gamle enkeltbildene er slettet.
224. Dyrene skal bruke det som står på øya, ikke bare gå forbi. Hvordan hver ting brukes, står i `THINGS` og `YARDS` i client/views/outing.gd. En ny ting som dyr kan bruke, skal ha en rad der, og client/tests/outing.gd prøver den.
225. Ting som ekte dyr bruker, har aldri et dyr som en del av modellen. Statuer og pynt har de nye figurene i liten utgave, laget av `bash tools/figurines.sh`.
226. Lekerommet har fire ting fra første dag, så det aldri er tomt. Der bestemmer spilleren ved å trykke på en ting. Tre ulike ting på rad teller som lek på serveren (`frolic`).
227. Kameraet på klippebordet og hos Daria rykker så langt tilbake at hele dyret synes, fra potene til ørespissene, og går nærmere de små (`whole` i client/views/room.gd).
228. Åpningsbildet viser spillerens egen figur og egne dyr fra forrige gang. Bildet er oppe med en gang, og noe rører seg alltid. Ingen skal stå bak linja eller knappen.
229. Ting i spesialklassen koster bare diamanter. Alt annet kan kjøpes med mynter eller diamanter. Diamantprisen regnes ut av myntprisen, og serveren avgjør beløpet.
230. Hvert byggetrinn på en utendørs plass skal synes: lykter og blomster på trinn 2, vimpler og gull på trinn 3.
231. Hjelpefilmene tas alltid opp om sommeren og uten høytid, så de passer hele året. De lages med client/tests/clips.gd i et vindu på 1152 × 648 og må tas opp på nytt når figurer eller knapper endres.
232. Tester som trenger serveren, kjøres tre om gangen på denne maskinen. Flere samtidig fyller minnet på 8 GB.
233. «Godt hjerte» er en egen poengsum med 30 nivåer ved siden av erfaring. Penger gir rikdom med en gang, godhet gir litt over lang tid: familier som fikk en venn som passer, sender en liten takk hver dag i fire uker. Reglene står i server/heart.ts, og serveren teller alt selv.
234. Det er tilfeldig hvem som passer best. Noen ganger er det den som gir mest, andre ganger ikke, så spilleren må lese kortene. Et dårligere hjem valgt for pengenes skyld trekker hjerter, og kortet viser det før valget.
235. Topplistene har fire tall: nivå, godt hjerte, tjent og hjem funnet, hver for alle og for venner. Bare serveren skriver dem. Alle har en plass, men andre ser «En dyrevenn» til spilleren har sagt ja til å vise navn, figur og flagg. Samme ja åpner for besøk. Ja og nei er like store.
236. Når noe flyttes, vises bare tre–fire runde knapper ved tingen: kryss, snu, bod og hake. Haken er grønn bare når stedet er grønt, og lagrer med en gang. Ingen store knapperader dekker øya.
237. Folk og dyr som møter noe, stopper gangen, går et skritt tilbake, husker stedet i seks sekunder og finner en annen vei (client/views/steps.gd). Ingen går på stedet. client/tests/pier.gd og crowd.gd måler det.
238. Dyrene leker sammen av seg selv, men høyst to leker om gangen og med pause imellom. Spilleren kan fløyte på alle eller på dem han eller hun velger, ved ballgropa, bassenget, løypa og de andre tingene (client/views/pals.gd). De som har lekt sammen seks ganger, er bestevenner.
239. Uhell kommer etter to til seks timer første gang, og siden med halvannet til tre og et halvt døgn imellom. Ingen dyr dør eller blir varig skadet. Hjelper ikke spilleren innen 20 timer, gjør Daria det, uten straff og uten hjerter.
240. Ingen dyr blir nektet hjelp fordi skapet eller lommeboka er tom. Daria låner bort utstyr for noen få mynter, og er det tomt for penger, er det gratis.
241. Medisin og lånt utstyr koster mer jo større senteret er: som oppgitt til og med nivå 10, halvannen gang på nivå 20, dobbelt på nivå 30 og to og en halv gang fra nivå 40. Der stopper det, for den som bare spiller tre minutter om dagen, tjener ikke mer etter det (`curePrice` i server/health.ts, `cure_price` i client/domain/life.gd). Med faste priser veide takken fra familiene mer enn de nye utgiftene, og spillet ble litt lettere i stedet for dyrere.
242. Helsesjekk, tenner, ører, ormekur, vaksiner og klør er seks stempler i helsepasset. Fullt pass gir to hjerter ekstra når dyret flytter, og er aldri et krav.
243. Bare katter reagerer på kattemynte, ikke alle liker den, og kattunger gjør det ikke. Slik er det i virkeligheten også. Den virker i noen minutter og er bare morsom.
244. Appen sier hvilket nummer den har (`KNOWS` i client/services/session.gd, nå 16) også når den henter senteret. Nye nummer betyr at eldre apper ikke får oppgaver eller uhell de mangler knapper til.
245. Simulerte spillere lager først det målet ber om, så det noen venter på, og sier nei til besøkende som har ventet lenge. Før ble enkle varer aldri laget, og mål kunne stå i månedsvis. Tall fra før denne endringen kan ikke sammenlignes med tall etter.
246. Utstyr som kjøpes til Daria, skal synes i rommet hennes. Mikroskop, varmelampe og røntgen henger på et stativ ved bordet (`GEAR` i client/views/fittings.gd). Hos Daria går kameraet nær stedet som stelles, men aldri så nær at øynene havner bak skiltet øverst (`snug` i client/views/room.gd).
247. Bandasjen måles rundt dyrets eget bein og følger de samme leddene som huden (`cloth` i client/views/details.gd). Den kan derfor ikke gli løs når beinet bøyes. Korte raser som dachs og corgi får den rundt poten, fordi de nesten ikke har legg.
