# Hjertehavn | Masterprompt for et komplett mobilspill

**Oppdrag til kodeagenten** • Produktplan 1.0 • Bokmål først, engelsk ved lansering • Arbeidstittel • 22. desember 2026

Du skal designe, programmere, illustrere, animere, teste og klargjøre Hjertehavn for Android og iOS. Begynn å implementere i arbeidsområdet nå. Dette er både startmeldingen din og kravspesifikasjonen du skal følge gjennom flere arbeidsøkter. Lever et kjørbart spill med kode, originale redigerbare ressurser, server, verktøy, tester og driftsdokumentasjon. En plan, video, statisk meny, nettside eller isolert demo oppfyller ikke oppdraget.

## 01 • Slik arbeider du helt til leveransen er ferdig

1. Les lokale prosjektinstrukser, undersøk Git-status, eksisterende kode, testverktøy og installerte versjoner. Bevar brukerens endringer. Ved tom mappe, opprett prosjektet. Lagre en uendret kopi av dette dokumentet i docs/BRIEF.md. Bruk kun tilganger du har. Les hele oppdraget før større arkitekturvalg.
2. Opprett docs/STATUS.md, docs/DECISIONS.md, docs/ACCEPTANCE.md og THIRD_PARTY_NOTICES. Del alle krav i nummererte oppgaver med avhengigheter, test, bevis og status. Hold rotens AGENTS.md og CLAUDE.md korte, med lenker til samme status og krav. Respekter eksisterende instrukser. Ved verktøybytte skal neste agent kunne fortsette uten ny produktforklaring.
3. Arbeid i små testbare endringer. For hver milepæl, implementer, kjør, ta skjermbilder eller video, inspiser, rett feil og kjør regresjonstester. Fortsett automatisk til neste milepæl. Ikke be om godkjenning for vanlige reversible valg. Dokumenter valg som påvirker kostnad, spilleropplevelse eller drift. Ikke overskriv andre endringer eller del hemmeligheter.
4. Bruk Codex som hovedutvikler og Claude som valgfri andreleser av visuelle resultater, økonomi, tester og Blender-skript, eller omvendt. Én agent skal også kunne gjøre alt alene. Bruk samme spesifikasjon og én skriver per fil. Ikke anta at en konto har tilgang til en annen tjeneste. Bruk lokale skript og gratisnivåer. Ingen betalte API-er, ekstern publisering, produksjonskjøp eller bestilling av infrastruktur uten eierens uttrykkelige samtykke.
5. Ved manglende nøkler, lag fungerende lokale adaptere og testmiljøer, fullfør alle uavhengige deler og merk nøyaktig hva som ikke er testet. Produksjon skal nekte oppstart med falsk betaling eller utviklernøkler. Ved øktgrense, lagre siste grønne bygg, feil, berørte filer, utestående krav og neste konkrete kommando. Ved gjenopptak les status først. Ikke påstå drift, butikkgodkjenning eller tester som ikke har skjedd.

## 02 • Spilløftet

Spilleren driver et lite omplasseringssenter ved en norsk fjord. Fra første møte under en brygge til det første bildet fra en ny sofa skal hvert dyr bli husket som et individ. Den mest verdifulle belønningen er å se at noe spilleren observerte faktisk gjorde livet i det nye hjemmet bedre.

Bruk sjangerens velkjente bygging, ventetider, oppgraderinger, samling og vennebesøk. Lag eget kart, eget visuelt språk, egne figurer, tekster, lyder, kostnader og tidskurver. Ikke hent ut eller gjenskap andre spills kode, karakterer, konkrete modeller, skjermbilder, kart eller grensesnitt. Ingen rettigheter til andres grafikk følger med en offentlig kodebase.

**Signaturmekanikk – små spor.** Hvert dyr har tre skjulte personlige preferanser. Spilleren oppdager dem ved å observere atferd i stell, lek og rolige øyeblikk. En katt som velger toppen av en bokhylle gir sporet «Liker å ha oversikt». Det åpner et konkret spørsmål på hjemmebesøk. Etter adopsjonen viser et postkort katten på en vindushylle som familien satte opp. Lagre koblingen mellom observasjon, valg og postkort. Samme mekanisme skal fungere med tekst, lyd av og redusert bevegelse.

**Det spilleren gjør** • Finn eller motta et dyr → gi trygghet og undersøkelse → lag en individuell omsorgsplan → oppdag spor → møt familier → velg et trygt hjem → få postkort, inntekt og omdømme → bygg plass til flere.

Tre rytmer skal fungere side om side. På to minutter kan spilleren hilse, fylle en skål og lese et brev. På 10–20 minutter kan de fullføre en hel historie og bygge om et område. I lange frivillige økter skal det finnes turstier, foto, interiør, minispill, nye møter, besøksruter og samarbeid. Mål glede og meningsfulle valg. Unngå straff ved fravær og krav om kontinuerlig skjermtid.

## 03 • De første 15 minuttene, scene for scene

| Tid | Hva spilleren ser og gjør | Hva spillet lagrer |
|---|---|---|
| 0–30 sek | Lett regn på brygga. En liten blandingshund kikker frem bak en kasse. Velg «Sett deg ned» eller «Legg ut et teppe». | Opprett konto med sikker lagring og første sak én gang. |
| 30–90 sek | Hunden kommer frem i eget tempo. Legg et tørt teppe i transportburet. Halen løsner litt. | Navneforslag Tiril, alder anslått 7 måneder, spor «liker mykt underlag». |
| 1,5–3 min | Veterinær Ada hilser. Undersøk med tre trykk. I denne enkle saken er hunden våt og skitten. | Gratis introduksjon, fiktiv faglig klarering, eierstatus avklart via tidshopp. |
| 3–5 min | Dra håndkle over pelsen eller trykk «Hjelp meg». Velg seng og mat. La Tiril selv nærme seg. | Startutstyr forbrukes én gang. Lagre første bilde og trygghetsendring. |
| 5–7 min | Bygg en liten lekekrok på 15 sekunder. En katt fra et dødsbo kommer til mottaket. Personalet tar imot. | Gratis introduksjonsbygg, åpne ny sak uten å avbryte den første. |
| 7–10 min | Tiril velger en rolig snuselek. Møt to forhåndsgodkjente husstander. Spør hva slags hverdag de har. | Vis to begrunnede treff. Første adopsjon har garantert god kandidat. |
| 10–12 min | Velg hjem, pakk med teppet og vink farvel. Vis oppgjøret med inntekt, utgifter og XP. | Én adopsjon, én betaling og ett varig albumoppslag. |
| 12–15 min | Et tidshopp gir første postkort. Velg å bygge kattehylle eller spare. Kameraet går tilbake til egen havn. | Avslutt opplæring. Ingen kjøpsvindu. Andre sak fortsetter. |

Alle trinn kan avbrytes og gjenopptas. Ved hopp over opplæring simuleres nøyaktig samme engangsoppgjør. Tilgjengelig alternativ til all presis berøring. Ingen irreversible feil i introduksjonen.

## 04 • Dyrene og livsløpet

Hver instans har stabil ID, art, raseprofil eller ukjent/blanding, farger, mønsterfrø, kroppsform, pelslengde, ører, hale, navn, anslått eller kjent fødselsdato, livsfase, kjønn, personlighet, tillit, favoritter, relasjoner, historikk og bildebok. Egenskaper må ha betydning i synlig atferd. Generer navn lokalt fra godkjente lister. La spilleren endre visningsnavn privat.

**Alder.** Vis uker for de minste, måneder før ett år, deretter år og måneder. Regn fra kalenderdato i UTC med reell forløpt tid, håndter skuddår og vis «ca.» ved usikker alder. Lag nye dyr i alle aldre slik at spilleren møter både små valper, kattunger, ungdommer, voksne og seniorer. Ingen universell gang-med-sju-regel. Katt har visningsgruppene under 1, 1 til under 7, 7 til under 11 og 11+. Hund har valp, ung voksen, voksen og senior med konfigurerbare overganger per størrelsesprofil, faglig kvalitetssikret før publisering. Vis aldri forventet dødsdato. Unger kan ankomme med mor og søsken, og skal ikke skilles eller formidles før faglig godkjenning. Ingen avlsøkonomi.

**Mål for raser.** Bygg et versjonert register for alle raser i valgte, dokumenterte hunde- og katteregistre. Registrene har ulike definisjoner. Angi kilde, tillatt bruk, dato, aliaser og dekningsrapport. Skill mellom navn i register, visuelt godkjent variant og spillbar variant. Ikke annonser alle raser før faktisk dekning er verifisert. Ikke kopier registertekster eller fotografier. Ukjent opphav er en gyldig profil.

| Omfang | Hunder | Katter |
|---|---|---|
| Første spillbare del | Blanding, labrador, dachshund | Huskatt, maine coon, siameser |
| Minste innhold før offentlig test | 12 godkjente profiler | 8 godkjente profiler |
| Første ordinære versjon | Minst 36 profiler pluss blandinger | Minst 24 profiler pluss huskatter |
| Fullt katalogmål | Dokumentert dekning av valgt hunderegister | Dokumentert dekning av valgt katteregister |

Bruk egne grunnmodeller for liten, langstrakt, middels, stor og kraftig hund samt lett, kompakt og stor katt. Skaler valper og kattunger med egne proporsjoner og ganglag. Rasevarianter krever tilpasset snute, kropp, ører, pels, hale og minst tre naturlige fargevarianter der det passer. Ingen rase får høyere pris, medfødt moralsk verdi eller garantert temperament.

**Personlighet.** Bruk fem uavhengige tall 0–100 for sosial interesse, aktivitet, lydfølsomhet, utforsking og kontaktbehov. Et dyr kan være kontaktsøkende og lydfølsomt samtidig. Hvert individ har tre preferanser, to vaner og ett særtrekk. Stress vises som signal om å gi ro. Avbryt frivillig aktivitet ved tydelig ubehag. Belønn spilleren for å lese signalet.

**Historier som må kunne spilles fra start til slutt**

| Sak | Første tegn | Avgjørende valg | Utfall |
|---|---|---|---|
| Tiril ved brygga | Våte poter | La henne komme frem | Teppe blir med til nytt hjem |
| Birk fra et dødsbo | Sover i gammel koffert | Bevar kjent lukt og rutine | Senior får rolig hjem og postkort |
| To kattunger i et skur | Holder sammen | Reserver plass til begge | Samlet adopsjon |
| Luna har gått seg bort | Slitt halsbånd | Sjekk registrert eier via personalet | Gjenforening med likeverdig belønning |
| Storm halter | Unngår bevegelse | Tilkall veterinær | Tilpasset rehabilitering og senere tur |
| Nori i en bakgård | Gjemmer seg | Skjermet rom og rolig observasjon | Velger en hylle i nytt hjem |
| Familie må flytte | Har med leker | Lær vaner fra tidligere hjem | Myk overgang med kjent leke |
| Mor med unger | Trenger plass | Samarbeid med fosterhjem | Faglig vurdering før eventuell flytting |
| Langvarig omsorg | Trenger tilrettelagt hverdag | Velg varig fosterhjem | Oppfølging og sosial støtte |
| Et siste farvel | Gammelt dyr i lindrende omsorg | Velg minnebok eller diskret tekst | Rolig avslutning uten salgsbelønning |

Lag minst 40 unike sakstekster, 60 husholdninger, 50 spor, 35 oppfølgingsbrev og 20 hendelser med egne konsekvenser til første ordinære versjon. Variasjon i navn alene teller ikke.

## 05 • Mottak, stell og veterinær

Saksflyt i serveren går fra meldt → reservert → mottatt → vurdert → omsorg → godkjent → kandidater → reservert hjem → formidlet → oppfølging. Bruk egne grener for gjenforening, ekstern fosterplass, retur og minnebok. Eieravklaring og veterinærstatus er uavhengige krav. Utsett adopsjon ved uavklart eierskap. Fullt senter gir trygg partnerplass og senere overføring. Reservasjon av plass og faktisk kapasitet skal valideres i samme transaksjon.

Seks synlige verdier 0–100 dekker helse H, metthet M, hygiene Y, trygghet T, hvile R og aktivitet A. Vis hva som hjelper og hvorfor. Spillverdier er fiktive. Personalet ivaretar basisbehov også mens spilleren er borte. Etter mottak kan ingen verdi falle under 55 på grunn av tid alene. En verdi som allerede er lavere fra en ny sak, må få hjelp og skal ikke forverres av fravær. Beregn endring fra lagrede tidspunkt uten en løkke per sekund.

| Handling | Aktiv del | Eksempel på spillvirkning | Variasjon |
|---|---|---|---|
| Mat og vann | Velg tilpasset skål | M +30 | Rolig sted, flere små måltider |
| Pelsstell | Følg hårets retning | Y +20, T +4 | Børsting, tørk, valgfri klipp etter behov |
| Trygt hvilested | Velg seng og ro | R +25, T +8 | Hundehus med liggeplass eller skjermet kattehule |
| Undersøkelse | Les veterinærens funn | Oppdater journal og åpne relevant plan | ID-sjekk, oppfølging, fiktiv vaksineavtale |
| Behandling | Forbered rommet | Veterinær fullfører riktig sakstrinn | Ingen doser eller medisinske instrukser |
| Snusetur eller jaktlek | Finn tre spor | A +22, T +6 | Seniorvennlig kort løype |
| Sosialisering | Avvent kontakt | T +12 | Barn i godkjent familie, rolig voksen, kjent dyr |
| Fysioterapi | Velg godkjent aktivitet | Registrer fullført trinn | Kun ved tildelt plan |

Klem verdier til 0–100. Ingen gevinst for gjentatte handlinger uten behov. Helse oppdateres gjennom godkjente fiktive sakstrinn. Vaksine, smittevern, tannhelse, sårstell, klør, rehabilitering og oppfølging skal ha journal, status, dato og tydelig neste handling. All reell faglig informasjon må kontrolleres av kvalifisert person før utgivelse. Ingen selvdiagnose, tvang eller grafiske skader.

**Dødsfall.** Skille mellom at tidligere eier er død, at et dyr kommer inn for lindrende omsorg og at en tidligere adoptert venn omtales i et senere brev. Bruk en valgfri skånsom historieinnstilling, med diskret standard og alternativt utfall i varig omsorg. Ingen tilfeldig død fordi appen var lukket, fordi en oppgave ble forsømt eller fordi spilleren ikke betalte. Ingen kjøpsknapp, tidspress, konkurransepoeng eller spesialsamleobjekt knyttet til sorg.

## 06 • Adopsjon med synlig årsak og litt tilfeldighet

Adopsjonsgebyr, støtte fra kommunen og oppfølging finansierer senteret. Gi spilleren mulighet til å si nei, vente, stille spørsmål og anbefale et annet dyr. Vis «Passer godt fordi …» og «Vi må avklare …». Utseende og klær påvirker aldri egnethet.

**Port før trekning.** Veterinær godkjent, eierstatus avklart, obligatoriske trinn fullført, H ≥ 75, M/Y/R ≥ 60, T ≥ 60 eller eksplisitt individuelt trygghetsmål oppfylt, ingen aktiv akutt sak. Tilpasset helseprofil kan bruke faglig klarering i stedet for absolutt H-krav og et normalisert mål i poengberegningen. Familie må oppfylle alle ufravikelige krav, også boforhold, allergier, tillatt dyrehold, trygghet med barn, eksisterende dyr, kapasitet, spesialbehov og samhold for par. Ingen tilfeldighet overstyrer dette.

1. Beregn omsorg Q = 0,25H + 0,15M + 0,10Y + 0,20T + 0,15R + 0,15A. Bruk normaliserte individuelle verdier for tilpassede mål. Avrund først ved visning.
2. Beregn familietreff F av fem delverdier fra 0 til 100. Vekt tid og rutiner 30 %, aktivitetsnivå 25 %, hjemmemiljø 20 %, erfaring og støtte 15 %, preferanser 10 %. Hvert felt har en dokumentert skala. Bruk for eksempel 100 ved perfekt match, 70 ved liten justering, 40 ved krevende tilpasning. Krev F ≥ 70. Åpne spørsmål kan avklare usikkerhet, aldri fjerne en kjent fare.
3. La K være andelen av de tre personlige sporene spilleren kjenner, målt i prosent. Beregn S = 0,45Q + 0,45F + 0,10K. Ved hver kvalifiserte besøksrunde er sjansen for en interessert familie p = clamp(0,20 + 0,007S, 0,35, 0,90). Eksempel Q=80, F=90, K=100 gir S=86,5 og p=80,55 %. Høyere omsorg gir alltid minst like god sjanse ellers likt. Tilfeldigheten gjelder interesse før avtalen, aldri et ombestemt kjøp etter avskjed.
4. Første ordinære sjekk ved godkjenning. Deretter én per 20 minutter, høyst fire forsøk frem til garantert kvalifisert tilbud i fjerde runde. Lagre ett serverstyrt utfall per dyr og runde. Håndter inntil fire runder ved retur. Ved tom kandidatpool opprett en faglig passende husstand fra en validert mal. Ved umulig kombinasjon, gi fosterstøtte, logg innholdsfeil og behold sikkerhetskravene.
5. Oppbevar opptil tre tilbud uten utløp mens spilleren er borte. Spilleren godkjenner alltid. Avslag skal gi mulighet for nytt møte. Lås familie, dyr, kapasitet, album, oppgjør og oppdrag i én operasjon. For par kreves ett felles tilbud og korrekt plassreservasjon for begge. Ved retur gjenåpnes historien med hjelp, tidligere engangsbelønning kan ikke hentes på nytt.
6. Lever et postkort etter 24 timer og ett senere tilbakeblikk etter sju dager, basert på faktisk valgte spor. La spilleren se tidligere hjem via et privat album. Ingen deling av virkelige personopplysninger.

## 07 • Økonomi og balansetest

Startverdiene under er hypoteser for simulatoren. Lag versjonert konfigurasjon med heltall for valuta, tidsangivelser i sekunder og dokumentert avrunding. Bruk navnene Mynter, Diamanter, XP og Omdømme konsekvent. Gems er samme valuta som diamanter. Ingen vekslingsvei til ekte penger.

| Ressurs | Start | Inntekt | Bruk |
|---|---:|---|---|
| Mynter | 650 | Adopsjon, gjenforening, frivillige oppdrag, arrangementer | Bygg, mat, utstyr, interiør |
| Diamanter | 15 gratis | Gode hjem, ukemål, milepæler, butikk | Kosmetikk, spesialpynt, kortere byggetid |
| XP | 0 | Omsorgsmål, historie, adopsjon, oppdrag | Permanente nivåer |
| Omdømme | 0 | Godt familietreff, oppfølging, samarbeidsmål | Nye samarbeidspartnere og historier |

**Én sak i tall.** Standardpakke koster 18 mat + 6 vask + 24 undersøkelse + 12 aktivitet = 60 mynter. Reserver disse ved inntak og vis hva som allerede er betalt. Introduksjonen har en gratis pakke. Manglende beløp dekkes automatisk i naturalytelser fra partnerlager. Ingen gjeld. Ved lang saksvarighet dekkes videre basisomsorg av driftspartner. Ekstra pleie, leker og egne valg kan kjøpes uten at de blir et skjult krav. Spesialbehandling dekkes direkte, kan ikke selges. Skill rabatterte innkjøp fra nye belønninger.

- Oppgjør per dyr = 105 + floor(0,6 × Q) + floor(0,4 × F) mynter. Q=80 og F=90 gir 189 brutto og 129 netto ved full egenbetaling. Gjenforening og godkjent varig fosterhjem har tilsvarende kommunalt oppgjør. Ingen utbetaling ved dødsfall. Ingen gevinst av å skape skade.
- Oppdrag per standardhistorie gir 3 × 10 XP for unike omsorgstrinn, 3 × 5 XP for spor og 55 XP ved vellykket formidling, totalt 100 XP. Første historie gir 100 ved fullført introduksjon, også ved hopp. Omdømme +2 ved godkjent plassering, +1 ved F ≥ 85 og +1 ved første oppfølging. Begrens farmbare handlinger med unike hendelses-ID-er.
- Hver tredje fullførte, unike plassering gir 1 diamant, maks 2 slike per UTC-døgn. Bevar delvis fremdrift over midnatt. Ukemål gir 5, hvert femte nivå gir 3, en valgfri dagsoppgave gir 1. Ingen tap av tidligere opptjente belønninger. Vis neste milepæl.
- Start med to ordinære plasser, én per art, og én midlertidig partnerplass. Gratis nødplass ved kapasitetsfeil. Etter første historie har spilleren 839 mynter ved eksempelets kvalitet og gratis startpakke. Et kjøp til 300 gir 539 igjen.
- Ett ordinært bygg om gangen, kø med to planlagte jobber. Tid er serverens sluttid. Gratis siste 60 sekunder. For gjenstående tid t > 60 sekunder er prisen ceil(2 × sqrt((t−60)/60)) diamanter, ellers 0. Eksempel 5 minutter gir 4, 1 time gir 16, 24 timer gir 76. Serveren beregner ny pris ved betaling og trekker aldri mer enn bekreftet. Avbryt før byggestart med full refusjon. Ved aktiv jobb vis nøyaktig refusjon før handling. Ingen diamantkostnad for helse, trygghet eller familietreff.
- Ekte penger kjøper aldri poeng direkte. Betalt byggefordel kan øke vanlig progresjon indirekte. Hold ukekonkurransen separat med like mange tellende handlinger og likt tilgjengelig innhold.

**Tester før prisene låses.** Lag et kommandolinjeverktøy med frø, konfigurasjonsversjon og CSV-rapport. Simuler minst 10 000 kontoer over 90 dager fordelt på 1 kort økt, 3 normale økter, 8 aktive økter, helgespill, langt fravær og en kjøpende kontrollgruppe. Bruk tid, kapasitet, tilbud, oppgraderinger, preferanser, avbrudd og faktisk kjøpslogikk fra spillet. Rapporter p10/p50/p90 for netto, tid til hvert nivå, tomgang, lager, plassmangel, ventetid til nytt dyr og diamantbruk. Mål første ekstra hunderom innen 3–6 normale saker, neste meningsfulle aktivitet tilgjengelig uten betaling og null fastlåste kontoer. Test ±25 % i kostnad, inntekt og spilletid. Ved feil, endre konfigurasjon, dokumenter før/etter og kjør igjen. Ikke kall dette validert spilleratferd før brukertest.

## 08 • Nivåer, plass og utbygging

Under følger 50 individuelle nivåer. Start på 1. XP til neste nivå fra n er 100 + 20(n−1) + 2(n−1)². Akkumulert XP beholdes ved opprykk. Kolonnene viser første prosjekt eller funksjon som åpnes. Myntpris og tid gjelder valgfri bygging. Funksjoner uten pris åpnes automatisk. Basispleie er tilgjengelig via partnere allerede fra nivå 1. Alle tider er egne startverdier. Velg et innholdsrikt første område før du utvider.

| Nivå | Total XP ved start | Nytt innhold | Mynter | Tid |
|---:|---:|---|---:|---|
| 1 | 0 | Mottak, to plasser, klinikkpartner, lekekrok | 0 | 15 s |
| 2 | 100 | Kattehylle og dagsoppdrag | 300 | 2 min |
| 3 | 222 | Ekstra hunderom, +1 plass | 500 | 5 min |
| 4 | 370 | Vennekode, besøkssti og postkasse | 0 | straks |
| 5 | 548 | Ekstra katterom, +1 plass | 650 | 10 min |
| 6 | 760 | Vaskerom og børstestasjon | 800 | 15 min |
| 7 | 1010 | Egen veterinærstue | 1100 | 30 min |
| 8 | 1302 | Snusehage og timeoppdrag | 1300 | 45 min |
| 9 | 1640 | Klatrerom og vindusplasser | 1500 | 1 t |
| 10 | 2028 | Havna øst, +2 valgfrie plasser | 2000 | 1 t 30 min |
| 11 | 2470 | Fôrkjøkken og innkjøpsplan | 1700 | 2 t |
| 12 | 2970 | Fotohjørne og minnealbumtema | 1800 | 2 t |
| 13 | 3532 | Redningsbil og skogsrute | 2300 | 3 t |
| 14 | 4160 | Stilleavdeling, +2 plasser | 2700 | 3 t |
| 15 | 4858 | Frivillighus og lagoppdrag | 3000 | 4 t |
| 16 | 5630 | Familierom for mor og unger | 3200 | 4 t |
| 17 | 6480 | Fosterhjemskart og oppfølging | 0 | straks |
| 18 | 7412 | Inngjerdet luftegård | 3600 | 5 t |
| 19 | 8430 | Verksted for leker | 3900 | 5 t |
| 20 | 9538 | Sørenga, +3 plasser | 4800 | 6 t |
| 21 | 10740 | Seniorstue med ramper | 4300 | 6 t |
| 22 | 12040 | Kattetunnel over tunet | 4600 | 7 t |
| 23 | 13442 | Treningshall og signaløvelser | 4900 | 7 t |
| 24 | 14950 | Rehabiliteringsrom | 5300 | 8 t |
| 25 | 16568 | Sommerbrygge og åpen dag | 5800 | 8 t |
| 26 | 18300 | Stellestudio og nye antrekk | 5500 | 8 t |
| 27 | 20150 | Gjestestue for hjemmebesøk | 5900 | 9 t |
| 28 | 22122 | Søksløype i skogen | 6200 | 9 t |
| 29 | 24220 | Vinterhage med lune senger | 6500 | 10 t |
| 30 | 26448 | Fjordlia, +3 plasser | 7800 | 10 t |
| 31 | 28810 | Sansehage med duftspor | 7200 | 10 t |
| 32 | 31310 | Mobil klinikk | 7600 | 11 t |
| 33 | 33952 | Tursti til utsiktspunkt | 8000 | 11 t |
| 34 | 36740 | Værskjul og regnværslek | 8400 | 12 t |
| 35 | 39678 | Nabohavn og felles redningsdager | 9000 | 12 t |
| 36 | 42770 | Bibliotek og lesestund | 8800 | 12 t |
| 37 | 46020 | Atelier for egne fargemønstre | 9200 | 13 t |
| 38 | 49432 | Kattekafé med besøksregler | 9600 | 13 t |
| 39 | 53010 | Skjermet familietun, +2 plasser | 10200 | 14 t |
| 40 | 56758 | Nordstranda og kyststi | 12000 | 14 t |
| 41 | 60680 | Lagerloft og dekorarkiv | 10800 | 15 t |
| 42 | 64780 | Spesialtilpasset lekepark | 11400 | 15 t |
| 43 | 69062 | Besøkssenter for skoler | 12000 | 16 t |
| 44 | 73530 | Sansesti i skumringen | 12600 | 16 t |
| 45 | 78188 | Fjordfestival og fellesscene | 13500 | 18 t |
| 46 | 83040 | Utekjøkken for frivillige | 13200 | 18 t |
| 47 | 88090 | Båthus og øyrute | 14000 | 20 t |
| 48 | 93342 | Utsiktshage, +3 plasser | 15000 | 20 t |
| 49 | 98800 | Historievegg for nye hjem | 16000 | 22 t |
| 50 | 104468 | Fyrtårnet og varige mesteroppdrag | 18000 | 24 t |

På nivå 50 fortsetter album, kosmetiske mestermerker, nye historier og ukemål uten nullstilling. Ved flere opprykk i én transaksjon gi alle engangsbelønninger. Innfør tre oppgraderingstrinn på ordinære bygg. Trinn 2 åpnes to nivåer senere, trinn 3 fem nivåer senere, senest nivå 50. Pris er 1,6× og 2,5× opprinnelig byggekostnad avrundet til nærmeste 10. Tid 1,25× og 1,75×, maks 24 t. Trinn gir synlig ombygging, tilpasning og nye aktivitetsvarianter. For startbygninger bruk basis 300 mynter og 5 min. Krav om flere plasser må stå eksplisitt i data. Hvert bygg skal ha et selvstendig formål og en test for faktisk virkning.

## 09 • En havn man får lyst til å komme tilbake til

**Kart.** Start på et 24 × 24 rutenett og utvid i fire retninger til maks 72 × 72. Kyst i sør, eldre trehus i vest, skog i nord og en liten bro i øst. Mottak 4 × 3 nær fergekaia. Hundetun 4 × 4 til venstre, kattehus 4 × 3 til høyre. Veterinær 4 × 3 ved innkjøringen. Trygt tun mellom byggene. Vis tydelig kant mot uåpnede områder. Lag separate soner for rolige dyr og aktivitet. Vann, stier og ramper må ha troverdig kontakt med terreng.

**Byggemodus.** Langtrykk eller egen knapp. Vis gyldig fotavtrykk med både mønster og farge. Flytt, roter 90°, lagre dekor i bod, angre, gjør om, bekreft samlet. Kostnadsfri flytting. Ikke tillat blokkert inngang, manglende rømningsvei, låst grunn, ugyldig høyde eller fjerning av bebodd plass uten trygg flytting. Serveren sjekker samme regler med kartversjon. Ved konflikt vis gjenopprettet kart og behold det lokale utkastet.

**Personlig hjem.** Gi selvvalgt navn på senter, avatar og medhjelper. Kroppsformer, hudtoner, hår, regntøy, støvler og tilbehør uten spillfordel. Hvert dyr får egen seng eller hundehus, farget teppe, navneskilt og to favorittgjenstander. Klær har art- og størrelsestilpasning og kan alltid tas av. Ved adopsjon beholdes opplåst kosmetikk, mens en visuell kopi kan følge med på postkort. Minst 40 dekorasjoner, 18 dyretilbehør og 18 menneskeplagg i v1, med gratis valg i hver kategori.

**Arrangementer.** Bruk en frøstyrt hendelsesplan med regler for dyrevelferd. Uavhengige startvekter for nye saker er funnet alene 25, våt/skitten 18, savnet 15, familieendring 12, skade 10, dødsbo 8, familiegruppe 7, partneroverføring 5. Normaliser blant gyldige typer. Varier sted, vær og behov. Maks én krevende historie i spill om gangen. Ny krevende sak tidligst etter tre rolige. Ingen alvorlig hendelse i opplæringen. Avslått sak går trygt til partner.

- Hver hele time roterer én liten aktivitet. Ta vare på opptil seks ubrukte tilbud. Eksempler er tre fine portretter, finn gjemte leker, lag en eske til fosterhjem. Spilleren velger og kan bytte umulige oppgaver. Belønning 12 mynter og 5 XP per utført tilbud.
- Daglig trekk fem oppdrag fra minst 30 maler. Tre er nok til dagspakken på 45 mynter, 25 XP og 1 diamant, som er den samme dagsdiamanten nevnt i økonomien. Alle må kunne gjennomføres uten kjøp, venner eller nye skader. Gi enkeltoppgaver på opptil fem minutter. Ingen tap av opparbeidede rekker. Ukentlig velg fem av sju mål for 5 diamanter, 150 XP og 200 mynter.
- Ukedagene kan ha tema som snusetur, interiør, adopsjonskveld, seniorbesøk, lekedag, åpen gård og søndagspost. Tilby ekstra minispill uten ubegrenset mynthøsting. Sesongarrangementer følger publisert kalender. Gi varsler på forespørsel med stilleperiode og maks ett planlagt varsel per dag i utgangspunktet. Ingen varsler om at et dyr lider.
- Implementer fire komplette minispill. Snusesøk bruker vindhint og tre gjemmesteder. Kattelek veksler mellom å vente og bevege en fjær. Foto belønner fanget naturlig uttrykk uten blitz. Hinderløype lar spilleren velge et trygt spor. Alle kan avsluttes eller gjennomføres med støtte uten tap. Varier oppsett per økt.

## 10 • Online og konkurranse

Asynkront fellesskap fra første nettversjon. Spilleren besøker en lagret, levende fremstilling av vennens senter. Bevegelser simuleres lokalt ut fra offentlig scenario. Merk tidspunkt for siste oppdatering. Ingen påstand om at vennen er pålogget. Ekte samtidige besøk er en senere utvidelse.

| Funksjon | Atferd og begrensning |
|---|---|
| Vennskap | Roterbar vennekode, forespørsel, godta, avslå, fjern, blokker og rapporter. Privat standard. Ingen ekte navn eller kontaktimport. |
| Besøk | Signert eller tilgangskontrollert øyeblikksbilde med tillatte kosmetiske data. Besøkende kan vanne en plante, legge igjen et ferdigskrevet kort og gi et hjerte. Ingen flytting, stell eller adopsjon hos andre. |
| Gaver | Én per venn per dag, maks fem utgående. Ingen overføring av premiumvaluta eller kjøpte varer. Serverkontrollert beholdning og innboks. |
| Rangering | Eget brett for venners nivå og total XP. Frivillig offentlig plassering med generert alias. Separat ukeliga med topp 10 omsorgsaktiviteter på felles treningssaker, maks 100 per sak. Like poeng gir delt plass. |
| Frivilliglag | Opptil 20 medlemmer bidrar til felles utstyr og åpne dager. Mål skaleres med antall aktive ved start. Ingen straff ved utmelding. Forhåndsskrevne meldinger. |
| Trygghet | Ingen fri chat, åpne bilder, privat kontakt eller geolokasjon i v1. Blokkering trekker tilbake tilgang begge veier og ugyldiggjør cache. Barn får strengere standardvalg etter målgruppevurdering. |

Rangering skrives av serveren. Avgjør ukegrenser ved mandag 00 UTC. Vis lokal tid i klienten. Bruk entydig uke-ID og unikt oppgjør per spiller. En forsinket klient kan ikke kreve en belønning på nytt. Begrens misbruk med frekvensgrenser, rapportkø og revisjonslogg.

## 11 • Kunstretning og animasjon

**Visuelt mål.** En lys vestlandsbygd sett som en håndmalt miniatyr fra skrått ovenfra. Tykke avrundede trekantlister, litt skjeve plankebord, mose mellom steiner, emaljeskilt og varme vinduer etter regn. Hovedformen på senteret er et bølget tak med rundt gavlvindu. Egen poteformet dørklokke brukes i post og overganger. Palett fjordblå #286B80, sjøgress #457966, solgul #F5BF55, tegl #C7654D, vanilje #FFF3D9, mørk blekk #203748. Test kontrast. Store lesbare silhuetter og roligere bakgrunn enn dyr. Unngå glatt plast, dominerende menyer og generiske geometriske plassholdere i ferdig bygg.

**Produksjon.** Start med konseptark av Tiril, Birk, Ada, mottaket og brygga fra tre vinkler og i faktisk skjermstørrelse. Velg ett godkjent referansebilde per motiv for å holde form og materialer stabile. Lag redigerbare .blend-filer, separate materialer, UV, rigg og navngitte klipp. Bruk Blender Python til standardlys, kamera, modulære bygg, eksport, kontaktark og tekniske kontroller. Håndjuster øyne, snuter, poter, pelsvolum og bevegelseskurver. Bruk egne detaljerte 3D-modeller i Godot med ortografisk kamera, ca. 45° dreining og 35° nedvinkel som start. Sammenlign med forhåndsrendrede 2D-varianter for fjerne dekorasjoner ved målt ytelsesbehov.

**Modellkrav.** Én enhet er én meter. Standardiser pivot ved bakke, navngitte festeplasser for tilbehør og flere detaljnivåer. Kontroller materialer, normals, skala, retning og animasjoner etter GLB-import. Sett foreløpig budsjett 6–12k trekanter per nært dyr, 1–3k i avstand og 2–4 materialer. Bruk teksturatlas, komprimerte teksturer, instansiering og bakte skygger der mulig. Juster etter faktisk mobilprofilering. Unngå egen tung fysikk per hårstrå.

| Gruppe | Obligatoriske bevegelser | Kvalitetskrav |
|---|---|---|
| Alle dyr | pust, blunk, se mot lyd, stå, gå, trave, vende, sitte, legge seg, sove, våkne, drikke, spise, undersøke, nærme seg, trekke seg unna | Lag egne overganger. Plantede poter må ikke gli. |
| Hund | snuse i sikksakk, lekebukk, hente, riste av vann, ulike haleføringer, søke kontakt | Halen følger kroppen med forsinkelse. Rolig hund har egen variant. |
| Katt | stelle pels, elte teppe, hoppe opp og ned, strekke seg, krype, hvile høyt, sakte blunk | Bøy før hopp, tydelig svev og myk landing. |
| Mennesker | gå, hilse, knele, bære kurv, vaske, fylle skål, bruke journal, leke, vinke | Hender festes til korrekt håndtak eller kontaktpunkt. |
| Bygg og miljø | dør, hengeskilt, vind, vannringer, regn, avrenning, lys, byggeprogresjon, flagg, båt | Hvert aktivt bygg viser hva som skjer også uten tekst. |

**Oppførsel.** Prioriter trygghet → faglig avtale → hvile og mat → valgt aktivitet → sosial kontakt → utforsking. Bruk tilstandsmaskin med minimumsvarighet, avbruddsregler, reservasjon av interaksjonspunkt og vei rundt hindringer. Fordel tilfeldige pauser på 3–12 sekunder. Lag minst tre hvilevarianter per art. Ved vei som er blokkert i tre sekunder, planlegg på nytt og frigjør reservasjoner. Ikke la alle dyr starte samme animasjon samtidig. Skjermopptak skal vise forskjell mellom første besøk og høy tillit hos samme dyr.

**Lyd.** Egen lydprofil med lav fjordbris, klokke på døra, dempede poter på tre, vann og korte musikalske tema fra originale eller lisensierte kilder. Varier gjentatte lyder, begrens samtidige bjeff og gi egne volumvalg for musikk, miljø, tale og effekter. Alt viktig skal forstås uten lyd.

## 12 • Skjermer og konkret interaksjon

Liggende mobilvisning med sikkerhetsmarginer. Kamera med én finger for panorering, klyp for zoom og knapp for å finne valgt dyr. Hold minst 70 % av normal hovedvisning åpen for verden. Vis avatar og nivå øverst til venstre, saldo øverst til høyre, liten oppgaveliste på siden, kart, dyr, bygg og venner som en lav verktøylinje. Ingen salgsplakat ved oppstart.

1. **Havn** åpner ved siste aktive sone. Trykk på et dyr for et kort med navn, alder, humør, viktigste behov og én foreslått handling. Neste trykk åpner full journal.
2. **Redningskart** viser beliggenhet i spillverdenen, antall dyr, anbefalt plass, historie og trygg partnerløsning. Velg mottak eller overføring.
3. **Dyrebok** har søk og filtre etter art, alder, behov, klarering og oppdagede spor. Før/etter-bilder skapes fra samme individuelle modell.
4. **Klinikk** viser dagens avtaler, forklaring på behandling og hva som skjer videre. Vis «Ada følger opp» ved avsluttet økt.
5. **Familiebesøk** sammenligner inntil tre kandidater, viser livsstil, usikkerhet og hva spilleren vet. Eksempel «Birk liker ro om morgenen. Hvordan er det hos dere?» Bekreft med dyrets navn.
6. **Bygg og bod** viser kostnad, tid, plass, tilgjengelig beholdning og forhåndsvisning. Ved manglende midler foreslå spillaktivitet først.
7. **Post og album** lar spilleren bla i nytt hjem, oppfølging, gjenforening og valgfri minnebok uten påtrengende varsler.
8. **Venner og lag** viser privatlivsvalg før synliggjøring. **Butikk** viser faktisk pris, total og restsaldo før kjøp. **Innstillinger** inkluderer språk, tekst, bevegelse, lyd, varsler, personvern, kontobytte, hjelp og sletting.

Lag tom, laster, frakoblet, feil, gjenopprettet og ferdig tilstand der relevant. Trykkflater minst 48 logiske enheter, justerbar tekst, symbol sammen med farge og valgfri redusert bevegelse. Test 16:9, 19,5:9 og 4:3, små skjermer, skjermhakk, stor tekst og oversettelser med 35 % ekstra tekstlengde.

## 13 • Teknisk løsning og gjenbruk

Velg en kompatibel, stabil Godot 4-versjon med typet GDScript, Blender, Nakama med TypeScript-moduler og PostgreSQL. Kjør lokalt med Docker Compose eller tilsvarende. Bruk mobiltilpasset renderer og mål på enhet. Lås versjoner, avhengigheter og eksportmaler etter en liten prøve med GLB, autentisering, lokal lagring og mobilbygg. Behold én server som fasit for økonomi, tillit, tilfeldige utfall, konkurranser og kjøp. Spillet skal ikke kreve generativ AI under drift.

**Sjekk disse prosjektene før du skriver egne løsninger.** Start med offisielle utgivelser. Les README, lisens, NOTICE, vedlikehold, sikkerhetsmeldinger, målmotor og avhengigheter for nøyaktig valgt versjon. Registrer URL, commit, lisens, filer, lokale endringer og attribusjon i docs/DEPENDENCIES.md. Ikke kopier kode uten tydelig lisens. Sjekk kunst, fonter og lyd separat. Ikke last inn ukjent kode direkte i produksjonsmiljøet.

| Kandidat | Faktisk oppgave | Før godkjenning |
|---|---|---|
| https://github.com/godotengine/godot-demo-projects | Utprøv kamera, navigasjon, mobilinput og animasjon | Velg riktig gren og kontroller hver demo separat |
| https://github.com/heroiclabs/nakama | Server, konto, lagring, sosial graf og poengtavler | Lokal oppstart, migrering og gjenoppretting |
| https://github.com/heroiclabs/nakama-godot | Godot-klient for nettfunksjoner | Koble til, gjenoppta økt og håndter feil |
| https://github.com/godot-sdk-integrations/godot-google-play-billing | Android-kjøpsbro | Bekreft påkrevd Billing-versjon og sandkassetest |
| https://developer.apple.com/storekit/ | StoreKit for iOS via vedlikeholdt bro eller egen modul | Test signerte transaksjoner, avbrudd og tilbakebetaling |
| https://www.blender.org/features/ | Automatisert modellering og eksport | Kontroller at klipp og materialer faktisk vises på enhet |

Dette er kandidater, ikke ferdig integrerte avhengigheter. Ikke kopier hele eksempelspill. Gjenbruk først på grensesnittnivå, dokumenter hvorfor egne utvidelser trengs, og hold endringer enkle å oppdatere.

**Mappestruktur**

    client/         project.godot, scenes, domain, views, services, shaders, i18n, tests
    server/         runtime, commands, stores, jobs, migrations, tests
    content/        animals, families, stories, quests, buildings, economy, locales
    art/            source, rigs, materials, exports, previews, licenses
    tools/          blender, import, validation, simulation, screenshots
    infra/          compose, config.example, backup, observability
    docs/           BRIEF, STATUS, DECISIONS, ACCEPTANCE, operations, releases

Tilby ett dokumentert lokalt oppstartspunkt. Lag kommandoer for bootstrap, dev, test, lint, content-check, simulate, export-android og export-ios, med fungerende implementasjoner. Ikke bruk hemmeligheter i klienten. Gjør første lokalstart mulig med testkontoer, frøstyrt innhold, hurtigklokke kun for utvikling og to samtidige testklienter.

### Datakontrakter

Bruk UUID, heltall for saldoer, UTC for tid, stabile innholds-ID-er, schema_version, revision og migreringer. Ikke stol på klientoppgitt eier. Bruk tilgangskontroll på hver forespørsel. Skill kontoopplysninger, offentlig presentasjon og kjøpsdata.

| Modell | Nødvendige felt utover ID og versjon |
|---|---|
| Player | account_id, locale, alias, xp, reputation, tutorial_step, preferences, consent_state |
| Shelter og Placement | owner_id, zone, grid_revision, building_id, x, z, rotation, tier, capacity, reserved_slots, finish_at |
| Animal | shelter_id, species, breed_id, appearance_seed, birth_date, approximate, traits, needs, bond_group, state, evaluated_at |
| Case og CareStep | animal_ids, origin, owner_clearance, clinical_clearance, conditions, required_steps, assigned_staff, due_at, resolved_at |
| Observation | animal_id, clue_id, discovered_at, source_action, postcard_tag |
| Household og Offer | constraints, preference_scores, animal_ids, round, outcome, fit, reason_ids, status |
| Adoption og Letter | case_id, household_id, final_scores, payout_id, snapshot, send_at, read_at |
| Ledger og Wallet | owner_id, currency, delta, source, business_key, opening, closing, paid_or_earned, created_at |
| Purchase | platform, environment, unique_transaction_key, player_binding, product_id, verification, grant_id, refund_state |
| Task og Reward | template_id, period_id, progress, required, claimed_at, event_key |
| Social | relationship, block, public_snapshot, club, role, weekly_score, moderation_state |

**Eksempel på innhold som skal valideres før innlasting**

~~~json
{
  "id":"case.tiril.01",
  "species":"dog",
  "breed_id":"dog.mixed",
  "age_months_at_intake":7,
  "age_approximate":true,
  "origin":"harbour",
  "story_key":"story.tiril.arrival",
  "required_steps":["owner_check","vet_check","dry","feed","rest"],
  "traits":{"social":68,"activity":72,"noise":63,"explore":55,"contact":46},
  "clues":["soft_blanket","quiet_games","short_walks"],
  "postcard_key":"letter.tiril.blanket",
  "tutorial":true
}
~~~

Lag tilsvarende validerte skjemaer for familier, progresjon, bygninger, oppgaver, hendelser, klær og priser. CI stopper ved duplikate ID-er, ødelagte referanser, utilgjengelige oppdrag, manglende språk, manglende klipp eller katalogvarer uten pris. Innholdsversjon på påbegynte byggejobber og oppgjør skal overleve senere prisendringer.

### Serverhandlinger og nettfeil

Implementer minst session.resume, shelter.load, rescue.accept, care.perform, clinic.complete, clue.discover, offer.list, adoption.confirm, reunion.confirm, build.place, build.finish, build.speedup, layout.save, quest.claim, friend.request, friend.respond, friend.block, visit.load, gift.send, club.contribute, leaderboard.list, store.verify og account.delete. Hver skrivende kommando inneholder command_id, expected_revision, payload og protokollversjon. Svar med server_time, revision, endrede felter, eventuelle transaksjoner og stabil feilkode.

1. Autentiser, kontroller eierskap, valider data og hent tidligere svar ved gjentatt command_id. Serveren bestemmer belønninger og tid.
2. Bruk versjonert atomisk lagring for sammenhengende spillerdata og unike forretningsnøkler for kjøp og utbetalinger. Verifiser hvilke operasjoner valgt Nakama-versjon kan utføre atomisk. Ved behov bruk egen transaksjonell lagring for oppgjør. Ikke skriv direkte til interne Nakama-tabeller. Publiser sekundærhendelser via en varig kø etter vellykket lagring. Mottakere må tåle gjentakelse.
3. Ved to telefoner som adopterer samme dyr får én suksess. Den andre får eksisterende kvittering eller konflikt og oppdatert visning. Aldri dobbel XP eller dobbelt trekk. Serverkrasj mellom registrering og svar skal være trygt å gjenta.
4. Uten nett kan spilleren se siste senter, øve på minispill, planlegge plassering og kladde stell. Vis hva som venter på synkronisering. Serveren godkjenner ved tilkobling. Krev nett ved betaling, belønning, nytt dyr og endelig adopsjon. Aldri vis lokalt beregnet premie som innvilget.
5. Lag gjestekonto med sikker tokenlagring, tilbud om varig kontokobling, tydelig varsel om risiko ved sletting og eksplisitt valg ved kontokonflikt. Test reinstallasjon, enhetsskifte, sletting og feil konto. Ikke slå sammen saldoer automatisk.

## 14 • Betaling, personvern og drift

Begynn med gratis intern testvaluta uten økonomisk verdi. Skill fysisk mellom lokal test, butikkens sandkasse og produksjon. Planlegg for digitale kjøp via Apple StoreKit og Google Play Billing i mobilappene. Sjekk gjeldende krav for faktisk marked, målgruppe og appkategori før lansering.

- Prøvekatalog med 30, 90 og 180 diamanter som forbruksvarer. Ingen valgte virkelige priser før eier har godkjent produkter og butikkoppsett. Hent lokalisert beløp og valuta fra butikken. Vis alle kostnader, restsaldo og forståelig pris i ekte penger ved betalt innhold. Tilby presis mengde eller direkte kjøpsalternativ ved behov for å hindre tvungent overskudd. Ingen utløp, villedende rabatt, falsk knapphet, tilfeldig betalt innhold eller annonser i omsorgssaker.
- Eksempler på varepriser er 3 for sløyfe, 6 for regnjakke, 12 for spesialseng, 18 for matchende antrekk og 30 for fyrhage. Vis modellen på riktig dyr eller person før kjøp. Bekreft alle diamanttrekk. Før separat oversikt over opptjent og kjøpt saldo.
- Opprett ordre → plattformens kjøpsark → send transaksjonsbevis til server → kontroller signatur eller butikk-API, app-ID, miljø, produkt, eierbinding, status og unik ID → tildel nøyaktig én gang → fullfør eller konsumer etter plattformreglene. Ventende eller avbrutte kjøp gir ingenting. Hent uferdige transaksjoner ved oppstart. Serverens historikk gjenoppretter kontosaldo, inkludert allerede registrerte forbruksvarer.
- Refusjoner og tilbakeføringer må behandles én gang med korreksjon i hovedboken. Ikke trekk ordinær omsorg eller lås dyr. Ved manglende gjenstående kjøpt saldo, flagg for støtte. Ha hjelpeside, kjøpshistorikk, varsler om uklare oppgjør og revisjon av manuelle rettelser.
- Avklar faktisk målgruppe med eier før offentlig test. Barn som figurer i spillet betyr ikke i seg selv at målgruppen er bestemt. Bruk dataminimering, private standardvalg, begrensninger på kjøp og kontakt, nødvendig foresattflyt og aldersriktig språk. Unngå målrettede annonser og kjøpepress. Sett pengebetaling av som standard for testkontoer og uavklarte barneprofiler. Gjennomgå personvern, forbrukerrettigheter og butikkvilkår med kvalifisert ansvarlig.
- Tilby kontosletting i appen og dokumentert nettvei, datauttrekk, tilbakekall av samtykke og kontaktpunkt. Lag en tabell for lagringstid med begrunnelse per kategori og prosedyre for lovpålagt oppbevaring. Logg pseudonyme hendelser uten fritekst, ekte navn, tokens eller rå kvitteringer. Ikke påstå at penger går til virkelige dyr uten dokumentert avtale.
- Adminfunksjoner krever egne roller og revisjonslogg. Kun eier kan aktivere ekte kjøp. Lag brytere for butikk, konkurranser, gaver, arrangementer og nye saker. Ved driftsfeil fortsetter basisomsorg. Dokumenter kryptert backup, gjenoppretting i isolert miljø, versjonsrullering og varsling ved unormale saldoer eller duplikater.

## 15 • Byggerekkefølge og bevis for ferdig arbeid

Hver rad krever kjørbar leveranse i samme prosjekt. Før en funksjon fra lokal prototype til ekte nettversjon. Fjern midlertidige løsninger før den aktuelle sluttkontrollen. Start med den minste sammenhengende spillopplevelsen og fortsett gjennom hele tabellen.

| Fase | Bygg | Godkjenn når |
|---|---|---|
| M0 Fundament | Kartlegg repo, lås verktøy, start klient og lokal server, opprett CI og innholdsvalidering | Ny utsjekk kan bygges fra dokumenterte kommandoer. Én modell importeres med animasjon. |
| M1 Første møte | Brygge, Tiril, kamera, berøring, trygghetsvalg, lagring og lyd | Spilleren kan avslutte midt i møtet og komme tilbake til samme dyr. |
| M2 Første hjem | Klinikk, stell, tre spor, to familier, adopsjon, postkort og katt | Hele opplæringen kan spilles på telefon. Korrekt saldo og ingen duplikater ved omstart. |
| M3 Visuell målestokk | Ferdig Tiril, Birk, Ada, ett bygg i tre trinn, vær, skygger og UI | Video av normal spilling og nærbilde viser kvaliteten som alle videre objekter skal holde. |
| M4 Utvidelse | Rutenett, bod, nivåer 1–10, flere saker, kapasitetskontroll og tid | Flytting, helombygging, langt fravær og prisendringer fungerer med lagret spill. |
| M5 Nett | Varige kontoer, autoritative oppgjør, innboks og konflikter | To enheter synkroniserer mot samme konto, to spillere holder data atskilt. |
| M6 Innhold | Nivå 11–50, katalogmål, hendelser, alle livsfaser, alle minispill og varig omsorg | Automatisk gjennomspilling når nivå 50. Hver opplåsing har faktisk funksjon. |
| M7 Fellesskap | Besøk, gaver, blokkering, lag, ukeoppgjør og personvern | To uavhengige kontoer fullfører besøk og samarbeid. Blokkert konto mister tilgang. |
| M8 Butikk | Kosmetikk og byggetid, lokal test og begge plattformsandkasser | Godkjente, kansellerte, forsinkede, gjentatte og refunderte transaksjoner stemmer med hovedbok. |
| M9 Balanse og kvalitet | Simulering, innholdssjekk, tilgjengelighet, belastning, språk, gjenoppretting og brukerprøve | Resultater dokumenteres med faktiske målinger og åpne avvik. |
| M10 Lanseringskandidat | Signeringsoppsett, butikktekster, skjermbilder fra eget spill, støtte, driftsrutiner og tilbakeføring | Ekte enhets- og sandkassetester er bestått. Eier får en presis liste over resterende godkjenninger. |
| M11 Katalogløftet | Utvid mot hele det definerte raseregisteret og vedlikehold det | Rapport viser manglende, avviste, godkjente og spillbare varianter. Ikke marker hele oppdraget ferdig ved deldekning. |

### Obligatoriske akseptansetester

- **A01** Spill ny konto, hopp over opplæringen, lukk under hvert trinn og gjenta. Ingen ekstra valuta. Første historie når minst nivå 2.
- **A02** Bruk samme dyr med Q 60, 80 og 100 ved identisk familie og spor. Tilbudssannsynlighet avtar aldri. Ingen ugyldig familie slipper gjennom ved 100 000 frø.
- **A03** Kontroller tre mislykkede trekninger og en fjerde runde med tvunget høyt tilfeldig tall. Runde fire gir godkjent kandidat. Forsøk å skille et bundet par. Serveren avviser.
- **A04** Test fødsel 29. februar, anslått alder, overgang til senior og 30 dagers fravær. Ingen dødsfall, tap av hjem eller negativ saldo på grunn av fravær.
- **A05** Bruk opp alle mynter og diamanter, fyll senteret og start en krevende sak. Vis trygg partnerplass og videre gratis omsorg.
- **A06** Flytt klokken frem og tilbake, bytt tidssone, gjenopprett utdatert klient og prøv å hente dagsgave to ganger. Serverens perioder gjelder.
- **A07** Send samme adopsjon og samme kjøp 100 ganger med parallelle forespørsler, også med ulike command_id. Nøyaktig ett oppgjør per forretningsnøkkel.
- **A08** Avbryt nett før og etter hver lagringsoperasjon. Gjenta køen. Ingen forsvunnet saldo, uendelig lasteskjerm eller synlig dobbelt dyr.
- **A09** Kontroller byggepris ved 0, 60, 61, 300, 3600 og 86400 sekunder. Etter frist er beløpet null. Fullført bygg kan ikke fremskyndes igjen.
- **A10** Gjenopprett kjøp etter appkrasj og på ny enhet. Avvis ukjent produkt, feil miljø, ugyldig eier og ventende transaksjon. Test full refusjon to ganger.
- **A11** Test venn, fremmed og blokkert konto. Kontroller at journaler, private navn og kjøpshistorikk aldri finnes i besøksresponsen. Slett konto og bekreft bortfall fra offentlige flater.
- **A12** Vis hvert dyr i tre lysforhold med alle tillatte klær og animasjoner. Generer kontaktark og stikkprøvevideoer. Rett svevende poter, klipping, feil proporsjoner og uleselige kostymer.
- **A13** Kjør en 30 minutters økt i utbygd havn med minst 20 synlige dyr, 12 personer, vær og aktive bygg. Mål p95 bildetid mot 33,3 ms på dokumentert rimelig telefon og 16,7 ms på kraftig telefon. Registrer minne, temperatur, batteri, oppstart og nettbruk. Ingen påstand om 60 FPS uten måling.
- **A14** Kjør belastning mot egen lokal testserver med 100 samtidige klienter, øk gradvis og rapporter p95, feil og flaskehalser. Gjenopprett backup på tom testinstans og avstem alle saldoer.
- **A15** La fem nye testspillere prøve uten instruksjoner når de er tilgjengelige. Mål om minst fire finner første dyr, forstår neste handling og kan begrunne familievalget. Registrer faktiske tilbakemeldinger. Ingen oppdiktede testpersoner.
- **A16** Kontroller alle nivågrenser, alle innholdslåser og oppdrag. Verifiser samme maksimale ukespoeng på gratis og kjøpende konto. Test full uke med null venner og null kjøp.

### Analyse og levering

Mål tid til første trygghetsvalg, fullført adopsjon, andel oppdagede spor, postkort åpnet, byggestopp, feil, frivillige returer dag 1/7/30 og bruk av støttefunksjoner. Samle bare nødvendige data med gyldig grunnlag. Undersøk om spillere forstår og liker omsorgen. Ikke optimaliser mot uro, sorg eller kjøpspress. Dokumenter hvilke målinger som er simulering, teknisk test eller ekte brukerdata.

Lever kildekode og låsefiler, redigerbare modeller, eksporterte spillressurser, lokal testserver, databaseendringer, installasjonsguide, testkontoer uten ekte hemmeligheter, Android-testbygg, iOS-prosjekt, støttede signerte bygg når tillatt, butikkmateriell, lisensoversikt, økonomirapport, testmatrise, kjente feil og driftsguide. Dokumenter eksakt hvor hver leveranse kan finnes. Ved manglende Mac, enheter, kontoer, nøkler, juridisk avklaring eller veterinærgjennomgang skal berørte kontroller stå som åpne. Ikke publiser eller bruk ekte betaling automatisk.

Bruk statusene PLANLAGT, IMPLEMENTERT, LOKALT TESTET, ENHETSTESTET, BLOKKERT og GODKJENT med bevis per krav. Ved slutten av hver økt oppgi fungerende bygg, hvilke kommandoer som faktisk ble kjørt, resultat, feil og neste steg. Neste økt begynner med første uferdige krav og fortsetter uten ny produktbrief.

## 16 • Primærkilder som skal kontrolleres ved implementering

- Godot og lisens https://godotengine.org/license/
- Godot-klient for Nakama https://heroiclabs.com/docs/nakama/client-libraries/godot/
- Nakama-klientens lisens https://github.com/heroiclabs/nakama-godot/blob/master/LICENSE
- Apple App Review Guidelines https://developer.apple.com/app-store/review/guidelines/
- Google Play-betaling https://support.google.com/googleplay/android-developer/answer/9858738
- Google Play Billing https://developer.android.com/google/play/billing/integrate
- EU-kommisjonen om forbrukervern i nettspill https://commission.europa.eu/topics/consumers/consumer-rights-and-complaints/enforcement-consumer-protection/coordinated-actions/social-media-online-games-and-search-engines_en
- AAHA, livsfaser hos katt https://www.aaha.org/resources/2021-aaha-aafp-feline-life-stage-guidelines/feline-life-stage-definitions/
- AAHA, livsfaser hos hund https://www.aaha.org/wp-content/uploads/globalassets/02-guidelines/canine-life-stage-2019/2019-aaha-canine-life-stage-guidelines-final.pdf

**Start nå.** Gjennomfør M0 og fortsett rett til første spillbare møte. Arbeid videre gjennom alle faser så langt tilgjengelige verktøy og tillatelser rekker. Det første beviset på fremgang skal være at Tiril reagerer på spillerens valg, og at hun husker det når spillet åpnes på nytt.
