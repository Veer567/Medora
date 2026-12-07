# MediRem Privacy Policy (DRAFT — Requires Qualified Legal Review)

> **IMPORTANT NOTICE:** This document is an engineering draft aligned with MediRem 2.0's actual code and data flows. It does **not** constitute legal advice and does **not** assert statutory compliance under HIPAA, GDPR, India DPDP Act 2023, or any other jurisdiction. Have qualified legal counsel review, customize, and approve this document before publishing or listing the app on Google Play or the Apple App Store.

**Last updated (Draft):** Phase 11  
**Application ID:** `com.vir.medirem`

---

## 1. Overview & Local-First Design

MediRem is designed as a **local-first medication reminder tool**. Your medicine list, schedules, dose history, stock counts, family profiles, and preferences are stored **on your device** in an encrypted SQLite database (SQLCipher). Database encryption keys are generated locally on your device and stored inside the operating system's secure keystore (Android Keystore / iOS Keychain).

We **do not** run third-party advertising networks, behavioral analytics SDKs, or telemetry trackers.

---

## 2. Information You Provide or Store

Depending on the features you choose to use, the app stores or processes:

1. **Medication & Schedule Data (on-device):** Medicine names, strengths, shapes/colors, dosage instructions, timings, stock counts, and taken/skipped/missed dose history.
2. **Household / Caregiver Profiles (on-device, optional):** Display names and profile colors for people you add (such as family members).
3. **Cloud Sync / Caregiver Sharing (strictly opt-in):** If you explicitly sign in with an account and create or join a shared Circle, your synced medicine and dose snapshots are stored in Google Firebase (Cloud Firestore) under your authenticated Circle so invited family members or caregivers can view or update shared schedules. You may turn off Cloud Sync or leave/delete Circles at any time.
4. **Encrypted Backup Files (optional, user-initiated):** You may export an AES-256-GCM passphrase-encrypted backup file (`.medirembak`) and store it in your own cloud drive or local storage.
5. **Pharmacy Preferences (optional):** Your selected "My Pharmacy" name/phone and, when you explicitly open the Nearby Pharmacies finder and grant approximate location (`ACCESS_COARSE_LOCATION`), a single coarse location lookup sent over HTTPS to OpenStreetMap / Overpass API to display nearby pharmacies. Location is **not** tracked in the background and **not** stored on our servers.
6. **Prescription Scan Camera (optional, on-device only):** When you open the camera to scan a prescription, images are processed strictly on-device via Google ML Kit Text Recognition. Images are not stored permanently and are never uploaded to external servers.

---

## 3. Notifications, Lock Screen & Home-Screen Widget Privacy

- Reminder notifications carry **opaque numeric IDs only** in notification payloads (no medicine names or personal identifiers in the broadcast payload).
- **Hide medicine names on lock screen** is **ON by default** in Settings: both lock-screen notifications and the home-screen widget display generic labels (e.g., `"Your next pill"`) unless you explicitly turn that setting off.

---

## 4. Data Retention, Export, and Deletion

- **Export:** You can export your data from **Settings -> Backup & Data -> Export** as plain JSON (for personal portability) or an encrypted `.medirembak` archive.
- **Delete all local data:** From **Settings -> Backup & Data -> Delete all my data**, you can permanently wipe the local database and secure keys.
- **Cloud account / Circle deletion:** If you opted into Cloud Sync, you can delete your account and Circle data directly from Settings inside the app or follow the web deletion procedure documented in our Account Deletion page.

---

## 5. Medical Disclaimer

MediRem is a reminder tool. It does not give medical advice, does not diagnose anything, and never tells you what dose to take. Always follow your doctor's or pharmacist's instructions.

---

## 6. Contact Information (To Be Completed by Publisher)

- **Publisher / Controller Name:** `[LEGAL ENTITY NAME]`
- **Support Email:** `[PRIVACY_CONTACT_EMAIL]`
- **Jurisdiction / DPO (if applicable):** `[DPO / GRIEVANCE OFFICER DETAILS FOR INDIA DPDP / EU GDPR]`

