import 'dart:convert';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

final doseRepositoryProvider = Provider<DoseRepository>((Ref ref) {
  final db = ref.watch(databaseProvider);
  return DoseRepository(db);
});

class DoseRepository {
  DoseRepository(this._db);

  final AppDatabase _db;

  Stream<List<DoseEvent>> watchTodayDoses({
    required int personId,
    DateTime? date,
  }) {
    final targetDate = date ?? DateTime.now();
    final startOfDay = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );
    final endOfDay = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
      23,
      59,
      59,
    );

    return (_db.select(_db.doseEvents)
          ..where(
            ($DoseEventsTable t) =>
                t.personId.equals(personId) &
                t.plannedAt.isBiggerOrEqualValue(startOfDay) &
                t.plannedAt.isSmallerOrEqualValue(endOfDay),
          )
          ..orderBy(<OrderingTerm Function($DoseEventsTable)>[
            ($DoseEventsTable t) => OrderingTerm.asc(t.plannedAt),
          ]))
        .watch();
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
  Future<void> markTaken(int doseId, {DateTime? takenAt}) async {
    final now = DateTime.now();
    final actualTakenAt = takenAt ?? now;

    await _db.transaction(() async {
      final dose = await (_db.select(
        _db.doseEvents,
      )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();

      final medicine =
          await (_db.select(_db.medicines)
                ..where(($MedicinesTable t) => t.id.equals(dose.medicineId)))
              .getSingle();

      // Decrement stock by dose amount
      final double newStock = max(0.0, medicine.stockCount - dose.amount);
      await (_db.update(_db.medicines)
            ..where(($MedicinesTable t) => t.id.equals(medicine.id)))
          .write(MedicinesCompanion(stockCount: Value<double>(newStock)));

      // Update dose status
      await (_db.update(
        _db.doseEvents,
      )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
        DoseEventsCompanion(
          status: const Value<String>('taken'),
          takenAt: Value<DateTime?>(actualTakenAt),
          recordedAt: Value<DateTime?>(now),
        ),
      );
    });
  }

  /// Mark dose skipped.
  Future<void> markSkipped(int doseId) async {
    final now = DateTime.now();
    await (_db.update(
      _db.doseEvents,
    )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
      DoseEventsCompanion(
        status: const Value<String>('skipped'),
        recordedAt: Value<DateTime?>(now),
      ),
    );
  }

  /// Undo dose: if previously taken, restores exact stock count and reverts status to pending.
  Future<void> undoDose(int doseId) async {
    await _db.transaction(() async {
      final dose = await (_db.select(
        _db.doseEvents,
      )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();

      if (dose.status == 'taken') {
        final medicine =
            await (_db.select(_db.medicines)
                  ..where(($MedicinesTable t) => t.id.equals(dose.medicineId)))
                .getSingle();

        // Restore stock
        final double restoredStock = medicine.stockCount + dose.amount;
        await (_db.update(
          _db.medicines,
        )..where(($MedicinesTable t) => t.id.equals(medicine.id))).write(
          MedicinesCompanion(stockCount: Value<double>(restoredStock)),
        );
      }

      // Revert status to pending
      await (_db.update(
        _db.doseEvents,
      )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
        const DoseEventsCompanion(
          status: Value<String>('pending'),
          takenAt: Value<DateTime?>(null),
        ),
      );
    });
  }

  /// Updates only the actual taken time of an already-taken dose. Per spec 3.13,
  /// changing the time of an already-taken dose does NOT change stock.
  Future<void> updateTakenTime(int doseId, DateTime takenAt) async {
    await (_db.update(_db.doseEvents)
          ..where(($DoseEventsTable t) => t.id.equals(doseId)))
        .write(DoseEventsCompanion(takenAt: Value<DateTime?>(takenAt)));
  }

  /// Snooze dose: temporarily sets snoozedUntil; planned time is never overwritten.
  Future<void> snoozeDose(
    int doseId, {
    Duration duration = const Duration(minutes: 10),
  }) async {
    final snoozedUntil = DateTime.now().add(duration);
    await (_db.update(
      _db.doseEvents,
    )..where(($DoseEventsTable t) => t.id.equals(doseId))).write(
      DoseEventsCompanion(snoozedUntil: Value<DateTime?>(snoozedUntil)),
    );
  }

  /// Reconciles missed doses: any pending dose where now > plannedAt + graceWindow becomes missed.
  Future<int> reconcileMissedDoses({
    required int personId,
    int graceMinutes = 60,
    DateTime? currentTime,
  }) async {
    final now = currentTime ?? DateTime.now();
    final threshold = now.subtract(Duration(minutes: graceMinutes));

    final pendingOverdue =
        await (_db.select(_db.doseEvents)..where(
              ($DoseEventsTable t) =>
                  t.personId.equals(personId) &
                  t.status.equals('pending') &
                  t.plannedAt.isSmallerThanValue(threshold),
            ))
            .get();

    for (final dose in pendingOverdue) {
      await (_db.update(_db.doseEvents)
            ..where(($DoseEventsTable t) => t.id.equals(dose.id)))
          .write(const DoseEventsCompanion(status: Value<String>('missed')));
    }

    return pendingOverdue.length;
  }

  /// Generates rolling 7-day DoseEvents from active schedules on app start.
  Future<void> generateRollingDoses({
    required int personId,
    DateTime? startDate,
    int days = 7,
  }) async {
    final start = startDate ?? DateTime.now();
    final activeMeds =
        await (_db.select(_db.medicines)..where(
              ($MedicinesTable t) =>
                  t.personId.equals(personId) &
                  t.status.equals('active') &
                  t.isAsNeeded.equals(false),
            ))
            .get();

    for (final med in activeMeds) {
      final schedules = await (_db.select(
        _db.schedules,
      )..where(($SchedulesTable t) => t.medicineId.equals(med.id))).get();

      for (final sched in schedules) {
        List<String> timesList = <String>[];
        try {
          final decoded = jsonDecode(sched.times);
          if (decoded is List) {
            timesList = decoded.map((e) => e.toString()).toList();
          }
        } catch (_) {
          timesList = <String>['08:00'];
        }

        for (int i = 0; i < days; i++) {
          final targetDay = start.add(Duration(days: i));
          final weekdayIndex = (targetDay.weekday - 1); // 0 = Mon, 6 = Sun

          // Check frequency rule
          if (!_appliesOnDay(sched, targetDay, weekdayIndex, start)) {
            continue;
          }

          for (final timeStr in timesList) {
            final parts = timeStr.split(':');
            final hour = int.parse(parts[0]);
            final minute = int.parse(parts[1]);
            final plannedDateTime = DateTime(
              targetDay.year,
              targetDay.month,
              targetDay.day,
              hour,
              minute,
            );

            // Check if dose event already exists for this planned time
            final existing =
                await (_db.select(_db.doseEvents)..where(
                      ($DoseEventsTable t) =>
                          t.medicineId.equals(med.id) &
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
                      amount: Value<double>(med.doseAmount),
                    ),
                  );
            }
          }
        }
      }
    }
  }

  bool _appliesOnDay(
    Schedule sched,
    DateTime targetDay,
    int weekdayIndex,
    DateTime cycleStart,
  ) {
    switch (sched.ruleType) {
      case 'weekdays':
        final mask = sched.weekdaysMask ?? 127;
        return (mask & (1 << weekdayIndex)) != 0;
      case 'everyNDays':
        final everyN = sched.everyN ?? 2;
        final differenceInDays = targetDay.difference(sched.startDate).inDays;
        return differenceInDays >= 0 && (differenceInDays % everyN == 0);
      case 'courseDays':
        final courseDays = sched.courseDays ?? 5;
        final differenceInDays = targetDay.difference(sched.startDate).inDays;
        return differenceInDays >= 0 && differenceInDays < courseDays;
      case 'daily':
      default:
        return true;
    }
  }
}
