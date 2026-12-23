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

## Testserveren på nett

- Adresse: https://paw-rescue-sandbox.onrender.com. Render, gratis, Frankfurt. Database hos Neon. Nøklene ligger i `.env.sandbox` på denne Mac-en og i Render, aldri i git. Render har laget sin egen OFFICE_KEY, som må hentes der for `tools/insight.mjs`.
- Ny versjon: endre her, kjør `bash tools/server-repo.sh`, og send `.local/server-repo` til det private lageret paw-rescue-server. Trykk så *Manual Deploy* i Render. Automatisk oppdatering er slått av, men Render legger ut ny versjon selv når `render.yaml` er endret.
- Kontroll: `SERVER=https://paw-rescue-sandbox.onrender.com node tools/sandbox-check.mjs`. Testspilleren slettes etterpå.
- Annonser: porten i `tools/ad-gate.mjs` tar imot Googles melding på `/ads/seen` og sender alt annet videre til Nakama. En avvist melding står i loggen som `ad message refused:` med årsaken. `ADMOB_UNITS` er de to annonseenhetene serveren godtar.
- Nye vilkår: når datoen i `server/legal.ts` endres, slutter eldre app-bygg å virke. Legg ut nettsiden, serveren og begge appene samtidig.
- Gratistimene i Render deles med de andre gratistjenestene på samme konto.
- Før andre enn eieren svarer ja til telling, må `node tools/insight.mjs tidy` kjøres hver natt mot denne serveren. Personvernerklæringen lover det.
