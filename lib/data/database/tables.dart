import 'package:drift/drift.dart';

/// Person profile table per MEDIREM_SPEC.md 3.16.
class Persons extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 24)();
  TextColumn get avatar => text().nullable()();
  BoolColumn get isOwner => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Medicine inventory and specifications per MEDIREM_SPEC.md 3.10 & Section 8.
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
  TextColumn get instructions => text().withDefault(const Constant(''))();
  RealColumn get stockCount => real().withDefault(const Constant(0.0))();
  TextColumn get status => text().withDefault(
    const Constant('active'),
  )(); // active, paused, finished, archived
  DateTimeColumn get pausedUntil => dateTime().nullable()();
  TextColumn get previousStatus => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Medicine dosage schedule rules.
class Schedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get medicineId => integer().references(Medicines, #id)();
  TextColumn get times =>
      text()(); // JSON list of HH:MM strings (e.g. '["08:00","20:00"]')
  TextColumn get ruleType => text().withDefault(
    const Constant('daily'),
  )(); // daily, weekdays, everyNDays, courseDays
  IntColumn get weekdaysMask =>
      integer().nullable()(); // Bitmask (Mon=1, Tue=2, etc.)
  IntColumn get everyN => integer().nullable()(); // Every N days
  IntColumn get courseDays =>
      integer().nullable()(); // Antibiotic course for N days
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
}

/// DoseEvents tracking planned doses and compliance per MEDIREM_SPEC.md 3.13.
/// Planned time is NEVER overwritten to keep history honest.
class DoseEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId => integer().references(Persons, #id)();
  IntColumn get scheduleId => integer().nullable().references(Schedules, #id)();
  IntColumn get medicineId => integer().references(Medicines, #id)();
  DateTimeColumn get plannedAt =>
      dateTime()(); // Planned dose time (NEVER OVERWRITTEN)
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
}

/// As-needed (PRN) dose log entries.
class AsNeededLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId => integer().references(Persons, #id)();
  IntColumn get medicineId => integer().references(Medicines, #id)();
  DateTimeColumn get loggedAt => dateTime()();
  RealColumn get amount => real().withDefault(const Constant(1.0))();
}

/// User settings and preferences.
class UserSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get ownerName => text().withDefault(const Constant('Veer'))();
  TextColumn get morningSlotStart =>
      text().withDefault(const Constant('06:00'))();
  TextColumn get afternoonSlotStart =>
      text().withDefault(const Constant('12:00'))();
  TextColumn get eveningSlotStart =>
      text().withDefault(const Constant('17:00'))();
  TextColumn get nightSlotStart =>
      text().withDefault(const Constant('21:00'))();
  BoolColumn get soundEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get lockScreenPrivacy =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get reducedMotion =>
      boolean().withDefault(const Constant(false))();
  IntColumn get graceWindowMinutes =>
      integer().withDefault(const Constant(60))();
  DateTimeColumn get lastBackupDate => dateTime().nullable()();
}
