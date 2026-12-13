# Hearth TV: boundaries

Hearth TV (`com.thesiegs.hearth`, this repo) is the Google TV launcher and the TV side of Hearth. This page says, in one
place, what it owns, what it offers other apps and devices, what it uses from others, and what it must leave alone.
Each line links to the page with the detail. The household-wide index is shepherd/BOUNDARIES.md; where the two
disagree about something Hearth TV owns, this page wins.

## Owns

- The TV's own rules for each kids profile while the TV isn't paired with Hearth's Home Assistant integration (once
  paired, Home Assistant's rules win outright): daily time, bedtime, YouTube minutes, blocked apps
  ([home-assistant.md](../home-assistant.md#hearth-integration), [user-guide.md](../user-guide.md)).
- Kids profiles on the TV, the lock that holds them, and the Parent PIN (kept on the TV and shared only with the household's other TVs).
- TV-to-TV sync of a household's TVs ([household-sync.md](../household-sync.md)).
- The profile provider's contract ([provider-contract.md](../provider-contract.md)) and the remote API's
  contract ([tv-remote-api.md](../tv-remote-api.md)).

## Exposes

| What | Who uses it | Detail |
| --- | --- | --- |
| Content provider `com.thesiegs.hearth.profile`, contract **10**: `/active`, `/wallpaper`, calls `verify_parent_pin`, `report_playing`, `report_started`, `report_kid_blocks`. Answers only `com.thesiegs.hearthtube` signed with Hearth TV's release certificate | HearthTube | [provider-contract.md](../provider-contract.md), [wallpaper-sync.md](../wallpaper-sync.md) |
| Intent `com.thesiegs.hearth.action.TIME_UP` (bring up Hearth TV's time's up card) | HearthTube | [provider-contract.md](../provider-contract.md#asking-for-hearth-tvs-times-up-card-an-intent) |
| Pop-ups on port **7676** ("Notifications for Android TV / Fire TV" protocol), home network only | Home Assistant automations; Hearth (server) | [home-assistant.md](../home-assistant.md#notifications) |
| Remote API, versions 1 and 2 (v2's first part built): session port **7677** (mDNS `_hearth-tv._tcp`), pairing port **7678** | Phones on the home network (Glint) | [tv-remote-api.md](../tv-remote-api.md); wire cases `android/app/src/test/resources/contract_fixtures/remote-wire-cases.json` |
| TV-to-TV sync, mDNS `_hearth-sync._tcp` | Other Hearth TVs in the household | [household-sync.md](../household-sync.md) |
| ESPHome Bluetooth proxy, port **6053** (off by default) | Home Assistant's ESPHome integration | [home-assistant.md](../home-assistant.md#share-bluetooth-with-home-assistant) |
| TTS engine "Hearth voice" (`android.intent.action.TTS_SERVICE`), passing speech on to Google's voice | Android on the TV | AndroidManifest.xml |
| The TV's side of the Hearth TV contract: pairing, the state it reports, the asks it sends | Hearth (server) | Hearth's [hearth-tv.md](https://github.com/theSiegs/Hearth/blob/master/docs/contracts/hearth-tv.md) |

Hearth TV shares a signing certificate with HearthTube; the provider and `/wallpaper` rely on it.

## Consumes

| What | Owner | Detail |
| --- | --- | --- |
| Hearth's device API, **contract 3** (`HaIntegration.CONTRACT`), and the Hearth TV state document | Hearth | Hearth's [hearth-tv.md](https://github.com/theSiegs/Hearth/blob/master/docs/contracts/hearth-tv.md) and [device-api.md](https://github.com/theSiegs/Hearth/blob/master/docs/contracts/device-api.md) |
| Home Assistant core REST and WebSocket APIs with the dashboard panel's long-lived token, outside Hearth's contract (Hearth gap 18) | Home Assistant | [ha-core.md](ha-core.md) |
| Intent `com.thesiegs.hearthtube.action.OPEN_SETTINGS`, ACTION_VIEW YouTube watch links aimed at HearthTube, HearthTube's media session (title and channel) | HearthTube | HearthTube's docs/contracts/BOUNDARIES.md |
| Glint's kid-time vectors (what a kid's time left reads as), copied with a sha256 pin and run against Hearth TV's today's line | Glint | `test/contract_fixtures/kid-time/SOURCE.md` |
| GitHub release feeds of Hearth TV and HearthTube (stable and latest), for updates | Hearth TV, HearthTube | `lib/providers/github_releases.dart` |
| Kid detection **rule 1**: on a TV Hearth TV is the authority, and its provider's `kids_profile` is the answer HearthTube follows. Hearth TV decides from the profile user's Family Link supervision, falling back to Google TV's suspended apps only when supervision can't be read | Glint | Glint's [kid-detection.md](https://github.com/theSiegs/Glint/blob/main/docs/contracts/kid-detection.md), `ProfileUsers.isKids` |

## Must not

- Change the Hearth TV contract without changing, in the same change, Hearth's hearth-tv.md, both of Hearth's tests
  that guard it (hearth-tv.md names them and what each guards), this repo's `TvStateDocumentFixtureTest` and both
  copies of `contract_fixtures/tv_state_document.json`.
- Change a provider column's or call's meaning without bumping the provider contract and adding its history line;
  never reuse a column for another meaning.
- Let anyone but HearthTube with the shared release certificate read the provider's row or `/wallpaper`.
- Send the Parent PIN anywhere but the household's own TVs ([household-sync.md](../household-sync.md)); callers of `verify_parent_pin` learn only whether it matched.
- Change Home Assistant's configuration. Hearth TV only calls services, reads states and listens for events with
  the panel token (and mints a token for another TV of the same household with it, [ha-core.md](ha-core.md)).
- Decide person rules while paired: Hearth (Home Assistant) decides; Hearth TV only enforces and fills gaps while
  Home Assistant is away, as the contract says.
- Call Family Link, Family Safety or Nintendo services.

## Versions

- Android: minSdk 28 (Android TV 9+), targetSdk 35, compileSdk 36.
- Provider contract 10. Remote API 2 (first part; version 1 phones still work). Hearth device API contract 3.
- Home Assistant: no minimum of its own (Hearth TV is not a Home Assistant integration); it needs a Hearth
  integration that speaks contract 3.
