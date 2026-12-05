import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../database/app_database.dart';
import 'slot_calculator.dart';

final doseRepositoryProvider = Provider<DoseRepository>((Ref ref) {
  final db = ref.watch(databaseProvider);
  return DoseRepository(db);
});

class DoseRepository {
  DoseRepository(this._db);

  final AppDatabase _db;

  /// Watches all doses belonging to the logical day of [date] (default now).
  Stream<List<DoseEvent>> watchTodayDoses({
    required int personId,
    DateTime? date,
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
  }) {
    final String key = SlotCalculator.logicalDateKey(
      date ?? DateTime.now(),
      dayStartMinutes: dayStartMinutes,
    );
    return watchLogicalDayDoses(personId: personId, logicalDateKey: key);
  }

  /// Watches all doses for a given `'YYYY-MM-DD'` [logicalDateKey].
  Stream<List<DoseEvent>> watchLogicalDayDoses({
    required int personId,
    required String logicalDateKey,
  }) {
    return (_db.select(_db.doseEvents)
          ..where(
            ($DoseEventsTable t) =>
                t.personId.equals(personId) &
                t.logicalDate.equals(logicalDateKey),
          )
          ..orderBy(<OrderingTerm Function($DoseEventsTable)>[
            ($DoseEventsTable t) => OrderingTerm.asc(t.plannedAt),
          ]))
        .watch();
  }

  /// Watches all [DoseEvent] history rows for [personId] sorted by planned
  /// instant ascending (used by Insights 14-day grid & 30-day PDF report).
  Stream<List<DoseEvent>> watchAllDosesForPerson(int personId) {
    return (_db.select(_db.doseEvents)
          ..where(($DoseEventsTable t) => t.personId.equals(personId))
          ..orderBy(<OrderingTerm Function($DoseEventsTable)>[
            ($DoseEventsTable t) => OrderingTerm.asc(t.plannedAt),
          ]))
        .watch();
  }

  Future<List<DoseEvent>> getDosesForLogicalDate({
    required int personId,
    required String logicalDateKey,
  }) {
    return (_db.select(_db.doseEvents)
          ..where(
            ($DoseEventsTable t) =>
                t.personId.equals(personId) &
                t.logicalDate.equals(logicalDateKey),
          )
          ..orderBy(<OrderingTerm Function($DoseEventsTable)>[
            ($DoseEventsTable t) => OrderingTerm.asc(t.plannedAt),
          ]))
        .get();
  }

  Future<List<DoseEvent>> getDosesForRange({
    required int personId,
    required DateTime from,
    required DateTime to,
  }) {
    return (_db.select(_db.doseEvents)
          ..where(
            ($DoseEventsTable t) =>
                t.personId.equals(personId) &
                t.plannedAt.isBiggerOrEqualValue(from) &
                t.plannedAt.isSmallerOrEqualValue(to),
          )
          ..orderBy(<OrderingTerm Function($DoseEventsTable)>[
            ($DoseEventsTable t) => OrderingTerm.asc(t.plannedAt),
          ]))
        .get();
  }

  /// Mark dose taken: decrements stock count by dose amount in a transaction.
  Future<void> markTaken(
    int doseId, {
    DateTime? takenAt,
    bool markEdited = false,
  }) {
    return markManyTaken(
      <int>[doseId],
      takenAt: takenAt,
      markEdited: markEdited,
    );
  }

  /// Marks a group of doses taken in one transaction, decrementing each
  /// medicine's stock by its own dose amount (Spec 3.20).
  Future<void> markManyTaken(
    List<int> doseIds, {
    DateTime? takenAt,
    bool markEdited = false,
  }) async {
    if (doseIds.isEmpty) {
      return;
    }
    final DateTime now = DateTime.now();
    final DateTime actualTakenAt = takenAt ?? now;

    await _db.transaction(() async {
      for (final int doseId in doseIds) {
        final DoseEvent? dose =
            await (_db.select(_db.doseEvents)
                  ..where(($DoseEventsTable t) => t.id.equals(doseId)))
                .getSingleOrNull();
        if (dose == null || dose.status == 'taken') {
          continue;
        }

        final Medicine medicine =
            await (_db.select(_db.medicines)
                  ..where(($MedicinesTable t) => t.id.equals(dose.medicineId)))
                .getSingle();

        final double newStock = max(0.0, medicine.stockCount - dose.amount);
        await (_db.update(_db.medicines)
              ..where(($MedicinesTable t) => t.id.equals(medicine.id)))
            .write(MedicinesCompanion(stockCount: Value<double>(newStock)));

        await (_db.update(
          _db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
          DoseEventsCompanion(
            status: const Value<String>('taken'),
            takenAt: Value<DateTime?>(actualTakenAt),
            recordedAt: Value<DateTime?>(now),
            snoozedUntil: const Value<DateTime?>(null),
            isEdited: Value<bool>(markEdited || dose.isEdited),
          ),
        );
      }
    });
  }

  /// Mark dose skipped.
  Future<void> markSkipped(int doseId) => markManySkipped(<int>[doseId]);

  /// Marks a group of doses skipped in one transaction (Spec 3.20).
  Future<void> markManySkipped(List<int> doseIds) async {
    if (doseIds.isEmpty) {
      return;
    }
    final DateTime now = DateTime.now();
    await _db.transaction(() async {
      for (final int doseId in doseIds) {
        await (_db.update(
          _db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
          DoseEventsCompanion(
            status: const Value<String>('skipped'),
            recordedAt: Value<DateTime?>(now),
            snoozedUntil: const Value<DateTime?>(null),
          ),
        );
      }
    });
  }

  /// Undo dose: if previously taken, restores exact stock count and reverts to pending.
  Future<void> undoDose(int doseId) => undoManyDoses(<int>[doseId]);

  /// Reverts a group of doses to pending and restores stock per medicine (Spec 3.20).
  Future<void> undoManyDoses(List<int> doseIds) async {
    if (doseIds.isEmpty) {
      return;
    }
    await _db.transaction(() async {
      for (final int doseId in doseIds) {
        final DoseEvent? dose =
            await (_db.select(_db.doseEvents)
                  ..where(($DoseEventsTable t) => t.id.equals(doseId)))
                .getSingleOrNull();
        if (dose == null) {
          continue;
        }

        if (dose.status == 'taken') {
          final Medicine medicine =
              await (_db.select(
                    _db.medicines,
                  )..where(($MedicinesTable t) => t.id.equals(dose.medicineId)))
                  .getSingle();

          final double restoredStock = medicine.stockCount + dose.amount;
          await (_db.update(
            _db.medicines,
          )..where(($MedicinesTable t) => t.id.equals(medicine.id))).write(
            MedicinesCompanion(stockCount: Value<double>(restoredStock)),
          );
        }

        await (_db.update(
          _db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
          const DoseEventsCompanion(
            status: Value<String>('pending'),
            takenAt: Value<DateTime?>(null),
            snoozedUntil: Value<DateTime?>(null),
            isEdited: Value<bool>(false),
          ),
        );
      }
    });
  }

  /// Updates only the actual taken time of an already-taken dose. Per spec 3.13
  /// & 3.21, changing the time does NOT change stock and never overwrites plannedAt.
  Future<void> updateTakenTime(
    int doseId,
    DateTime takenAt, {
    bool markEdited = true,
  }) async {
    final DateTime now = DateTime.now();
    await (_db.update(
      _db.doseEvents,
    )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
      DoseEventsCompanion(
        takenAt: Value<DateTime?>(takenAt),
        recordedAt: Value<DateTime?>(now),
        isEdited: Value<bool>(markEdited),
      ),
    );
  }

  /// Snooze dose: temporarily sets snoozedUntil; planned time is never overwritten.
  Future<void> snoozeDose(
    int doseId, {
    Duration duration = const Duration(minutes: 10),
  }) {
    return snoozeManyDoses(<int>[doseId], duration: duration);
  }

  Future<void> snoozeManyDoses(
    List<int> doseIds, {
    Duration duration = const Duration(minutes: 10),
    DateTime? now,
  }) async {
    if (doseIds.isEmpty) {
      return;
    }
    final DateTime snoozedUntil = (now ?? DateTime.now()).add(duration);
    await _db.transaction(() async {
      for (final int doseId in doseIds) {
        await (_db.update(
          _db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
          DoseEventsCompanion(snoozedUntil: Value<DateTime?>(snoozedUntil)),
        );
      }
    });
  }

  /// Reconciles missed doses per Spec 3.13 & 3.21:
  /// 1. Rollover: any pending dose from a previous logical day becomes Missed.
  /// 2. Grace window: any pending dose on the current logical day where
  ///    `now > plannedAt + graceMinutes` becomes Missed.
  Future<int> reconcileMissedDoses({
    required int personId,
    int graceMinutes = 60,
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
    DateTime? currentTime,
  }) async {
    final DateTime now = currentTime ?? DateTime.now();
    final String currentLogicalKey = SlotCalculator.logicalDateKey(
      now,
      dayStartMinutes: dayStartMinutes,
    );
    final DateTime threshold = now.subtract(Duration(minutes: graceMinutes));

    final List<DoseEvent> pending =
        await (_db.select(_db.doseEvents)..where(
              ($DoseEventsTable t) =>
                  t.personId.equals(personId) & t.status.equals('pending'),
            ))
            .get();

    int count = 0;
    await _db.transaction(() async {
      for (final DoseEvent dose in pending) {
        final bool endedLogicalDay =
            dose.logicalDate.compareTo(currentLogicalKey) < 0;
        final bool pastGrace = dose.plannedAt.isBefore(threshold);
        if (endedLogicalDay || pastGrace) {
          await (_db.update(
            _db.doseEvents,
          )..where(($DoseEventsTable t) => t.id.equals(dose.id))).write(
            const DoseEventsCompanion(status: Value<String>('missed')),
          );
          count++;
        }
      }
    });
    return count;
  }

  /// Generates rolling [days]-day DoseEvents from active schedules on app start
  /// (Spec 3.10, 3.21, 3.25, 9.2).
  Future<void> generateRollingDoses({
    required int personId,
    DateTime? startDate,
    int days = 7,
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
    String? currentTimeZoneId,
    bool skipPastOnFirstDay = false,
  }) async {
    final DateTime now = startDate ?? DateTime.now();
    final DateTime startLogical = SlotCalculator.logicalDateOf(
      now,
      dayStartMinutes: dayStartMinutes,
    );

    final List<Medicine> activeMeds =
        await (_db.select(_db.medicines)..where(
              ($MedicinesTable t) =>
                  t.personId.equals(personId) &
                  t.status.equals('active') &
                  t.isAsNeeded.equals(false),
            ))
            .get();

    for (final Medicine med in activeMeds) {
      final List<Schedule> schedules = await (_db.select(
        _db.schedules,
      )..where(($SchedulesTable t) => t.medicineId.equals(med.id))).get();

      for (final Schedule sched in schedules) {
        final List<String> timesList = _decodeTimes(sched.times);
        final String effectiveZoneId = med.keepHomeTime
            ? (med.homeTimeZoneId ?? sched.timeZoneId)
            : (currentTimeZoneId ?? sched.timeZoneId);

        for (int i = 0; i < days; i++) {
          final DateTime targetLogicalDay = DateTime(
            startLogical.year,
            startLogical.month,
            startLogical.day + i,
          );
          final int weekdayIndex = targetLogicalDay.weekday - 1; // 0=Mon..6=Sun

          if (!appliesOnDay(
            sched,
            targetLogicalDay,
            weekdayIndex: weekdayIndex,
          )) {
            continue;
          }

          final String logicalKey = SlotCalculator.formatDateKey(
            targetLogicalDay,
          );

          for (final String timeStr in timesList) {
            final int? parsedMins = SlotCalculator.parseHmToMinutes(timeStr);
            if (parsedMins == null) {
              continue;
            }
            final int hour = parsedMins ~/ 60;
            final int minute = parsedMins % 60;

            final DateTime plannedDateTime = _resolveZoneInstant(
              logicalDate: targetLogicalDay,
              hour: hour,
              minute: minute,
              dayStartMinutes: dayStartMinutes,
              timeZoneId: effectiveZoneId,
            );

            if (skipPastOnFirstDay && i == 0 && !plannedDateTime.isAfter(now)) {
              continue;
            }

            final DoseEvent? existing =
                await (_db.select(_db.doseEvents)..where(
                      ($DoseEventsTable t) =>
                          t.medicineId.equals(med.id) &
                          t.logicalDate.equals(logicalKey) &
                          t.plannedAt.equals(plannedDateTime),
                    ))
                    .getSingleOrNull();

            if (existing == null) {
              await _db
                  .into(_db.doseEvents)
                  .insert(
                    DoseEventsCompanion.insert(
                      personId: personId,
                      scheduleId: Value<int?>(sched.id),
                      medicineId: med.id,
                      plannedAt: plannedDateTime,
                      logicalDate: logicalKey,
                      timeZoneId: Value<String>(effectiveZoneId),
                      amount: Value<double>(med.doseAmount),
                    ),
                  );
            }
          }
        }
      }
    }
  }

  /// Logs an as-needed (PRN) dose on the active logical day and decrements
  /// stock (Spec 3.10, 3.26).
  Future<void> logAsNeededDose({
    required int personId,
    required int medicineId,
    required double amount,
    DateTime? loggedAt,
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
  }) async {
    final DateTime when = loggedAt ?? DateTime.now();
    final String logicalKey = SlotCalculator.logicalDateKey(
      when,
      dayStartMinutes: dayStartMinutes,
    );

    await _db.transaction(() async {
      final Medicine medicine = await (_db.select(
        _db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(medicineId))).getSingle();

      final double newStock = max(0.0, medicine.stockCount - amount);
      await (_db.update(_db.medicines)
            ..where(($MedicinesTable t) => t.id.equals(medicineId)))
          .write(MedicinesCompanion(stockCount: Value<double>(newStock)));

      await _db
          .into(_db.asNeededLogs)
          .insert(
            AsNeededLogsCompanion.insert(
              personId: personId,
              medicineId: medicineId,
              loggedAt: when,
              logicalDate: logicalKey,
              amount: Value<double>(amount),
            ),
          );
    });
  }

  Stream<List<AsNeededLog>> watchAsNeededLogsForPerson(int personId) {
    return (_db.select(_db.asNeededLogs)
          ..where(($AsNeededLogsTable t) => t.personId.equals(personId))
          ..orderBy(<OrderingTerm Function($AsNeededLogsTable)>[
            ($AsNeededLogsTable t) => OrderingTerm.desc(t.loggedAt),
          ]))
        .watch();
  }

  Future<int> getAsNeededCountForLogicalDay({
    required int medicineId,
    required String logicalDateKey,
  }) async {
    final List<AsNeededLog> rows =
        await (_db.select(_db.asNeededLogs)..where(
              ($AsNeededLogsTable t) =>
                  t.medicineId.equals(medicineId) &
                  t.logicalDate.equals(logicalDateKey),
            ))
            .get();
    return rows.length;
  }

  Future<AsNeededLog?> getLastAsNeededLog(int medicineId) {
    return (_db.select(_db.asNeededLogs)
          ..where(($AsNeededLogsTable t) => t.medicineId.equals(medicineId))
          ..orderBy(<OrderingTerm Function($AsNeededLogsTable)>[
            ($AsNeededLogsTable t) => OrderingTerm.desc(t.loggedAt),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  static List<String> _decodeTimes(String rawJson) {
    try {
      final dynamic decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return decoded.map((dynamic e) => e.toString()).toList();
      }
    } catch (_) {}
    return <String>['08:00'];
  }

  static DateTime _resolveZoneInstant({
    required DateTime logicalDate,
    required int hour,
    required int minute,
    required int dayStartMinutes,
    required String timeZoneId,
  }) {
    final DateTime wall = SlotCalculator.resolvePlannedDateTime(
      logicalDate,
      hour,
      minute,
      dayStartMinutes: dayStartMinutes,
    );
    if (timeZoneId.isNotEmpty && timeZoneId != 'UTC') {
      try {
        final tz.Location loc = tz.getLocation(timeZoneId);
        return tz.TZDateTime(
          loc,
          wall.year,
          wall.month,
          wall.day,
          wall.hour,
          wall.minute,
        );
      } catch (_) {
        // Timezone database not initialized or unknown zone; fall back to local.
      }
    }
    return wall;
  }

  /// Returns whether [sched] applies on [targetLogicalDay] (weekday index
  /// optional; defaults to `targetLogicalDay.weekday - 1`). Shared by dose
  /// generation and Week view (Spec §3.2 & §3.10).
  static bool appliesOnDay(
    Schedule sched,
    DateTime targetLogicalDay, {
    int? weekdayIndex,
  }) {
    final int wd = weekdayIndex ?? (targetLogicalDay.weekday - 1);
    final int diff = SlotCalculator.calendarDayDiff(
      sched.startDate,
      targetLogicalDay,
    );
    if (diff < 0) {
      return false;
    }
    if (sched.endDate != null &&
        SlotCalculator.calendarDayDiff(targetLogicalDay, sched.endDate!) < 0) {
      return false;
    }

    switch (sched.ruleType) {
      case 'weekdays':
        final int mask = sched.weekdaysMask ?? 127;
        return (mask & (1 << wd)) != 0;
      case 'everyNDays':
        final int everyN = max(1, sched.everyN ?? 2);
        return diff % everyN == 0;
      case 'courseDays':
        final int courseDays = sched.courseDays ?? 5;
        return diff < courseDays;
      case 'daily':
      default:
        return true;
    }
  }
}
