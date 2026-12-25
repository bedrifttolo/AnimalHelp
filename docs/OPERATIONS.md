# Lokal drift og feilsøking

Prosjektet kjøres med én Nakama-instans på 127.0.0.1:7350 og en isolert PostgreSQL-tjeneste uten publisert port. Compose-prosjektet heter potehavn. Bruk kun syntetiske kontoer. Ikke del porten over lokalnett eller tunnel. Oppgi aldri passord, token, spiller-ID, kvitteringer eller rå logger med slike verdier i feilrapporter.

## Start og stans

- Start Docker Desktop og kjør `make dev`. API-et kan kontrolleres med `curl -f http://127.0.0.1:7350/healthcheck`.
- Se status med `docker compose -f infra/compose.yaml ps`. Kjør `make server` etter endring av TypeScript. Dette restarter kun spillserveren. Bruk `docker compose -f infra/compose.yaml stop` ved avslutning. Behold datavolumet.
- Ved frakobling forsøker klienten samme kommando med samme ID ved neste tilkobling. Ved konflikt brukes siste lagrede revisjon. Uten tilkoblet Google eller Apple er det ingen kontogjenoppretting. Ingen ekte betalinger.
- `bash tools/restore-test.sh` strømmer en pg_dump til en ny midlertidig database, sammenligner brukernøkkel, saldoer, XP og revisjoner og sletter bare denne midlertidige databasen. Kjør uten samtidige skriv. Resultatet i restore.txt er en lokal test i samme klynge.
- Før produksjon må ansvarlig etablere kryptert backup med separat nøkkelforvaltning og verifisere gjenoppretting i et isolert miljø. Ta øyeblikksbilde før migrering, test både ny og forrige versjon mot kopien. Stopp skriving ved avvik og gå tilbake til siste kompatible versjon. Bekreft siste kvittering og avstem hovedbok før åpning. Produksjon, alarmgrenser, vaktordning og kontaktpunkt er ikke etablert.

## Dataminimering under utvikling

| Data | Hvorfor | Lagring nå | Før test med andre |
|---|---|---|---|
| Tilfeldig enhetskode | Gjenåpne samme økt | Lokal profil og testserver til manuell sletting | Keychain og Keystore, sikker kobling og sletting |
| Spilldata, hovedbok og relasjoner | Konfliktkontroll | Lokalt volum til manuell sletting | Fastsett frister og rettigheter |
| Kallenavn og øvingsbilde | Personlig visning | Kun appens område | Eksport og sletting i app |
| Brukernavn, flagg, figur, venner og gaver | Venner finner og besøker hverandre | Testserver, slettes med kontoen. Andre ser bare feltene i DECISIONS 48 | Fastsett frister og rapportering |
| Kjøp | Samme betaling leveres én gang | Kvitteringens hash, vare, tid og spiller-ID i `receipts`. Bare testkjøp til nå | Ansvarlig fastsetter dokumentasjonskrav |
| Analyse | Ingen innsamling | Ingen | Avklar målgruppe, samtykke og formål |

Ikke aktiver identifiserende logging. Kontoen kan slettes i spillet. Kobling til Google og Apple og kjøp er bygget, men ikke prøvd med ekte nøkler, se LAUNCH. Serveren godtar MODE=local og MODE=sandbox. Produksjonsmiljø er ikke bygget.

## Plass på Mac-en

Ryddet 23.12.2026, for å få plass til ny macOS og Xcode. Alt under kan lages eller hentes på nytt:

- Gamle bygg: `.local/xcode*`, `builds/ios`, `builds/phone`, `builds/android/build` og `assets`, `PawHarbor.apk`, og de nedlastede Godot-pakkene. `make export-android`, `make export-ios`, `tools/phone.sh`, `tools/play.sh` og `tools/testflight.sh` lager dem igjen.
- De to simulatorene «Paw Harbor QA» og «Paw Harbor iPad QA». Lag nye med `xcrun simctl create` før `tools/turn.sh` eller `tools/mobile-qa.sh` kjøres.
- Gradles nedlastinger. Neste Android-bygg henter dem på nytt og tar derfor lengre tid.

Arkivet av siste iPhone-bygg og Android-pakken ligger fortsatt i `builds/testflight` og `builds/play`.

Ryddet 24.12.2026: kildekoden til Godot med det som var kompilert av den (`.local/godot-4.5.1-stable` og `source.tgz`, 1,1 GB). Den brukes bare til simulatoren. `bash tools/arm-sim.sh` henter og kompilerer den på nytt, og det tar lang tid.

Det meste av plassen ellers er andre prosjekters simulatorer og Docker-bilder, og macOS: en ferdig nedlastet oppdatering og rundt 10 GB vekslefil. Begge deler blir mindre etter omstart og oppdatering.

## Testserveren på nett

- Adresse: https://paw-rescue-sandbox.onrender.com. Render, gratis, Frankfurt. Database hos Neon. Nøklene ligger i `.env.sandbox` på denne Mac-en og i Render, aldri i git. Render har laget sin egen OFFICE_KEY. Den ble hentet 24.12.2026 og ligger nå i `.env.sandbox`, så `tools/insight.mjs` og `tools/tolo.mjs` virker mot nettet.
- Ny versjon: endre her, kjør `bash tools/server-repo.sh`, og send `.local/server-repo` til det private lageret paw-rescue-server. Trykk så *Manual Deploy* i Render. Automatisk oppdatering er slått av, men Render legger ut ny versjon selv når `render.yaml` er endret.
- Rekkefølge: serveren først, så appen. Appen sier hvilket nummer den har (`KNOWS` i client/services/session.gd), og serveren gir eldre apper bare det de kan. Topplistene lages av serveren selv ved oppstart og fylles når hver spiller åpner spillet.
- Kontroll: `SERVER=https://paw-rescue-sandbox.onrender.com node tools/sandbox-check.mjs`. Testspilleren slettes etterpå.
- Annonser: porten i `tools/ad-gate.mjs` tar imot Googles melding på `/ads/seen` og sender alt annet videre til Nakama. En avvist melding står i loggen som `ad message refused:` med årsaken. `ADMOB_UNITS` er de to annonseenhetene serveren godtar.
- Nye vilkår: når datoen i `server/legal.ts` endres, slutter eldre app-bygg å virke. Legg ut nettsiden, serveren og begge appene samtidig.
- Gratistimene i Render deles med de andre gratistjenestene på samme konto.
- Før andre enn eieren svarer ja til telling, må `node tools/insight.mjs tidy` kjøres hver natt mot denne serveren. Personvernerklæringen lover det.

## Nytt bygg til testerne

1. Skriv hva som er nytt i `content/whats-new.json`, på norsk og engelsk.
2. `bash tools/testflight.sh build`, så `bash tools/testflight.sh upload external`. Uten ordet `external` kan bare teamet få bygget, og det kan ikke endres etterpå.
3. Vent til bygget er ferdig behandlet hos Apple, vanligvis noen minutter.
4. `bash tools/share.sh <byggnummer>` legger det i External testers og sender det til Apples testkontroll. Det skjer i et eget Safari-vindu der eieren er logget inn, og uten nøkler. Med `look` bak nummeret sier det bare om gruppen har bygget.

Endres nettsiden til Apple, stopper verktøyet og skriver hvor. Da gjøres det samme for hånd: TestFlight, bygget, Add Group, External testers, Next, teksten på begge språk, Submit for Review.

## Tolo (Owner), det åpne dyresenteret

- `node tools/tolo.mjs plan` tegner det som tekst og prøver alle årstider og høytider mot reglene. `preview` skriver det en besøkende får, til `.local/tolo`.
- `node tools/tolo.mjs create` lager kontoen én gang og åpner døren. Passordet lages der og legges i `.env.tolo`. Er kontoen der fra før, endres ingenting.
- `node tools/tolo.mjs replace` setter senteret tilbake til planen i `tools/tolo-plan.mjs`. **Alt som er endret for hånd i spillet, går tapt.** Venner, gaver og kjøp blir med videre.
- På nett: samme kommandoer med `SERVER=https://paw-rescue-sandbox.onrender.com OFFICE_KEY="$(sed -n 's/^OFFICE_KEY=//p' .env.sandbox)"`. Laget der 24.12.2026. Passordet blir det samme begge steder.
- Pynten skifter av seg selv når den første besøkende kommer i en ny årstid eller høytid. Hva som settes ut når, står i `scenes` i `tools/tolo-plan.mjs`. En ny liste der må sendes med `replace`.
- Mistes `.env.tolo`, kan ingen logge inn mer. Legg passordet i en passordbok også.
