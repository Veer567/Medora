import 'package:drift/drift.dart';
import 'package:timezone/timezone.dart' as tz;

import '../database/app_database.dart';
import '../repositories/dose_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/slot_calculator.dart';

/// Surfaced when `tzChangeMode == 'ask'` and the phone moved to a new zone
/// (MEDIREM_SPEC.md §3.25).
class TimeZoneChangeInfo {
  const TimeZoneChangeInfo({
    required this.previousZoneId,
    required this.newZoneId,
  });

  final String previousZoneId;
  final String newZoneId;
}

/// Handles time zone change detection and travel policies (Spec 3.25).
class TimezoneCoordinator {
  const TimezoneCoordinator();

  /// Checks [currentZoneId] against `settings.lastKnownTimeZoneId`.
  ///
  /// - First run: stores `homeTimeZoneId` & `lastKnownTimeZoneId`.
  /// - If unchanged: returns null.
  /// - If changed and policy is `'follow'`: remaps non-`keepHomeTime` pending
  ///   doses to [currentZoneId] and updates `lastKnownTimeZoneId`.
  /// - If changed and policy is `'home'`: updates `lastKnownTimeZoneId` only.
  /// - If changed and policy is `'ask'`: returns [TimeZoneChangeInfo] so UI can
  ///   show the one-time choice sheet.
  Future<TimeZoneChangeInfo?> checkAndHandleChange({
    required AppDatabase db,
    required SettingsRepository settingsRepo,
    required DoseRepository doseRepo,
    required String currentZoneId,
    DateTime? now,
  }) async {
    final UserSetting settings = await settingsRepo.getSettings();
    final String? previous = settings.lastKnownTimeZoneId;
    if (previous == null || previous.isEmpty) {
      await settingsRepo.setTimeZones(
        homeZoneId: settings.homeTimeZoneId ?? currentZoneId,
        lastKnownZoneId: currentZoneId,
      );
      return null;
    }

    if (previous == currentZoneId) {
      return null;
    }

    switch (settings.tzChangeMode) {
      case 'follow':
        await applyFollowPhone(
          db: db,
          settingsRepo: settingsRepo,
          doseRepo: doseRepo,
          newZoneId: currentZoneId,
          now: now,
        );
        return null;
      case 'home':
        await settingsRepo.setTimeZones(lastKnownZoneId: currentZoneId);
        return null;
      case 'ask':
      default:
        return TimeZoneChangeInfo(
          previousZoneId: settings.homeTimeZoneId ?? previous,
          newZoneId: currentZoneId,
        );
    }
  }

  /// "Same clock times here": remaps pending doses for medicines without
  /// `keepHomeTime` so their wall-clock `HH:mm` stays unchanged in [newZoneId].
  Future<void> applyFollowPhone({
    required AppDatabase db,
    required SettingsRepository settingsRepo,
    required DoseRepository doseRepo,
    required String newZoneId,
    DateTime? now,
  }) async {
    final UserSetting settings = await settingsRepo.getSettings();
    final DateTime current = now ?? DateTime.now();
    final tz.Location? newLoc = _safeLocation(newZoneId);

    await db.transaction(() async {
      final List<Medicine> meds = await db.select(db.medicines).get();
      final Map<int, Medicine> medById = <int, Medicine>{
        for (final Medicine m in meds) m.id: m,
      };

      // Update schedules for non-home-time medicines.
      for (final Medicine m in meds) {
        if (!m.keepHomeTime) {
          await (db.update(db.schedules)
                ..where(($SchedulesTable t) => t.medicineId.equals(m.id)))
              .write(SchedulesCompanion(timeZoneId: Value<String>(newZoneId)));
        }
      }

      // Remap pending DoseEvents for non-home-time medicines.
      final List<DoseEvent> pending = await (db.select(
        db.doseEvents,
      )..where(($DoseEventsTable t) => t.status.equals('pending'))).get();

      for (final DoseEvent d in pending) {
        final Medicine? m = medById[d.medicineId];
        if (m == null || m.keepHomeTime) {
          continue;
        }
        final tz.Location? oldLoc = _safeLocation(d.timeZoneId);
        final DateTime oldWall = oldLoc != null
            ? tz.TZDateTime.from(d.plannedAt, oldLoc)
            : d.plannedAt;
        final DateTime remapped = newLoc != null
            ? tz.TZDateTime(
                newLoc,
                oldWall.year,
                oldWall.month,
                oldWall.day,
                oldWall.hour,
                oldWall.minute,
              )
            : DateTime(
                oldWall.year,
                oldWall.month,
                oldWall.day,
                oldWall.hour,
                oldWall.minute,
              );
        final String newLogicalKey = SlotCalculator.logicalDateKey(
          remapped,
          dayStartMinutes: settings.dayStartMinutes,
        );

        await (db.update(
          db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(d.id))).write(
          DoseEventsCompanion(
            plannedAt: Value<DateTime>(remapped),
            logicalDate: Value<String>(newLogicalKey),
            timeZoneId: Value<String>(newZoneId),
          ),
        );
      }
    });

    await settingsRepo.setTimeZones(lastKnownZoneId: newZoneId);

    final List<Person> persons = await db.select(db.persons).get();
    for (final Person p in persons) {
      await doseRepo.generateRollingDoses(
        personId: p.id,
        startDate: current,
        dayStartMinutes: settings.dayStartMinutes,
        currentTimeZoneId: newZoneId,
      );
    }
  }

  /// "Keep home times": leaves existing instants anchored to `homeTimeZoneId`
  /// and marks [newZoneId] as acknowledged for this trip.
  Future<void> applyKeepHome({
    required SettingsRepository settingsRepo,
    required String newZoneId,
  }) {
    return settingsRepo.setTimeZones(lastKnownZoneId: newZoneId);
  }

  static tz.Location? _safeLocation(String zoneId) {
    if (zoneId.isEmpty || zoneId == 'UTC') {
      return null;
    }
    try {
      return tz.getLocation(zoneId);
    } catch (_) {
      return null;
    }
  }
}
