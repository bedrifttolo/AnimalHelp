# Paw Rescue • 25.12.2026, økt 19

Godt hjerte, topplister, dyr som leker sammen, førstehjelp hos Daria og en mye enklere måte å flytte ting på. Alt ligger bare på denne maskinen: ikke lagret i git, ikke på testserveren og ikke i TestFlight. Byggene hos testerne er de samme som etter økt 15.

**Rekkefølge når dette skal ut:** serveren først, så appen (appnummer 16). **Personvernteksten i appen og på nettsiden må oppdateres før topplistene når en spiller.** Hva som må stå der, er beskrevet i [PRIVACY](PRIVACY.md).

## Godt hjerte og topplister (Claude)

- **Godt hjerte** er en poengsum med 30 nivåer. Et hjem som passer, gir hjerter. Et dårlig hjem valgt for pengenes skyld tar noen bort. Det er tilfeldig om den som gir mest, også passer best, så kortene må leses ([bilde](../art/previews/good-heart.jpg)).
- **Det lønner seg over tid:** familier som fikk rett venn, sender litt mynter hver dag i fire uker. Hvert nivå gir en gave, og et stort hjerte gir et bedre rykte. En gang om dagen kan spilleren dele mat med dyr som har lite.
- **Topplister** for nivå, godt hjerte, tjent og hjem funnet. Hver liste kan vise alle eller bare venner, og har en Besøk-knapp. Andre ser «En dyrevenn» til spilleren sier ja til å vise navnet.

## Dyrene (Claude)

- **De leker sammen:** bryting, boksing, tautrekking, ballkast, jaging, kos og hilsing, to til fire om gangen. Trykk på ballgropa, bassenget, hinderløypa eller andre ting, og fløyt på alle eller på dem du velger. De som leker ofte sammen, blir bestevenner ([bilder](../art/previews/play-together.jpg)).
- **Hopp** er laget om: sats, strekk, landing, og potene klarer bommen. Hunder hopper over gjerdet i løypa hver gang. Alle 72 dyr i prøven kom over. Bommen er 30 cm høy, og ingen pote var lavere enn 54 cm.
- **Kattemynte** gjør kattene tussete: de ruller, snurrer og sover det av seg. Noen katter bryr seg ikke, og kattunger gjør det aldri.
- **Folk og dyr går ikke i vegger lenger.** De stopper, går et skritt tilbake og finner en annen vei.

## Helse hos Daria (Claude)

- **Nytt å gjøre:** pusse tenner, rense ører, stor helsesjekk og ormekur, alt med fingeren. Helsepasset har seks stempler, og fullt pass gir hjerter når dyret flytter ([bilder](../art/previews/health.jpg)).
- **Uhell** skjer av og til: torn i poten, skår, flått, vepsestikk, vond mage, feber, forstuing, rusk i øyet, snøklump og klo. Dyret halter eller ser slapt ut, og et skilt viser hvem som trenger hjelp. Ingen blir varig skadet.
- **Utgifter:** vaksiner, salver, bandasjer og medisin brukes opp og må kjøpes. Ni redskaper kan kjøpes, fra 80 til 38 000 mynter. Lampa, røntgen og mikroskopet synes i rommet.
- **Blir man rik for fort?** Nei. Etter 90 dager har en vanlig spiller tjent rundt 0,43 millioner mynter, og alt i spillet koster rundt 36 millioner. Med de nye utgiftene tjener alle gruppene litt mindre enn før økta, mellom én og åtte prosent, og kommer til samme nivåer. Å velge det beste hjemmet gir omtrent like mye som å velge mest penger. Se [BALANCE](BALANCE.md).

## Enklere å flytte ting (Claude)

- Hold inne på noe, dra det til et grønt sted, og trykk på haken. Krysset angrer. De store knapperadene er borte. Bare tre–fire små runde knapper følger tingen.

## Rettet underveis

- **Appen sa ikke hvilket nummer den hadde** når den hentet senteret. Serveren trodde derfor at nye apper var gamle, og byttet nye raser og klær mot eldre. Nå sier den det hver gang.
- Et dyr på vei til hinderløypa kunne bli stående bak to som lekte. Nå flytter de som leker av seg selv, seg.
- Tre av fire dyr kunne stå i veien for hverandre når de skulle ligge inntil hverandre. Nå tar alle den nærmeste plassen.
- På store hunder dekket skiltet øynene mens man stelte poten.
- Bandasjen glapp når beinet ble bøyd. Nå måles den rundt dyrets eget bein og følger det.
- Hjelpeboka har fått tre nye sider med film: Førstehjelp, Lek sammen og Godt hjerte. Filmene for Helse, Innred og Familier er tatt opp på nytt ([ett bilde fra hver](../art/previews/help-films.jpg)).
- Simuleringen laget aldri enkle varer når den kunne lage dyre, så mål sto stille i måneder. Det var en feil i målingen, ikke i spillet.
- Se [beslutning 233–247](DECISIONS.md).

**Testet:** Alle delene av `make test` er kjørt i små grupper, ikke som én kjøring: hele servertesten, spillet mot ekte lokal server, tilfeldig trykking på fem nivåer, 100 samtidige spillere uten feil, 30 simulerte spillere i 90 dager uten at noen satt fast, og `make lint`. Bandasjen kom til slutt, og etter den er testene for Daria, hjem, stell og figurer kjørt om igjen. Nye tester: server/tests/heart.cjs, health.cjs og boards.mjs, og client/tests/heart.gd, clinic.gd, pals.gd, course.gd og pier.gd. 701 gåturer på åtte nivåer kom alle fram, og ingen gikk gjennom noe. Bandasjen er sett på alle 120 raser, voksne og unger.

**Ikke testet:** Ingen telefon har kjørt dette, bare Mac. Den polske teksten er ikke lest av noen som har polsk som morsmål. Ingenting er lagt på testserveren, i TestFlight eller i Google Play, så topplistene er bare prøvd med oppdiktede kontoer. Hvor morsomt det er, vet vi først når noen har spilt.

# Historikk • Paw Rescue • 25.12.2026, økt 18

Dyrene bruker tingene igjen, lekerommet er stort, åpningsbildet er spillerens eget, og hjelpefilmene er tatt opp på nytt. Alt ligger bare på denne maskinen: ikke lagret i git, ikke på testserveren og ikke i TestFlight. Byggene hos testerne er de samme som etter økt 15.

**Rekkefølge når dette skal ut:** serveren først, så appen. Den nye appen sender handlinger den gamle serveren ikke kjenner (lek i lekerommet, og klipp, stjerner og maling betalt med diamanter).

## Lek, rom og priser (Claude)

- **Ute på øya** gjør dyrene noe med det som står der: hopper, klatrer, bader, løper gjennom tunneler, sover i hus og kurver. Før gikk de mest forbi. 108 måter å bruke 79 ting på. Ingen bader ute om vinteren.
- **Løpegården, tunhusene, hyttene, hagepaviljongen, lekehagen og bestevennenes hus** er bygd om, med vei inn og plass til å være der. De to øverste trinnene av 19 utesteder ser nå finere ut; 18 av dem så helt like ut før ([bilder](../art/previews/yards.jpg)).
- **Lekerommet** er større. Bassenget, ballbassenget, tunnelen og trampolina er der fra første dag, og ti ting til kommer med byggetrinnene. Trykk på en ting, så går dyret bort og bruker den. Dra i gulvet for å se deg rundt ([bilder](../art/previews/playroom.jpg)).
- **Helse** foregår nå i Darias eget undersøkelsesrom ([bilde](../art/previews/vet-room.jpg)).
- **Åpningsbildet** viser spillerens egen figur og egne dyr. De kommer gående inn, og linja rører på seg hele tiden mens spillet lastes. En ny spiller møter Daria og de andre ([bilder](../art/previews/start.jpg)).
- **Priser:** ting i spesialklassen koster bare diamanter. Alt annet kan kjøpes med mynter eller diamanter, og begge prisene står på kortet ([bilder](../art/previews/prices.jpg)).
- **Gamle figurer** er byttet ut på statuer, kaker, spilledåser og knapper. De frosne dyrene som satt i klatretrær og senger, er fjernet. Nå er det de ekte dyrene som ligger der.
- **Hjelpefilmene:** alle 15 er tatt opp på nytt med de nye figurene, i sommerlys og uten høytid. De har 30 bilder hver, mot 16 før, og en finger som gjør hele oppgaven. De tar 12 MB i appen, mot rundt 40 før ([ett bilde fra hver](../art/previews/help-films.jpg)).
- **Rettet underveis:** store hunder hadde hodet utenfor bildet på klippebordet og hos Daria. Siden med hudfarger viste 20 av 24 og ga en feil. Dyrekortet dekket hopperingen på smale skjermer. Badeleken fikk ekte vann. Uten nett sto det «20815 dager» på høytidsknappen. Dyr som ennå er forsiktige, klatrer og hopper ikke før de er trygge.
- Se [beslutning 224–232](DECISIONS.md).

**Testet:** alle prøvene i `make test` er kjørt og besto, men i små grupper og ikke som én kjøring, fordi maskinen har 8 GB minne. Med er 26 serverprøver, den lokale serveren med database og 100 samtidige innlastinger. Nytt: client/tests/outing.gd prøver alle måtene dyrene bruker ting på. client/tests/boot.gd åpner appen slik en spiller gjør, også uten nett, og erstatter start.gd. client/tests/prices.gd ser etter riktig betaling. client/tests/touch.gd `part=gym` trykker på alt i lekerommet, med hund og katt. Full øy med 48 dyr på M1: 4,3–6,3 ms per bilde i midten av målingene.
**Ikke testet:** ingen telefon har kjørt dette. Bildene som viser hvem som kommer inn på åpningsbildet, krever et vindu og er ikke med i `make test`. De nye polske tekstene er ikke lest av en som har polsk som morsmål.

# Historikk • Paw Rescue • 24.12.2026, økt 16 og 17

Nye folk, nye dyr og en garderobe med 1294 deler. Alt ligger bare på denne maskinen: ikke lagret i git, ikke på testserveren og ikke i TestFlight. Byggene hos testerne er de samme som etter økt 15. Codex begynte i økt 16, Claude fortsatte i økt 17.

## Folk, dyr og klær (Codex og Claude)

- **Folk er laget om fra grunnen** i stil med Snapchats 3D-figurer: eget ansikt for kvinne, mann og barn, synlig hals, rolige farger og hår i hele flater. Ingenting er kopiert derfra ([før og nå](../art/previews/people-before-now.jpg), [hele figurer](../art/previews/people-before-now-2.jpg)). De 112 beboerne har fått hvert sitt utseende.
- **Daria** er dyrlegen: platinablondt, langt hår, blå øyne og rosa lepper, i arbeidstøyet, legefrakken og stetoskopet fra før. Eieren har godkjent utseendet ([bilde](../art/previews/daria.jpg)).
- **Egen figur:** mann eller kvinne kan velges, og alle former kan brukes av begge. Ansiktsform, øyne, bryn, nese, munn, hudfarge, høyde og kropp er gratis. 76 frisyrer ([alle](../art/previews/hair.jpg)), 17 skjegg og 56 hele antrekk ([32 av dem](../art/previews/outfits.jpg)).
- **Garderoben:** 1294 deler. 1101 kjøpes med mynter, 153 med diamanter og 40 er gratis. 54 av dem hører til høytider.
- **Dyr:** 120 raser og 27 blandinger med 558 pelsfarger som finnes hos rasen i virkeligheten. Synlig pels, krøller og mønster, nye bevegelser, og munnen er lukket når dyret ikke er varmt ([før og nå](../art/previews/animals-before-now.jpg), [hele dyr](../art/previews/animals-before-now-2.jpg)). Alder, unger, negler, lang pels, skitt, våt pels, klipp og klær virker på alle.
- **Leker og skåler** har samme lys og myke kanter som dyrene.
- **Startbildet,** guiden, alle portretter og klesikoner er tegnet på nytt ([bilde](../art/previews/start.jpg)).
- **Rettet underveis:** klokker og hansker som svevde, hull i jakker, hud gjennom trøyer, øredobber ved siden av øret og en hvit strek i ansiktet på vorstehhunden.
- **Avstand:** folk tegnes enklere langt unna. Full øy med 48 dyr og 21 folk på M1: 5,9–7,7 ms per bilde i midten av målingene, mot 4,0–5,8 ms før.
- **Sikkerhetskopier:** `../AnimalHelp-before-figures-16` er spillet før alt dette, `../AnimalHelp-before-avatar-17` er slik Codex forlot det.
- Se [beslutning 212–223](DECISIONS.md).

**Testet:** 24 serverprøver uten database, blant dem 30 spillere i 90 dager. client/tests/figures.gd kler på og tegner alle 112 folk, 22 barn, 20 eldre, 1294 deler og 147 raser. client/tests/ages.gd lar alle 147 raser vokse opp og bli gamle. client/tests/solid.gd ser 23 scener der ingenting går gjennom noe. client/tests/rooms.gd, client/tests/start.gd, `tools/check.py`, TypeScript og GDScript besto også.
**Ikke testet:** `make test` er ikke kjørt som helhet, fordi Docker på maskinen ikke svarer på kommandoer. Derfor har den lokale serveren en eldre utgave, og prøvene der en finger mater, leker, bader, steller og kjøper klær, er ikke kjørt etter ombyggingen. Filmsnuttene i hjelpen (client/art/guide) viser fortsatt de gamle figurene av samme grunn. Ingen telefon har kjørt dette. De nye polske tekstene er ikke lest av en som har polsk som morsmål.

# Historikk • Paw Rescue • 24.12.2026, økt 15

Ett vindu for alle nye hjem, og dyr som ser ut som alderen sin. Bygg 202612241505 er lastet opp til TestFlight 24.12.2026, lagt i gruppen External testers og sendt til Apples testkontroll. Bygg 202612241331 er godkjent og i bruk der. Serveren er ikke endret siden økt 14. Google Play har et eldre bygg. Spillets egen kode er ikke lagret i git siden 5de688f og ad70808.

## Ett vindu for nye hjem, og små som er små (Claude)

- **Samme vindu overalt.** «Finn et hjem» i stellerommet, familien på besøk, valget i historien, eieren som er funnet og varig omsorg viser de samme kortene: hvem det er, hvordan de bor, prosent, det som taler for, det som taler mot, mynter og valg. Den gamle tekstlinja med «Navn • 90» og «Adopter» er borte.
- **Du står der også.** Å adoptere selv er et eget kort ved siden av familiene, målt med samme regel. Det sier at dyret blir for alltid, at det ikke gir mynter, og hvor mange plasser du har ([bilder](../art/previews/homes.jpg)).
- **Når ingen spør:** kortet sier når neste besøk kan komme, og har «Følg historien» og «Pause besøk».
- **Tilbake dit du var.** Krysset går til stellerommet når vinduet ble åpnet derfra. I historien åpner det seg av seg selv når familiene har vinket.
- **Valper og kattunger** har stort hode, store øyne, korte bein, rund mage og myke ører. De vokser litt hver dag i tolv dager. Klær, halsbånd og leker følger med ([bilder](../art/previews/ages.jpg)).
- **De eldste** blir grå om snuten og over øynene, blekere i pelsen, går litt saktere og holder hodet lavere.
- **Småbildene** i menyene følger alderen: 190 nye bilder. Stellerommet sier «Valp • voksen om 10 dager».
- **Rettet:** de minste forsvant nesten i badekaret. Nå står de høyere, så hodet er over kanten.
- **Deling med testere** er et fast verktøy: `bash tools/share.sh <byggnummer>` ([drift](OPERATIONS.md)).
- Se [beslutning 206–211](DECISIONS.md).

**Testet:** `make test` besto ([testloggen](test-results.txt)). Appen inneholder ingen hemmelige verdier. Nytt i testene: client/tests/match.gd åpner vinduet fra alle steder, velger, angrer og adopterer, og sammenligner spillerens prosent med serveren for 400 dyr. client/tests/ages.gd lar alle 95 raser vokse opp og bli gamle. client/tests/fits.gd ser nå 648 vinduer, også tre kort ved siden av hverandre med stor polsk tekst.
**Ikke testet:** ingen telefon har kjørt dette. Polsk tekst er ikke lest av en som har polsk som morsmål.

# Historikk • Paw Rescue • 24.12.2026, økt 14

Folk kommer seg av brygga, ingenting kan tas ubegrenset av, 146 nye ting, og en gjennomgang av alt man kan gjøre. Testserveren på nett og Tolo er oppdatert 24.12.2026, og bygg 202612241331 er lastet opp til TestFlight samme dag. Det er ikke lagt i gruppen External testers; de har fortsatt bygg 202612232200. Google Play har et eldre bygg. Spillets egen kode er ikke lagret i git siden 5de688f og ad70808.

## Rettet, tettet og fylt på (Claude)

- **Brygga.** Besøkende ble stående fast i bodene, rekkverket og hverandre der brygga møter øya. Bodene er flyttet, stien av er bredere, og de som venter, står langs kanten. Går det i stå, finner de en ny vei.
- **Grenser.** Dyr som er mette, utørste, rene eller nettopp stelt, tar ikke imot mer. De snur hodet bort, spillet sier når de vil ha igjen, og verken varer eller mynter brukes. Tre godbiter om dagen per dyr. Serveren passer på det samme.
- **146 nye ting:** 85 til øya, 18 leker, 22 til dyrene å ha på og 21 til spilleren. De er spredt på nivå 10 til 120, så hvert nivå har noe nytt. 37 av dem står også hos Tolo ([bilder](../art/previews/tolo-new-things.jpg)).
- **Hull som ga noe gratis:** samme merke kunne hentes om og om igjen ved å skrive nummeret på en annen måte, og hovedhuset kunne kjøpes med diamanter og avbestilles for mynter. Begge er stengt på serveren. En vanlig app kunne ikke gjøre det første.
- **Dyr som kom tilbake fra et hjem som ikke passet,** fikk aldri nye familier på besøk. Bodde ingen andre på senteret akkurat da, lot spillet seg ikke åpne igjen. Begge feilene ligger i serveren fra økt 13. De er rettet, og dyr som allerede sitter fast, løsner av seg selv.
- **Knapper som ikke virket:** «Bygg» på Besøksstien (nivå 4) og Fosterkartet (nivå 17), som kommer av seg selv. Linja for å flytte ting kunne havne under skjermen. En knapp øverst kunne treffe øya bak når en verktøyrad var åpen. Et navn kunne havne på feil dyr. Grå knapper sier nå hva som mangler.
- **Ting som forsvant:** hinderløypa og lekene ble borte når spilleren hadde grusvei. Boblene over øya sluttet å virke mens hovedhuset ble bygget ut.
- **Eldre apper** ville sluttet å tegne øya på besøk hos noen med de nye tingene. Serveren utelater nå det appen ikke kjenner.
- **Hatter** går ikke lenger gjennom frisyren, verken på dyr eller spiller.
- Se [beslutning 194–205](DECISIONS.md).

**Testet:** `make test` besto ([testloggen](test-results.txt)). 240 dyresentre fra den forrige serveren ble åpnet og spilt videre uten tap. På nett besto `tools/sandbox-check.mjs`, og en oppdiktet ny spiller besøkte Tolo både med denne appen og som en eldre app. Appen inneholder ingen hemmelige verdier. Nytt i testene: client/tests/monkey.gd trykker på alt den finner på fem nivåer og stopper på en knapp serveren sier nei til. client/tests/things.gd setter ut, navngir og når alle 333 ting. client/tests/fits.gd ser 630 vinduer på tre språk, med liten og stor tekst, på tre skjermer. client/tests/pier.gd følger 356 turer over brygga. server/tests/limits.cjs og odd.cjs prøver hver handling mange ganger og med tull. tools/simulation/weeks.cjs lar 30 oppdiktede spillere spille i 90 dager og stopper hvis noen blir sittende fast.
**Ikke testet:** ingen telefon har kjørt dette. Polsk tekst er ikke lest av en som har polsk som morsmål. Den store simuleringen med 10 000 kontoer er ikke kjørt på nytt. 140 kontoer i 90 dager ga samme nivå, hjem og stjerner som tabellene i [BALANCE](BALANCE.md).

# Historikk • Paw Rescue • 24.12.2026, økt 13

Tolo (Owner): et ferdig dyresenter som alle kan besøke. Testserveren på nett er oppdatert 24.12.2026, og Tolo er laget der. Bygg 202612241141 er lastet opp til TestFlight samme dag. Det kan brukes av inviterte utenfor teamet, men er ikke lagt i gruppen External testers; de har bygg 202612232200, som Apple har godkjent. Google Play har fortsatt et eldre bygg. Spillets egen kode er ikke lagret i git siden 5de688f og ad70808.

## Tolo (Owner) (Claude)

- **Øverst hos alle.** En gullrad øverst i vennelisten med navn, flagg og «Besøk». Ingen trenger å være venner.
- **Ferdig utbygd.** Nivå 120, alle 50 bygg på siste trinn, 28 verksteder og stasjoner med fem stjerner, åtte bed, rundt 40 dyr og 438 ting satt ut i ti områder med hvert sitt preg.
- **Følger året.** 37 plasser pyntes om av seg selv til fire årstider og ti høytider.
- **Egen konto,** helt atskilt fra eierens private. Innlogging og passord ligger i `.env.tolo`, som git ikke tar med. I spillet: Innstillinger, Konto, Logg inn med passord. «Tilbake til mitt dyresenter» går ut igjen.
- **Besøk er blitt bedre, også hos venner.** Man kan gå rundt og zoome. «Neste sted» viser områdene ett for ett. Et trykk forteller hva noe heter og fra hvilket nivå man kan få det. Avlingene vises.
- **Rettet:** på besøk kunne man bare se det første utsnittet, og «Legg igjen et hjerte» virket ikke. En tuklet app kunne vist seg for andre under et hvilket som helst navn; den veien er stengt på serveren.
- Se bildene [sommer](../art/previews/tolo-summer.png), [jul](../art/previews/tolo-christmas.png) og [flere årstider](../art/previews/tolo-seasons.png), [beslutning 187–193](DECISIONS.md) og [hvordan Tolo stelles](OPERATIONS.md).

**Testet:** `make test` besto med 82 PASS ([testloggen](test-results.txt)), også varslene fra økt 12. Nye tester: server/tests/showcase.cjs går gjennom et helt år dag for dag og passer på at ingen dør blir stengt, og at fremmede bare kan se. client/tests/tolo.gd er en helt ny spiller som besøker Tolo, går rundt, logger inn med passord og går tilbake til sitt eget. Vår, sommer, høst, jul, vennedagene, midtsommer og halloween er sett på i vindu.
**På nett:** 240 dyresentre laget og spilt med den forrige serveren ble åpnet og spilt videre på den nye uten tap, og alt den forrige appen sender, virker fortsatt. `tools/sandbox-check.mjs` besto. En oppdiktet ny spiller fant Tolo øverst, besøkte senteret på 0,2 sekunder og ble slettet etterpå. Appen inneholder ingen hemmelige verdier.
**Ikke testet:** ingen telefon har kjørt dette, og det gjelder også varslene fra økt 12. Polsk tekst er ikke lest av en som har polsk som morsmål.

# Historikk • Paw Rescue • 24.12.2026, økt 12

Varsler på iPhone og Android. Alt ligger bare på denne maskinen. Ingenting er lastet opp. Serveren er ikke endret i denne økten.

## Varsler når spilleren er borte (Claude)

- **Hva det sies fra om:** hagen er moden, et bygg er ferdig, noen venter på brygga, redningsbilen er tilbake, små er født, postkort, ny stjerne, ferja og høytider.
- **Ikke mas.** Høyst to om dagen, minst fem timer mellom, bare mellom 9 og 20, og hver type én gang per fravær. Det hyggeligste går først.
- **Lenge borte:** en rolig hilsen etter 1, 3, 7 og 14 dager. Så er det stille til spilleren kommer tilbake.
- **Spilleren blir spurt** når noe på øya trenger tid. Ja og nei er like store. Nei betyr nei. Lukkes vinduet, spør spillet én gang til etter tre dager. Bryteren ligger i innstillingene, som også sier fra hvis telefonen stopper varslene.
- **Logoen:** hjertet med poten er ikonet i statuslinja på Android, med Tilly ved siden av teksten. iPhone viser app-ikonet selv. `python3 tools/note_art.py` lager bildene.
- **Rettet:** Android glemte varselet når telefonen ble startet på nytt. På iPhone kunne planen bli lest før den var skrevet ferdig.
- Se [beslutning 183–186](DECISIONS.md).

**Testet:** client/tests/remind.gd besto uten vindu: reglene time for time i 30 dager i sju tidssoner, spørsmålet i spillet og bryteren. Android-delen, iPhone-delen og bildene er kompilert hver for seg, og manifestet er kontrollert for begge Android-byggene.
**Ikke testet:** hele `make test`, bilder av det nye vinduet, ferdige bygg, og om et varsel faktisk kommer på en telefon eller i en simulator. Maskinen hadde 125 MB ledig disk og fullt minne. Polsk tekst er ikke lest av en som har polsk som morsmål.

# Historikk • Paw Rescue • 24.12.2026, økt 11

Dyrene får egne hjem, og øya blir et sted de faktisk bruker. Alt ligger bare på denne maskinen. Ingenting er lastet opp til TestFlight, Google Play eller testserveren på nett. Serverreglene er endret (egne hus og gaver ved nivå), så app og testserver må sendes ut samtidig. Runden ble startet av Codex, som stoppet på bruksgrensen sin, og gjort ferdig og prøvd av Claude.

## Hjem, fløyte og hint (Codex)

- **Eget hus.** På dyrets kort kan spilleren velge hvilket hus det skal bo i. Fløyta sender våkne dyr hjem, eller til tunet hvis de ikke har hus.
- **Dyrene på bryggen** kan trykkes på og leder til mottaket.
- **Med fingeren.** Høsting og rydding skjer bare når man drar. Et trykk gjør ikke lenger jobben alene.
- **Drahint** viser hva som kan dras, blir borte etter litt og kan slås av i innstillingene.
- **Bedene** treffes riktig, også alle fire i et felt på 2 × 2.
- **Oppskrifter** står i kjøkkenet og i guiden: to gulrøtter blir én porsjon gulrotmos.
- **Jevnere nivåer.** 23 gaver er lagt på nivåer som manglet noe nytt. Butikken viser det som kan kjøpes, og de tre neste.
- **Navn:** «Run fence» heter nå Dog yard fence, og hundehuset med blått tak heter Blue-roof kennel.
- **Lekerommet** er et eget, større rom, og tilbakeknappen er rød og tydelig.

## Øya og rommene (Claude)

- **Ingen vandrer i ring.** To dyr som møttes i en trang passasje, kunne gå rundt et hus i det uendelige. Nå venter det ene, og det andre går utenom eller stiller seg til side.
- **Trange steder holdes åpne.** Ingen stopper i porter eller smale passasjer. De besøkende står på rekke langs gjerdet, ikke foran porten.
- **Hinderløype** ved bekken fra første dag: flagg, tre kjegler og et lavt hinder. «Run course» på kortet, eller et trykk på løypa, sender et dyr gjennom. Den flytter seg hvis man bygger der, og legges bare der kameraet ser den. Et dyr som må vike på veien, husker oppgaven og prøver igjen.
- **Leker på bakken** er større, ligger ved kanten av veien og aldri gjemt bak et hus. Leker spilleren har kjøpt, legges også ut.
- **Rommene følger huset.** Når klinikken, salongen eller lekerommet bygges ut, får rommet inne nye møbler, gulv, messing og til slutt marmor.
- **Butikken** sorterer låste bygg etter nivå. Et siste kort viser hvor mange som kommer senere. Det samme gjelder leker og klær i stellet.
- **Hjelpeteksten** sier sigd, ikke kurv, og forteller om lekene og løypa.
- **Innstillingene** får plass på skjermen på alle tre språk.
- Se [hinderløypa](../art/previews/course.png) og [beslutning 174–182](DECISIONS.md).

**Testet:** `make test` besto med 80 PASS ([testloggen](test-results.txt)). Nye tester: client/tests/meet.gd spiller 60 tun med trange passasjer. Med den gamle logikken gikk dyr i ring i 18 av dem, nå i ingen, og alle kom hjem på fløyta. Samme test sender 120 dyr til hinderløypa, og alle kom over hinderet. client/tests/fittings.gd åpner alle rom med og uten utbygging. Oppstart på Mac tar rundt 1,7 sekunder, og deretter er det jevnt 60 bilder i sekundet. Bilder av kartet, butikken, stellet og innstillingene er sett på i vindu.
**Ikke testet:** ingen telefon har kjørt dette. Drahintene, treffpunktene og farten må prøves med finger på en ekte skjerm. Polsk tekst er ikke lest av en som har polsk som morsmål. Lagrede spill fra testserveren på nett er ikke prøvd mot de nye serverreglene; det må gjøres før utsending (beslutning 172).

# Historikk • Paw Rescue • 23.12.2026, økt 10

Nyeste utgave ligger i TestFlight, bygg 202612232200. Det kan også brukes av inviterte utenfor teamet når Apple har godkjent det for betatest. Én tester utenfor teamet er lagt til i gruppen External testers. Bygget ble sendt til Apples betagjennomgang 23.12.2026 og venter på svar. Invitasjonen går av seg selv når det er godkjent. Testserveren må være oppe imens. Testserveren på nett er oppdatert samtidig. Google Play har fortsatt det forrige bygget. Runden ble startet av Codex, som stoppet på bruksgrensen sin, og prøvd og sendt av Claude.

## Egne dyr for alltid, og finpuss (Codex)

- **Adopter selv.** Spilleren kan beholde dyr for godt. Tre plasser fra start, flere på nivå 10, 25 og 50. De tar ikke plass fra dyr som trenger hjelp, og ingen familie kan hente dem.
- **Samme familie hele veien.** De som står på bryggen, er de samme som i valget.
- **Samme dyr i leken.** Fri lek bruker dyret man valgte. Ada ber ikke om å vaske et dyr som er rent.
- **Snusesøk** er laget om: følg sporet, vent på dyret, og gni frem premien.
- **Rettet:** transportburet har åpning, ører stikker ikke gjennom hatter, og fremgang forsvinner ikke når fingeren løftes midt i vask eller bandasje.
- **Ikke ferdig:** nytt app-ikon. Skissen ligger i art/brand/tilly.svg og brukes ikke. Resten av planen til Codex er ukjent.

**Testet:** alle testene besto med 74 PASS, og i tillegg companions og homes på serveren ([testloggen](test-results.txt)). Én test feilet først: den laget et tilfelle som ikke finnes i spillet, med to familier i en sak som aldri får dem. Testen er rettet, ikke spillet. 85 lagrede spill laget med den gamle serveren ble åpnet og spilt videre på den nye uten tap. `tools/sandbox-check.mjs` besto mot serveren på nett.
**Ikke testet:** ingen telefon har kjørt dette bygget.

# Historikk • Paw Rescue • 23.12.2026, økt 9

Verktøy å velge mellom, og ting som beveger seg når de brukes. Alt ligger bare på denne maskinen. Ingenting er lastet opp til TestFlight, Google Play eller testserveren på nett.

## Trykk, velg, sveip (Claude)

- **Bedene.** Et modent bed gir valget mellom sigd og frø. Sigden høster. Frø over et modent bed høster og planter på nytt i samme sveip. Alle frø kan nås med piler; før stoppet lista på ti.
- **Hver plante for seg.** Planten kuttes der fingeren er, vipper over og faller. Frø drysser, jorda spretter, og spirene kommer opp én etter én.
- **Vannkanne.** Et bed som vokser kan vannes én gang per avling. Da går det en tidel av tiden fortere.
- **Rydding.** Sag til stubber, stokker og døde trær, hakke til stein, saks til kratt og sigd til høyt gress. Man drar frem og tilbake til ringen er full. Spon flyr, treet velter, steinen sprekker. Ingenting betales før ringen er full.
- **Ting på øya** har valg: rist treet, vann blomstene, plask i vannet, lokk på et dyr, eller flytt.
- **Mat og vann** helles når det holdes over skålen. **Gjester** får varene dratt bort til seg.
- **Hendelser** som løv, snø og egg samles i ett sveip med rive, spade eller kurv.
- **Sju nye verktøy** i spillets egen stil og fire nye lyder: sag, graving, vann og fall.
- Et vanlig trykk virker fortsatt overalt. Da gjør verktøyet jobben selv.
- Rettet: det døde treet het «Steinrøys».
- Se [høstingen](../art/previews/harvest.png), [ryddingen](../art/previews/clearing.png) og [beslutning 164–170](DECISIONS.md).

**Testet:** `make test` besto med 74 PASS ([testloggen](test-results.txt)). Ny test: client/tests/field.gd gjør alt med ekte fingerbevegelser mot serveren og feiler hvis en plante eller et tre hopper. Skjermbilder på norsk og engelsk er sett gjennom på Mac. Testen room.gd feilet av og til fordi en hendelse på øya kan gi sin egen belønning i samme øyeblikk. Spillet gjorde rett, og testen er rettet (40 av 40 kjøringer).
**Ikke testet:** ingen telefon har kjørt dette. Fingeren, vibrasjonen og farten må prøves der. Ingen har lyttet til de nye lydene. Polsk tekst er ikke lest av en som har polsk som morsmål.

# Historikk • Paw Rescue • 23.12.2026, økt 8

Endringer etter at eieren prøvde appen. Alt ligger bare på denne maskinen. Ingenting er lastet opp til TestFlight, Google Play eller testserveren på nett.

## Med fingeren, ikke med knapper (Claude)

- **Mindre hakking.** Kartet tegner bare det som endres. En skål som fylles tok 74 ms før, nå 8. Et bygg som startes: 75 til 9. Butikken: 72 til 40. Målt på Mac M1 uten skjerm, nivå 30 med 16 dyr. En telefon som ikke henger med, tegner verden litt mindre skarpt.
- **Første dyr henger sammen.** Teppet ligger der det legges. Hunden er skitten til spilleren har vasket den med såpe, vann og håndkle. Det er samme dyr hele veien.
- **Fingeren gjør jobben** hos veterinæren, i badet og med lekene. En hånd viser hvor. «La Ada gjøre det» kommer bare frem når man står fast, eller med rolige bevegelser på.
- **Dyrene biter, drar, jager og bringer tilbake leker.** Snusesøk, fjær, foto og løype spilles med fingeren på gulvet.
- **Ett sveip over modne bed** høster dem rett fra kartet.
- **Familiene** har navn, ansikt, jobb, hjem, hverdag og prosent for hvor godt de passer, med grunner. Man kan be om litt mer. Av og til gir den som passer dårligst mest. Da kan dyret komme tilbake.
- **56 personer** med hvert sitt ansikt, 120 fornavn og 50 etternavn. Håret og luene er laget på nytt.
- **Under bygging.** Alt som settes ut, får byggeplass og tid. Gaver og de første ventetidene gjøres ferdig gratis.
- **Adas omvisning har 20 stopp**, opp fra 13, og viser hvor langt man er kommet.
- **Julepynten** henger over vinduene og dekker ikke innholdet lenger.
- **Ingen går gjennom hverandre.** Dyr, folk, vegger og bilen holder avstand.
- Se [familiene](../art/previews/families.png), [byggeplassen](../art/previews/site.png), [personene](../art/previews/people.png), [badet](../art/previews/bath.png) og [beslutning 152–163](DECISIONS.md).

**Testet:** `make test` besto med 71 PASS ([testloggen](test-results.txt)). Nye tester: server/tests/homes.cjs og client/tests/homes.gd, solid.gd, crowd.gd, games.gd og touch.gd. Skjermbilder av hele første historie, omvisningen, familiene og butikken er sett gjennom på Mac.
**Ikke testet:** ingen telefon har kjørt dette. Hakking, varme og hvordan fingeren treffer må prøves der. Automatisk skarphet er aldri utløst. Ingen vet ennå om det er morsommere. Polsk tekst er ikke lest av en som har polsk som morsmål. På kartet kan et dyr fortsatt streife en person i et øyeblikk, høyst 19 cm i siste måling.

# Historikk • Paw Rescue • 23.12.2026, økt 7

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
- Varsler: ingen har sett et komme på en telefon ennå. Android-delen er bare kompilert.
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
