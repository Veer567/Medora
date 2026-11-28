# MediRem 2.0

> A calm, reliable medication companion built around one idea: **the app is a pill organizer tray.**

[![MediRem CI](https://github.com/vir/medirem/actions/workflows/ci.yml/badge.svg)](https://github.com/vir/medirem/actions/workflows/ci.yml)

---

## 1. Overview

MediRem is an Android-first, iOS-second Flutter application designed to make medication adherence effortless, intuitive, and reassuring.

### Core Product Principles
1. **The tray is the mental model**: The screen maps directly to the familiar morning, afternoon, evening, and night compartments of a physical pill organizer tray.
2. **Local-first source of truth**: Health data stays securely on the user's device in an encrypted database. No cloud account is required for full functionality.
3. **Guest mode by default**: Sign-in is only requested when linking family members or remote caregivers.
4. **Reliability beats everything**: Scheduled reminders must ring on time regardless of app state, device reboot, or aggressive OEM battery optimizers.
5. **No brand colour**: The UI resembles paper and ink; colour is reserved exclusively for the medicines' own pill swatches and clear status signals.
6. **Tool, not medical advice**: MediRem never suggests medical verdicts or tells patients what to do with missed doses; it directs them to consult their doctor or pharmacist.

---

## 2. Architecture

MediRem follows a strict **Feature-First Architecture** with Flutter Riverpod for reactive state management and GoRouter for declarative routing.

```
lib/
├── app.dart                     # App entry point (MediRemApp, theme, routerConfig)
├── main.dart                    # main() initialization, logging setup, ProviderScope
├── core/                        # Cross-cutting foundational modules
│   ├── constants/               # Centralized constants (AppConstants.appDisplayName)
│   ├── logging/                 # PII-safe AppLogger (no-op in release builds)
│   ├── routing/                 # GoRouter route declarations & navigation
│   └── theme/                   # ThemeExtensions, tokens, typography (Phase 1)
├── data/                        # Local database & repository interfaces (Phase 2)
│   ├── database/                # SQLCipher encrypted Drift database
│   ├── models/                  # Person, Medicine, Schedule, DoseEvent
│   └── repositories/            # Data repositories
└── features/                    # Feature-first domain modules
    ├── today/                   # Today Tray signature view (Day & Week views)
    ├── medicines/               # Medicine cabinet, dosage forms, stock tracker
    ├── reminders/               # Local notifications, exact alarms, boot receivers
    └── settings/                # Preferences, people on this phone, encrypted backup
```

---

## 3. Getting Started

### Prerequisites
- **Flutter SDK**: `^3.41.6` (Channel stable)
- **Dart SDK**: `^3.11.4`
- **Java**: JDK 17
- **Android SDK**: API level 34+

### Running the App
```bash
# Get dependencies
flutter pub get

# Run static analysis
flutter analyze --fatal-infos

# Run unit and widget tests
flutter test

# Run app in debug mode
flutter run
```

### Building Obfuscated Release APK
```bash
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
```

---

## 4. Security & Privacy Notes

MediRem is built from Day 1 with strict health data protection standards:

- **Zero Repo Secrets**: No API keys, keystores, or real `.env` files in git. CI scans all commits using Gitleaks.
- **Data at Rest Encryption**: Database keys are generated on first launch and stored in the platform hardware keystore (Android Keystore / iOS Keychain).
- **Android Hardening**:
  - `android:allowBackup="false"` to prevent unauthorized ADB / cloud backup extraction.
  - Network Security Config disables cleartext HTTP across all endpoints (`cleartextTrafficPermitted="false"`).
  - R8 code shrinking and resource minification enabled on release builds.
  - Exported components strictly audited.
- **PII-Safe Logging**: Health data, dosages, names, and tokens are prohibited from system logs. `AppLogger` is sanitized and no-ops in release mode.
- **Lock Screen Privacy**: Notification payloads carry opaque IDs only. Default setting hides medicine names when the phone is locked.

---

## 5. Development Phases

- [x] **Phase 0**: Project foundation, guardrails, security baseline, CI, and strict linter
- [ ] **Phase 1**: Design system (theme tokens, Fraunces/DM Sans fonts, PillView, component gallery)
- [ ] **Phase 2**: Encrypted local data layer (Drift + SQLCipher, Person, Medicine, DoseEvent)
- [ ] **Phase 3**: Reliable reminders (timezone-aware exact alarms, background handlers, boot resilience)
- [ ] **Phase 4**: Today screen (4-compartment tray, lid drop motion, pill fall, clack sound)
- [ ] **Phase 5**: Medicines tab, add/edit sheet, 3-step onboarding, encrypted backup/restore
- [ ] **Phase 6**: Week view grid & 6-day refill ritual
- [ ] **Phase 7**: Insights (14-day history grid, miss pattern detection, doctor PDF export)
- [ ] **Phase 8**: Pharmacy finder & bundled Indian medicine database
- [ ] **Phase 9**: Camera prescription scan (on-device OCR & duplicate check)
- [ ] **Phase 10**: Optional family linking (Firebase Auth/Firestore view-only live tray)
- [ ] **Phase 11**: Home screen widget, localization (EN/HI/GU), release hardening
