import 'package:drift/drift.dart';

/// Person profile table per MEDIREM_SPEC.md 3.16.
class Persons extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 24)();
  TextColumn get avatar => text().nullable()();
  BoolColumn get isOwner => boolean().withDefault(const Constant(false))();

  /// Phase 6 (Spec 3.2): canonical 'YYYY-MM-DD' logical date through which
  /// this person's weekly tray has been filled, plus the scheduled Saturday
  /// evening reminder instant.
  TextColumn get filledUntilDate => text().nullable()();
  DateTimeColumn get weekRefillReminderAt => dateTime().nullable()();

  /// Phase 7 (Spec 3.4): bitmask of slots with a +15 min follow-up nudge
  /// turned on (1=Morning, 2=Afternoon, 4=Evening/Night).
  IntColumn get followUpSlotMask => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Medicine inventory and specifications per MEDIREM_SPEC.md 3.10, 3.14, 3.23,
/// 3.25, 3.26 & Section 8.
class Medicines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId => integer().references(Persons, #id)();
  TextColumn get name => text()();
  TextColumn get strength => text()();
  TextColumn get genericName => text()();
  TextColumn get colorHex => text()();
  TextColumn get shape => text()(); // capsule, tablet, oval
  RealColumn get doseAmount => real().withDefault(
    const Constant(1.0),
  )(); // half-steps (0.5, 1.0, 1.5...)
  TextColumn get unit => text().withDefault(
    const Constant('tablet'),
  )(); // tablet, capsule, ml, drop, puff, injection, patch, sachet
  BoolColumn get isAsNeeded => boolean().withDefault(const Constant(false))();
  IntColumn get minGapHours => integer().nullable()();
  IntColumn get maxDosesPerDay =>
      integer().nullable()(); // Spec 3.26: optional 1..24
  TextColumn get instructions => text().withDefault(const Constant(''))();
  RealColumn get stockCount => real().withDefault(const Constant(0.0))();
  TextColumn get status => text().withDefault(
    const Constant('active'),
  )(); // active, paused, finished, archived
  DateTimeColumn get pausedUntil => dateTime().nullable()();
  TextColumn get previousStatus => text().nullable()();

  /// Spec 3.25: keep reminders anchored to [homeTimeZoneId] when travelling.
  BoolColumn get keepHomeTime => boolean().withDefault(const Constant(false))();
  TextColumn get homeTimeZoneId => text().nullable()();

  /// Spec 3.23: per-medicine refill threshold override (days for scheduled,
  /// pills for as-needed; null = use UserSettings).
  IntColumn get refillThresholdDays => integer().nullable()();

  /// Spec 3.23 state machine: lowest threshold already alerted for the current
  /// stock run (re-armed when refilled/raised above threshold).
  IntColumn get lastRefillAlertThreshold => integer().nullable()();
  BoolColumn get zeroStockAlertSent =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get refillSnoozedUntil => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Medicine dosage schedule rules (Spec 3.10, 3.16, 3.25).
class Schedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId => integer().references(Persons, #id)();
  IntColumn get medicineId => integer().references(Medicines, #id)();
  TextColumn get times =>
      text()(); // JSON list of HH:MM strings (e.g. '["08:00","20:00"]')
  TextColumn get timeZoneId => text().withDefault(const Constant('UTC'))();
  TextColumn get ruleType => text().withDefault(
    const Constant('daily'),
  )(); // daily, weekdays, everyNDays, courseDays
  IntColumn get weekdaysMask =>
      integer().nullable()(); // Bitmask (Mon=1, Tue=2, ..., Sun=64)
  IntColumn get everyN => integer().nullable()(); // Every N days
  IntColumn get courseDays =>
      integer().nullable()(); // Antibiotic course for N days
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
}

/// DoseEvents tracking planned doses and compliance per MEDIREM_SPEC.md 3.13,
/// 3.21 & 3.25. Planned time is NEVER overwritten to keep history honest.
class DoseEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId => integer().references(Persons, #id)();
  IntColumn get scheduleId => integer().nullable().references(Schedules, #id)();
  IntColumn get medicineId => integer().references(Medicines, #id)();
  DateTimeColumn get plannedAt =>
      dateTime()(); // Planned dose instant (NEVER OVERWRITTEN)

  /// Logical day key `'YYYY-MM-DD'` per Spec 3.21 (post-midnight Night doses
  /// belong to the logical day that began the evening before).
  TextColumn get logicalDate => text()();

  /// Time zone identifier in effect for this dose (Spec 3.25).
  TextColumn get timeZoneId => text().withDefault(const Constant('UTC'))();

  RealColumn get amount => real().withDefault(const Constant(1.0))();
  TextColumn get status => text().withDefault(
    const Constant('pending'),
  )(); // pending, taken, skipped, missed
  DateTimeColumn get takenAt =>
      dateTime().nullable()(); // Actual time dose was taken
  DateTimeColumn get recordedAt =>
      dateTime().nullable()(); // Timestamp when action was logged
  DateTimeColumn get snoozedUntil =>
      dateTime().nullable()(); // Temporary snooze target time

  /// True when a forgotten dose was logged or corrected retroactively (3.21).
  BoolColumn get isEdited => boolean().withDefault(const Constant(false))();
}

/// As-needed (PRN) dose log entries (Spec 3.10, 3.21, 3.26).
class AsNeededLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId => integer().references(Persons, #id)();
  IntColumn get medicineId => integer().references(Medicines, #id)();
  DateTimeColumn get loggedAt => dateTime()();

  /// Logical day key `'YYYY-MM-DD'` for daily-maximum counting (Spec 3.26).
  TextColumn get logicalDate => text()();

  RealColumn get amount => real().withDefault(const Constant(1.0))();
}

/// User settings and preferences (Spec 3.11, 3.15, 3.21–3.25).
class UserSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get ownerName => text().withDefault(const Constant('Veer'))();

  /// Spec 3.21: start of logical day in minutes from midnight (02:00..06:00,
  /// default 04:00 = 240).
  IntColumn get dayStartMinutes => integer().withDefault(const Constant(240))();

  /// Quick-start default times for each slot (Spec 3.11, 8.14, 8.15).
  TextColumn get defaultMorningTime =>
      text().withDefault(const Constant('08:00'))();
  TextColumn get defaultAfternoonTime =>
      text().withDefault(const Constant('13:30'))();
  TextColumn get defaultEveningTime =>
      text().withDefault(const Constant('20:00'))();
  TextColumn get defaultNightTime =>
      text().withDefault(const Constant('21:30'))();

  IntColumn get graceWindowMinutes =>
      integer().withDefault(const Constant(60))();

  /// Spec 3.22: repeat reminders (0..3 times, 5..30 min), sound, vibration.
  IntColumn get repeatCount => integer().withDefault(const Constant(2))();
  IntColumn get repeatIntervalMinutes =>
      integer().withDefault(const Constant(10))();
  TextColumn get reminderSound =>
      text().withDefault(const Constant('chime'))(); // chime, bell, soft
  BoolColumn get vibrateEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Spec 3.23: refill alerts and saved pharmacy.
  BoolColumn get refillAlertsEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get refillThresholdsDays =>
      text().withDefault(const Constant('[5,2]'))();
  TextColumn get refillAlertTime =>
      text().withDefault(const Constant('09:00'))();
  TextColumn get myPharmacyName => text().nullable()();
  TextColumn get myPharmacyPhone => text().nullable()();

  /// Spec 3.25: time zone change policy ('ask' | 'follow' | 'home').
  TextColumn get tzChangeMode => text().withDefault(const Constant('ask'))();
  TextColumn get homeTimeZoneId => text().nullable()();
  TextColumn get lastKnownTimeZoneId => text().nullable()();

  /// Spec 3.11 / 3.16 / 3.24: privacy, security, appearance, feedback.
  BoolColumn get lockScreenPrivacy =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get appLockEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get appLockDelaySeconds => integer().withDefault(
    const Constant(0),
  )(); // 0=immediately, 60=1m, 300=5m
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get themeMode =>
      text().withDefault(const Constant('system'))(); // system, light, dark
  TextColumn get timeFormat =>
      text().withDefault(const Constant('system'))(); // system, 12h, 24h
  BoolColumn get simpleMode => boolean().withDefault(const Constant(false))();
  BoolColumn get soundEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get reducedMotion =>
      boolean().withDefault(const Constant(false))();

  /// Spec 3.27 (Phase 5B): Easy mode for older adults.
  /// Helper PIN hash & salt stay strictly in FlutterSecureStorage, never DB.
  BoolColumn get easyModeEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get easyHelperName => text().nullable()();
  TextColumn get easyHelperPhone => text().nullable()();
  BoolColumn get easyNotifyHelperOnMissed =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get easyAutoReadAloud =>
      boolean().withDefault(const Constant(false))();

  /// Spec 3.28 (Phase 9): consent switch "Ask me every time" before sending a
  /// cropped handwritten photo for AI reading (default ON).
  BoolColumn get scanAskBeforeUpload =>
      boolean().withDefault(const Constant(true))();

  DateTimeColumn get lastBackupDate => dateTime().nullable()();
  DateTimeColumn get backupNudgeDismissedAt => dateTime().nullable()();
}
