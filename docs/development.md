# Development

> **Draft.** Hearth TV is in early development and this document is a draft: features, settings and
> setup steps may change or be incomplete.

Hearth TV is a Flutter app (Dart, in `lib/`) with a native Android layer (Java, in `android/app/src/main/java/com/thesiegs/hearth/`)
that does everything Flutter can't: the accessibility services, Google TV profile tracking, Home Assistant servers,
installs, and the Watch Next provider.

## Requirements

- Flutter **3.50.3** (pinned in `pubspec.yaml`)
- JDK 21 and the Android SDK (compile SDK 36, target SDK 35) with the NDK Flutter asks for (it installs it on the first build)
- A Google TV device or emulator. Profile features need Google TV; the Google TV emulator images work for most of it
  (see [Testing profiles](#testing-profiles)).

## Build and test

```sh
flutter pub get
dart run build_runner build                                         # mocks and Drift code
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
flutter analyze --no-fatal-infos                                    # as CI runs it
flutter test
node test/js/phone_seal_test.js                                     # the phone pages' encryption
node --test test/js/hearth_panel_test.mjs                           # Hearth's page in Home Assistant
cd android && ./gradlew :app:testDebugUnitTest                      # the Java side's unit tests
```

SQLite comes with the `sqlite3` package: its build hook downloads a prebuilt, checksummed library for the app and for
`flutter test` on the computer, so there's nothing to install (the first build needs network access to GitHub).

```sh
flutter build apk --debug          # installs as com.thesiegs.hearth.debug, next to a release build
flutter build apk --release        # signed with KEYSTORE_FILE, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD
                                   # (or storeFile, storePassword, keyAlias, keyPassword in android/local.properties);
                                   # unsigned without them
```

A debug build is a separate app (`com.thesiegs.hearth.debug`), so it can sit next to the real one. To test Hearth TV as
the TV's launcher, install a release build.

Search artwork and where-to-watch details come from TMDB. Builds without a key work, with search finding titles
through Wikidata only (no artwork or availability); to include one, pass
`--dart-define=TMDB_API_KEY=<key>`. Never commit the key.

**Install on a Google TV** with `adb install -r --user 0 <apk>`, then turn the services back on (Set up Hearth TV
shows what's off). Reinstalling or force-stopping Hearth TV switches its accessibility services off.

## Project layout

| Path | What |
|---|---|
| `lib/main.dart`, `lib/flauncher_app.dart` | Start-up and providers |
| `lib/providers/` | State and services: apps, settings, wallpaper, Watch Next, profiles, search, updates, Home Assistant |
| `lib/widgets/` | Home screen, cards, dock, panels; `settings/` holds every settings page |
| `lib/flauncher_channel.dart` | The method channel to the Android side |
| `lib/l10n/` | Strings (English only: `app_en.arb`) |
| `android/.../LauncherAccessibilityService.java` | Home Button Fix, profile tracking, screen time, remote remaps, idle sleep |
| `android/.../ProfilePairing*.java`, `PinRecipe*.java`, `DataPinRecipe.java` | Profile Pairing and PIN entry for streaming apps (recipes: `android/app/src/main/assets/pin-recipes.json`) |
| `android/.../Ha*.java` | Home Assistant: pairing and status with the Hearth integration, the notifications server, the panel, phone setup |
| `android/.../ProfileUsers.java`, `GoogleTvAccount.java`, `AppWatchers.java`, `Agent*.java`, `KidsProfiles.java`, `ProfileAppAccess.java` | Google TV profiles: kids' as Android users, adults' as accounts in the owner's user (whose is on, from Google TV's home); whose Continue Watching entry is; Hearth TV on the kids profiles |
| `android/.../ProfileProvider.java` | The provider HearthTube reads ([contract](provider-contract.md)) |
| `android/.../Household*.java` | Household sync: TV keys, the member list, exchanges, joining, notices ([design](household-sync.md)) |
| `drift_schemas/` | Database schema history, for migration tests |
| `tool/` | Developer tools (below) |

The Dart package is still called `flauncher`, after the project Hearth TV descends from.

## Strings

Hearth TV is English only. Add every new string to `lib/l10n/app_en.arb` with a description (Android-side strings live in
`android/app/src/main/res/values/strings*.xml`). There are no other locales to keep in step.

## Testing profiles

`tool/profilesim/` makes adult and kids Google TV profiles on an emulator without Google accounts, so profile
switches, bedtime and Hearth TV in other profiles can be tested without a real family's TV:

```powershell
.\tool\profilesim\build.ps1                                 # builds the test supervisor app
.\tool\profilesim\profiles.ps1 -Serial emulator-5554 add Kid -Kids
.\tool\profilesim\profiles.ps1 -Serial emulator-5554 switch 10
.\tool\profilesim\profiles.ps1 -Serial emulator-5554 bedtime 10 on
```

Other tools: `tool/generate_icons.py` (app icon and TV banner).

## A copy stuck on a kids profile

Hearth TV and HearthTube on a kids profile carry Android's per-user "block uninstall" flag, so Google TV's launcher
can't remove them at a profile start. Only Hearth TV in the owner's user sets and lifts the flag, over its own adb;
Hearth TV's Remove (Settings > Family > Kids profiles, and the step before Settings > System > Uninstall Hearth TV) lifts it first. The copies hold no adb key
(Hearth TV up to 2026.10.60 shared its key with them so a copy could clean itself up; newer versions tell a copy that
still has it to delete it). So if Hearth TV is uninstalled from the owner's user some other way, the kids' copies stay
and can't be removed from the kids profile. To release them, any one of:

- Install Hearth TV again (same signing key) and use Settings > Family > Kids profiles > Remove Hearth TV from kids profiles.
- With adb to the TV, for each user `N` and package (`com.thesiegs.hearth`, `com.thesiegs.hearthtube`), run the flag
  helper from Hearth TV's APK with `false`, then uninstall:
  `CLASSPATH=$(pm path com.thesiegs.hearth | sed s/package://) app_process /system/bin
  com.thesiegs.hearth.KidsBlockUninstallMain <package> N false` and `pm uninstall --user N <package>`. This needs
  Hearth TV's APK still installed for some user; two arguments instead of three only read the flag.
- Delete the profile in Google TV's settings (its apps and data go with it).

Once a day, on the first profile switch of the day (or when Hearth TV starts), Hearth TV re-checks the copies on every kids
profile that isn't running, if a parent has set Hearth TV up on them and the TV trusts Hearth TV's adb key: it sets the flag
again where it went missing and grants Hearth TV its Watch Next and calendar access there.

## Releasing

1. Bump `version:` in `pubspec.yaml`: a date-style name and a higher build number (`2026.10.20+8120`). The build
   number only ever rises (the updater offers a release only when it is higher than the installed one). Hearth TV's
   version is its own: the Home Assistant integration lives in [Hearth](https://github.com/theSiegs/Hearth) and keeps
   its own version in `custom_components/hearth/manifest.json`.
2. Add release notes in `fastlane/metadata/android/en-US/changelogs/<build number>.txt`, and update
   [CHANGELOG.md](../CHANGELOG.md).
3. Commit, tag `v<name>` (annotated), and push the branch and tag.

`.github/workflows/release.yml` builds and signs the APKs (`Hearth-universal`, `-arm64-v8a`, `-armeabi-v7a`) and
publishes the GitHub release that the in-app updater reads. It needs the repository secrets `KEYSTORE_BASE64`,
`KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD` and `TMDB_API_KEY`. For now every release is published as a
pre-release, since Hearth TV is in early development (the workflow's `PRERELEASE`). The build is told which it is
(`--dart-define=HEARTH_PRERELEASE`), and the in-app **Include pre-releases** switch, for Hearth TV and HearthTube alike,
starts on in a pre-release and off in a release, and is set again when the installed kind changes. Once Hearth TV
leaves early development, `PRERELEASE` can go back to "tags with a `-`". Every release must be signed with the same key, or installed copies can't update.

`.github/workflows/ci.yml` analyzes, runs the Flutter, Java and phone-page tests and builds a debug APK on every
push and pull request. CodeQL scans every push too.

**Turning a streaming app version's PIN entry off for everyone:** list it in `pin-entry/disabled.json` on `master`
(see `pin-entry/README.md`). Installed copies read it at most every 12 hours while a PIN is saved.

**Fixing a streaming app's PIN recipe without a release:** raise the recipe's `version` in `pin-entry/recipes.json`
on `master` (see [PIN recipes](pin-recipes.md)); installed copies read it on the same schedule. PIN typing must be
tried on a TV before a recipe change goes to `master`.

## Conventions

- Commit messages: `type(area): what changed, in plain words` (`fix(dock): moving an app inside the dock doesn't
  scroll the page`).
- Comments say why, not what. Keep the style of the file you're in.
- Never commit personal data: no real names, addresses, IPs or device names in code, tests, docs or commit messages.
  Use neutral examples ("Alex", "Sam", `192.0.2.10`).
