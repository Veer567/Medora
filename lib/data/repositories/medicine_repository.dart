import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import 'slot_calculator.dart';

final medicineRepositoryProvider = Provider<MedicineRepository>((Ref ref) {
  final db = ref.watch(databaseProvider);
  return MedicineRepository(db);
});

class MedicineRepository {
  MedicineRepository(this._db);

  final AppDatabase _db;

  /// Pure days-left computation per MEDIREM_SPEC.md §3.10 & §3.23.
  /// Returns `null` for as-needed medicines (which track remaining pill count
  /// instead of days).
  static int? computeDaysLeft(Medicine med, List<Schedule> schedules) {
    if (med.isAsNeeded) {
      return null;
    }
    if (med.stockCount <= 0) {
      return 0;
    }
    double dosesPerDay = 0;
    for (final Schedule s in schedules) {
      int timesCount = 1;
      try {
        final dynamic decoded = jsonDecode(s.times);
        if (decoded is List && decoded.isNotEmpty) {
          timesCount = decoded.length;
        }
      } catch (_) {}

      switch (s.ruleType) {
        case 'weekdays':
          final int mask = s.weekdaysMask ?? 127;
          int activeDays = 0;
          for (int i = 0; i < 7; i++) {
            if ((mask & (1 << i)) != 0) {
              activeDays++;
            }
          }
          dosesPerDay += timesCount * (max(1, activeDays) / 7.0);
          break;
        case 'everyNDays':
          final int everyN = max(1, s.everyN ?? 2);
          dosesPerDay += timesCount / everyN;
          break;
        case 'daily':
        case 'courseDays':
        default:
          dosesPerDay += timesCount;
          break;
      }
    }
    final double dailyConsumption =
        max(1.0, dosesPerDay) * max(0.5, med.doseAmount);
    return (med.stockCount / dailyConsumption).floor();
  }

  Stream<List<Medicine>> watchMedicines({int? personId}) {
    final query = _db.select(_db.medicines);
    if (personId != null) {
      query.where(($MedicinesTable t) => t.personId.equals(personId));
    }
    return query.watch();
  }

  Stream<List<Schedule>> watchSchedules({int? personId}) {
    final query = _db.select(_db.schedules);
    if (personId != null) {
      query.where(($SchedulesTable t) => t.personId.equals(personId));
    }
    return query.watch();
  }

  Future<List<Schedule>> getSchedulesForMedicine(int medicineId) {
    return (_db.select(
      _db.schedules,
    )..where(($SchedulesTable t) => t.medicineId.equals(medicineId))).get();
  }

  /// Checks whether another active medicine for [personId] shares the same
  /// brand or generic name (Spec 8 item 11).
  Future<Medicine?> findDuplicateActive(
    int personId, {
    required String name,
    String genericName = '',
    int? excludeId,
  }) async {
    final String cleanName = name.trim().toLowerCase();
    final String cleanGeneric = genericName.trim().toLowerCase();
    if (cleanName.isEmpty) {
      return null;
    }
    final List<Medicine> active = await getActiveMedicines(personId: personId);
    for (final Medicine m in active) {
      if (excludeId != null && m.id == excludeId) {
        continue;
      }
      final String mName = m.name.trim().toLowerCase();
      final String mGeneric = m.genericName.trim().toLowerCase();
      if (mName == cleanName ||
          (cleanGeneric.isNotEmpty && mGeneric == cleanGeneric)) {
        return m;
      }
    }
    return null;
  }

  Future<List<Medicine>> getActiveMedicines({int? personId}) {
    final query = _db.select(_db.medicines)
      ..where(($MedicinesTable t) => t.status.equals('active'));
    if (personId != null) {
      query.where(($MedicinesTable t) => t.personId.equals(personId));
    }
    return query.get();
  }

  Future<Medicine?> getMedicine(int id) {
    return (_db.select(
      _db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> createMedicine(MedicinesCompanion entry) {
    return _db.into(_db.medicines).insert(entry);
  }

  Future<bool> updateMedicine(Medicine entry) {
    return _db.update(_db.medicines).replace(entry);
  }

  /// Sets stock to [newStock] (clamped >= 0). Raising stock re-arms all refill
  /// alert thresholds per Spec 3.23.
  Future<void> updateStock(int id, double newStock) async {
    final double clamped = max(0.0, newStock);
    await _db.transaction(() async {
      final Medicine? current = await getMedicine(id);
      final bool raised = current != null && clamped > current.stockCount;
      await (_db.update(
        _db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(id))).write(
        MedicinesCompanion(
          stockCount: Value<double>(clamped),
          lastRefillAlertThreshold: raised
              ? const Value<int?>(null)
              : const Value<int?>.absent(),
          zeroStockAlertSent: clamped > 0
              ? const Value<bool>(false)
              : const Value<bool>.absent(),
          refillSnoozedUntil: raised
              ? const Value<DateTime?>(null)
              : const Value<DateTime?>.absent(),
        ),
      );
    });
  }

  /// Adds [addedAmount] to stock and re-arms refill alert thresholds (Spec 3.23).
  Future<void> recordRefill(int id, double addedAmount) async {
    if (addedAmount <= 0) {
      return;
    }
    await _db.transaction(() async {
      final Medicine? current = await getMedicine(id);
      if (current == null) {
        return;
      }
      final double updated = current.stockCount + addedAmount;
      await (_db.update(
        _db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(id))).write(
        MedicinesCompanion(
          stockCount: Value<double>(updated),
          lastRefillAlertThreshold: const Value<int?>(null),
          zeroStockAlertSent: const Value<bool>(false),
          refillSnoozedUntil: const Value<DateTime?>(null),
        ),
      );
    });
  }

  Future<void> pauseMedicine(int id, {DateTime? until}) async {
    await (_db.update(
      _db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(id))).write(
      MedicinesCompanion(
        status: const Value<String>('paused'),
        pausedUntil: Value<DateTime?>(until),
      ),
    );
  }

  Future<void> resumeMedicine(int id) async {
    await (_db.update(
      _db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(id))).write(
      const MedicinesCompanion(
        status: Value<String>('active'),
        pausedUntil: Value<DateTime?>(null),
      ),
    );
  }

  /// Automatically resumes paused medicines whose `pausedUntil` date has
  /// arrived (Spec 3.14). Returns the number of medicines resumed.
  Future<int> autoResumePausedMedicines({DateTime? now}) async {
    final DateTime today = now ?? DateTime.now();
    final List<Medicine> paused = await (_db.select(
      _db.medicines,
    )..where(($MedicinesTable t) => t.status.equals('paused'))).get();

    int resumed = 0;
    for (final Medicine m in paused) {
      final DateTime? until = m.pausedUntil;
      if (until != null && SlotCalculator.calendarDayDiff(until, today) >= 0) {
        await resumeMedicine(m.id);
        resumed++;
      }
    }
    return resumed;
  }

  Future<void> finishMedicine(int id) async {
    await (_db.update(_db.medicines)
          ..where(($MedicinesTable t) => t.id.equals(id)))
        .write(const MedicinesCompanion(status: Value<String>('finished')));
  }

  Future<void> archiveMedicine(int id) async {
    final Medicine? current = await getMedicine(id);
    await (_db.update(
      _db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(id))).write(
      MedicinesCompanion(
        status: const Value<String>('archived'),
        previousStatus: Value<String?>(current?.status),
      ),
    );
  }

  Future<void> restoreMedicine(int id) async {
    final Medicine? current = await getMedicine(id);
    final String restoreStatus = current?.previousStatus ?? 'active';
    await (_db.update(
      _db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(id))).write(
      MedicinesCompanion(
        status: Value<String>(restoreStatus),
        previousStatus: const Value<String?>(null),
      ),
    );
  }

  Future<int> deleteForever(int id) async {
    return _db.transaction(() async {
      await (_db.delete(
        _db.doseEvents,
      )..where(($DoseEventsTable t) => t.medicineId.equals(id))).go();
      await (_db.delete(
        _db.schedules,
      )..where(($SchedulesTable t) => t.medicineId.equals(id))).go();
      await (_db.delete(
        _db.asNeededLogs,
      )..where(($AsNeededLogsTable t) => t.medicineId.equals(id))).go();
      return (_db.delete(
        _db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(id))).go();
    });
  }
}
