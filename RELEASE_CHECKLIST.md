# Production Release Checklist — Shadow Chronicles: 50 Trials

## 1. Automated Bug & Quality Checks (Verified)
- [x] **Unit & Widget Tests**: `flutter test` — **7/7 passing** (`test/widget_test.dart`):
  - 50-level progression across 5 life stages (Boy → Youth → Adult → Veteran → Old Master)
  - Level scoring, 3-star ratings, and Bushido Tier promotion
  - Animated Samurai `HomeScreen` rendering
  - Elemental powers (`AIR` 10s float, `WIND` +50% speed, `FIRE` red blade +45% dmg, `WATER` slip & fall) + 20s recharge
  - 2-second per-move cooldown enforced on both player and enemy
  - Multi-user Guest profiles, Google Play / Apple linking, and telemetry logging
- [x] **Static Analysis**: `flutter analyze` — **0 compile errors**
- [x] **Web Production Build**: `flutter build web` — **Passing**, deployed on Cloud Run

---

## 2. Security & Secret Hygiene (Verified)
- [x] **No Hardcoded Secrets**: Scanned `lib/` and `android/app/src/` — zero API keys, tokens, or passwords in source.
- [x] **No Cleartext HTTP**: Zero `http://` endpoints in app code or Android manifests.
- [x] **Release Keystore Excluded from Git**: `android/key.properties` and `android/app/upload-keystore.jks` are ignored via `android/.gitignore`.
- [ ] **Back Up Your Upload Keystore**: Securely back up `android/app/upload-keystore.jks` and `android/key.properties` offline (Google Play App Signing requires this key for all future updates).
- [ ] **Enable R8 Code Shrinking (Recommended before Play Store)**: Add `isMinifyEnabled = true` and `isShrinkResources = true` in `android/app/build.gradle.kts` `release` block and test the release APK on a physical device.

---

## 3. Player Profile & Data-Saving Protocols
- [x] **Multi-Profile Isolation**: Each profile (`UserProfile`) stores isolated `PlayerProgress` (`highestUnlockedLevel`, `totalScore`, `levelRecords`, `equippedAuraId`, `unlockedItemIds`).
- [x] **Guest-First Onboarding**: Zero-friction start as `Guest #1001` with local persistence (`SharedPreferences` under `sc_profiles_v2` & `sc_active_profile_id`).
- [x] **Account Linking Protocol**: `AccountLinkService` upgrades Guest profiles to `Google Play` or `Apple` while preserving 100% of existing progress.
  - [ ] **Production SDK Swap**: Replace `LocalAccountLinkService` (`lib/services/account_link_service.dart`) with `games_services` + `sign_in_with_apple` + `firebase_auth` / Cloud Firestore sync before store submission.
- [x] **Owner Telemetry Isolation**: `BattleTelemetryEvent` logs are stored under `sc_telemetry_events` and visualized exclusively in the separate Owner Analytics Dashboard (`owner_dashboard/`), with no admin UI exposed to players.

---

## 4. Legal & Store Compliance
- [x] **Privacy Policy**: `PRIVACY_POLICY.md` created — host at a public HTTPS URL (e.g., GitHub Pages or your website) and paste the link into **Google Play Console → App Content → Privacy Policy**.
- [ ] **Google Play Data Safety Form**:
  - Declare local-only storage for Guest mode, and optional App Activity / Account Info if Google Play Games / Firebase cloud sync is enabled.
- [ ] **Content / Age Rating (IARC)**:
  - Fantasy martial-arts silhouette combat (no gore/blood) → typically **PEGI 7 / ESRB Everyone 10+**.
- [ ] **Store Listing Assets**:
  - App Icon (`512×512` PNG), Feature Graphic (`1024×500` PNG), and 4–8 landscape gameplay screenshots.
  - Replace default Flutter launcher icons (`android/app/src/main/res/mipmap-*`) with custom Shadow Chronicles Samurai artwork.
- [ ] **In-App Purchases (Future)**:
  - Currently 100% Free-For-All (`FreeForAllStubIapService`). When enabling `in_app_purchase`, declare *"Contains ads / In-app purchases"* accurately in Play Console & App Store Connect.

---

## 5. Build & Ship Commands (Run Locally)
```bash
flutter pub get
flutter test
flutter build apk --release        # Direct Android APK: build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release  # Google Play AAB:   build/app/outputs/bundle/release/app-release.aab
```
