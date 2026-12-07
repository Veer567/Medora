# MediRem 2.0

A calm, local-first medication reminder app modeled after a physical **4-compartment pillbox** (`Morning`, `Afternoon`, `Evening`, `Night`) for yourself and the people you care for. Built with Flutter, Drift + SQLCipher (`sqlite3mc`), Riverpod, `go_router`, on-device ML Kit OCR, and optional Firebase Family Cloud Sync.

---

## Features

- **Today & Week Pillbox Tray:** Live 4-slot tray with animated compartment lids, celebratory tray clack sound (optional, ambient mix), bulk **Take whole slot / Take all** actions, undo, snooze, skip, and per-dose refill decrements.
- **Reminders & Lock-Screen Privacy:** Local scheduled notifications carrying opaque dose IDs only, snooze/taken notification actions, refill alerts, and default-ON lock-screen name hiding (`"Your next pill"`).
- **On-Device Prescription Scan:** Camera preview + Google ML Kit Text Recognition (`google_mlkit_text_recognition`) parsed locally into editable medicine drafts — images stay strictly on-device.
- **Insights, History & Doctor PDF:** 7-day / 30-day adherence calendar, streak counter, and one-tap sharable Doctor Summary PDF (`pdf`, `printing`).
- **Refill Finder & Local Backups:** Optional coarse-location lookup against OpenStreetMap Overpass API, offline JSON export, and passphrase-encrypted `.medirembak` backups (AES-256-GCM + Argon2/PBKDF2 via `cryptography`).
- **Optional Family Mode (Cloud Sync):** Strictly opt-in Firebase Auth + Google Sign-In + Firestore Circle sharing with caregiver permissions and Firestore security rules (`firestore.rules`).
- **Home-Screen Widget (Android):** Next-dose home-screen widget (`home_widget`) with 1-tap **Taken** background callback and multi-person switcher, respecting lock-screen privacy.
- **Languages:** English (`en`), Hindi (`hi` — हिन्दी), and Gujarati (`gu` — ગુજરાતી), selectable in **Settings → Appearance → Language**.
- **Security & Privacy Controls:** SQLCipher database encryption with keys stored in OS keystore (`flutter_secure_storage`), optional biometric app lock (`local_auth`), cleartext traffic disabled, `allowBackup="false"`, zero third-party analytics/ad SDKs, and full in-app data wipe.

---

## Architecture

```mermaid
flowchart TB
  UI["Presentation Layer\nToday · Week · Medicines · Insights · Family · Settings\nThemeExtension (Light/Dark) · AppLocalizations (en/hi/gu)"]
  State["State & Routing\nflutter_riverpod · go_router"]
  Repos["Domain & Lifecycle Services\nMedicineLifecycleService · DoseRepository\nNotificationService · HomeWidgetService\nPrescriptionParser · DoctorReportService"]
  Local["Encrypted Local Store\nDrift + sqlite3mc (SQLCipher)\nKeys in Android Keystore / iOS Keychain"]
  Native["Native & Device APIs\nAndroid AppWidget · Local Notifications\nCamera + ML Kit OCR · LocalAuth Biometrics"]
  OptCloud["Strictly Opt-In Network\nFirebase Auth/Firestore/Functions (Family Sync)\nOverpass API HTTPS (Pharmacy Finder)"]

  UI --> State --> Repos
  Repos --> Local
  Repos --> Native
  Repos -. "Only when user opts in" .-> OptCloud
```

---

## Getting Started

### Prerequisites

- Flutter stable SDK (Dart `^3.11.4`)
- Android SDK / Java 21 (AGP 9.x)
- Node.js 20 + Firebase CLI (only if running Cloud Functions / Firestore Security Rules emulator tests)

### Local Setup

1. Install dependencies & generate localization / Drift code:
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
2. Run formatting, strict analysis, and tests:
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze --fatal-infos
   flutter test
   ```
3. *(Optional)* Enable Firebase Cloud Sync locally by placing your untracked `google-services.json` in `android/app/` (never commit it; `android/app/build.gradle.kts` applies the Google Services Gradle plugin automatically when present).
4. *(Release Signing)* Copy `android/key.properties.example` to `android/key.properties` and point it at your untracked keystore (gitignored).
5. Build an obfuscated Release APK with R8 shrinking:
   ```bash
   flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
   ```

---

## Design Decisions

- **Local-First Encrypted Storage over Cloud-Required Backend:** Medication adherence logs and schedules live in an on-device SQLCipher database keyed from Android Keystore / iOS Keychain (`flutter_secure_storage`). The app remains 100% functional without creating an account; Firebase Cloud Sync is isolated behind an explicit user opt-in.
- **Physical Pillbox Mental Model:** Instead of an endless vertical list of timestamps, doses map deterministically into four daily compartments (`Morning`, `Afternoon`, `Evening`, `Night`) via `SlotCalculator`, keeping the home view scannable even at 200% system font scale.
- **Zero-PII Notification & Widget Payloads:** Scheduled notification intents carry only opaque integer IDs (`doseId` / `slot`), and both notifications and Android home-screen widgets respect `lockScreenPrivacy` (default ON) before rendering medicine or person names.
- **Strict Permission Minimization:** `USE_EXACT_ALARM` is removed from the merged Android manifest via `tools:node="remove"` in favor of user-grantable `SCHEDULE_EXACT_ALARM` with an automatic inexact fallback; location uses `ACCESS_COARSE_LOCATION` only on-demand in Nearby Pharmacies.

---

## Legal & Store Documentation (Drafts)

Engineering drafts prepared for qualified legal review prior to public distribution live in [`docs/legal/`](docs/legal/):

- [`docs/legal/PRIVACY_POLICY_DRAFT.md`](docs/legal/PRIVACY_POLICY_DRAFT.md)
- [`docs/legal/TERMS_OF_USE_DRAFT.md`](docs/legal/TERMS_OF_USE_DRAFT.md)
- [`docs/legal/STORE_PRIVACY_AND_DATA_SAFETY.md`](docs/legal/STORE_PRIVACY_AND_DATA_SAFETY.md)
- [`docs/legal/account-deletion.html`](docs/legal/account-deletion.html)
