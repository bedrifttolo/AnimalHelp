# AnimalHelp

## Paw Rescue

Et Godot-spill på engelsk, norsk og polsk under utvikling. Møt Tiril ved en norsk fjord, prøv snuseleken, finn et hjem og åpne det første postkortet. Nye spillere starter på engelsk og kan velge **English**, **Norsk** eller **Polski** øverst til høyre på startskjermen. Dyrene har egne navn på hvert språk. English players meet **Tilly** and **Basil**. The language switch preserves progress and custom nicknames.

[Startskjermen](art/previews/start.jpg) · [Lekerommet](art/previews/playroom.jpg) · [Helse](art/previews/health.jpg) · [Godt hjerte](art/previews/good-heart.jpg) · [Hagene](art/previews/yards.jpg) · [Vestkysten](art/previews/west.png) · [Tidligere gjennomspilling](art/previews/PawHarbor.mp4) · [De ni øyene](art/previews/islands.png) · [De 68 dyrene](art/previews/roster68.png) · [Fremdrift](docs/STATUS.md) · [Akseptansetester](docs/ACCEPTANCE.md) · [Full oppgaveindeks](docs/TASKS.tsv) · [Drift](docs/OPERATIONS.md) · [Før lansering](docs/LAUNCH.md)

### Spill på denne Mac-en

Start Docker Desktop. Kjør fra prosjektroten.

```sh
make dev
```

Daria viser rundt den første gangen. Man velger et hus, en leke og et tre gratis, lager sin egen figur og velger et navn. Turen kan hoppes over. Trykk på et bed og dra frø over det, trykk igjen når det er modent. Trykk på fôrkjøkkenet for å lage mat, på tavla for å sende pakker og på et dyr for å se hva det ønsker seg. **Butikk** har bygg, verksteder, byggere, mat, leker, klær, ting, flagg, øyer og en egen hylle i høytidene. **Innred** flytter og snur alt. **Fløyta** kaller dyrene hjem. Trykk på ballgropa, bassenget eller hinderløypa for å fløyte på dem som skal leke der. **Godhet** øverst viser det gode hjertet og topplistene. Bildet av deg øverst åpner figuren din. Tannhjulet har lyd, bevegelse, språk og på telefon påminnelser.

Kjør to separate klienter uten å restarte serveren mellom dem.

```sh
make server
.local/Godot.app/Contents/MacOS/Godot --path client -- profile=Liv &
.local/Godot.app/Contents/MacOS/Godot --path client -- profile=Ben &
```

Velg **Venner** etter introduksjonen. Kopier egen kode til den andre klienten og inviter. Bruk oppdateringsknappen før godkjenning. Testkontoene opprettes ved første oppstart. Det brukes ingen produksjonskontoer.

### Ny utsjekk på macOS

Krever Node 22, npm, Bash, Make, Python 3, Docker Compose og nett. Kjør `make bootstrap`, `make test`, så `make dev`. Godot 4.5.1 og eksportmalene hentes til .local, med SHA-512-sjekk. Ingen endringer i systemets Godot-installasjon. Blender 5.2.2 er nødvendig for å regenerere modellene. I dette arbeidsområdet ligger eksporterte GLB-er og lyd klare.

| Kommando | Resultat |
|---|---|
| `make art` | Regenererer .blend, GLB og WAV fra egne skript. Kopier manuelle modellendringer før regenerering. |
| `bash tools/village-art.sh` | Lager modellene på øya og i rommene på nytt, fire Blender-prosesser samtidig. Navn som argument lager bare dem |
| `bash tools/figurines.sh` | De små figurene på statuer, kaker og pynt, laget av de ekte dyrene |
| `.local/Godot.app/Contents/MacOS/Godot --path client --resolution 1152x648 -s tests/clips.gd -- profile=film` | Tar opp hjelpefilmene på nytt fra spillet. Navn som argument tar bare dem: `feed bath` |
| `sh tools/pet-art.sh` og `sh tools/pet-icons.sh` | De 147 dyrene, og bilder av dem i alle farger og aldre. Navn etter det første lager bare dem |
| `blender -b -P tools/avatar/figure.py -- only` | Kroppen og ansiktene alle mennesker er laget av |
| `sh tools/avatar/all.sh cuts`, `wear` og `bits` | Frisyrer, klær og tilbehør, tre Blender-prosesser samtidig |
| `python3 tools/people.py` | Utseendet til beboerne, fra content/people.json |
| `sh tools/robe-icons.sh` og `sh tools/portraits.sh` | Bilder av alle klær og av beboerne |
| `python3 tools/life.py` | Mat, leker, klær, hendelser, byggere, hovedhus og høytider. Leser også tools/days.py og tools/health.py (utstyr, medisin og uhell) |
| `python3 tools/robe.py` | Farger og klær til egen figur |
| `node tools/flags.mjs <mappe>` | Flaggene fra pakken flag-icons |
| `sh tools/icons.sh` | Alle ikoner tegnet fra modellene |
| `python3 tools/goods.py` | Varer, verksteder, mål og merker til server og klient |
| `sh tools/look.sh english` | Bilder av alle vinduer i .local/look |
| `python3 tools/polish.py` | Polsk tekst fra content/polish.json til client/domain/polish.gd. `missing` viser tekster som mangler polsk. |
| `python3 tools/title_font.py` | Tittelskriften med polske bokstaver |
| `python3 tools/ground.py` | Kart, områder, ting og startoppsett. Skriver content/ground.json og datafilene til server og klient. Kjør `npx tsc` etterpå. |
| `make content-check` | Kontrollerer nivåer, språkpar, figurer, animasjonskanaler og brief |
| `make lint` | TypeScript og GDScript |
| `make test` | Starter testserveren på nytt. Domenetester, omstart, UI, klubb, besøk, samtidig oppgjør, belastning og frakobling. Oppretter syntetiske kontoer i lokal base. |
| `make simulate` | 10 000 simulerte kontoer i grunnscenarioet og 500 i hver av seks varianter, docs/economy.csv. To år med 48 kontoer i hver gruppe, docs/economy-years.csv |
| `make export-android` | Signert intern APK i builds/PawHarbor.apk og Android Studio-prosjekt i builds/android |
| `make export-ios` | Xcode-prosjekt i builds/ios/PawHarbor.xcodeproj og usignert enhetsbygg i .local/xcode/Build/Products/Debug-iphoneos |
| `bash tools/build-all.sh` | Alle mobilbygg. Eksport i tur og orden, Gradle og Xcode samtidig |
| `make simulator` | Bygger Godot for ARM64-simulator med uvx og SCons og kompilerer Xcode-prosjektet |
| `bash tools/run_sim.sh iPad-A16` | Oppretter lokal iPad-simulator, tar bilde og stanser den. Bruk iPhone-17-Pro for telefon. Forutsetter simulatorbygget, iOS 26.5 og server. Sett SAVE til en lokal testprofil for også å åpne tunet. |
| `bash tools/restore-test.sh` | Midlertidig gjenoppretting og avstemming. Kjør uten samtidige skriv. |
| `bash tools/reel.sh` | Gjennomspilling med ny lokal profil. Lager video med avkortet venting. Krever uv og kjørende server. |

### Mobilprosjekter

Xcode 26.5, Android Studio med SDK 36, Build Tools 35.0.0, JDK 21 gjennom SDKMAN og Gradle 8.11.1 er brukt. Kildene ligger i client og server. Prosjektene under builds er genererte og skrives over ved ny eksport. Første Xcode-eksport bruker offisiell enhetsmal. Bygg alltid med `make simulator` for Apple Silicon-simulator siden den offisielle 4.5.1-malen bare har Intel-simulatorbibliotek. Simulatorbygget bruker OpenGL ES og en egen skaleringsinnstilling. Ekte enheter er ikke målt.

Mac og iOS-simulator bruker 127.0.0.1. Android-emulator bruker 10.0.2.2. En fysisk telefon eller et nettbrett uten forbindelse til serveren kan bruke øvingsmodus. Full progresjon krever en nåbar server. Ingen produksjonsserver er satt opp. Ikke eksponer dette lokale testmiljøet. Innlogging med Google og Apple og kjøp av diamanter er bygd inn, men virker først når eieren har lagt inn egne nøkler. Se [LAUNCH](docs/LAUNCH.md). Ingen ekte kjøp er gjort, og ingenting er publisert.
