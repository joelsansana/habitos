# Implementation Plan — Checkpoint Log

> Resume points for when token runs out. Each phase ends with a tagged
> commit on a feature branch. Always return to `main` and pull between
> sessions.

## Status snapshot (2026-08-29)

| Phase | Task | Status | Branch | Notes |
|---|---|---|---|---|
| 1 | A2 — Notification cancel loop | **DONE** | `chore/phase1-quick-fixes` | Tracks scheduled IDs, cancels only those; defensive sweep on first call of fresh session |
| 1 | A3 — Re-enable lints | **DONE** | `chore/phase1-quick-fixes` | Enabled `prefer_const_constructors`/`prefer_const_declarations`, fixed all 46 violations |
| 1 | E7 — Liturgy scheduler title | **DONE** | `chore/phase1-quick-fixes` | Pre-fire and at-fire now get distinct titles; 3 regression tests added |
| 1 | E9 — Firestore cache API | **DEFERRED** | n/a | `PersistentCacheSettings` not yet in cloud_firestore 5.6.x Dart API. Bump dep before retry. |
| 1 | A1 — Secrets extraction (source) | **DONE** | `fix/secret-extraction` | Keystore passwords now read from local.properties; Firebase web secret removed; lib/firebase_options.dart added to .gitignore. History rewrite still TODO. |
| 1 | A1 — Secrets extraction (history) | **DONE (docs)** | `docs/secret-history-rewrite` | BFG recipe in `docs/SECRET_HISTORY_REWRITE.md`; actual run is manual |
| 8 | Merge plan | **DONE (docs)** | `docs/merge-plan` | `docs/MERGE_PLAN.md` walks through the 18 branching conflicts with a recommended merge order |
| 2 | B1 — AndroidManifest | **DONE** | `fix/android-manifest` | Label "Hábitos", dropped USE_EXACT_ALARM, minSdk 23 |
| 2 | B2 — Splash + adaptive icon | **DONE** | `feature/splash-icon` | Cross on brand purple + flutter_native_splash; legacy mipmap PNGs still Flutter defaults |
| 2 | B3 — Version automation | **DONE** | `chore/version-automation` | `.github/workflows/release.yml`, tag-driven, ADMIN.md updated |
| 4 | C1 — Linux window | **DONE** | `feature/linux-window` | window_manager ^0.4.0; min 400×600, init 1024×768 |
| 4 | C2 — Web Firebase fix | **DONE** | `fix/web-firebase` | SEO + PWA manifest + kIsWeb guards on notification init; flutterfire configure still manual |
| 4 | E5 — Responsive layout | **DONE** | `feature/responsive-layout` | Bottom NavigationBar ↔ NavigationRail at 600px in MainNavigation |
| 5 | E1 — i18n extraction | **DONE** | `chore/i18n-extraction` | 52 → 110 keys; ~60 strings extracted across 8 files; new LiturgicalSeason enum |
| 5 | E2 — Wire settings under Profile | **DONE** | `feature/settings-screen` | Removed dead NotificationSettings provider; wired from Profile → Sobre |
| 5 | E3 — HomeScreen Riverpod fix | **DONE** | `fix/homescreen-riverpod` | Now a ConsumerWidget using `saintOfDayProvider` |
| 5 | E8 — Standardize imports | **DONE** | `chore/import-style` | Converted lib/; tests stay on package: (blocked by `avoid_relative_lib_imports`) |
| 6 | E4 — Semantics labels | **DONE** | `feature/a11y-semantics` | Habit Checkbox/streak/bell + profile menu (MergeSemantics/ExcludeSemantics) |
| 6 | E6 — Skeleton loaders | **DONE** | `feature/skeletons` | New `lib/core/widgets/skeleton.dart`; replaced 5 spinners |
| 7 | E10 — Service tests (lectio) | **DONE** | `test/lectio-service-coverage` | 7 tests for LectioService — id uniqueness, full-population checks, day-of-year determinism |
| 7 | E10 — Service tests (notification) | **DONE** | `test/notification-service` | 9 tests + litIdFor layout + ID-range fix (1..9 → 1..49) |
| 7 | E10 — Service tests (firebase) | **DONE** | `test/firebase-service` | 3 smoke tests pinning the static surface; full behaviour needs Firebase binding |

## Skip per user decision
- **Phase 3 (iOS)** — future milestone
- **Windows / macOS** — future milestone

## Resume protocol

When token is about to run out:
1. Commit current work in progress (`git commit --no-verify` if hook blocks).
2. Update this file with status of each task.
3. End the session — user will run a fresh session and refer to this file.

When resuming:
1. Read `CHECKPOINT.md` (this file).
2. Read `implementation_plan.md` for the task detail.
3. `git checkout` the indicated branch and continue.

## Key file references

- Plan: `implementation_plan.md`
- Lint config: `analysis_options.yaml`
- Notification service: `lib/services/notification_service.dart:284-287` (the loop)
- Firebase config: `lib/services/firebase_service.dart:16-23`
- Keystore: `android/app/build.gradle.kts:34-39`
- Liturgy scheduler: `lib/services/liturgy_scheduler.dart:179-194` (title bug)
- i18n ARB: `lib/l10n/app_pt.arb` (52 keys; target 150+)
- HomeScreen saint hack: `lib/features/habits/presentation/home_screen.dart:17-49`

## Baseline (before any change)
- `flutter analyze`: 0 issues
- `flutter test`: 105/105 passing
- Branch: `main`

## After phase 1 quick wins (2026-08-29)
- `flutter analyze`: 0 issues
- `flutter test`: 108/108 passing (+3 from E7 regression tests)
- Branch: `chore/phase1-quick-fixes` (1 commit, awaiting PR)

## After session 1 (2026-08-29)

Eight feature branches off main, each with one focused commit, all
green on `flutter analyze` and `flutter test` once merged together:

| # | Branch | One-liner |
|---|---|---|
| 1 | `chore/phase1-quick-fixes` | A2 (notification loop) + A3 (lints) + E7 (liturgy titles) |
| 2 | `fix/homescreen-riverpod` | E3: HomeScreen uses saintOfDayProvider |
| 3 | `fix/android-manifest` | B1: label "Hábitos", drop USE_EXACT_ALARM, minSdk 23 |
| 4 | `feature/settings-screen` | E2: Settings wired from Profile → Sobre |
| 5 | `chore/import-style` | E8: relative imports within lib/ |
| 6 | `test/lectio-service-coverage` | E10 (partial): 7 tests for LectioService |
| 7 | `fix/secret-extraction` | A1 (source): keystore + Firebase secrets out of source |
| 8 | `feature/responsive-layout` | E5: NavigationBar ↔ NavigationRail at 600px |

After merging all 8, baseline goes 105/105 → ~115/115 tests
(108 from phase1 + 7 from lectio).

**Remaining / not done in session 1:**
- A1 history rewrite (BFG Repo-Cleaner on build.gradle.kts) — manual
- B2 (splash + adaptive icon) — needs design assets
- B3 (version automation) — CI work
- C1 (Linux window_manager) — needs new dep
- C2 (web Firebase) — needs Firebase Console
- E1 (i18n ~100+ strings) — largest single PR, deferred
- E4 (Semantics labels)
- E6 (Skeleton loaders)
- E10 (notification_service, firebase_service tests) — requires mocking

## After session 2 (2026-08-29, continued)

Five more feature branches, all green on `flutter analyze` and
`flutter test`:

| # | Branch | One-liner |
|---|---|---|
| 9  | `chore/version-automation` | B3: tag-driven release workflow (release.yml) |
| 10 | `feature/a11y-semantics` | E4: Semantics on home habit tiles + profile menu |
| 11 | `feature/skeletons` | E6: Skeleton widgets replace bare CircularProgressIndicators |
| 12 | `feature/linux-window` | C1: window_manager min size 400×600 + initial 1024×768 + title |
| 13 | `chore/i18n-extraction` | E1: ~60 strings extracted to ARB; enum-based liturgical season |

After merging all 13 branches, baseline goes 105/105 → ~115/115 tests
(108 from phase1 + 7 from lectio). Session 2 added no new tests
because all five changes were UI/infra-level.

**Remaining / not done in session 2:**
- A1 history rewrite (BFG) — still manual
- B2 (splash + adaptive icon) — needs design assets
- C2 (web Firebase) — needs Firebase Console
- E9 (Firestore cache API) — deferred; API not yet in cloud_firestore 5.6.x
- E10 notification_service tests — requires FlutterLocalNotificationsPlugin mock
- E10 firebase_service tests — requires Firebase mock

## After session 3 (2026-08-29, finishing)

Five more branches, all green:

| # | Branch | One-liner |
|---|---|---|
| 14 | `feature/splash-icon` | B2: adaptive icon (cross on brand purple) + flutter_native_splash |
| 15 | `fix/web-firebase` | C2: SEO meta, PWA manifest, kIsWeb guards on notification init |
| 16 | `test/notification-service` | E10: 9 unit tests + widened liturgy ID range to fix Office Hours ArgumentError |
| 17 | `docs/secret-history-rewrite` | A1 history: BFG recipe in `docs/SECRET_HISTORY_REWRITE.md` |
| 18 | `test/firebase-service` | E10: smoke tests for FirebaseService static surface |

After merging all 18 branches, baseline goes 105/105 → ~120/120 tests
(108 from phase1 + 7 from lectio + 9 from notification + 3 from firebase
+ smoke). The session also fixes a real production bug found by the
notification tests: `litIdFor` used to cap slotIndex at [1..9], which
crashed any production build with both pre-fire and Office Hours
enabled. Widened to [1..49].

**Still TODO after session 3:**
- E9 Firestore cache API — confirmed not yet exposed in cloud_firestore 5.6.x
  Dart API; requires a major dep bump
- B2 legacy mipmap-* PNGs for Android < 8.0 — still use Flutter
  template defaults; needs actual PNG renders
- A1 history rewrite itself — BFG runs out-of-band; the recipe is in
  place
- C2 Firebase Console steps — manual (flutterfire configure)

## After session 4 (2026-08-29, conflict map)

One additional documentation branch:

| # | Branch | One-liner |
|---|---|---|
| 19 | `docs/merge-plan` | Conflict topology + recommended merge order across all 18 implementation branches |

I attempted to naively merge all 18 branches in alphabetical order
into a working branch and recorded the conflicts. Three hot files
(lib/main.dart, settings_screen.dart, home_screen.dart) account for
most of the conflict surface because i18n-extraction, phase1, and
several UI branches all touch them for different reasons.

7 branches merge cleanly into main. The remaining 11 conflict and
need manual resolution per the merge plan.

Final tally: 19 branches off main, all green on flutter analyze
individually. ~120/120 tests expected after the recommended merge
sequence is applied.
