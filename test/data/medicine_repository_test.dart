import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/medicine_repository.dart';

void main() {
  group('MedicineRepository', () {
    late AppDatabase db;
    late MedicineRepository repo;
    late int personId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = MedicineRepository(db);

      personId = await db
          .into(db.persons)
          .insert(
            PersonsCompanion.insert(
              name: 'Me',
              isOwner: const Value<bool>(true),
            ),
          );
    });

    tearDown(() async {
      await db.close();
    });

    test('add and fetch medicine', () async {
      final medId = await repo.createMedicine(
        MedicinesCompanion.insert(
          personId: personId,
          name: 'Metformin',
          strength: '500 mg',
          genericName: 'Metformin hydrochloride',
          colorHex: '#EDE7D6',
          shape: 'oval',
          doseAmount: const Value<double>(1.0),
          unit: const Value<String>('tablet'),
          stockCount: const Value<double>(24.0),
        ),
      );

      final med = await repo.getMedicine(medId);
      expect(med, isNotNull);
      expect(med!.name, 'Metformin');
      expect(med.stockCount, 24.0);
      expect(med.status, 'active');
    });

    test('pause, resume, and finish medicine flows', () async {
      final medId = await repo.createMedicine(
        MedicinesCompanion.insert(
          personId: personId,
          name: 'Amlodipine',
          strength: '5 mg',
          genericName: 'Amlodipine besylate',
          colorHex: '#4F7CAC',
          shape: 'capsule',
        ),
      );

      // Pause
      final pauseDate = DateTime(2026, 12, 1);
      await repo.pauseMedicine(medId, until: pauseDate);
      var med = await repo.getMedicine(medId);
      expect(med!.status, 'paused');
      expect(med.pausedUntil, pauseDate);

      // Resume
      await repo.resumeMedicine(medId);
      med = await repo.getMedicine(medId);
      expect(med!.status, 'active');
      expect(med.pausedUntil, isNull);

      // Finish
      await repo.finishMedicine(medId);
      med = await repo.getMedicine(medId);
      expect(med!.status, 'finished');
    });

    test('archive, restore, and delete forever', () async {
      final medId = await repo.createMedicine(
        MedicinesCompanion.insert(
          personId: personId,
          name: 'Atorvastatin',
          strength: '10 mg',
          genericName: 'Atorvastatin calcium',
          colorHex: '#E27D8F',
          shape: 'tablet',
        ),
      );

      // Archive
      await repo.archiveMedicine(medId);
      var med = await repo.getMedicine(medId);
      expect(med!.status, 'archived');
      expect(med.previousStatus, 'active');

      // Restore
      await repo.restoreMedicine(medId);
      med = await repo.getMedicine(medId);
      expect(med!.status, 'active');

      // Delete forever
      await repo.deleteForever(medId);
      med = await repo.getMedicine(medId);
      expect(med, isNull);
    });
  });
}
