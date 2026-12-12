# Easy Mode Usability Test Script (3–5 Older Adults)

Source: `docs/MEDIREM_SPEC.md` §3.27 & Phase 5B. Run this on a real phone (~360 dp wide or similar, system text scale tested at normal and 150–200%) before shipping Easy mode.

## Participants & Setup
- **Participants:** 3 to 5 older adults who are not heavy smartphone users.
- **Pre-test setup (by facilitator acting as the helper):**
  1. Complete the 4-step Easy mode setup wizard with the participant's permission (`Settings -> Easy mode -> Set up Easy mode`). Enter a recognizable family helper contact (e.g., their daughter/son) and 4-digit PIN.
  2. Seed at least:
     - 1 missed morning dose (past the grace window),
     - 1 current `Take now` pill group with 2–3 distinct shapes/colours,
     - 1 upcoming evening dose for the `Today` list.
  3. Do not coach, point, or hint during the tasks. Speak plainly and ask them to think aloud.

---

## Core Tasks (Must Be Completed Without Help)

1. **"What do I take now?"**
   - *Goal:* Participant identifies the pills in the **Take now** card by name, colour, shape, and quantity (not colour alone).
   - *Expected path:* Reads the **Take now** card directly on the Easy Home screen.

2. **"Show me you have taken it."**
   - *Goal:* Participant logs taking the due pills.
   - *Expected path:* Taps the large **`I took it`** button (`>= 72 dp`), sees the green **`Taken. Well done!`** confirmation card, and notices **`Oops, undo`** stays on screen.
   - *Bonus check:* Ask *"What if you tapped that by mistake?"* -> participant taps **`Oops, undo`**, then taps **`I took it`** again.

3. **"You forgot this morning, what do you do?"**
   - *Goal:* Participant handles the **`You may have missed your ... pills`** card safely.
   - *Expected path:* Reads `"Did you take them?"` and selects either **`Yes, I took them`**, **`No, skip them`**, or **`Not sure? Call {helper}.`** without guessing extra doses.

4. **"Call your daughter."** *(substitute the configured helper relationship/name)*
   - *Goal:* Participant switches to the **Help** tab and initiates a call.
   - *Expected path:* Taps the bottom **`Help`** tab -> taps the large **`Call {helper}`** button -> phone dialer opens.
   - *Optional follow-up:* Ask them to tap **`Read today's pills aloud`** to confirm TTS voice clarity and volume.

---

## What to Observe & Record

For each participant and each task, log:
- **Completion without hints:** Pass / Needed hint / Blocked.
- **First-tap hesitation (> 3 seconds):** Did they pause to decide where to tap? Which label or icon caused doubt?
- **Visual distinction:** Did they tell pills apart using shape + colour + name? Did any colour/contrast cause squinting?
- **Text & clipping check (at 150–200% font size):** Did any card title, pill row, or button wrap awkwardly or require horizontal/unclear scrolling?
- **Missed-pill safety:** Did they understand the difference between *"Yes, I took them"* and *"No, skip them"*, and notice *"Not sure? Call ..."* without expecting dosing advice?
- **Accidental taps & recovery:** Did they feel confident using **`Oops, undo`** and recognize **`For helpers`** stays out of their way?

**Exit criterion (Spec §3.27):** Fix every hesitation or misreading observed across the 3–5 sessions before release.

