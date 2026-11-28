import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

final medicineRepositoryProvider = Provider<MedicineRepository>((Ref ref) {
  final db = ref.watch(databaseProvider);
  return MedicineRepository(db);
});

class MedicineRepository {
  MedicineRepository(this._db);

  final AppDatabase _db;

  Stream<List<Medicine>> watchMedicines({int? personId}) {
    final query = _db.select(_db.medicines);
    if (personId != null) {
      query.where(($MedicinesTable t) => t.personId.equals(personId));
    }
    return query.watch();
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

  Future<void> updateStock(int id, double newStock) async {
    await (_db.update(_db.medicines)
          ..where(($MedicinesTable t) => t.id.equals(id)))
        .write(MedicinesCompanion(stockCount: Value<double>(newStock)));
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

  Future<void> finishMedicine(int id) async {
    await (_db.update(_db.medicines)
          ..where(($MedicinesTable t) => t.id.equals(id)))
        .write(const MedicinesCompanion(status: Value<String>('finished')));
  }

  Future<void> archiveMedicine(int id) async {
    final current = await getMedicine(id);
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
    final current = await getMedicine(id);
    final restoreStatus = current?.previousStatus ?? 'active';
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
    // Delete associated schedule and doses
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
  }
}
