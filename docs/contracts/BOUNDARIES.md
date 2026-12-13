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
- The shelf's per-profile `shelf_order`: a list of tile-kind ids (`all_apps`, `my_time`, later `media`, `lights`,
  `dash:<heading>`), never entity ids. Ids it doesn't know are skipped and kinds it doesn't list follow in the default
  order. It travels with the profile's layout and household sync like every other setting.
- The profile provider's contract ([provider-contract.md](../provider-contract.md)) and the remote API's
  contract ([tv-remote-api.md](../tv-remote-api.md)).

## Exposes

| What | Who uses it | Detail |
| --- | --- | --- |
| Content provider `com.thesiegs.hearth.profile`, contract **10**: `/active`, `/wallpaper`, calls `verify_parent_pin`, `report_playing`, `report_started`, `report_kid_blocks`. Answers only `com.thesiegs.hearthtube` signed with Hearth TV's release certificate | HearthTube | [provider-contract.md](../provider-contract.md), [wallpaper-sync.md](../wallpaper-sync.md) |
| Intent `com.thesiegs.hearth.action.TIME_UP` (bring up Hearth TV's time's up card) | HearthTube | [provider-contract.md](../provider-contract.md#asking-for-hearth-tvs-times-up-card-an-intent) |
| Pop-ups on port **7676** ("Notifications for Android TV / Fire TV" protocol), home network only | Home Assistant automations; Hearth (server) | [home-assistant.md](../home-assistant.md#notifications) |
| Remote API, version 1: session port **7677** (mDNS `_hearth-tv._tcp`), pairing port **7678** | Phones on the home network (Glint) | [tv-remote-api.md](../tv-remote-api.md) |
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
| GitHub release feeds of Hearth TV and HearthTube (stable and latest), for updates | Hearth TV, HearthTube | `lib/providers/github_releases.dart` |
| Kid detection **rule 1**: on a TV Hearth TV is the authority, and its provider's `kids_profile` is the answer HearthTube follows. Hearth TV decides from the profile user's Family Link supervision, falling back to Google TV's suspended apps only when supervision can't be read | Glint | Glint's [kid-detection.md](https://github.com/theSiegs/Glint/blob/main/docs/contracts/kid-detection.md), `ProfileUsers.isKids` |

### What the shelf below the dock consumes

The shelf (design v2, `lib/widgets/shelf/`) reads these. When a provider isn't installed or is unavailable it steps
down quietly and comes back by itself (shepherd standards: integration availability). Rows marked *later* are for
shelf stages not built yet; today the shelf holds all apps, a kid's my time, and the room and house tiles
(media, lights, climate, routines, doors, family).

| Provider | What the shelf consumes | Not installed | Unavailable |
| --- | --- | --- | --- |
| Home Assistant | the panel's address and token; non-admin registry lists (`config/area_registry/list`, `config/device_registry/list`, `config/entity_registry/list_for_display`) and `subscribe_entities` over WebSocket to draw; every action through Java's `shelfCall` (ShelfGate) over REST; Java reads the same registry lists itself for a kid's room check | all apps (+ my time for a kid) only | HA tiles greyed; no actions |
| Hearth | the kid's time and holds (the time pill's source); `hearth.kid_may_control` (Hearth's kid-controls contract), asked on attach, again after `hearth_kid_controls_changed` (subscribed while the shelf is in use), and for each kid press (the shelf, the remote's mapped buttons, notices' buttons); the state document's `people` map and `bluetooth_proxy.area` | no my time; kids get no controls; no room tiles | my time greyed with no value, or gone; kids read-only (any failure, `ready: false` or more than 5 s) |
| Pigeon | `sensor.<person>_waiting` (count; `messages`: from, verb, status, never words), for the profile's own person | no messages tile | messages greyed, no count |
| Docket | `docket.lists` (lists/2) through Java, which passes on only lists whose `owners` name the profile's person; each list's `todo` entity for its open count. Read only (no check-off yet) | no lists tile | lists greyed, no value |
| HA core calendars | `calendar.*` labelled `owner_<person>` (own label, else its device's, per the owner-labels standard); the next event from the entity's attributes | no calendar tile | calendar greyed |
| Mantel | *later:* `sensor.household_timers_<area>`, ember switches | no embers tile | embers greyed |
| Whereabouts | *later:* `sensor.<person>_whereabouts` | Home Assistant's `person.*` home/away | that face greyed |
| Glint | `glint-tokens.json` and the fonts, copied in at build time (`assets/glint/SOURCE.md` pins them) | — | — |
| Music Assistant | *later:* its `media_player` entities | other players only | its players leave the stack |
| House news (HA core) | *later:* device-class sensors, weather alerts | no tile | the sensor drops out; the tile greys when none |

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
- Provider contract 10. Remote API 1. Hearth device API contract 3.
- Home Assistant: no minimum of its own (Hearth TV is not a Home Assistant integration); it needs a Hearth
  integration that speaks contract 3.
