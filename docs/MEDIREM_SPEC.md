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

### 3.6a Scan: see 3.28
The scan flow below is superseded in detail by section 3.28 (printed and handwritten prescriptions, triage, consent, review with image snippets, manual entry).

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

### 3.11 Settings (a short list that opens small pages)
Rule: the Settings home is a short list, never a wall of controls. Each row has a one-line summary of its current value and opens its own full-screen page (back button returns to the list) with at most about 8 controls. Opened from the settings icon (sliders, labelled "Settings") on Today; not a tab. Sheets (backup, add person, confirmations, report a problem, about) open on top of the pages.
**Home (about 9 items):**
1. **Account card:** guest ("You're using MediRem as a guest. Everything works without an account. Sign in only if you want to link family." plus **Sign in with Google**) or signed in (3.17), with the "Your name" field.
2. **Fix card, only when something is wrong:** a red "Reminders may be late" card with a **Fix** button when notification or exact-alarm permission is off or battery optimisation is blocking reminders. When everything is fine nothing is shown (no permission status rows).
3. **People** (summary: the names, 3.16)
4. **Reminders** (summary: the four times)
5. **Refills and pharmacy** (summary: "Alerts at 5 and 2 days")
6. **Privacy and security** (summary: lock-screen names, app lock)
7. **Backup and data** (summary: last backup)
8. **Appearance** (summary: theme and time format)
9. **Help and about** (summary: version)
**Pages:**
- **People:** list with Rename and Remove, "+ Add a person".
- **Reminders:** the four slot times (-30 / +30 steppers). Below them one row, **Advanced**, collapsed by default, that expands: count as missed after N min, your day starts at, remind me again (count and interval), reminder sound, vibrate, "If my time zone changes", Keep reminders reliable (battery guide), Do Not Disturb help.
- **Refills and pharmacy:** Refill alerts switch, the thresholds (10, 7, 5, 3, 2, 1 days), the time of day, and My pharmacy (3.23).
- **Privacy and security:** Hide names on the lock screen (default on), App lock.
- **Backup and data:** Backup block (3.15), Deleted medicines, Export my data, and **Delete all data on this phone** (red, last, confirmation sheet).
- **Appearance:** Theme, Time format, Larger text, Lid sound, Reduce motion (3.24).
- **Help and about:** Help and FAQ, Report a problem (3.18), Send feedback, Rate, Share; About MediRem, Medical disclaimer, Privacy policy, Terms, Open-source licences, Replay welcome; the version line. **Developer options** (load and clear sample data, preview a reminder, refill alert and time zone sheet) are hidden in debug builds only and appear after tapping the version line 7 times; they are compiled out of release builds.
**Rules to keep Settings small:** a setting almost everyone leaves at its default goes under Advanced; a setting that needs a paragraph to explain should be a smart default instead; no preview buttons or status rows in normal use; every row at least 52 dp high; switches use real switch semantics; destructive items are red and always confirmed. The home-screen widget is configured on the widget itself (3.12).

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

## 7. Out of scope for v1 (do NOT build; ask first)
In-app purchases, ordering medicines online, doctor accounts, dosing or medical advice of any kind, and:
- **Cycles** such as 21 days on and 7 days off, and **tapering** schedules (2, then 1, then half a tablet). Workaround: create separate courses.
- **Meal-anchored timing** ("30 minutes before breakfast"). v1 uses clock times, slot defaults and instruction chips.
- **Symptom, side-effect, blood-pressure or sugar logs**, doctor appointments, pet medicines, wearable apps.
- **Screenshot and recent-apps privacy blocking** (dropped by decision).
- **Crash reporting and analytics SDKs** (problems arrive through Report a problem; revisit later with explicit opt-in).
- **Remote caregivers editing someone's schedule** (view-only status in v1; spec 3.16).
- **Landscape or tablet-specific layouts** beyond the centred column (3.24).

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

### 3.17 Account: sign in, sign out, delete account
- **Guest is the default and fully functional.** The Sign in button appears only in Settings and where family linking needs it. Sign out and Delete account are never shown to guests.
- **Sign out** (confirmation): "Your tray stays on this phone. Family links stop syncing until you sign in again." Clears tokens and cached cloud data on the device; does not touch medicines or history.
- **Delete account** is different from **Delete all data on this phone**. It permanently deletes the account and all cloud data (links, synced status, push tokens), asks the user to type DELETE (and to re-authenticate if the session is old), states what stays on the phone, and cannot be undone. Linked family members are told the link ended. This must be reachable inside the app; also provide a web page or form for deletion requests where the app stores require it. Check current Apple and Google Play account-deletion and data-safety requirements before release and state what you found in the report.
- Deleting the account never deletes local backups the user saved.

### 3.18 Report a problem
- A sheet with: a category (A reminder didn't ring, Wrong time or wrong day, The app crashed or froze, Something looks wrong, Something else), a description (10 to 1000 characters), and a switch "Include device info" (default on) that shows exactly what would be included: app version and build, Android or iOS version, phone model, notification permission, exact-alarm permission, battery-optimisation status.
- Never included: medicine names, people, doses, history, backups, tokens or the database. No logs are attached unless the user opts in and can read them first.
- Nothing is sent silently. In v1 the button ("Review and send") opens the user's email app with the report prepared and addressed to the support address (decide and configure it); the user sees the whole message before sending. No backend is needed.
- Validation messages are short and specific ("Pick what went wrong", "Tell us a little more").

### 3.19 About and legal
About MediRem: one short paragraph and the version. Medical disclaimer text: "MediRem is a reminder tool. It doesn't give medical advice, doesn't diagnose anything and never tells you what dose to take. Always follow your doctor's or pharmacist's instructions." Privacy policy, Terms of use and Open-source licences open web pages or in-app pages; drafts must be reviewed by a qualified person before release. The Play Data Safety form and the App Store privacy details must match what the app really collects.

### 3.20 Several medicines at the same time
Very common (for example four pills at 8:00 AM). Rule: **a group is the set of pending doses for one person at one planned time.** Groups are derived, not stored; there is no new table.
- **Tray.** Up to 3 pending pills show with their names. With 4 or more, the compartment switches to a compact grid of up to 6 pills with the caption "N pills" (the names are on the cards below). The lid shows the earliest time and the total count.
- **Dose list.** When 2 or more doses share a time, a group header precedes their cards: the time, "N medicines", and a primary button **Take all** (all pending and not yet missed). If the group is missed, the button reads **I took them all** and opens the time picker once for the whole group. Individual cards keep their own Taken, Snooze, Skip and Taken earlier actions, so people can take them one by one or all at once.
- **Instructions still matter.** Each card keeps its own instruction ("with food", "empty stomach"). If instructions in one group conflict, show a neutral line ("These have different instructions. Check each one.") and still allow Take all; never judge which is right.
- **Take all is one action.** One toast ("3 medicines taken") with a single Undo that reverts every dose in the group and restores stock for each medicine. Stock decreases per medicine by its own dose amount. The pill-fall animation plays for all pills, then one lid-close if the compartment completes. Partial groups work: after some are taken, **Take all** applies to the rest.
- **Missed, snooze, skip.** Missed and late are tracked per dose (per medicine), so Insights stay accurate. Snooze applies to the remaining pending doses of the group.
- **Notifications: one per group.** A single notification per person and planned time: title "3 medicines at 8:00 AM" (prefixed with the person's name when there is more than one person), a list of the medicine names with their pill swatches, and actions **Take all**, **Snooze**, **Skip all**. A single-medicine group uses the normal Taken / Snooze / Skip layout. On the lock screen with the privacy setting on, names are hidden ("MediRem: time for a dose"). Notification IDs are derived from personId and planned time; when members of a group are resolved individually, update or cancel the notification so it lists only what is still pending. People are never merged: two people at the same time get two notifications, each labelled with its person.
- **Platform limits.** iOS keeps only a limited number of pending local notifications (64), so grouping reduces the count; schedule only the nearest groups and top them up on app start and from notification actions. Check current Android and iOS limits.
- **Doctor PDF and Insights** still list every medicine individually.
- **Tests.** Group derivation by person and time; Take all with a partial group; Undo of a group restores every dose and stock; grouped notification content and action handling; the tray compact mode at 4, 6 and 8 pills.

## 9. Second audit: remaining gaps (decide before the phase noted)
Verified in the demo where marked "verified". Items 1 to 7 change the data model or core flows.

1. **Day boundary and the Night slot (verified bug; designed in 3.21).** With the current rule (Morning is anything before 12:00) a dose at 00:30 to 05:59 lands in Morning. Decision: the logical day starts at 04:00 (configurable). Morning 04:00 to 11:59, Afternoon 12:00 to 16:59, Evening 17:00 to 20:59, Night 21:00 to 03:59. Doses after midnight belong to the previous logical day and sort after 23:59. Store `plannedAt` as a full instant plus a `logicalDate`. At the day boundary, any dose still pending becomes **Missed** (kept in history, never deleted). *Phase 2.*
2. **New medicines must not create past doses (verified bug, fixed in the demo).** Adding a medicine at 1:40 PM with an 8:00 AM time used to create an instantly "missed" dose. Rule: the first dose is the next planned time from now; the toast says when it starts ("Starts at 8:00 PM" or "First dose tomorrow"). Optional step to design: "Did you already take today's earlier dose?" with Yes (log as taken at the planned time) or No. Onboarding follows the same rule. *Phase 2 and 5.*
3. **History and past days (designed in 3.21).** In Insights, tapping a day opens a day detail (every dose with planned and actual time and status). Within the last 7 days the person can log a forgotten dose or correct a time; edited entries are marked "edited" and never silently overwrite the planned time. Today gets a "Yesterday" link to the same view. *Phase 7 (data in Phase 2).*
4. **Out of stock (designed in 3.23: alerts come before it runs out).** The demo clamps stock at zero and says nothing (verified). When stock reaches 0: a "You've run out" card on the medicine and on Today with **Refill** and **Fix stock**; taking doses stays allowed because the count may be wrong. *Phase 5.*
5. **Low-stock notification (designed in 3.23).** Once, quietly, when a medicine crosses the Low threshold (default 5 days), with a Refill action; never repeated daily. *Phase 3.*
6. **Repeat reminders and sound (designed in 3.22).** Not in the demo (verified). Settings: "Remind me again" off, 1, 2 or 3 times, every 5 to 30 minutes (default: 2 times, 10 minutes), stopping as soon as the group is resolved; reminder sound choice from a small bundled set plus vibration on or off. Do Not Disturb: explain honestly that reminders follow the phone's rules; link to the system settings; do not request special do-not-disturb access in v1. Check current Android and iOS rules for alarm-style sounds before choosing the audio stream. *Phase 3.*
7. **Time zone and travel (designed in 3.25).** Default: reminders follow the phone's local clock. Per medicine option "Keep my home time" for time-critical medicines. When the phone's time zone changes, show a one-time sheet: "Your time zone changed. Keep the same clock times here, or keep your home times?" Tests across time zone and DST changes. *Phase 2 and 3.*
8. **As-needed maximum per day (optional, user-entered; designed in 3.26).** A "Most doses per day (from your prescription)" field next to the minimum gap. When logging reaches or passes it, show a neutral line ("You've logged 4 today. Your limit is 4. Ask your doctor or pharmacist if unsure"); the app never suggests a limit. *Phase 5.*
9. **Theme and time format are not binary (designed in 3.24).** Dark mode is an on/off switch in the demo (verified). Use Theme: System (default) / Light / Dark, and Time format: System (default) / 12-hour / 24-hour; dates follow the locale. *Phase 5.*
10. **Orientation, tablets, text size (designed in 3.24).** Portrait only on phones in v1; on tablets and foldables center the content with a maximum width (about 560 dp). Test the four-column tray at 200% text on a 360 dp phone, and fall back to a two-by-two tray if names clip. *Phase 4 and 11.*
11. **Screenshot and app-switcher privacy.** Dropped by decision (not built in v1).
12. **Crash reporting and analytics.** Decision: none in v1. Problems arrive through Report a problem. Revisit later with an explicit opt-in. *Decision recorded.*
13. **Not in v1 (see section 7).** Cycles such as 21 days on and 7 off, tapering schedules (2, then 1, then half a tablet; workaround: separate courses), meal-anchored timing (before or after breakfast with an offset; v1 uses slot times and instruction chips), symptom, side-effect and vitals logs, appointments, pet medicines, wearables.
14. **Carried over, lower risk.** Refill flow ("I refilled" with a new stock count), duplicate check on manual add, double-tap guard, remaining empty and error states, slot-time constraints and the Settings wording that slot defaults only seed new medicines.

### 3.21 Day boundary, history and yesterday (resolves second-audit items 1 and 3)
- **Logical day.** The day starts at a configurable time (default 04:00; Settings, Reminders, "Your day starts at", 02:00 to 06:00 in 30-minute steps). Night runs from 21:00 to the start of the next logical day, so a 00:30 dose is in Night and sorts after 23:59, and belongs to the logical day that began the evening before. Store `plannedAt` as a full instant plus `logicalDate`. All time comparisons (due, missed, late, sorting, grouping) use the logical day, never raw clock strings.
- **Rollover.** When the logical day ends, every dose still pending becomes **Missed** (kept in history, never deleted) and a fresh day of doses is generated.
- **Insights day detail.** Each day in the 14-day grid is a button (accessible name "Day N, tap for details"). It opens a sheet with the full date and one card per slot: the medicines in that slot, a status tag (Taken, Missed, Still to come) and, for taken doses that were corrected, "Taken 8:20 AM, edited".
- **Fix a forgotten dose.** For days in the last 7, a missed slot offers "I did take it. Log it...", which opens a time picker and saves the slot as taken, marked **edited**; the planned time is never overwritten. Older than 7 days: read-only, with an explanation. Edits are included in the doctor PDF as "edited".
- **Yesterday.** Today has a third segment, **Yesterday**, that opens the same detail for the previous logical day. Other people on the phone show "No history yet" until they have data. In the real app the detail lists the actual dose events (planned time, actual time, amount, status); the demo uses sample history.

### 3.22 Repeat reminders, sound and Do Not Disturb (resolves second-audit items 5 and 6)
- **Remind me again** (Settings, Reminders): Off, 1, 2 or 3 times (default 2), every 5 to 30 minutes in 5-minute steps (default 10). Repeats are for the whole group, stop the moment any action is taken on it, and are cancelled when the group is resolved from inside the app. The notification says so: "I'll remind you again in 10 min, up to 2 times, unless you answer." After the last repeat the dose stays pending until it becomes Missed through the normal grace window. Caregiver alerts (Family) are separate.
- **Sound and vibration.** Choose Chime, Bell or Soft from a small bundled set (original, tiny, no third-party licence); Vibrate on or off. Verify current Android and iOS rules before choosing an alarm-style audio stream; default to the normal notification stream.
- **Do Not Disturb.** Reminders follow the phone's rules. A Settings row explains how to allow MediRem in the Do Not Disturb exceptions and links to the system settings. The app does not request special Do Not Disturb access in v1.
- **Refill alerts.** See 3.23 (proactive alerts before a medicine runs out, with pharmacy options).
- **Scheduling.** Repeats count towards iOS's pending-notification limit, so schedule repeats only for the nearest groups and top them up on app start and from notification actions.

### 3.23 Refill alerts: warn before a medicine runs out (resolves second-audit items 4 and 5, and first-audit gap 9)
The alert must come **before** the medicine runs out, with a way to act on it immediately.
- **Days left** = stock divided by (doses per day x amount per dose). As-needed medicines have no days left; they use a pill count instead (default alert at 5 pills, per-medicine override). Paused, finished and archived medicines never alert.
- **Thresholds (customizable).** Settings, Reminders, **Refill alerts** (default on): the person chooses any of 10, 7, 5, 3, 2 and 1 days left (default **5 and 2**; at least one must stay selected) and the time of day to be told (default 09:00, 06:00 to 21:00 in 30-minute steps). Each medicine can override the first threshold in the add/edit form ("Refill alert at N days", default = use the settings).
- **Alert behaviour (state machine).** Each threshold fires **once** when stock first crosses it, at the chosen time of day, and never repeats daily. A final alert fires when stock reaches 0 ("has run out"). **Remind me tomorrow** moves that alert to the same time next day. Recording a refill, or raising the stock above a threshold by editing, re-arms all thresholds. Alerts about several medicines on the same day are merged into one notification ("2 medicines running low") listing each with its days left.
- **Notification.** Single: "Amlodipine: about 4 days left", actions **Find a pharmacy**, **I refilled**, **Tomorrow**. Grouped: "2 medicines running low" with **See them** and **Tomorrow**. With "Hide names on the lock screen" on, a locked phone shows only "MediRem: a medicine is running low". Notification IDs are scoped by person (3.16); alerts for other people on the phone say whose medicine it is once unlocked.
- **In the app.** (1) A card at the top of Today ("Amlodipine is running low. About 4 days left at your current doses." with **Refill** and **Later**; several medicines: "2 medicines running low" with **See them**; at zero the card says "has run out" and adds "You can still log doses, in case the count is off"). (2) On Medicines, the card shows a Low or **Ran out** tag and a **Refill** button.
- **Refill sheet.** Title "Refill {medicine}" and the stock line. Then pharmacy information cards, each with the name, distance, Open or Closed with hours, and exactly two actions: **Call** and **Directions** (opens the dialer and the maps app). The first card is **My pharmacy** if the person saved one (Settings, My pharmacy: name and phone, stored encrypted on the phone, works offline); below it, **Nearby** results (spec 3.7 and Phase 8: location is requested only when the sheet needs it, with clear messages for denied, off, offline and empty). Then "Already got more?": a stepper for the number of pills added (steps of 5) and **I refilled**, plus **Remind me tomorrow** and **Close**.
- **Fix stock.** If the count is wrong, the medicine's edit form lets the person correct the stock; logging a refill adds to the current count.
- **Privacy.** Nothing about the person's medicines is sent to pharmacies or to the places provider; only the search query and the coarse location needed for it. Call and Directions hand off to the phone's dialer and maps app.
- **Tests.** Threshold crossing fires once and only once; multiple thresholds; re-arm after refill; zero stock alert; same-day merge; per-medicine override; as-needed pill threshold; paused or archived medicines are silent; "tomorrow" reschedule; lock-screen privacy text; refill sheet with and without My pharmacy and with location denied.

### 3.24 Appearance, formats and layout (resolves second-audit items 9 and 10)
- **Theme:** System (default, follows the phone's light or dark setting), Light or Dark; a three-way control in Settings, Appearance, applied immediately. Choosing System removes any forced theme.
- **Time format:** System (default, follows the phone), 12-hour or 24-hour, applied **everywhere** a time is shown (tray lids, dose cards, group headers, missed and snooze text, notifications, reminder-time rows, day start, refill-alert time, history). The native time pickers follow the phone. Dates follow the locale.
- **Text size:** Simple mode and the system text scale must never clip. When the effective text scale is 1.3 or more, the tray becomes a **2 x 2 grid** of compartments (Morning, Afternoon, Evening, Night) with the same states and labels; test at 200% on a 360 dp wide phone.
- **Orientation and large screens:** portrait only on phones in v1. On tablets and foldables the content is centred in a column about 560 dp wide (nothing stretches edge to edge); landscape on tablets uses the same centred column. Test one tablet-size emulator.

### 3.25 Time zones and travel (resolves second-audit item 7)
- **Default:** reminders follow the phone's local clock (wall-clock times: 8:00 AM stays 8:00 AM wherever the phone is). Store the wall-clock time with the time zone id so DST changes stay correct.
- **Per medicine, "Keep my home time"** (add/edit form, scheduled medicines only): for time-critical medicines the reminder stays on the home time zone's clock when the phone travels (8:00 AM India time rings at 2:30 AM in London). The form says so in plain words.
- **Setting:** Settings, Reminders, "If my time zone changes": **Ask me** (default), **Follow phone**, **Keep home**.
- **When the phone's time zone changes** and the setting is Ask me, show one sheet: "Your time zone changed. You are now on London time. Keep the same clock times here, or keep your home times?" with the clock-time consequence of each choice, and buttons Same clock times, Keep home times, Decide later. Medicines marked "Keep my home time" always stay on home time. The choice is remembered per trip and can be changed in Settings.
- Rescheduling happens immediately and the logical-day rules (3.21) use the zone in effect for each dose. Tests across time zone and DST changes, including a trip that crosses the day boundary.

### 3.26 As-needed maximum per day (resolves second-audit item 8)
- Optional field, as-needed medicines only: **Most doses per day** (0 to 24, default "No limit"), labelled "Only fill these in if your prescription says so". The app never proposes a limit.
- The As needed card shows "2 of 4 today" when a limit is set. Counting uses the logical day (3.21).
- When the count has reached the limit and the person taps **Log a dose**, show a confirmation: "You've logged 4 today. Your limit from the prescription is 4. Ask your doctor or pharmacist if you are unsure. Log another dose anyway?" with **Log it** and Cancel. Wording stays neutral and never gives advice; the person can always log.
- Tests: count resets at the day boundary; limit reached and exceeded; no limit set; the minimum gap (3.10) and the maximum together.

### 3.27 Easy mode for older adults (a simple layer on the same data)
Goal: someone who is not comfortable with phones can answer one question, "what do I take now?", and do one thing, "I took it". Easy mode is a **mode of the same app**, not a second app: same database, reminders and notifications, different screens.
- **Roles.** The **helper** (a family member or caregiver) installs, adds medicines, sets times, grants permissions and turns Easy mode on, ideally while sitting with the person. The **senior** only reads and taps. Anything that changes settings or leaves Easy mode needs the helper PIN. Remote setup from another phone is out of scope for v1.
- **Entry and setup wizard** (Settings, Easy mode, "Set up Easy mode"; 4 steps, full screen, cancellable): (1) "Who will use this phone?" Me (keeps the full app) or Someone who needs it simple; (2) "Who should they call for help?" helper name, phone, and a switch "Tell them if pills are missed" (needs Family mode on both phones, Phase 10); (3) Set a helper PIN (4 digits); (4) "Check reminders work": notification, alarms and reminders and battery status with **Fix** buttons, a **Send a test reminder now** button, and the instruction "Ask them to tap I took it once". Turning on Easy mode applies stronger reminder defaults (repeat 3 times every 10 minutes, vibration on).
- **Easy home (the only main screen).** Large greeting and the time. At most four cards: (a) **Take now** (or "Next at 8:00 PM") with every pill of that time as a large row (pill drawing with colour and shape, name, amount and unit, instruction), and one huge **I took it** button (at least 72 dp tall, full width); before the time, no button, only "I will remind you at ...". (b) A **missed** card for doses past the grace window: "You may have missed your 8:00 AM pills" with **Yes, I took them** (logs at the planned time) and **No, skip them**, plus "Not sure? Call {helper}" (never advice about taking a late dose). (c) After taking: a persistent green "Taken. Well done!" card with a big **Oops, undo** button (it stays until the next change; no vanishing snackbar). (d) A plain **Today** list: time, medicine names, a tick when done. When nothing is left: "All done for today".
- **Navigation.** Two tabs only, **Today** and **Help**, 64 dp high with icon and word. **Help:** a huge **Call {helper}** button, **Read today's pills aloud**, and a small "For helpers" link that opens the PIN sheet and then the helper settings (Change helper contact, Send a test full-screen reminder, Back to Easy mode, Turn off Easy mode). Hidden in Easy mode: Medicines, Insights, Family, Week, People, Scan, Settings, backup nudges, refill cards (the helper handles refills), as-needed medicines, and every advanced option.
- **Full-screen reminder.** A reminder opens a full-screen page: bell, "Time for your morning pills", the time, the pills in large rows, **I took it**, **Remind me in 10 minutes**, **Read aloud** and **Call {helper}**. Reading aloud uses the phone's text-to-speech (English, Hindi and Gujarati when the device has the voices) and also starts automatically if the person has turned that on. Android restricts full-screen intents for apps that are not calling or alarm apps, so the default is a high-priority heads-up notification with large Taken and Snooze actions that opens this page when tapped; use a full-screen intent only if current Android and Play policy allow it for this app, and report what you found.
- **Interface rules.** Text scale about 1.5 to 2 times the normal size with high contrast; tap targets at least 56 to 64 dp with generous spacing; **no hidden gestures** (no swipe, long-press, drag or double-tap); no messages that vanish by themselves for confirmations and undo; one task per screen; plain words ("pills", "morning", "I took it", never "dose", "adherence", "snooze", "grace window"); pills identified by name, colour and shape, never by colour alone; every action reversible; no chains of pop-ups.
- **Helper PIN.** Four digits, stored only as a salted slow hash in the secure store; 5 wrong tries lock the PIN for 30 seconds (then longer); "forgot PIN" is reset with the phone's own lock screen (biometric or device credential), never by email. The PIN protects leaving Easy mode and helper settings; it is not a medical record lock.
- **Scope.** Easy mode shows the owner's tray only. Grouped doses show as one "Take now" card with all pills and a single **I took it** (same Take all behaviour and a single Undo as spec 3.20). Missed, taken-late and stock tracking continue per medicine in the background.
- **Accessibility and testing.** TalkBack labels on every card and button; 200% text without clipping on a 360 dp phone; contrast checked; and, before release, a usability test with 3 to 5 older adults who must complete without help: "What do I take now?", "Show me you have taken it", "You forgot this morning, what do you do?", "Call your daughter". Fix every hesitation.
- **Tests.** Wizard validation (name, phone, 4-digit PIN); Easy mode on and off; nothing from the hidden list is reachable; PIN lockout; I took it for a group of three and Undo; missed card Yes and No; the heads-up notification opens the full-screen page; text-to-speech content; layout at 200% text.

### 3.28 Scan v2: printed and handwritten prescriptions (supersedes 3.6)
Principle: **assist, never automate.** A confident wrong reading of a medicine name is worse than no reading, so nothing is added until the person has checked every line.
- **Tiers.** (1) Printed text (strips, pharmacy labels, printed prescriptions): on-device text recognition, nothing leaves the phone. (2) Handwriting: an optional "Read with AI" step, only with consent. (3) Always available: **Type it instead** with autocomplete from the bundled medicine list.
- **Capture.** Use a document scanner flow (edge detection, crop, flatten) with tips: paper flat, good light, no shadow, hold steady; encourage cropping to one medicine line at a time and cropping out any patient or doctor names. Preprocess (grayscale, contrast, deskew) before recognition.
- **Triage (is it handwriting?).** After on-device recognition, compute the share of words that match the medicine list and common prescription words; if it is low (start at 40%, tune on the test set) show "This looks handwritten. Only 2 of 11 words matched your medicine list." with the options Read with AI, Type it myself and Cancel. Use confidence values only if the recognition package really exposes them.
- **Consent sheet (every time by default).** "Send this photo to be read?" with the facts: only the cropped photo you chose is sent; it is not saved and no location or phone details go with it; make sure names are cropped out; you check every result before anything is added. Buttons Send photo and Don't send. An optional "Ask me every time" setting (default on) can be turned off in Settings and revoked at any time.
- **AI reading path (Phase 9.1, optional).** The app calls **your own backend** (for example a cloud function) that calls a vision-capable model; the model key never ships in the app; the backend is protected with app attestation and rate limits, accepts only a cropped image, strips metadata, stores and logs nothing, and has timeouts and a size limit. The model is asked for strict JSON per line (raw text, medicine name guess, up to 3 candidate names, strength, frequency, duration, confidence) and must answer "illegible" instead of guessing; use a low temperature. Check the provider's current data-retention and zero-retention terms before use and record them in the report. The app validates the JSON against a schema and discards anything malformed.
- **Constrain and correct.** Match every medicine guess to the bundled Indian brand and generic list with fuzzy matching (edit distance plus a phonetic comparison) and offer the **top 3 candidates**; parse prescription shorthand with rules (1-0-1, 1-1-1, OD, BD, TDS, QID, SOS, HS, AC, PC, x 5d, "after food"); anything that does not land near a list entry is marked uncertain, never silently accepted.
- **Review screen.** One card per line with: the **cropped image of that line** (a real snippet) beside the result, a status with icon and words (Looks right, Check this, Couldn't read, Typed by you), the candidate names as chips, the parsed schedule, and a mandatory **I checked this** tick. A line without a tick is not added. Lines that could not be read offer **Type the name**. Text: "Handwriting can be misread. Compare each line with your prescription, or ask your pharmacist." The duplicate-ingredient warning (3.10) appears when relevant, worded "Check with your doctor or pharmacist". The button reads "Add N medicines" and stays disabled until at least one line is ticked. After adding, the Week view fills (3.2).
- **Type it instead.** Search box with live suggestions from the list (matches anywhere in the name) plus "Use 'x' as typed" for names not in the list (markup stripped, 40 characters).
- **Privacy and safety.** Images are processed in memory and never stored; nothing is sent without consent; no logs of images or recognised text; the review step is the safety net; no dosing advice; Easy mode hides scanning (the helper scans).
- **Evaluation (before claiming anything).** Build a test set of 30 to 50 prescriptions (the owner's own, redacted, or written samples with consent) and report for each approach, per field: medicine name exact and in the top 3, strength, frequency, duration, plus the share of lines marked uncertain and the share of wrong lines that were marked Looks right (this last number must be near zero). Put the honest numbers in the README.
- **Tests.** Triage thresholds; shorthand parser (many examples); fuzzy matcher with look-alike names; JSON schema validation and malformed responses; consent required before any network call; an unticked line is never added; typed entry; no image bytes in logs.
