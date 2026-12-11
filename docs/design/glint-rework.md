# Hearth TV rework: how to use Glint (study)

Status: **study, for a decision**. No code changes. Written 2026-12-11 from HearthTV master (release 2026.12.06 plus
the toolchain update to Flutter 3.50.3, AGP 9.4.1, Kotlin 2.4.21) and Glint `main` at `d6ff3e511`, read only.

Why: the owner put Hearth TV on the list for a rework that makes use of Glint (owner, 2026-12-11). This page compares
three ways to do that, maps Hearth TV's features to Glint's, and recommends one with a staged plan.

## Where the two stand

| | Hearth TV | Glint |
| --- | --- | --- |
| What it is | The Google TV launcher, and Hearth's agent on the TV (`com.thesiegs.hearth`) | Phone, tablet and wall-panel front ends (`com.thesiegs.glint`, `.phone`, `.panel`) |
| UI | Flutter (Dart), about 43k lines in `lib/`, 136 test files | Jetpack Compose (Kotlin), touch-first. No TV or D-pad form factor |
| Platform side | Java, about 41k lines in 145 files, 102 test files: accessibility service, profiles as Android users, provider, Hearth client, household sync, remote API server | Kotlin modules, about 640k lines in the repo |
| Hearth (Home Assistant) client | Its own, in Java (`HaIntegration`, `HaAllowance`, `HaStatusReporter`, `HaLocks`). Several parts are **hardened** (docs/hardened-components.md) | `:hearth-client:core` (plain JVM Kotlin, about 4.6k lines) and `:hearth-client:android`: device API contract 3, state document, household summary, `KidTimeView` with shared cases |
| Shared already | `esphome-proxy` (vendored from Glint, copy and pin, see android/esphome-proxy/README.md) | The source of `esphome-proxy` |
| Build | Groovy Gradle, Flutter plugin loader, AGP 9.4.1, Kotlin 2.4.21, minSdk 28, target 35 | Kotlin DSL with a version catalog, AGP 9.4.1, Kotlin 2.4.21, minSdk 26, target 36, compile 37 |

The two already talk over contracts: Glint's `:tv-remote` is the phone end of Hearth TV's remote API (v1 and v2), and
both read Hearth's device API (contract 3). Glint's shared modules are internal to its repo: no published artifact, no
API stability promise, 0.x (hearth-client README). The glint session owns the Glint repo; Hearth TV must not edit it.

## Hearth TV's features and their Glint counterparts

| Hearth TV feature | Glint counterpart | Fit |
| --- | --- | --- |
| Home screen: rows, categories, apps grid, Continue Watching (Watch Next), dock, TV inputs | `:glint-start` (tiles, stacks, the app list), `:glint-tiles` | Concept only. Glint is touch and Compose; a TV home needs D-pad focus and leanback rules |
| The look: wallpaper (picked, Bing, gradients), frosted glass, cards | `:glint-look`, and `glint-look/tokens/glint-tokens.json` (language-neutral tokens, owned by Glint, checked by `GlintTokensTest`) | **Good, via the tokens file.** Flutter can read the JSON |
| Profiles follow Google TV's (kids as Android users, adults as accounts), Hearth TV as agent in kids' users | None | TV only |
| Kids' limits on the TV: held apps, time's up card, lock now, offline countdown | `KidTimeView`/`KidTimeAmounts` in `:hearth-client:core` (what time left reads as), Glint's kid-phone rules | Partial. Hearth TV's enforcement and offline logic are hardened, TV-specific, and stay |
| Kid detection | Glint's contract #5 (rule 1: one authority per device, safe direction wins), which names Hearth TV as an implementer | **Gap:** Hearth TV's docs don't say it follows rule 1. It uses Family Link supervision, and Home Assistant once paired |
| Pairing, status posts and the state document with Hearth | `:hearth-client:core` `HearthDeviceClient`, `HearthParse`, `HearthPostGate`; `:hearth-client:android` `HearthDeviceStore` | **Strong overlap.** The same contract twice, in Java and in Kotlin |
| Parent PIN (and household PIN sync across TVs) | `verify_pin` grants in hearth-client | Partial. TV-to-TV PIN sync is Hearth TV's own |
| TV-to-TV household sync (`_hearth-sync._tcp`) | None | TV only |
| Remote API server (7677/7678, `_hearth-tv._tcp`) | `:tv-remote` `HearthWire`, `HearthV2`, the phone end | The other end. The wire shapes could be shared as test cases |
| Pop-ups on 7676 | None | TV only |
| Home Assistant dashboard panel, remote buttons that run HA services | `:glint-tiles` `ha/HaModel.kt`, the wall panel (`:glint-panel`) | Partial. A shared HA model is possible; the UI isn't |
| Approve from a phone (`mobile_app_notification_action`) | Glint answers approvals (`hearth/approvals/answer`) | The other end |
| Streaming app PINs and Profile Pairing (`pin-recipes.json`) | `:glint-recipes` (app kinds, categories, `hearth.values/1`) | Different recipes. App categories could be shared |
| Search where a title streams (TMDB), weather, calendar agenda | Glint's own search and tiles | No shared code today |
| Hearth voice (TTS pass-through), voice keyboard | `:glint-voice` (Compose voice overlay, `VoiceSource`) | Weak: a UI module, Compose only |
| ESPHome Bluetooth proxy (6053) | `:esphome-proxy` | **Same code, vendored** |
| The provider for HearthTube (`com.thesiegs.hearth.profile` v10) | Glint's provider for HearthTube.mobile (contract #1) | Parallel contracts, one per device kind |
| Self-updates and HearthTube updates from GitHub releases | Glint's updater for Glint and Glint Phone | Same idea, separate code |
| Self-adb (dadb) installs on kids profiles, Home Button Fix, idle sleep, backups, data usage | None | TV only |

About two thirds of Hearth TV has no Glint counterpart because it is about being a TV launcher. The real overlap is
the **Hearth client** (the same device contract implemented twice), the **look** (tokens), **esphome-proxy** (already
shared), the **remote API wire** (two ends of one contract), and **kid detection** (a rule Hearth TV should follow).

## The options

### A. Keep Flutter, use Glint's pieces only through stable contracts

Hearth TV stays Flutter + Java. It takes nothing from Glint as code except esphome-proxy (as today). What it shares
is contracts and test cases: the look as `glint-tokens.json`, the state-document fixture, `kid-time` and other vector
files run by both sides, the remote API wire cases, kid detection rule 1.

- **Gains:** Glint's look on the TV without Compose; one meaning for time left, kid status and the remote wire,
  checked by the same cases in both repos; no build coupling; nothing hardened is rewritten.
- **Costs:** the Hearth client stays implemented twice (Java and Kotlin), so a device contract change is made in both,
  held together only by shared cases. Small up front: a token reader in Dart, vector tests in Dart/Java.
- **Shared code consumed:** none beyond esphome-proxy (copy and pin). Vectors are copied with a sha256 pin, as Glint
  already does for Docket's lists/1.
- **Ownership:** Glint owns the tokens and the vectors it writes; Hearth owns the device contract and its fixture;
  Hearth TV owns the remote API and its cases.
- **Risk to kids' rules on TVs:** lowest. The enforcement code doesn't move.

### B. Native Kotlin rebuild on Glint's shared modules

A new Hearth TV in Kotlin and Compose for TV, built on `glint-contract`, `hearth-client`, `tv-remote` (its wire),
`glint-look`, `glint-tiles`, `glint-voice` and `esphome-proxy`.

- **Gains:** one language and one Hearth client across phone, panel and TV; Glint's look and tiles natively; a single
  toolchain.
- **Costs:** very large. About 84k lines of Flutter and Java, with 238 test files, to replace. A TV form factor Glint
  doesn't have (D-pad focus, leanback, profile users). And Glint's tiles and voice are touch-first, so much of
  `:glint-tiles` wouldn't carry over. The hardened parts (Allowance, HaAllowance's offline logic, holdRunningApp,
  HaStatusReporter) would have to be ported with their tests, never rewritten (hardened-components.md). Realistically
  months, with both apps maintained meanwhile.
- **Shared code consumed:** it would need a real cross-repo mechanism. Either a Gradle composite build (`includeBuild`
  of the Glint checkout, which configures Glint's whole build, needs Glint's plugins, and ties Hearth TV's builds to
  whatever Glint's branch holds), or published artifacts (GitHub Packages or a Maven repo, with versions and a
  stability promise Glint doesn't make yet).
- **Ownership:** the glint session owns the shared modules, so every TV need becomes a request to Glint, and Glint's
  0.x modules can change under Hearth TV.
- **Risk to kids' rules on TVs:** highest. Every rule the TV enforces is re-implemented at once, and a gap means a kid
  gets past a limit on the biggest screen in the house.

### C. Middle path: keep the Flutter UI, share the Kotlin platform modules that have no UI

Hearth TV keeps Flutter for its UI and keeps its TV-only Java. Over time it takes Glint's **UI-free JVM modules**
where the same contract is implemented twice. That means `:hearth-client:core` (and `:hearth-client:android`'s store)
first, `:tv-remote`'s wire types for the remote API server's tests, and `esphome-proxy` as today. It adds A's shared
contracts: tokens, vectors and kid rule 1.

- **Gains:** one Hearth client parser and contract implementation for phone, panel and TV, so a device contract
  change lands once. Glint's look via tokens. Small steps that each ship on their own.
- **Costs:** Kotlin in the Android side grows. That's already there for esphome-proxy, and the toolchains now match.
  Moving Hearth TV's Java client onto hearth-client has to keep the hardened behaviour: HaAllowance's offline logic
  stays Hearth TV's own, on top of hearth-client's parsed document, and the seam is proven with the existing fixture
  tests before and after. The parsing and transport parts are worth sharing; enforcement isn't.
- **Shared code consumed:** **copy and pin first** (the esphome-proxy pattern: a vendored folder, the source commit
  in a README, the local changes listed, a check that the copy matches). Move to published artifacts once Glint
  publishes hearth-client with a version and a license (its README says that is decided at publishing). A Gradle
  composite is a fallback for development only, not for releases.
- **Ownership:** Glint owns the shared modules. Hearth TV never edits its copy except for the listed local changes,
  and sends fixes upstream to the glint session. Hearth owns the device contract both implement.
- **Risk to kids' rules on TVs:** moderate and controllable. Only parsing and transport move, one at a time, behind
  the existing TvStateDocumentFixtureTest, the seam tests and Hearth's contract tests. Enforcement stays put.

## Recommendation

**C, starting with A's steps.** A gives most of the visible gain (the look, one meaning for kid time and kid status)
at the lowest risk. C then removes the one real duplication, the Hearth client, without touching enforcement. B costs
far more than it gains while Glint has no TV form factor, and it puts every kids' rule on the TV at risk at once.
Revisit B only if Glint grows a TV surface of its own.

## Staged plan

Each stage is its own task, ships on its own and keeps all of Hearth TV's tests passing.

1. **Kid detection rule 1 (A).** Check Hearth TV against Glint's contract #5. If it differs, fix the ladder (explicit
   choice, then any kid signal, unknown never loosens) and add the rule's table cases to the Java tests. Hearth TV
   lists the rule under Consumes on its BOUNDARIES page.
2. **Shared vectors (A).** Run hearth-client's `kid-time` cases (what time left reads as) in Hearth TV's tests, copied
   with a sha256 pin. Run the remote API's wire cases on both ends (Hearth TV owns the remote API, so it writes them,
   and Glint's `:tv-remote` runs them).
3. **The look (A).** A Dart reader for `glint-tokens.json` (colors, glass, corners, type scale, motion) behind Hearth
   TV's own theme, so the TV draws like Glint where the owner wants it to. A design pass first: which surfaces follow
   Glint and which stay TV-specific.
4. **hearth-client, vendored (C).** Copy `:hearth-client:core` the way esphome-proxy is. First use it only in tests:
   parse the shared fixture with both the Java client and hearth-client and require the same result. Then switch the
   parsing and transport (`HaIntegration`'s pairing, polling and status post) to it, one call at a time, keeping
   `HaAllowance`, `Allowance` and `HaStatusReporter`'s decisions as they are.
5. **Published modules (C).** When the glint session publishes hearth-client and esphome-proxy with versions, replace
   the copies with dependencies and drop the vendored folders.

Not in the plan: rebuilding the UI in Compose, sharing `:glint-tiles` or `:glint-voice`, and anything that moves
enforcement out of Hearth TV.

## Open questions for the owner

- Should the TV look like Glint (stage 3), or keep its own TV look and only share colors?
- Is the glint session willing to promise stability for hearth-client (a version and a license), so stage 5 can happen?
- The Parent PIN learning branch (contract 4, T-2026-12-11-031) changes the same client code as stage 4. Decide it
  first.
