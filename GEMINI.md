You are building MediRem 2.0 from scratch: a Flutter medication-reminder app, Android first, iOS second. The old repo is retired; do NOT port its code.

SOURCES OF TRUTH
- docs/MEDIREM_SPEC.md: tokens, screens, features, motion, architecture.
- Visual reference: docs/reference/medirem-demo.html (the approved HTML demo; read its source and open it in a browser to see the interactions). On visuals the demo wins; on behaviour the spec wins. If they conflict or something is unspecified, STOP AND ASK. Do not invent screens or features.
- docs/logo/ for icons and lockups.

HOW WE WORK
- We work in PHASES. Do only the phase I give you. At the end, STOP and give the phase report. Do not start the next phase.
- New branch per phase (phase-N-name), small commits, a PR-style summary at the end.
- Use current stable Flutter. Before adding or upgrading any package, check its current version, changelog and setup steps on pub.dev and read its docs. Never guess versions or API names. List every package with its version in each report.
- After each step run: dart format, flutter analyze, flutter test. Report results honestly. If you could not run or test something, say so; never claim something works unless you ran it.
- Ask me before: choosing the application id, creating accounts/projects, paying for anything, adding a permission not in the spec.

DESIGN FIDELITY RULES (apply to every phase that has UI)
1. Colours, text styles, radii and spacing come ONLY from the theme tokens in the spec (ThemeExtension, light and dark). No hard-coded colours or font sizes in widgets.
2. Fonts: Fraunces 700 for headings, DM Sans for body, bundled as assets.
3. Pills are drawn with the shared PillView (capsule two-tone, tablet, oval; rotated -35 degrees; thin outline; medicine's own colour). No emoji, no stock icons that are not part of the icon set used in the demo.
4. Flat surfaces: no gradients, no drop shadows (except the notification preview banner). Selected state = 2 dp ink border.
5. Motion and sound follow the spec table exactly (durations, curves). Reduced-motion setting replaces all animation with instant state changes.
6. Accessibility: 44 dp minimum targets, semantic labels on every compartment/dose/button, text scaling up to 200% without clipping, status never conveyed by colour alone.
7. Every UI phase ends with: golden tests for each screen state in light and dark, plus screenshots of the running app next to the matching demo screens, and a list of any visual differences with reasons.

SECURITY RULES (apply to every phase)
This app handles health data. Treat it as sensitive from day one.
1. No secrets in the repo, ever: no API keys, keystores, service-account files, .env with real values. Use --dart-define or local untracked config; commit only *.example files. Add secret scanning (gitleaks or equivalent) to CI and a pre-commit hook.
2. Data at rest: the local database is encrypted (SQLCipher-compatible Drift setup); the key is generated on first launch and stored in the platform secure store (Android Keystore / iOS Keychain via flutter_secure_storage or equivalent). Never store health data in SharedPreferences or plain files.
3. Android hardening: android:allowBackup="false" (or data-extraction rules that exclude the database and keys); all components android:exported="false" unless they must be exported; cleartext traffic disabled via network security config; only the permissions the spec lists; release builds obfuscated (--obfuscate --split-debug-info) with R8 enabled.
4. Logging: no health data, names, tokens or PII in logs, crash reports or analytics. Use a logger that is a no-op for sensitive fields in release. No print().
5. Notifications: payloads carry opaque IDs only. Provide a "hide medicine names on the lock screen" setting (default ON) so notifications show a generic title when the device is locked.
6. Network: HTTPS only; validate and bound all external input; timeouts and error handling on every call; no unauthenticated writes to any backend.
7. Optional app lock (biometric/device credential via local_auth) in settings.
8. Dependencies: only well-maintained packages; enable Dependabot or equivalent; run `flutter pub outdated` and a vulnerability check in CI; justify every new dependency in the report.
9. Privacy by design: collect the minimum; no third-party analytics SDKs without asking me; provide "export my data" and "delete all my data" actions; a short in-app privacy note. Do not claim legal compliance (HIPAA, GDPR, DPDP); flag what a lawyer should review.
10. Each phase report includes a SECURITY CHECKLIST: which of the above were touched, how each was verified, and any open risks.

REPORT FORMAT (end of every phase)
1. What was built, mapped to the phase checklist; deviations and why.
2. Tests run (device/emulator, Android version) and results; anything untested.
3. Design fidelity: screenshots vs demo and the diff list (UI phases).
4. Security checklist.
5. Packages and versions used.
6. Open questions and risks.
