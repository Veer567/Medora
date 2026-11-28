# MediRem 2.0: build spec for the IDE agent

Flutter app (Android first, iOS second). A medication companion built around **one idea: the app is a pill organizer tray.** The approved visual reference is the HTML demo `docs/reference/medirem-demo.html` (open it in a browser and read its source). When this spec and the demo disagree, ask; otherwise the demo wins on visuals and this spec wins on behaviour.

## 1. Product rules

- Local-first: the on-device database is the source of truth. Cloud is only for sync and caregiver features.
- Guest mode by default. Ask for sign-in only when linking family.
- Reminder reliability beats everything else. Build and test it first.
- It is a reminder tool, not medical advice. Show a disclaimer in onboarding and in the report footer. Interaction warnings read "check with your doctor", never a verdict.
- No brand colour. The interface is paper and ink; **colour comes from the medicines' own pill colours.**

## 2. Design system

### Colour tokens (ThemeExtension, light and dark)

| Token | Light | Dark |
|---|---|---|
| bg | #F2EFE7 | #161512 |
| card | #FBF9F3 | #201F1B |
| ink | #1A1A18 | #F1EEE6 |
| mute | #6B685E | #9C988B |
| line | #DDD8CB | #34322C |
| tray | #E6E1D4 | #2A2823 |
| lid | #CBC4B1 | #46423A |
| on (text on ink) | #F2EFE7 | #161512 |
| ok | #2F7D4F | #6FCF97 |
| soon | #8F5700 | #F0B04A |
| miss | #B4233F | #FF7A93 |
| mark (the only highlight) | #FFE066 | #FFE066 |

Status colours (ok, soon, miss) always come with an icon; never rely on colour alone.

### Pill colours (user-pickable per medicine)
Cream #EDE7D6, amber #E8A33D, blue #4F7CAC, rose #E27D8F, green #7DB36B, lime #C9C34A, lilac #B493D9. Shapes: `capsule` (two-tone, 2:1), `tablet` (circle), `oval`. Draw them with `CustomPainter`, rotated -35 degrees, with a thin dark outline so pale pills stay visible. A medicine's colour tints its dose card at about 20% over `card`.

### Typography
- Headings: **Fraunces** 700, letter-spacing -0.02em (screen titles, compartment names, sheet titles).
- Body and UI: **DM Sans** 400/500/700.
- Scale: title 30, section 17, body 15, small 13, micro 10 (all-caps, tracked).
- Support system text scaling. "Simple mode" sets the scale to about 1.25 and enlarges tap targets.

### Shape and spacing
Radii: tray 22, compartment 15, card 18, buttons fully rounded (pill). Minimum tap target 44 dp. Borders are 1.5 dp `line`; the selected compartment uses a 2 dp `ink` border. Flat surfaces, no gradients, no drop shadows (except the notification banner).

### Motion and feedback
| Event | Spec |
|---|---|
| Lid closes (last pill in a compartment taken) | Lid drops from above, 550 ms, overshoot curve (0.3, 1.5, 0.5, 1) |
| Pill taken | Pill falls 46 px, scales to 0.5, fades, 380 ms, then state is committed |
| Overdue pills (open compartment, dose time passed) | Gentle sway, 1.8 s loop, rotation -35 to -18 degrees and 3 px lift |
| Week refill | Pills drop into cells, 450 ms each, stagger 45 ms x (dayIndex*4 + slotIndex) |
| Sound | Short "clack" on lid close and on refill (triangle wave, 220 Hz down to 70 Hz over 80 ms, gain 0.18, 120 ms decay). Respect the system silent mode and a settings toggle. |
| Haptic | Light impact on Taken |
| Undo | Snackbar with Undo for 4.2 s after take or skip. No confirmation dialogs. |
| Reduced motion | Replace all animations with instant state changes. |

## 3. Screens

Bottom navigation, five slots: **Today, Medicines, [Scan capsule button], Insights, Family.** The scan button is a two-tone capsule (amber left half, ink right half), 76x52, raised 22 px above the bar, with a 4 px card-coloured outline.

### 3.1 Today (Day view) - the signature screen
- Top bar: capsule logo and "MediRem" wordmark; bell button (preview or test reminder) and "Aa" simple-mode toggle.
- Greeting: date in small text, then "Good afternoon, {name}" in Fraunces, then "N pills left in today's tray".
- Segmented control: Day | Week.
- **Tray**: four equal compartments in a rounded `tray` container (Morning < 12:00, Afternoon 12:00-17:00, Evening 17:00-21:00, Night 21:00 or later; make the boundaries configurable).
  - Each compartment shows its name; the compartment for the current time slot also shows a yellow "Now" tag.
  - **Open** (selected): shows its pending pills with their names, stacked.
  - **Closed with pills**: a lid showing the next dose time and "N pills".
  - **Done**: a lid with a check icon and "done".
  - Tapping a compartment selects it (opens its lid) and updates the list below.
- Below the tray: the selected slot's name, then one **dose card** per dose: pill swatch, medicine name, strength, time and note. Pending doses show **Taken** (filled ink) and **Snooze 10m** buttons; taken shows "Taken 8:05 AM" with a check; skipped shows "Skipped".
- When the last pill in a compartment is taken: lid-close animation and sound, then the next compartment with pending doses becomes selected.
- Empty state: "Today's tray is empty. Nicely done."

### 3.2 Today (Week view)
- Header "This week's tray", subtitle "Week of {date}".
- Grid: 7 day columns x 4 slot rows of mini compartments with day and date headers; today's column is live (check on done slots, pills on pending).
- Days that are not yet filled are empty. A card below says "6 days still empty" with a **Refill tray** button; after refilling it says "Tray filled for 6 days. Next refill: Saturday evening." and a refill reminder is scheduled.
- After a prescription scan, "Fill my tray" opens this view with the pills dropping in.

### 3.3 Medicines
- Title, "N active. Tap one to read it in plain words."
- One card per medicine: pill swatch, name, strength, "N left, about D days", an OK or Low tag (Low at 5 days or fewer), and a row of mini pills showing remaining stock (maximum 14, then "+N").
- Tap to expand: generic name, a plain-language summary, and (if Low) a **Refill, find pharmacy** button that opens the pharmacy sheet.
- Add and edit medicine form: name, strength, pill colour and shape, schedule, notes (for example "after dinner"), starting stock.

### 3.4 Insights
- Three stats: day streak, doses taken %, missed count.
- **14-day grid**: each day is a column of four small bars (morning to night). Filled ink = taken, outlined miss colour = missed, grey = still to come. Weekday labels underneath, with a one-line legend.
- Insight card (warn border): the pattern in plain words, for example "4 of your 5 misses were after 6 PM", with a **Turn on** action that adds a follow-up reminder 15 minutes later.
- **Export 30-day report for my doctor** produces a PDF (name, medicines, adherence by day, footer disclaimer) and opens the share sheet.

### 3.5 Family
- "Asha's tray": a live mini tray (four compartments: done, missed, pending, pending) with a Live tag and "Last dose logged" time.
- Missed-dose card (miss border): "{medicine} not logged. Due at 1:30 PM, now 10 minutes overdue." Actions: **Send a nudge** (push to the patient), **Call**.
- Late-alert threshold selector: 10, 15 or 30 minutes.
- "Who can see what" explanation card; the patient controls whether medicine names are shared.
- Link flow: invite code or link; either side can revoke at any time.

### 3.6 Scan sheet (bottom sheet from the scan button)
1. Camera viewfinder with a scanning line and "Reading handwriting and printed text...".
2. Review: "Found N medicines" with a "Check each one" prompt. Each result shows its pill swatch, name, schedule text and a confidence tag. Low-confidence rows are editable before adding.
3. Warning card for duplicate active ingredients (for example two paracetamol brands), wording as in section 1.
4. **Fill my tray** adds the medicines and schedules, then opens the Week view with the fill animation. **Cancel** closes.

### 3.7 Pharmacy sheet
Title "Nearby pharmacies". Each row: name, distance, open or closed with hours, an Open/Closed tag, **Call** and **Directions** buttons. Data from Google Places (or Mapbox); handle empty results, no location permission, and no network with clear messages.

### 3.8 Reminder notification
Actionable notification showing the pill swatch, medicine and strength, and "Your 1:30 PM pill". Actions: **Taken**, **Snooze**, **Skip**, all working without opening the app. The in-app preview banner slides from the top and auto-dismisses after 9 seconds.

### 3.9 Onboarding (3 steps, full screen, skippable)
Top: three progress segments and a "Skip" text button. Bottom: Back (soft) and a primary ink button.
1. **Welcome**: headline "Your pill box, in your pocket." (Fraunces, about 37 px), one line of body text, a four-compartment tray where one pill drops into each compartment in sequence (600 ms, 250 ms stagger), and an optional "What should I call you?" field. Button: "Let's fill yours".
2. **What's in your box?**: option chips for common medicines, each with its own pill swatch (multi-select, selected = 2 dp ink border), plus a "Scan a prescription instead" soft button that leaves onboarding and opens the scan sheet. Button: "Continue". Selected medicines are saved on finish.
3. **When should I remind you?**: a card with the four slots, each with a time and -30 / +30 minute buttons, and a warning-border card "One thing to allow" that explains, before the system prompts appear, why notifications and the alarms-and-reminders setting are needed, and mentions the battery setting on Xiaomi, Oppo and Samsung phones. Button: "Open my tray".
The permissions themselves are requested afterwards, one at a time, in context.

### 3.10 Add / edit medicine (bottom sheet, v2)
Order: live preview card (pill and name); Name; Strength; Colour swatches (seven pill colours); Shape (Capsule, Tablet, Oval); **Dose** (amount stepper in half steps from 1/2 to 10, unit picker: tablet, capsule, ml, drop, puff, injection, patch, sachet; default 1 tablet; labels use correct singular/plural, for example "1/2 tablet", "2 tablets", "5 ml"); **Only when needed** switch; then either the **As-needed block** or the **schedule block**; **Instructions** (presets: With food, After food, Before food, Empty stomach, At bedtime, plus a free text field); **Stock** stepper in the chosen unit (steps of 5); Add to my tray / Cancel.
- **Schedule block** (when "Only when needed" is off): "When do you take it?" quick-start chips for the four slots (each adds that slot's default time), one editable time row per dose using the system time picker (5-minute steps) with a remove button, and "+ Add another time". Each medicine keeps its own exact times, independent of the global slot times; the slot a dose lands in is derived from its time. Then **How often**: Daily (default), Some days (weekday chips), Every N days (stepper, 2 to 30), For N days (stepper, 1 to 60, shows "Last dose: <date>. After that it moves to Finished.").
- **As-needed block**: no times and no reminders. It appears in an "As needed" section on Today with a **Log a dose** button and "last logged ..." text. Optional "Wait between doses" in hours (0 = no limit); only the user's prescription value is shown, the app never suggests an interval.
- Taking a dose (or logging an as-needed dose) decrements stock by the dose amount; Undo restores it. Days left = stock / (doses per day x amount); as-needed medicines show only the remaining count and a Low tag at 5 or fewer.
- Medicine cards show the schedule summary and dose ("Mon, Wed, Fri · 2 tablets"). The Week grid only shows a medicine on the days its rule applies.
- Validation: a name is required; scheduled medicines need at least one time, and "Some days" needs at least one weekday. Show a short message; never fail silently. Edit mode adds Pause, Finish course and Delete (see section 8, item 6).

### 3.13 Missed doses and logging a past dose
- **Missed state.** A pending dose becomes **Missed** after a grace window (default 60 minutes; Settings, 15 to 240 minutes in 15-minute steps). It stays visible and keeps its compartment's lid open until the person resolves it.
  - Dose card: berry outline and tint, an alert icon with "Missed at 8:00 AM" (text and icon, not colour alone), and two actions: **I took it** (opens the time picker) and **Skip**. Neutral help line: "Not sure what to do about a missed dose? Ask your pharmacist or doctor." The app never says whether to take a late dose or how much.
  - Tray: a compartment containing a missed dose shows a berry "Missed" tag in place of "Now", a berry border, and "N missed" on its lid when closed. The Today subtitle adds "· N missed".
  - Insights counts a dose as missed only if it was never resolved by the person (a late "I took it" is a late dose, not a miss).
- **Taken earlier.** Pending doses show a small underlined link **Taken earlier...** under the buttons, and taken doses show **Change time**. Both open a sheet: "When did you take it?", the medicine and planned time, a time picker limited to today and not in the future, and Save / Cancel. Saving a time on a pending dose logs it as taken (stock decreases once); changing the time of an already-taken dose does not change stock.
- **Planned vs actual.** Always store the planned time and the actual time separately. A dose taken more than 15 minutes after the planned time shows "Taken 8:20 AM · 20 min late" and counts as late in adherence statistics; the planned time is never overwritten.
- **Skip** is available from the missed card, and Undo is offered after Taken and Skip but not after a time edit.

### 3.14 Medicine detail: edit, pause, finish, delete
Tapping a medicine card expands it (generic name, plain-language summary, refill button when low). It then shows a row of actions that depend on the status. Statuses: **active, paused, finished, archived**.
- **Edit** (active and paused): opens the add form pre-filled ("Edit medicine", button "Save changes"). Edits apply **from now on**: past and taken doses are never changed. Pending doses whose time is no longer in the schedule are removed; new times create doses only for later today and future days. Reminders are rescheduled.
- **Pause**: a sheet with "Until I resume" or "Until a date" (date must be after today). A paused medicine leaves the tray and the as-needed list, has no reminders, shows a "Paused" or "Paused until 30 Nov" tag, and offers **Resume**. It resumes automatically on the chosen date; resuming creates only the remaining doses for today.
- **Finish** (confirmation sheet): for courses or medicines the person has stopped. Reminders stop, history is kept, the medicine moves to a **Finished** section at the bottom of the list and offers **Restart**. A "For N days" course finishes automatically after its last dose (the app asks "Course complete?").
- **Delete** (confirmation sheet, berry button): archives the medicine. It disappears from the tray and the list, reminders stop, history is kept. **Settings, Deleted medicines** lists archived items with **Restore** (back to the previous status) and **Delete forever** (second confirmation: removes the medicine and all of its history).
- Counts, the tray and the Week view only include active medicines.

### 3.15 Backup and restore (encrypted, no account needed)
Why: guest mode, an encrypted local database and disabled Android backups mean a lost or replaced phone would otherwise lose everything.
- **Entry points.** Settings, Backup block ("No account and no cloud copy. Last backup: never / date", buttons **Back up now** and **Restore**); and a dismissible **nudge card** at the top of Today ("Back up your tray") shown when there has never been a backup and at least one dose has been logged, then again every 30 days. "Later" hides it for that period.
- **Back up.** A sheet explains that the backup is locked with a passphrase only the user knows and that a forgotten passphrase cannot be recovered (bold, plain words). Fields: passphrase (at least 8 characters) and confirmation, with a tip that a few random words are easier to remember than symbols. **Create backup** shows a short "Locking..." state, then "Backup ready": the file is saved through the phone's share sheet (suggested name `medirem-backup-YYYY-MM-DD.mrbackup`) and the person is told to keep it somewhere reachable from a new phone. The demo shows the encrypted text with a Copy button instead of a file.
- **Restore.** Choose the file (demo: paste the text) and enter the passphrase. The app opens it, shows a summary ("Found 4 medicines and 7 doses from 23 Nov") and only then offers a berry **Replace this phone's data** button. Nothing changes until that confirmation. A wrong passphrase, a damaged or tampered file and an unknown version all give the same single message ("That passphrase or backup didn't work"); never reveal which.
- **What is inside.** People (profiles), medicines, schedules, dose history, as-needed logs and relevant settings (name, slot times, grace window, sound). Never the database key, the passphrase, tokens or any account data.
- **Cryptography.** Authenticated encryption (AES-256-GCM) with a random salt and nonce per backup and a key derived from the passphrase with a memory-hard KDF (Argon2id) if a well-maintained Flutter package exists, otherwise PBKDF2-HMAC-SHA256 with the iteration count recommended by current OWASP guidance (verify the current figure; the demo uses PBKDF2 with 310,000 iterations because browsers do not offer Argon2). Use a versioned header (`MRBK1`) so formats can change later. Never store the passphrase. Never write an unencrypted copy anywhere, including temporary files and logs.
- **Validation on restore.** Reject files over a size limit, wrong version, or malformed content; check types and ranges of every field; escape or strip markup from text fields; limit counts (for example 500 medicines, 20,000 dose events); restore inside a database transaction so a failure leaves existing data untouched; reschedule all reminders after a successful restore.
- **Onboarding copy.** Say plainly that there is no account and no cloud copy, and point to Backup.

### 3.16 People on this phone (profiles)
Decision: v1 supports several people on one device (for example "Me" and "Mom"), mainly for a parent who does not use a smartphone. Remote caregivers (spec 3.5) are a separate, view-only feature.
- **Model.** A `Person` row (id, name, isOwner). Medicine, Schedule, DoseEvent, AsNeededLog and the per-person parts of settings carry a `personId`. The owner ("Me", named in Settings) cannot be removed. Maximum 6 people. Names are user text: strip markup, limit to 24 characters.
- **People row.** On Today, Medicines and Insights, directly under the header: a chip per person (28 px avatar circle with the initial, then the name; selected = 2 dp ink border) and a "+" chip. Minimum height 44 dp. Switching person changes every view and selects the first compartment with pending doses. Colour is never used to tell people apart (pill colours already carry meaning); the initial and the name do.
- **It must always be obvious whose tray it is.** For anyone other than the owner the Today title reads "Mom's tray" (instead of the greeting), toasts add the name ("Telmisartan taken (Mom)"), and notifications and the widget carry the name.
- **Add person** (sheet): a name field and the line "Their reminders ring on this phone, labelled with their name." After saving, the new person's Today shows an empty state ("Nothing in Mom's tray yet" with **Add a medicine** and **Scan**). **Rename** and **Remove** live in Settings, People on this phone. Removing asks for confirmation, deletes that person's medicines, doses and scheduled reminders, and suggests making a backup first. Owner rename edits the Name field.
- **Empty and first-use states.** A person with no history shows "No history yet" in Insights instead of empty charts; the subtitle on Today reads "Nothing scheduled yet".
- **Notifications.** Notification IDs and channels are scoped by personId so people never collide; the text names the person ("Mom: 8:00 PM pill" style, using the lock-screen privacy rule below); Taken, Snooze and Skip act on the right person's dose. Reconcile and reschedule run for all people.
- **Lock-screen privacy.** With "Hide medicine names on the lock screen" on (default), a locked phone shows a generic text with no medicine name and no person name ("MediRem: time for a dose"); the full text appears once unlocked.
- **Widget.** Configurable per widget instance: choose a person (default: the owner). Shows that person's next dose; the name appears only when the privacy setting allows.
- **Insights, stock, as-needed, missed doses and the doctor PDF are per person.** The PDF shows the chosen person's name as typed by the user and is generated for one person at a time.
- **Backup (3.15).** Includes all people; restore replaces all of them; validate that every medicine's `personId` exists (otherwise assign it to the owner), cap the number of people, and sanitise names. "Delete all my data" removes every person.
- **Family tab.** Add a short explainer card: "On this phone, or on their own phone?" People without a smartphone are added from the people row; people with their own phone are linked for live status.
- **App lock and privacy.** One app lock covers all people; there is no per-person lock in v1 (say so in Settings).

### 3.11 Settings (bottom sheet from the gear on Today)
Name; toggles for Dark mode, Lid sound and Larger text; Reminder times (the same stepper rows as onboarding); a preview of the home-screen widget; a "Caring for someone?" account card with "Continue with Google" and "Stay a guest" (sign-in is never a blocking screen); Replay welcome; the medical disclaimer line. Additional production items: "Hide medicine names on the lock screen" (default ON), app lock (biometric or device credential), battery helper link, Export my data, Delete all my data (with a clear confirmation), and a short privacy note, the **People on this phone** block (section 3.16) and the **Backup** block (section 3.15).

### 3.12 Home-screen widget
Small card on the tray colour: pill swatch, "Next · 1:30 PM", medicine and strength, and a **Taken** button that works without opening the app. It honours the lock-screen privacy setting (shows a generic label when names are hidden).

## 4. Features, in build priority

**P0, build and verify first**
1. Local database and repositories (Drift): Medicine, Schedule, DoseEvent, CareLink.
2. Reliable reminders: timezone-aware scheduling, notification permission, exact-alarm handling for Android 12+ (check `canScheduleExactAlarms`, send the user to the system settings page when denied, fall back to inexact timing), reschedule after reboot, in-app guide for battery optimisation, notification actions that work while the app is closed. Test on at least 4 real devices with the app terminated.
3. Today tray with take, skip, snooze and undo, plus the lid animation and sound.
4. Medicines list, add and edit, stock decrement on take, low-stock state.

**P1**
5. Week view and refill ritual with its reminder.
6. Insights: 14-day grid, streaks, pattern insight, follow-up reminder.
7. Doctor PDF report.
8. Pharmacy finder sheet.
9. Simple mode, dark mode, accessibility labels (screen reader names for every compartment and dose), reduced-motion support.

**P2**
10. Scan to add (on-device OCR, review step, duplicate-ingredient warning, bundled drug list for Indian brand names and generics).
11. Family and caregiver mode (Firebase Auth, Firestore, FCM; security rules written and tested).
12. Home-screen widget.
13. Languages: English, Hindi, Gujarati.

## 5. Architecture and packages

Feature-first folders (`core`, `data`, `features/{today,week,medicines,insights,family,scan,reminders}`), Riverpod for state, `go_router`, Drift, `flutter_local_notifications` plus `timezone`, `workmanager`, `google_mlkit_text_recognition`, `pdf` plus `printing`, `home_widget`, Firebase (`firebase_auth`, `cloud_firestore`, `firebase_messaging`). Check pub.dev for current versions before pinning. Tray state is derived from DoseEvent rows; no separate tray store.

## 6. Quality bar
- Unit tests for schedule generation, slot assignment, stock days-left, streaks and the miss-pattern insight.
- Widget tests for the tray (open, closed, done states) and golden tests for light and dark.
- CI on GitHub Actions (analyze, test, build APK).
- README with demo GIF, architecture diagram and a "design decisions" section (why the tray, why no brand colour).

## 7. Out of scope for v1
In-app purchases, ordering medicines online, doctor accounts, and any dosing advice.

## 8. Known gaps: decide and design BEFORE building (found in the demo audit)

These are not in the demo. Items 1 to 7 change the data model or core flows, so settle them before Phase 2 (data layer) and Phase 4 (Today).

1. **Dose amount and unit.** Support "2 tablets", "half a tablet", "5 ml", "10 drops", "1 injection". Add `doseAmount` and `unit` to Medicine/Schedule; stock decrements by the amount taken, not by 1. The demo's form has no field for this.
2. **Frequency and duration.** Every day, certain weekdays, every N days, "for N days" (antibiotic courses) and "until the stock runs out". The data model has `daysOfWeekMask`, `startDate`, `endDate`; the form needs the controls.
3. **As-needed (PRN) medicines.** No scheduled reminders; a "Log a dose" button, a note on the last time taken, and an optional minimum interval warning ("last taken 2 h ago").
4. **Missed doses.** The demo has no missed state. After the configurable window, a pending dose becomes Missed: berry outline on the card, "Missed at 1:30 PM", actions **Take now** and **Skip**, and a count in Insights. Wording stays neutral; never tell the user what dose to take.
5. **Log a past dose.** "I took it earlier": a time picker on Taken, and editing a logged time within the last 24 h. Snooze stays temporary: a snoozed dose keeps its planned time (adherence uses the planned time) and shows "snoozed until X".
6. **Edit, pause and delete a medicine.** Spec 3.10 mentions edit mode; the demo has none. Add edit, delete (with confirmation) and pause (for travel or a hospital stay). Changing times reschedules reminders.
7. **Multiple people on one phone and who may edit.** Many users manage a parent's medicines who may not have a smartphone. Decide: (a) profiles on one device ("Asha's tray", switch at the top of Today), (b) remote caregivers who can only view status, (c) remote caregivers who can also edit the schedule. Pick the model before Phase 10; it affects the data model (add a Person table and personId on Medicine).
8. **Backup and restore.** Guest mode, an encrypted local database and Android backups turned off mean a lost or replaced phone loses everything. Provide an encrypted export/import file and, optionally, account sync as backup. Say this clearly in onboarding.
9. **Refill flow.** After "Refill", the user needs "I refilled" to enter a new stock count; a configurable low-stock threshold (default 5 days).
10. **Instructions field.** "With food", "empty stomach", "after dinner" as a short note chosen from presets or typed; it shows on the dose card and in the notification.
11. **Duplicate check on manual add.** Warn when the name or generic matches an active medicine (the demo only does it after a scan).
12. **Double-tap guard.** Warn if the same dose was marked taken in the last few minutes, or if the previous dose of the same medicine was logged less than a configurable interval ago. Wording: "You logged this 20 minutes ago. Log it again?"
13. **Empty and error states.** No medicines yet, no insight data yet (first days), notification permission denied, exact-alarm permission denied, location denied, offline, and a failed scan.
14. **Slot times vs slot boundaries.** Slots are defined by clock boundaries (Morning < 12:00 and so on) while the default time per slot is editable. Constrain each default time to its own slot's range so a "Morning" default cannot land in the afternoon.
15. **Slot default times are only quick-start values.** Changing them in Settings does not move existing medicines' times (each medicine keeps its own times); say so in the Settings text.

### Fixed in the demo during the audit
- Snooze moved any dose into the afternoon and changed its planned time; it now keeps the planned time and shows "snoozed until". Snooze appears only on due doses.
- Dose IDs could collide once a medicine had more than four times per day.
- The duplicate-ingredient warning contained a dosing figure ("under 4 g a day"); it now says to check with a doctor or pharmacist.
- The Family missed-dose card named the medicine, which contradicts the default privacy setting; it now says "An afternoon dose isn't logged" and shows names only if the patient allows it.
- Small tray labels were about 9 to 10 px and the lid caption had low contrast (3.2:1 light, 3.5:1 dark); labels are now at least 11.5 px and the lid caption uses the ink colour.

### Accessibility notes still open
- Micro-labels in the tray (11.5 px) are still small for elderly users; Simple mode must scale them and may abbreviate slot names ("Aft.") so they do not clip. Verify at 200% text scale on a 360 px wide phone.
- Pills are told apart by colour AND shape AND the written name; keep all three, and never remove the name labels.
- Run a TalkBack pass in Phase 11 and fix what it finds.

### Decisions made after the audit
- **Multiple people on one phone: profiles on the same device in v1** (avatar chips at the top of Today, for example "Me" and "Mom"; notifications are labelled with the person; names stay hidden on the lock screen by default). Remote caregivers get view-only status in v1; remote editing is deferred and needs its own consent and security design. Add a `Person` table and `personId` on Medicine, Schedule and DoseEvent from the start.
- Gaps 1, 2, 3 and 10 are designed in section 3.10; gaps 4 (missed doses) and 5 (taken earlier) in section 3.13. Gap 6 (edit, pause, finish, delete) is in section 3.14. Gap 8 (encrypted backup and restore) is in section 3.15. Gap 7 (profiles for several people on one phone) is in section 3.16. Remaining lower-risk gaps: 9 (refill flow), 11 (duplicate check on manual add), 12 (double-tap guard), 13 (remaining empty/error states), 14 and 15 (slot time rules).
