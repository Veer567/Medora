# Store Privacy Disclosures Draft (Google Play Data Safety & Apple App Store Privacy)

> **IMPORTANT NOTICE:** Engineering mapping based strictly on implemented MediRem 2.0 features. Must be verified against the publisher's Google Play Console / App Store Connect legal entity, Firebase project configuration, and reviewed by legal counsel before submission.

---

## 1. Google Play — Data Safety Form Draft

| Question | Draft Answer | Implementation Basis |
|---|---|---|
| Does your app collect or share any of the required user data types? | **No (Local-Only mode)** / **Yes (only if Firebase Auth + Cloud Sync Circle is enabled)** | Core app runs 100% offline with SQLCipher. Optional Firebase Auth & Firestore sync only execute when user explicitly signs in / joins a Circle. |
| Is all data encrypted in transit? | **Yes** | `android/app/src/main/res/xml/network_security_config.xml` sets `cleartextTrafficPermitted="false"`. HTTPS/TLS enforced for Firebase and Overpass API. |
| Do you provide a way for users to request that their data is deleted? | **Yes** | In-app (`Settings -> Backup & Data -> Delete all my data` + Firebase account/Circle wipe) + standalone web deletion page (`account-deletion.html`). |

### Data Types Declared (When Optional Cloud Sync / Refill Finder Used)
1. **Health & fitness -> Health info** (Optional user-entered medicine/dose schedules)
   - *Collected?* **Only if Cloud Sync enabled** (transmitted to user's Firestore Circle; otherwise local-only).
   - *Shared with third parties?* **No** (shared only with user-invited Circle members).
   - *Purpose:* App functionality (multi-device & caregiver sync).
   - *User control:* Optional (strictly opt-in).
2. **Personal info -> Name & Email / User ID** (Optional Firebase Auth sign-in)
   - *Collected?* Only if user signs in for Cloud Sync.
   - *Shared?* Displayed only to Circle members joined via explicit invite code.
   - *Purpose:* Account management & caregiver Circle functionality.
3. **Location -> Approximate location (`ACCESS_COARSE_LOCATION`)**
   - *Collected?* Ephemeral query when user opens **Nearby pharmacies**; sent over HTTPS to OpenStreetMap Overpass API (`https://overpass-api.de`).
   - *Stored on publisher servers?* **No** (discarded after UI renders).
4. **Camera (`CAMERA`)**
   - Processed strictly on-device via Google ML Kit Text Recognition (`google_mlkit_text_recognition`). Not transmitted off-device or stored.
5. **Diagnostics / Analytics / Advertising**
   - **None collected.** No Crashlytics, Firebase Analytics, AdMob, or third-party tracking SDKs are bundled.

---

## 2. Google Play — Restricted Permissions Checklist

- `SCHEDULE_EXACT_ALARM`: Medication reminders require timely delivery; app also strips `USE_EXACT_ALARM` (`tools:node="remove"`) so it complies with Google Play policy reserving `USE_EXACT_ALARM` for calendar/alarm-clock apps, and falls back gracefully if exact alarms are denied.
- `CAMERA`: Runtime-prompted only when tapping **Scan** with plain-language rationale.
- `ACCESS_COARSE_LOCATION`: Runtime-prompted only when tapping **Nearby pharmacies**. No `ACCESS_FINE_LOCATION` or `ACCESS_BACKGROUND_LOCATION`.
- `USE_BIOMETRIC`: Optional app lock in Settings (`local_auth`).
- **Health Apps Declaration (Google Play):** Select **Medication and pain management / Reminder tool**; attach medical disclaimer & confirm app is not a medical device.

---

## 3. Apple App Store — App Privacy ("Nutrition Label") Draft

- **Without Cloud Sync:** **Data Not Collected** (all medication schedules live in encrypted local SQLite/SQLCipher; Overpass pharmacy lookup uses user-initiated coarse coordinates without persistent identifiers).
- **With Cloud Sync (opt-in):**
  - *Health & Fitness* -> Linked to User -> App Functionality (optional).
  - *Contact Info (Email / Name)* + *Identifiers (User ID)* -> Linked to User -> App Functionality (optional).
  - *Location -> Coarse Location* -> Data Not Linked to You -> App Functionality (ephemeral pharmacy search).
  - *Usage Data / Diagnostics / Advertising:* **None**.

