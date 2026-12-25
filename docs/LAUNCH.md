# Going live: what only the owner can do

The code for sign-in and diamond purchases is finished on the phone side and the server side. Since 23 December 2026 the private test server has real Apple and Google sign-in keys and Apple's purchase secret. Sections 2 and 3 are done for testing, and so are the Apple products in section 5 (Norway only). They have **not been tried on a phone yet**. Google Play is set up for internal testing, see section 4. The app is not released.

You sign in yourself every time. Never send a password. Keys marked **secret** go only into the server's environment, never into the game, this folder or a chat.

## 1. Accounts

| Account | Cost when this was written | Needed for |
|---|---|---|
| Apple Developer Program | 99 USD a year | iPhone and iPad, Sign in with Apple, purchases |
| Google Play Console | 25 USD once | Android phones and tablets, purchases |
| Google Cloud project | free for sign-in | Sign in with Google on both |
| Server for the game and its database | monthly, not chosen | playing online outside this computer |

Both shops also want a bank account and tax details before they allow purchases. They pay out to that account; the game never sees it.

## 2. Apple

1. In Certificates, Identifiers & Profiles: register the app `no.potehavn.harbor` with **Sign in with Apple** and **In-App Purchase**.
2. In `client/export_presets.cfg`, iOS preset, `entitlements/additional`: add `com.apple.developer.applesignin` with the value `Default`. It is left out now because a build without a developer account cannot be signed with it.
3. In `client/project.godot`, section `[potehavn]`: set `accounts/apple=true`.
4. In App Store Connect: create the app and the six products in section 5, type *consumable*.
5. In App Store Connect, App Information: make the *App-Specific Shared Secret* (**secret**). Server: `APPLE_IAP_SECRET`.

Diamonds must be sold through Apple's own purchase sheet. A player with a card in Apple Pay can pay with it there. A separate Apple Pay button for diamonds is not allowed.

## 3. Google sign-in

Google Cloud Console, APIs & Services, Credentials. Make three OAuth client IDs:

| Type | Give it | Put the ID in |
|---|---|---|
| Web | nothing | `accounts/google_web_client_id` |
| iOS | `no.potehavn.harbor` | `accounts/google_ios_client_id` |
| Android | `no.potehavn.harbor` and the SHA-1 of the signing key | nowhere, it only has to exist |

Server: `GOOGLE_CLIENT_IDS` = the web and iOS IDs separated by a comma. The server refuses sign-ins made for any other app.

## 4. Google Play purchases

Done on 23 December 2026 for internal testing: the app, the receipt key on the test server and the first Android build. `bash tools/play.sh build` and `upload` make and send the next build (`PLAY_STATUS=completed` sends it to the testers, without it Play keeps a draft).

- Two service accounts, both limited to Paw Rescue. `paw-receipts` can only read purchases and is on the server. `paw-publisher` can only handle drafts and test tracks, and its key stays on this Mac.
- `~/.paw-rescue` holds both keys and the upload key. **Keep a copy somewhere safe.** A lost upload key can be replaced through Google, but that takes days.
- Play wants prices before VAT. 15.20 becomes 19 NOK in the shop. The purchase option must be marked backwards compatible, or the game cannot see the product.
- Only accounts under *License testing* in Play Console buy for free. Any other tester pays real money.
- Trader status is declared for the whole developer account (23 December 2026), with the owner's confirmation of a sole proprietorship. Play also asks once per app, and that form is still open for Paw Rescue.
- The forms "contains ads" (yes) and "advertising ID" (no) are filled in and saved, but wait to be sent from Play's publishing overview.
- Before a public release Play also needs the store listing, age rating, data safety and target audience forms. Data safety must mention the ads.

## 5. Diamond packs

The same product IDs in both shops. The phone shows the price the shop gives.

| Product ID | Suggested price |
|---|---|
| `no.potehavn.gems80` (80 diamonds) | 19 NOK |
| `no.potehavn.gems250` (250 diamonds) | 55 NOK |
| `no.potehavn.gems700` (700 diamonds) | 139 NOK |
| `no.potehavn.gems1600` (1600 diamonds) | 279 NOK |
| `no.potehavn.gems4500` (4500 diamonds) | 699 NOK |
| `no.potehavn.gems10000` (10000 diamonds) | 1399 NOK |

## 6. A share for a real shelter

The game already sets aside 10 % of what is left of each payment after 25 % tax and the shops' cut of 30 %. `node tools/insight.mjs share` shows the sum month by month. It is an estimate: check it against the shops' own statements. Nothing is paid out by itself, and players see nothing yet.

1. Send [the letter](shelter/epost-dyrebeskyttelsen-bergen.md) with [the draft agreement](shelter/avtale-utkast.docx) attached. The suggestion is Dyrebeskyttelsen Bergen. Nothing has been sent.
2. Sign an agreement: the percentage, how often you pay, who may use whose name and pictures, who updates the animals, and what happens if you stop.
3. Ask a lawyer and an accountant about the rules for collecting for a good cause in each country, the tax, and what you may say. Read Apple's and Google's current rules too. The money must come from your own income after the sale: the game must not ask players for donations through diamonds. Apple's [review guidelines](https://developer.apple.com/app-store/review/guidelines/) (3.2.1 and 3.2.2) limit collecting money for good causes inside an app. We found no official answer on telling players that a share of the income goes to one, so ask App Review first.
4. Fill in `content/partner.json`, run `python3 tools/partner.py` and restart the server.
5. Every month, download the money reports from Apple and Google and run `node tools/shelter-share.mjs <reports>`. It counts only Paw Rescue and says what to pay. You make the bank payment yourself.
6. After each payout, write the total in `handed_over_nok`. That is the only sum players see.

## 7. Ads for diamonds

Three films give 2 diamonds, then a pause of four hours, at most three rounds in 24 hours. The numbers are in `server/ads.ts` (`adDeal`). The AdMob account, both apps, both ad units, and the reward address are ready. A European consent message exists too, but the app does not use it: Google does not ask children.

1. The payments profile in AdMob is complete (23 December 2026). Google is reviewing the account, which usually takes a day and at most about two weeks.
2. Link each app to its shop page in AdMob once it is public. Google reads `https://www.tolojensentech.no/app-ads.txt`, which is online, so the shop pages must name that website.
3. In the release build only, put the real units in the env file: `ADMOB_ANDROID_UNIT=ca-app-pub-3196952437949290/9531277481` and `ADMOB_IOS_UNIT=ca-app-pub-3196952437949290/6634660565`. Test builds must keep Google's practice units. Never watch your own real ads: Google can close the account.
4. Point the reward address on both units at the public server when there is one. Now it is the test server.
5. In App Store Connect: tell App Privacy about the ads, and say yes to the question about ads in the age rating.
6. The game is for all ages and asks nobody for an age, so every player gets ads for children (`mobile/android/Ads.java`, `mobile/ios/Ads.m`). [Play's rules for families](https://support.google.com/googleplay/android-developer/answer/9893335) apply. They say an app for children *and* older people must have a neutral question about age. We treat everybody as a child instead, and have found no rule that says this is enough. Ask Google or a lawyer before release. If a question is needed, it must not be a wall: every answer lets the player in.
   Apple does not allow ordinary ads in the Kids category or in apps meant mainly for children ([1.3 and 5.1.4](https://developer.apple.com/app-store/review/guidelines/)). Do not choose that category, and do not write "for kids" in the shop.
7. The 10 % for a shelter is counted from purchases, not from ads. Change the draft agreement if ads should count too.

## 8. Before anyone outside can play

Deadlines from the mails Apple and Google sent, read on 23 December 2026:

- **April 2027, Apple (ITMS-90725):** uploads must be built with Xcode 27 or later. Xcode 27.3 needs macOS 26.6 or later. On 23 December 2026 this Mac had macOS 26.5.1 and Xcode 26.5. Order: macOS 26.7.5, Xcode 27.3 from the App Store, its iOS 27 platform, then a new test build. Whether Godot 4.5.1 builds with Xcode 27 is not tested. Builds sent before then keep working in TestFlight for their 90 days.
- **15 February 2027, Google Play:** limits on memory use, and on code size for games with more than 50 MB of it. Paw Rescue has 17 MB of code, so that limit does not apply. Memory use has not been measured on an Android phone.
- **January 2027, Google Play:** age signals become mandatory for players in California and Brazil. The game is only planned for Norway now. Look at this again before opening more countries.

- The server only starts in local or sandbox mode (`server/game.ts`). The hosted test server uses sandbox mode, which refuses real purchases. This is on purpose. A public server needs its own passwords and keys, encrypted traffic (https), backups and a new address in the game.
- Check the download size in Play Console. The test file for Android is now 287 MB with everything unpacked. If the store counts it as too big, part of the pictures must go in a separate asset pack.
- Test each purchase and each sign-in with the shops' free test accounts first.
- Fill in the shops' forms: age rating, privacy, data deletion. Players can already delete their account inside the game, which both shops require.
- Children play this, and the game does not ask for an age. Ask a lawyer about privacy, ads and purchases for children in the countries you choose. [PRIVACY.md](PRIVACY.md) says exactly what is stored and counted.
- Give the real server its own secret `OFFICE_KEY` for the owner's tools. The online test server already has one, and it refuses to start without it. Only the server on this Mac uses Nakama's standard key. Run `node tools/insight.mjs tidy` every night.
- Read reports about players often: `node tools/insight.mjs reports`. The game promises that somebody looks at them.
- Refund notices: turn on App Store Server Notifications and Google's real-time notifications and point them at the server. The code is ready but has never received a real one.
- Have a vet read the care advice.
- Check that the name Paw Rescue is free to use.
