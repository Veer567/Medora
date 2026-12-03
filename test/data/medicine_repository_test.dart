import 'dart:convert';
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

      final owner = await (db.select(
        db.persons,
      )..where(($PersonsTable t) => t.isOwner.equals(true))).getSingle();
      personId = owner.id;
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

    test('pause, autoResumePausedMedicines, and finish flows', () async {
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

      final pauseDate = DateTime(2026, 12, 1);
      await repo.pauseMedicine(medId, until: pauseDate);
      var med = await repo.getMedicine(medId);
      expect(med!.status, 'paused');
      expect(med.pausedUntil, pauseDate);

      // Before resume date -> stays paused
      expect(
        await repo.autoResumePausedMedicines(now: DateTime(2026, 11, 30)),
        0,
      );
      // On resume date -> resumes automatically
      expect(
        await repo.autoResumePausedMedicines(now: DateTime(2026, 12, 1)),
        1,
      );
      med = await repo.getMedicine(medId);
      expect(med!.status, 'active');
      expect(med.pausedUntil, isNull);

      await repo.finishMedicine(medId);
      med = await repo.getMedicine(medId);
      expect(med!.status, 'finished');
    });

    test(
      'recordRefill and updateStock re-arm refill alert thresholds',
      () async {
        final medId = await repo.createMedicine(
          MedicinesCompanion.insert(
            personId: personId,
            name: 'Amlodipine',
            strength: '5 mg',
            genericName: 'Amlodipine besylate',
            colorHex: '#4F7CAC',
            shape: 'capsule',
            stockCount: const Value<double>(2.0),
            lastRefillAlertThreshold: const Value<int?>(2),
            zeroStockAlertSent: const Value<bool>(true),
            refillSnoozedUntil: Value<DateTime?>(DateTime(2026, 12, 3)),
          ),
        );

        await repo.recordRefill(medId, 30.0);
        final med = await repo.getMedicine(medId);
        expect(med!.stockCount, 32.0);
        expect(med.lastRefillAlertThreshold, isNull);
        expect(med.zeroStockAlertSent, isFalse);
        expect(med.refillSnoozedUntil, isNull);
      },
    );

    test(
      'computeDaysLeft respects frequency rules and as-needed returns null',
      () async {
        final int dailyId = await repo.createMedicine(
          MedicinesCompanion.insert(
            personId: personId,
            name: 'Metformin',
            strength: '500 mg',
            genericName: 'Metformin',
            colorHex: '#EDE7D6',
            shape: 'oval',
            doseAmount: const Value<double>(0.5),
            stockCount: const Value<double>(10.0),
          ),
        );
        await db
            .into(db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: personId,
                medicineId: dailyId,
                times: jsonEncode(<String>['08:00', '20:00']),
                startDate: DateTime(2026, 11, 28),
              ),
            );
        final dailyMed = (await repo.getMedicine(dailyId))!;
        final dailyScheds = await (db.select(
          db.schedules,
        )..where(($SchedulesTable t) => t.medicineId.equals(dailyId))).get();
        // 10 / (2 * 0.5) = 10 days
        expect(MedicineRepository.computeDaysLeft(dailyMed, dailyScheds), 10);

        final int prnId = await repo.createMedicine(
          MedicinesCompanion.insert(
            personId: personId,
            name: 'Dolo',
            strength: '650 mg',
            genericName: 'Paracetamol',
            colorHex: '#7DB36B',
            shape: 'tablet',
            isAsNeeded: const Value<bool>(true),
            stockCount: const Value<double>(5.0),
          ),
        );
        final prnMed = (await repo.getMedicine(prnId))!;
        expect(
          MedicineRepository.computeDaysLeft(prnMed, <Schedule>[]),
          isNull,
        );
      },
    );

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

      await repo.archiveMedicine(medId);
      var med = await repo.getMedicine(medId);
      expect(med!.status, 'archived');
      expect(med.previousStatus, 'active');

      await repo.restoreMedicine(medId);
      med = await repo.getMedicine(medId);
      expect(med!.status, 'active');

      await repo.deleteForever(medId);
      med = await repo.getMedicine(medId);
      expect(med, isNull);
    });
  });
}
