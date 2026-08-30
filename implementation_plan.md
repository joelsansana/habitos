# Hábitos — Comprehensive Audit & Improvement Plan

Full codebase audit completed on 2026-08-27. This document covers findings and proposed improvements for **Android**, **PC** (Linux/Web), and a new **iOS** app.

---

## Audit Summary

### What's Working Well ✅
- **Architecture**: Clean vertical slicing with `data/domain/presentation` per feature
- **State Management**: Consistent Riverpod usage across most features
- **Calendar Engine**: Robust moveable feast projector with thorough test coverage (4 test files)
- **Theming**: Material 3 with dark mode via `ThemeMode.system`
- **CI**: GitHub Actions runs `flutter analyze` + `flutter test` on every PR
- **Offline-first**: SharedPreferences for habits, no login required
- **Test gate**: 87/87 tests as merge requirement

---

## Part A — Critical Issues (All Platforms)

### 🔴 A1. Security: Hardcoded Secrets in Git

> [!CAUTION]
> The release signing keystore and passwords are committed to the repository.

| File | Issue |
|---|---|
| [`build.gradle.kts`](file:///home/joel/Documents/projects/habitos/android/app/build.gradle.kts#L34-L39) | `storePassword = "habitos123"`, `keyPassword = "habitos123"` in plaintext |
| [`android/app/key.jks`](file:///home/joel/Documents/projects/habitos/android/app/key.jks) | Release signing key committed to repo |
| [`firebase_service.dart`](file:///home/joel/Documents/projects/habitos/lib/services/firebase_service.dart#L16-L23) | Firebase API key + project config hardcoded in Dart source |
| [`google-services.json`](file:///home/joel/Documents/projects/habitos/google-services.json) | Root-level copy (also at `android/app/`) — gitignored but already tracked |

**Proposed fix:**
1. Move keystore passwords to `local.properties` or environment variables; reference from Gradle via `project.property(...)`.
2. Remove `key.jks` from git history (requires `git filter-branch` or BFG).
3. Use `flutterfire configure` to generate `firebase_options.dart` instead of hardcoding web `FirebaseOptions`.
4. Verify `google-services.json` is actually excluded from tracked files (`.gitignore` lists it, but it may be cached).

---

### 🔴 A2. Performance: 1,400 Sequential `cancel()` Calls on Startup

> [!WARNING]
> [`notification_service.dart`](file:///home/joel/Documents/projects/habitos/lib/services/notification_service.dart) loops IDs 100–1499, issuing 1,400 individual `await _notifications.cancel(id)` calls every time preferences change or on app startup.

**Proposed fix:** Use `cancelAll()` first, then schedule only the needed slots. If other notification IDs must survive, maintain a registry of active IDs and cancel only those.

---

### 🔴 A3. Lint Config Suppresses Important Warnings

[`analysis_options.yaml`](file:///home/joel/Documents/projects/habitos/analysis_options.yaml) disables:
- `avoid_print: false` — allows `print()` in production
- `unused_local_variable: ignore` — hides dead code
- `non_constant_identifier_names: false` — weakens naming enforcement
- `prefer_const_*: false` (×3) — loses tree-shaking optimizations

**Proposed fix:** Re-enable `avoid_print` (use `debugPrint` gated on `kDebugMode`), `unused_local_variable`, and the `prefer_const_*` rules incrementally.

---

## Part B — Android Improvements

### B1. AndroidManifest & Google Play Compliance

| Issue | Location | Fix |
|---|---|---|
| App label is `"Catholic Habits"` not `"Hábitos"` | [AndroidManifest.xml:8](file:///home/joel/Documents/projects/habitos/android/app/src/main/AndroidManifest.xml#L8) | Change to `"Hábitos"` |
| `USE_EXACT_ALARM` may trigger Play Store rejection | [AndroidManifest.xml:6](file:///home/joel/Documents/projects/habitos/android/app/src/main/AndroidManifest.xml#L6) | Remove `USE_EXACT_ALARM`; keep only `SCHEDULE_EXACT_ALARM` with proper runtime request |
| SDK versions use Flutter defaults (`minSdk 21`) | [build.gradle.kts:25-27](file:///home/joel/Documents/projects/habitos/android/app/build.gradle.kts#L24-L31) | Consider setting explicit `minSdk = 23` (Android 6) for notification runtime permissions |
| Missing ProGuard/R8 rules | `build.gradle.kts` | Add `isMinifyEnabled = true` + `isShrinkResources = true` for release builds |

### B2. Missing Adaptive Icon & Splash Screen

- No custom `ic_launcher` assets found (using Flutter default)
- No `flutter_native_splash` configuration

**Proposed fix:**
1. Design adaptive icon with foreground/background layers
2. Add `flutter_native_splash` with brand-matching colors (deepPurple seed)

### B3. App Versioning

- Version stuck at `1.0.0+1` in [`pubspec.yaml`](file:///home/joel/Documents/projects/habitos/pubspec.yaml#L4)
- No versioning automation in CI

**Proposed fix:** Implement semantic versioning in CI; bump `versionCode` on each release build.

---

## Part C — PC Improvements (Linux & Web)

### C1. Linux Platform — Scaffolded but Untested

The [`linux/`](file:///home/joel/Documents/projects/habitos/linux) directory exists with default Flutter CMake config but:
- No desktop-specific adaptations (window size, menu bar, keyboard shortcuts)
- No Firebase desktop plugins (Firebase SDK doesn't support Linux natively)
- Notification service uses `flutter_local_notifications` which has limited Linux support

**Proposed improvements:**
1. **Window management**: Set minimum window size (e.g., 400×700) via `window_manager` package
2. **Responsive layout**: Add `LayoutBuilder` breakpoints for wider screens (sidebar navigation instead of bottom nav for >600px width)
3. **Firebase fallback**: Use Firestore REST API or skip Firebase on Linux; wrap `FirebaseService.initialize()` with platform checks
4. **Keyboard navigation**: Add keyboard shortcuts for tab switching
5. **Desktop menu**: Native menu bar with common actions

### C2. Web Platform — Exists but Broken

The [`web/`](file:///home/joel/Documents/projects/habitos/web) directory exists with boilerplate `index.html`, but:
- Firebase web config uses an **Android `appId`** (`1:66957835605:android:...`) — will fail at runtime
- No PWA service worker for offline
- `flutter_local_notifications` has no web support — notifications will crash
- No SEO metadata

**Proposed improvements:**
1. Register a proper web app in Firebase Console and update `FirebaseOptions`
2. Add platform guards around notification service for web
3. Implement responsive web layout (same LayoutBuilder work as Linux)
4. Add PWA manifest and service worker for offline support
5. Add proper `<title>`, `<meta>` tags for SEO

### C3. Missing Platform: Windows & macOS

- `windows/` and `macos/` directories don't exist
- Could be generated with `flutter create --platforms=windows,macos .` if desired

---

## Part D — iOS App Plan

> [!IMPORTANT]
> The `ios/` directory does not exist. This requires full iOS scaffolding.

### D1. Bootstrap iOS Platform

```bash
flutter create --platforms=ios .
```

This generates the Xcode project, `Info.plist`, `AppDelegate.swift`, `Runner.xcworkspace`, etc.

### D2. Firebase iOS Setup

1. Register an iOS app in Firebase Console (`com.sansana.habit`)
2. Download `GoogleService-Info.plist` → place in `ios/Runner/`
3. Add to `.gitignore`
4. Update `firebase_service.dart` to handle iOS initialization (already uses `Firebase.initializeApp()` for non-web, so this should work)

### D3. iOS Notifications Setup

The existing `notification_service.dart` already contains iOS-aware code (via `flutter_local_notifications`), but:
1. **Permissions**: Add notification permission request at appropriate time (not on first launch — show rationale first)
2. **`Info.plist`**: Add `UIBackgroundModes: [remote-notification]` if FCM is reactivated
3. **Provisional notifications**: Consider iOS provisional authorization for softer opt-in

### D4. iOS-Specific UX Considerations

| Area | Recommendation |
|---|---|
| **Navigation** | Consider `CupertinoTabBar` for iOS-native tab feel, or keep Material 3 for consistency |
| **Haptics** | Add `HapticFeedback.lightImpact()` on habit completion |
| **Pull-to-refresh** | iOS users expect pull-to-refresh on list screens |
| **Safe Area** | Ensure all screens wrap content in `SafeArea` for notch/Dynamic Island |
| **App Store** | Prepare privacy nutrition labels (app stores locally, no tracking — simple privacy policy) |

### D5. iOS Build & Distribution

1. **Apple Developer Account** required ($99/year)
2. **Certificates & Provisioning**: Set up in Xcode → Signing & Capabilities
3. **TestFlight**: Use for beta testing before App Store submission
4. **CI Extension**: Add iOS build job to `ci.yml`:
   ```yaml
   build-ios:
     runs-on: macos-latest
     steps:
       - uses: actions/checkout@v4
       - uses: subosito/flutter-action@v2
       - run: flutter build ios --no-codesign
   ```

---

## Part E — Cross-Platform Code Quality Improvements

### E1. i18n — Massive Hardcoded String Debt

> [!WARNING]
> The app has **100+ hardcoded Portuguese strings** across 10+ files, despite having an `app_pt.arb` with only 52 keys. This is the single largest code quality issue.

**Key files with hardcoded strings:**
- [`home_screen.dart`](file:///home/joel/Documents/projects/habitos/lib/features/habits/presentation/home_screen.dart) — ~25 strings
- [`calendar_screen.dart`](file:///home/joel/Documents/projects/habitos/lib/features/calendar/presentation/calendar_screen.dart) — ~15 strings (incl. month names)
- [`readings_screen.dart`](file:///home/joel/Documents/projects/habitos/lib/features/readings/presentation/readings_screen.dart) — ~15 strings
- [`notifications_screen.dart`](file:///home/joel/Documents/projects/habitos/lib/features/profile/presentation/notifications_screen.dart) — ~30 strings
- [`saint_screen.dart`](file:///home/joel/Documents/projects/habitos/lib/features/saint/presentation/saint_screen.dart) — ~10 strings
- [`lectio_screen.dart`](file:///home/joel/Documents/projects/habitos/lib/features/lectio_divina/presentation/lectio_screen.dart) — ~10 strings
- [`settings_screen.dart`](file:///home/joel/Documents/projects/habitos/lib/features/settings/settings_screen.dart) — entire screen
- [`main.dart`](file:///home/joel/Documents/projects/habitos/lib/main.dart) — Welcome screen + 2 nav labels

**Proposed approach:** Batch-extract all hardcoded strings to `app_pt.arb` in a single `chore/i18n-extraction` PR. This also future-proofs for EN/ES if ever needed.

### E2. Orphaned Settings Screen

[`settings_screen.dart`](file:///home/joel/Documents/projects/habitos/lib/features/settings/settings_screen.dart) is never imported or navigated to from anywhere. It also contains 4 unimplemented TODOs (sync, login). Either wire it up or remove it.

### E3. Riverpod Violation in HomeScreen

[`home_screen.dart:28-43`](file:///home/joel/Documents/projects/habitos/lib/features/habits/presentation/home_screen.dart#L28-L43) manually manages saint loading state with `setState()` instead of using the existing `saintOfDayProvider` from [`saint_providers.dart`](file:///home/joel/Documents/projects/habitos/lib/features/saint/presentation/saint_providers.dart). This duplicates logic and violates the Riverpod-only convention.

### E4. Accessibility — Zero Coverage

- No `Semantics` widgets anywhere in the codebase
- No screen reader support
- No high-contrast mode

**Proposed fix:** Add `Semantics` labels to all interactive elements, starting with navigation and habit toggles.

### E5. Responsive Layout — Missing Entirely

- `MediaQuery` used once (for 24h format check)
- No `LayoutBuilder`, no breakpoints
- App is phone-portrait-only

**Proposed fix:** Add adaptive layout that switches from bottom nav to sidebar rail/drawer at tablet/desktop widths (>600px). This is essential for Linux, web, and iPad support.

### E6. Skeleton Loaders

All loading states show `CircularProgressIndicator()`. Replace with shimmer/skeleton effects for smoother UX.

### E7. Liturgy Scheduler Title Bug

In [`liturgy_scheduler.dart`](file:///home/joel/Documents/projects/habitos/lib/services/liturgy_scheduler.dart), both the 10-minute pre-roll notification and the at-time notification share the same title (e.g., `"Missa em 10 minutos"`), so the canonical-time notification incorrectly says "em 10 minutos".

### E8. Import Style Inconsistency

Mixed usage of:
- `import 'package:habitos/...'` (package imports)
- `import '../../../...'` (relative imports)

**Proposed fix:** Standardize on relative imports within `lib/` (Flutter convention).

### E9. Deprecated Firestore API

[`firebase_service.dart:30`](file:///home/joel/Documents/projects/habitos/lib/services/firebase_service.dart#L30) uses `cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED` — deprecated. Migrate to `PersistentCacheSettings`.

### E10. Test Coverage Gaps

| Feature | Has Tests? | Gap |
|---|---|---|
| Calendar (data) | ✅ 4 test files | Well covered |
| Habits (data+domain) | ✅ 2 test files | Covered |
| Readings (rosary, saint) | ✅ 2 test files | Covered |
| Profile (notifications) | ✅ 1 test file | Basic coverage |
| Liturgy scheduler | ✅ 1 test file | Covered |
| Lectio Divina | ❌ | `lectio_service.dart` untested |
| NFP (data+domain) | ❌ | Soft-retired, but code exists |
| Settings | ❌ | Orphaned screen, no tests |
| NotificationService | ❌ | Core service, no unit tests |
| FirebaseService | ❌ | No tests at all |

---

## Part F — Proposed Execution Order

> [!IMPORTANT]
> These are prioritized by impact and risk. Security fixes first, then platform enablement, then polish.

### Phase 1: Security & Critical Fixes (1-2 days)
- [ ] A1 — Extract secrets from git
- [ ] A2 — Fix notification cancel loop
- [ ] A3 — Re-enable lint rules

### Phase 2: Android Polish (1-2 days)
- [ ] B1 — Fix AndroidManifest (label, permissions)
- [ ] B2 — Adaptive icon + splash screen
- [ ] B3 — Version automation

### Phase 3: iOS Bootstrap (2-3 days)
- [ ] D1 — Generate iOS platform
- [ ] D2 — Firebase iOS setup
- [ ] D3 — Notification permissions
- [ ] D4 — iOS UX polish (haptics, safe area)
- [ ] D5 — CI build job

### Phase 4: PC/Desktop Enablement (2-3 days)
- [ ] C1 — Linux window management + responsive layout
- [ ] C2 — Web Firebase fix + platform guards
- [ ] E5 — Responsive layout (bottom nav → sidebar)

### Phase 5: Code Quality (3-5 days)
- [ ] E1 — i18n string extraction (~100+ strings)
- [ ] E2 — Wire up or remove settings screen
- [ ] E3 — Fix Riverpod violation in HomeScreen
- [ ] E7 — Fix liturgy scheduler title bug
- [ ] E8 — Standardize imports
- [ ] E9 — Migrate deprecated Firestore API

### Phase 6: UX & Accessibility (2-3 days)
- [ ] E4 — Add Semantics labels
- [ ] E6 — Skeleton loaders
- [ ] B2 — Splash screen

### Phase 7: Test Coverage (2-3 days)
- [ ] E10 — Tests for lectio_service, notification_service, firebase_service

---

## Open Questions

> [!IMPORTANT]
> These decisions will shape the implementation scope.

1. **iOS Priority**: Do you want iOS scaffolding now, or is this a future milestone? An Apple Developer Account ($99/year) is required for TestFlight/App Store.
  - Future  milestone.

2. **Web Support**: The web platform exists but is broken. Should we fix it for real use, or remove the `web/` directory to avoid confusion?
  - Fix for real use.

3. **Windows/macOS**: Should we add these platforms? (`flutter create --platforms=windows,macos .`)
  - Not right now, future milestone.

4. **i18n Scope**: Should we extract strings as a single large PR, or incrementally per-feature? Also — is English (EN) ever planned?
  - As a single large PR. English is planned based on growth.

5. **Settings Screen**: The screen at `lib/features/settings/` is orphaned with 4 TODO stubs. Wire it up under Profile, or delete it?
  - Wire it up under Profile.

6. **Keystore Recovery**: The release `key.jks` and passwords are in git history. Do you want a full history rewrite (BFG Repo Cleaner), or is rotating the signing key acceptable?
  - Do a full history rewrite.

## Verification Plan

### Automated Tests
```bash
flutter analyze    # 0 issues expected
flutter test       # 87/87 expected (baseline), then growing
```

### Manual Verification
- Test on Android device/emulator after security fixes
- Test on Linux desktop after C1 changes
- Test on web browser after C2 changes
- Test iOS on Simulator after D1-D3
