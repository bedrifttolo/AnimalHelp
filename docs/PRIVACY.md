# What the game stores, and what it counts

A plain description of what the code does today, for the owner and for whoever checks the law side. It is not legal advice and not the text players will read in the shops. A lawyer must check it before launch, above all because children may play.

## Needed to play

| What | Where | Until |
|---|---|---|
| The shelter: animals, buildings, coins, tasks, how far the player has come | our game server | the player deletes the account |
| A random number that is the device's key to the shelter, or the number Apple or Google gives | our game server and the device | the account is deleted |
| Player name, flag and character, only if the player makes them | our game server, seen by friends. Seen by everybody only after a yes, see the leaderboards | the account is deleted |
| Four numbers for the leaderboards: level, good heart, coins earned, homes found | our game server, seen by everybody without a name | the account is deleted |
| Friends, blocked players, hearts and gifts | our game server | the account is deleted |
| Payments: a scrambled receipt number, the pack, the time and the account | our game server | kept for the accounts |
| Reports about a player: reason, the name at the time, date. Not who reported; that is only a scrambled number | with the player it is about | the owner closes it, or that account is deleted |

## Counting: only after a yes

New players are asked once, "May we count a little?". *No* and *Yes* are the same size and color. Closing the question is not a yes. Nothing is written down on the device or sent before a yes. The answer can be changed at any time in Settings, "Help us improve", and a *no* deletes what was waiting on the device.

After a yes the game sends numbers such as "step 04 reached: 1" to our own server, which adds them to one total for the day. There is no name, account, device number, advertising number or address in what is stored. One player cannot be picked out, so a single player's counts cannot be found or deleted afterwards either.

| Counted | Example |
|---|---|
| Steps in the guided start and the first twelve goals, with playing time so far | `step:04_fill`, `time:04_fill` |
| At which step the game was put away in the first ten minutes | `left:06_kit_play` |
| How many are still playing after 2, 5, 10, 20 and 30 minutes | `play:minute_10` |
| How many come back after 1, 3, 7 and 30 days | `back:day_07` |
| Which windows are opened, and whether the picture runs smoothly | `open:shop`, `slow:under_25` |
| Errors and crashes: the error text, the step, the version, and whether it is iOS or Android | "Closed without warning" |

The player name, email addresses, long numbers and folder names are taken out of error texts, on the device and again on the server. The server uses the account in memory for one hour to stop misuse; it is not written down.

Totals older than a year and errors older than three months are deleted with `node tools/insight.mjs tidy`. **On a real server this must run by itself every night.** That is not set up, because there is no real server yet.

## Leaderboards and visits: a name only after a yes

Every player has a place on the lists, shown to others as "An animal friend" with a level and a number. The game asks once whether others may see the player name, the character and the flag, and visit the island. *No* and *Yes* are the same size and color. Without a yes nobody but friends can see who it is or visit. The answer can be changed at any time under the lists, and a *no* takes the name away at once.

- Others never see what is in the storehouse, how many coins somebody has, or when they play.
- There is no chat, and no way to write to somebody from the lists. A player can ask to become friends, and can block or report a name.
- Only the server writes the numbers, from the saved shelter.
- The places on the lists are deleted with the account.

**The privacy notice inside the app and on the web page must say this before the leaderboards reach any player.** The published notice was written before they existed.

## Notes from the phone: only after a yes

The game asks once whether it may tell the player when something is ready. The notes are planned and kept on the phone. Nothing about them is sent to our server, Apple or Google, and no address for the phone is stored. Turning them off in Settings removes what was planned.

## Ads: only when the player taps a film

Nothing is fetched from Google's ad service before the player taps "Watch ad" in the diamond shop. Children play this and nobody is asked for an age, so Google is told to treat every player as a child. The ads are rated for everyone and are not based on who the player is.

- The app does not use the phone's advertising number, on Android or iPhone.
- Google still gets the internet address, information about the device and how the ad was shown.
- Google also gets the player's random account number and a one-time ticket, so it can tell our server that the film was seen. It does not get the name or email address.
- Our server keeps how many films are seen in this round, when the last rounds were paid, and open tickets. It is deleted with the account.

## Why it asks first

Since 1 January 2025 the Norwegian Electronic Communications Act (ekomloven § 3-15) asks for a real consent, of the same quality as in the GDPR, before something that is not needed is stored on or read from a device. That is how we read [this overview](https://cookieinformation.com/blog/norwegian-cookie-guidelines-explained/), which is written by a company that sells consent tools, not by the authorities. Check it with Nkom's and Datatilsynet's own pages.

## To be decided before launch

- Which countries, and the age for consent there. The question asks children to fetch a grown-up, but it does not check.
- The web server in front of the game will see internet addresses. Decide how long its logs are kept.
- The text players read in the shops, and the forms in App Store Connect and Play Console. They must match this page.
