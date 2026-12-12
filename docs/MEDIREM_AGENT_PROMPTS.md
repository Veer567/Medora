# MediRem 2.0: phased agent prompts

How to use: paste the **MASTER PROMPT** once at the start of the agent session (or save it as the project's rules file, for example `CLAUDE.md` or `.cursorrules`). Then paste **one phase prompt at a time**. Review the agent's phase report before starting the next phase. Do not skip phases: later phases depend on earlier ones.

Put these in the project first: `docs/MEDIREM_SPEC.md`, `docs/logo/` (the unzipped logo kit) and `docs/reference/medirem-demo.html` (the demo file; the agent cannot open the private online link).

---

## MASTER PROMPT (paste once)

```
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
```

---

## PHASE 0: Foundation and guardrails

```
PHASE 0: project foundation and guardrails. No product features yet.

1. Ask me for the application id (reverse-domain, never com.example.*) and the app display name (use "MediRem" for now; keep it in one place so it can be renamed).
2. flutter create . with Android and iOS only. Feature-first structure: lib/core, lib/data, lib/features/{today,medicines,reminders,settings}, lib/app.dart.
3. Install and configure: flutter_riverpod, go_router, logging setup, flutter_lints with a strict analysis_options.yaml.
4. Android baseline from the security rules: allowBackup off, exported flags, network security config (no cleartext), R8/obfuscation configured for release, minimal permissions (none yet beyond INTERNET if needed).
5. Repo hygiene: .gitignore for keys/local config, *.example config files, gitleaks (or equivalent) in a pre-commit hook and in CI.
6. GitHub Actions: format check, analyze, test, and a debug APK build on every push.
7. README skeleton: what the app is, how to run, architecture overview, security notes section.

Acceptance: CI is green; a deliberately planted fake API key in a test branch is caught by the secret scanner (then removed); release build produces an obfuscated APK; `flutter analyze` has zero issues.
```

## PHASE 1: Design system

```
PHASE 1: design system. Reproduce the demo's visual language as reusable code.

Build:
- Theme tokens as a ThemeExtension (light + dark) exactly as in the spec: bg, card, ink, mute, line, tray, lid, on, ok, soon, miss, mark; type scale; radii (tray 22, compartment 15, card 18, buttons pill); borders 1.5 dp.
- Bundled fonts: Fraunces 700, DM Sans 400/500/700.
- PillView (CustomPainter) with shapes capsule/tablet/oval and the seven pill colours; mini variant for stock rows.
- Widgets: AppButton (filled ink, soft), AppCard, StatusTag, the capsule logo/wordmark lockup, scan capsule button (amber/ink split, 76x52), icon set matching the demo (line icons, 2 dp stroke).
- A dev-only "gallery" screen showing every token and widget in light and dark, plus text scale 1.0 and 2.0.
- Launcher icon (adaptive + monochrome) and notification icon from docs/logo.

Design fidelity: golden tests for every widget in light/dark; gallery screenshots next to the demo.
Security: confirm no network calls and no data storage in this phase; fonts bundled, not downloaded at runtime.
Acceptance: gallery matches the demo's look; contrast of text on every surface meets WCAG AA; goldens pass.
```

## PHASE 2: Encrypted data layer

```
PHASE 2: encrypted local data layer. No UI yet except a dev data viewer.

Build:
- Drift database with SQLCipher-compatible encryption. Key generated on first run, stored in the platform secure store. Verify (and show in the report) that the database file is unreadable without the key.
- Tables (see spec 3.10 and section 8): Person(id, name, avatar); Medicine(id, personId, name, strength, genericName, colorHex, shape, doseAmount [decimal, half steps], unit [tablet|capsule|ml|drop|puff|injection|patch|sachet], isAsNeeded, minGapHours?, instructions, stockCount, status [active|paused|finished|archived], pausedUntil?, previousStatus?); Schedule(id, medicineId, times [list of local HH:MM], ruleType [daily|weekdays|everyNDays|courseDays], weekdaysMask?, everyN?, courseDays?, startDate, endDate?); DoseEvent(id, personId, scheduleId?, medicineId, plannedAt, amount, status [pending|taken|skipped|missed], takenAt? (the actual time the dose was taken), recordedAt? (when it was entered); never overwrite plannedAt); AsNeededLog(id, personId, medicineId, loggedAt, amount); Settings (slot boundaries, sound, lock-screen privacy, reduced motion). Stock decrements by the dose amount.
- Repositories and Riverpod providers. Slot assignment and the logical day exactly as in spec 3.21: Morning 04:00-11:59, Afternoon 12:00-16:59, Evening 17:00-20:59, Night 21:00-03:59, day start configurable (default 04:00); store plannedAt as an instant plus logicalDate; never compare raw clock strings; at rollover pending doses become Missed. Tests: 00:30 and 03:59 are Night and sort after 23:59, 04:00 is Morning, changing the day start, rollover, DST.
- Rolling 7-day DoseEvent generation, topped up on app start. Store local wall-clock time plus the timezone id so DST and travel behave. Mark overdue pending doses as missed after a configurable window.
- Take / skip / undo with stock decrement and restore.
- Export-all-data (JSON) and delete-all-data functions (used later by Settings).
- Dev-only seed matching the demo data (Metformin, Vitamin D3, Amlodipine, Atorvastatin), in a clearly separate dev-only file excluded from release builds.
- Migration setup and a first migration test.

Tests: slot assignment, dose generation per day-of-week, DST and timezone edge cases, days-left, take/undo, missed-window, export/delete.
Security: encrypted at rest verified; no health data in logs; backups excluded.
Acceptance: all tests pass; encrypted file cannot be opened as plain SQLite.
```

## PHASE 3: Reliable reminders

```
PHASE 3: reminders. This is the riskiest phase; take your time and test on real hardware.

Build:
- flutter_local_notifications + timezone, initialised with the DEVICE timezone (flutter_timezone). Never hard-code a region.
- Notification channel with proper importance; small icon from the logo kit.
- In-context permission flow: (1) POST_NOTIFICATIONS on Android 13+. (2) Exact alarms: declare SCHEDULE_EXACT_ALARM, check at runtime whether exact scheduling is allowed, if not explain briefly and send the user to the system "Alarms & reminders" settings page; until granted, fall back to inexact-while-idle and show a non-blocking banner. Do NOT declare USE_EXACT_ALARM unless you first verify current Google Play policy permits it for medication reminders; if unsure, ask me. (3) Reschedule after reboot and after app update (verify the boot receiver wiring in the manifest).
- Schedule from DoseEvents for the rolling window; cancel or replace when a dose is taken, skipped, snoozed, edited or deleted. The scheduled set must always match the database; add a reconcile function and call it on app start.
- Actions: Taken, Snooze 10 min, Skip. They must work with the app fully closed: top-level @pragma('vm:entry-point') handlers that safely open the encrypted database in the background isolate (get the key from the secure store), update the DoseEvent and reschedule.
- Privacy: payloads carry opaque IDs only; implement the "hide names on lock screen" setting (default ON) using public/private notification versions.
- Refill alerts exactly as in spec 3.23: days-left computation, customizable thresholds (default 5 and 2 days) and time of day, per-medicine override, once-per-crossing state machine with re-arm on refill, zero-stock alert, same-day merge into one notification, 'Tomorrow' rescheduling, lock-screen privacy. Tests as listed in 3.23.
- Time zone behaviour exactly as in spec 3.25: wall-clock times stored with a time zone id, per-medicine home-time option, detection of a time zone change and the one-time sheet, rescheduling on change. Tests across time zone and DST changes and across the logical-day boundary.
- Repeat reminders, sound, vibration, Do Not Disturb help text and the one-time low-stock notification exactly as in spec 3.22. Tests: repeats stop when any action is taken, are cancelled when the group is resolved in the app, respect the pending-notification budget, and never fire after the dose is resolved.
- Easy mode reminders (spec 3.27): stronger defaults while Easy mode is on, a high-priority heads-up notification with large Taken and Snooze actions that opens the full-screen reminder page; research current Android full-screen-intent rules before using one.
- Grouped notifications exactly as in spec 3.20: one notification per person and planned time listing the medicines, with Take all / Snooze / Skip all (single-medicine groups keep Taken / Snooze / Skip); IDs derived from personId and planned time; update or cancel when members are resolved individually; respect the iOS pending-notification limit by scheduling only the nearest groups and topping up. Tests with 1, 3 and 6 medicines at the same time, and two people at the same time.
- Multi-person support (spec 3.16): scope notification IDs/channels by personId, label notifications with the person's name unless the lock-screen privacy setting hides it, make actions act on the right person's dose, and reconcile for all people. Test with two people having doses at the same time.
- Dev-only tools: "fire a test reminder in 10 s" and a list of scheduled notifications.
- Battery-optimisation helper screen (explains the one setting to change on Xiaomi/Oppo/Samsung and deep-links where possible).
- Preview banner widget for the in-app "preview reminder" (spec 3.8), styled per the demo.

Acceptance (report exactly what you did, device and Android version): reminder 2 minutes ahead fires with the app in background AND swiped away; each action updates the database correctly; survives reboot; exact-alarm-denied fallback works; lock-screen privacy works; unit tests for scheduling and reconcile logic.
Security: payloads contain no names/doses; background isolate opens the DB without exposing the key.
```

## PHASE 4: Today screen (Day view)

```
PHASE 4: the signature screen. Follow spec 3.1 and the demo exactly.

Build:
- Header: capsule logo + wordmark, bell (preview reminder) and Aa (simple mode) buttons, settings entry; greeting in Fraunces; "N pills left in today's tray"; Day/Week segmented control (Week disabled for now).
- Tray: four compartments with open / closed-with-lid / done-lid states, the "Now" tag on the current slot, tap to select. Detail list below with dose cards tinted by pill colour, Taken and Snooze 10m buttons, "Taken 8:05 AM" state, Skipped state.
- Motion: pill fall-out 380 ms before the state commits; lid drop 550 ms with overshoot when a compartment completes; the next pending compartment auto-selects; sway on overdue pills in the open compartment; reduced-motion fallback.
- Feedback: light haptic on Taken; "clack" sound (bundled asset, off-switch in settings); Undo snackbar 4.2 s; no confirmation dialogs.
- Empty state "Today's tray is empty. Nicely done."
- Missed doses and "Taken earlier" exactly as in spec 3.13 (missed card with I took it / Skip, missed tag and berry border on the compartment, time-picker sheet limited to today, "N min late" label, planned time never overwritten, grace window setting).
- Simple mode (about 1.25x scale and larger targets).
- Several medicines at the same time exactly as in spec 3.20: compact tray grid with 4 or more pills, group header with Take all / I took them all, a single Undo for the whole group, per-medicine stock and late/missed tracking. Tests as listed in 3.20.
- Yesterday segment on Today and the day detail sheet (spec 3.21) may be stubbed with a clearly marked placeholder until Phase 7; the data model must already support them.
- People row on Today (spec 3.16): the active person's name must be obvious ("Mom's tray" title), and switching must be one tap.
- Accessibility labels like "Afternoon, 1 pill, Amlodipine due now".

Tests: widget tests for all three compartment states, take/undo flow, slot auto-advance; goldens light/dark at text scale 1.0 and 1.5.
Design fidelity: screenshots vs demo for: morning done, afternoon due, all done, simple mode.
Acceptance: a person can open the app, take every pill of the day, and see all lids close, with reminders still correct afterwards.
```

## PHASE 5: Medicines, onboarding, settings

```
PHASE 5: Medicines tab, add/edit form, onboarding, settings, app lock.

Build:
- Medicines list per spec 3.3 (pill swatch, stock as a row of mini pills max 14 then "+N", Low tag at <=5 days, expandable plain-language detail, Refill button placeholder that will open the pharmacy sheet in a later phase).
- Add/edit medicine sheet as in the demo: live pill preview, name, strength, colour swatches, shape, times of day (maps to Schedule), stock stepper. Input validation and length limits.
- Onboarding (3 steps) as in the demo: animated empty tray, "What's in your box?", reminder times + permission explanation card. Skippable. Selected medicines are saved to the real database.
- Settings exactly as in spec 3.11: a SHORT home list (account card, a red 'Fix' card only when reminders are at risk, People, Reminders, Refills and pharmacy, Privacy and security, Backup and data, Appearance, Help and about) where each row shows a one-line summary and opens a small full-screen page; the rarely used reminder options sit under a collapsed 'Advanced' row; no permission-status rows in normal use. Include Report a problem (3.18), About and the medical disclaimer (3.19), Delete all data on this phone, Export my data, the app lock and the battery-reliability guide. Developer options (load and clear sample data, previews) are hidden until the version line is tapped 7 times, exist only in debug builds, and are compiled out of release builds, proven by a test. Sign in, Sign out and Delete account appear only as the guest state in this phase; they become functional in Phase 10. Tests: navigation between the home and every page, the Fix card appears only when a permission is missing, the Advanced row expands and collapses, and the hidden developer options.
- People on this phone exactly as in spec 3.16: Person model with personId on every person-scoped table, the people row on Today/Medicines/Insights, add/rename/remove flows, empty states, owner cannot be removed, maximum 6 people. Everything in the UI is scoped to the selected person. Tests: switching person scopes tray/medicines/insights; removing a person deletes their data and cancels their reminders; backup round trip with several people; markup stripped from names.
- Encrypted backup and restore exactly as in spec 3.15: passphrase-based authenticated encryption with a versioned header, share-sheet export and file-picker import, preview before replace, transactional restore, strict validation, 30-day nudge. Choose the KDF and parameters from current guidance and a maintained package (check pub.dev); state your choice and parameters in the report. Tests: round trip, wrong passphrase, tampered file, truncated file, wrong version, oversized file, malformed fields, failed restore leaves data untouched, reminders rescheduled after restore, no plaintext or key in logs or temp files.
- Appearance and formats exactly as in spec 3.24 (Theme System/Light/Dark, Time format System/12/24 applied to every displayed time through ONE formatting function, 2 x 2 tray at text scale 1.3+, centred 560 dp column on tablets, portrait-only phones); the as-needed daily maximum and its confirmation per spec 3.26; and the per-medicine 'Keep my home time' option plus the Settings 'If my time zone changes' control per spec 3.25. Tests: every time string respects the chosen format; the tray at 200% text on a 360 dp phone; the limit confirmation; the time zone choice.
- Refill flow exactly as in spec 3.23: the Today running-low card, Low and Ran out tags, the Refill sheet (My pharmacy, nearby pharmacy cards with only Call and Directions, I refilled stepper, Remind me tomorrow), the Refill alerts settings, My pharmacy storage (encrypted), and Fix stock. The nearby list may use sample data until Phase 8 provides real results; mark it clearly.
- Medicine detail actions exactly as in spec 3.14: edit (applies from now on, never rewrites history), pause (until resume or a date), finish, delete (archive with restore from Settings; permanent delete needs a second confirmation). Tests: edit/pause/resume/finish/delete/restore/purge and that tray, counts and reminders only use active medicines.
- Home-screen widget and sign-in are NOT in this phase.

Security: app lock works on cold start and after backgrounding (configurable delay); delete-all removes the database, key, scheduled notifications and settings; export writes only to the user-chosen location via the share sheet.
Tests: form validation, schedule creation, delete-all, app-lock flow. Goldens for each screen/state; screenshots vs demo.
```

## PHASE 5B: Easy mode for older adults

```
PHASE 5B: Easy mode exactly as in spec 3.27 and the demo (Settings, Easy mode; the wizard; the Easy home; the Help tab; the full-screen reminder; the helper PIN). It is a mode of the same app and database, not a second app.

Build:
- The 4-step helper setup wizard with validation (helper name, helper phone, 4-digit PIN) and the reminder checks with Fix buttons and a test reminder.
- The Easy home with the Take now card (one huge "I took it" for the whole group, single Undo), the missed card (Yes I took them / No skip them, "Not sure? Call {helper}"), the persistent "Taken. Well done!" card with Oops undo (no vanishing snackbars), and the Today list. Two tabs only (Today, Help). Hide everything in the hidden list of 3.27.
- The Help tab: Call {helper} (opens the dialer), Read today's pills aloud (system text-to-speech; check which languages and voices are available and report), and the For helpers link that asks for the PIN and opens helper settings (change contact, test reminder, back to Easy mode, turn off).
- The full-screen reminder page and the heads-up notification that opens it. Research current Android rules for full-screen intents (they are restricted for apps that are not calling or alarm apps) and Play policy; default to the heads-up notification with large actions; report your findings and ask me before declaring any special permission.
- The PIN: salted slow hash in the secure store, 5 wrong tries lock for 30 seconds then longer, reset through the phone's own lock (device credential), never by email.
- Interface rules from 3.27: text 1.5 to 2 times with high contrast, tap targets 56 to 64 dp (72 dp for I took it), no hidden gestures, plain words, pills by name plus colour plus shape, every action reversible.
Tests: wizard validation; Easy mode on and off; nothing from the hidden list is reachable; PIN lockout and reset; I took it for a group of three and Undo; missed card Yes and No; the notification opens the full-screen page; text-to-speech content; layout at 200% text on a 360 dp phone; goldens light and dark; screenshots next to the demo.
Also write a short usability test script for 3 to 5 older adults (tasks in 3.27) and tell me what to observe. Security checklist as always.
```

## PHASE 6: Week view and refill ritual

```
PHASE 6: Week view (spec 3.2). 7 days x 4 slots grid of mini compartments; today's column live; empty future days; "Refill tray" button fills the week with the staggered pill-drop animation (450 ms each, 45 ms x (day*4+slot) delay) and the clack sound; the card text states from the demo; schedule a "refill by Saturday evening" reminder (through the reminders service). Persist "filled until" state in the database. Reduced-motion fallback. Tests, goldens, screenshots vs demo. Security checklist as always.
```

## PHASE 7: Insights and doctor report

```
PHASE 7: Insights (spec 3.4) and history (spec 3.21): tappable days, day detail sheet, logging a forgotten dose within 7 days marked 'edited', Yesterday on Today, edits shown in the PDF. Stats (streak, % taken, missed), the 14-day grid (four bars per day; filled taken, outlined missed, grey pending), the pattern insight computed from real data with a "Turn on" action that adds a follow-up reminder 15 min later, and the 30-day PDF report (name, medicines, adherence by day, disclaimer footer) via the pdf/printing packages and the share sheet. The report is generated on-device and never uploaded. Unit tests for streak and pattern logic with fixed fixtures; goldens; screenshots vs demo.
```

## PHASE 8: Pharmacies and medicine information

```
PHASE 8: pharmacy sheet (spec 3.7, reused by the refill sheet in 3.23: each result is an info card with exactly Call and Directions) and medicine info.
- Pharmacy finder using Google Places (or Mapbox; ask me which and for the key setup). Request location only when the user taps Refill/Find pharmacy ("while in use"), handle denied/off/no-network/empty results with clear messages. The API key is restricted to the app (package name + SHA-1) and injected through --dart-define; nothing sent to the provider except the search query and coarse location needed. Show name, distance, open/closed, Call and Directions (open the maps app).
- Medicine info: bundled JSON asset of about 150 common Indian brand names mapped to generic name and plain-language summary (I will review the content for accuracy; mark every entry "informational, not advice"); fallback to a public drug API only if I approve one. Friendly empty state.
Security: no user medicine list is ever sent to any third party; confirm in the report exactly what leaves the device. Tests with mocked network; goldens; screenshots.
```

## PHASE 9: Scan to add (printed and handwritten)

```
PHASE 9: scan exactly as in spec 3.28 and the demo (scan sheet, triage, consent, review with image snippets, type it instead). Assist, never automate: nothing is added until the person ticks "I checked this" on each line.

Build:
- Capture with a document scanner flow (crop, flatten) and preprocessing; on-device text recognition for printed text; camera permission requested in context; images processed in memory and never stored.
- The triage step using the share of words that match the medicine list (tune the threshold on the test set; use confidence values only if the package really exposes them).
- The shorthand parser (1-0-1, OD, BD, TDS, QID, SOS, HS, AC, PC, x 5d, "after food") and the fuzzy matcher (edit distance plus phonetic) against the bundled Indian brand and generic list, returning the top 3 candidates.
- The review screen with the real cropped image of each line next to the result, status with icon and words, candidate chips, parsed schedule, mandatory "I checked this", Type the name, the duplicate-ingredient warning, and "Add N medicines". The Type it instead search with live suggestions and "Use 'x' as typed" (sanitised).
- The consent sheet and a settings switch "Ask me every time". NO network call may happen without consent (prove with a test). The AI reading path itself is Phase 9.1; until then "Read with AI" must say it is not available yet and offer Type it myself.
- Build an evaluation harness and a test set of 30 to 50 prescriptions (printed and handwritten; ask me for samples and never commit real patient data). Report per field: medicine name exact and in top 3, strength, frequency, duration, share of lines marked uncertain, and the share of wrong lines marked "Looks right" (must be near zero). Do not claim accuracy beyond the measured numbers.
Tests as listed in 3.28, goldens, screenshots next to the demo. Security checklist as always.
```

## PHASE 9.1: AI reading of handwriting (optional, after Phase 9 and my approval)

```
PHASE 9.1: the AI reading path from spec 3.28. Before writing code, ask me: which provider and model, where the backend runs (for example Firebase Cloud Functions), the budget, and whether I accept sending cropped prescription photos to that provider. Then:
- Backend proxy: authenticated with app attestation, rate limited, accepts only a cropped image under a size limit, strips metadata, stores and logs nothing, timeouts, no secrets in the app. Check the provider's CURRENT data-retention and zero-data-retention terms and report them verbatim in your report with links.
- Prompting: strict JSON schema per line (raw text, medicine name, up to 3 candidates, strength, frequency, duration, confidence), instruct the model to answer "illegible" instead of guessing, low temperature. Validate the response against the schema in the app and on the server; discard malformed output.
- App side: consent first (never skip), progress state, errors (offline, timeout, rate limit) with a clear fallback to Type it myself, results go through the same fuzzy matching, parser and review screen. Never auto-add.
- Evaluate on the same test set as Phase 9 and compare with on-device only. Report the real numbers and the cost per scan, and tell me honestly whether this path is good enough to ship.
Security checklist and a threat model for the proxy (abuse, key leakage, prompt injection through image text, cost attacks).
```

## PHASE 10: Firebase and family mode

```
PHASE 10: optional accounts and caregiver mode (spec 3.5). Ask me before creating the Firebase project.
- Guest mode stays the default. Sign-in only when linking family (Google sign-in first).
- Link via invite code with expiry; either side can revoke at any time. The patient controls whether medicine names are shared (default: only taken/missed status).
- Firestore data model that syncs ONLY what the patient allows. Security rules written with least privilege (owner and linked caregiver only, field-level validation, no public reads), unit-tested with the Firebase emulator. Enable App Check. Restrict API keys.
- FCM push for "dose is late by N minutes" (threshold 10/15/30) and caregiver "nudge"; use server-side logic (Cloud Functions) where needed; no secrets in the client.
- Family screen exactly as in the demo (mini tray, missed card, nudge/call, threshold selector, who-can-see-what card).
- Account states per spec 3.17: signed-in account card, Sign out (confirmation, clears tokens and cached cloud data, keeps local data), Delete account (typed DELETE, re-authentication if the session is old, deletes the account and all cloud data via a server-side function, informs linked members, leaves local data and backups alone). Check current Apple and Google Play account-deletion requirements and report them.
- Easy mode and Family: the setup wizard's 'Tell them if pills are missed' switch must create or reuse a caregiver link (spec 3.5 and 3.27); a missed dose on the senior's phone alerts the helper.
Security: emulator rule tests included in CI; threat-model notes in the report (what a malicious linked caregiver or an attacker with an invite code could do); account deletion removes cloud data.
```

## PHASE 11: Widget, languages, hardening, release

```
PHASE 11: home-screen widget (next dose + Taken tap that works without opening the app and honours the lock-screen privacy setting), English/Hindi/Gujarati localisation (arb files; review text with me), an accessibility audit with TalkBack (fix everything found), performance pass (frame times on the tray animations on a mid-range phone), release hardening (obfuscation verified, no debug flags, signing set up without committing keys, Play Data Safety form draft, privacy policy draft flagged for legal review), final README with demo GIF, architecture diagram, and a "design decisions" section. - Widget person configuration per spec 3.16 (default owner; name only when the privacy setting allows).
- Legal and store readiness per spec 3.19: privacy policy, terms and licences pages wired in; Play Data Safety and App Store privacy details drafted to match real behaviour; an account-deletion web page or form if the stores require one; medical disclaimer shown in onboarding, About and the doctor report. Flag everything a qualified person must review.
Provide a final security review against the Master rules.
```
