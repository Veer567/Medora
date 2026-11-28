import 'dart:convert';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/dose_repository.dart';

void main() {
  group('DoseRepository', () {
    late AppDatabase db;
    late DoseRepository repo;
    late int personId;
    late int medId;
    late int schedId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = DoseRepository(db);

      personId = await db
          .into(db.persons)
          .insert(
            PersonsCompanion.insert(
              name: 'Me',
              isOwner: const Value<bool>(true),
            ),
          );

      medId = await db
          .into(db.medicines)
          .insert(
            MedicinesCompanion.insert(
              personId: personId,
              name: 'Amlodipine',
              strength: '5 mg',
              genericName: 'Amlodipine besylate',
              colorHex: '#4F7CAC',
              shape: 'capsule',
              doseAmount: const Value<double>(1.0),
              stockCount: const Value<double>(10.0),
            ),
          );

      schedId = await db
          .into(db.schedules)
          .insert(
            SchedulesCompanion.insert(
              medicineId: medId,
              times: jsonEncode(<String>['08:00', '20:00']),
              startDate: DateTime(2026, 11, 28),
            ),
          );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'generateRollingDoses creates doses across 7-day window without duplicates',
      () async {
        final start = DateTime(2026, 11, 28);
        await repo.generateRollingDoses(
          personId: personId,
          startDate: start,
          days: 7,
        );

        final doses = await (db.select(db.doseEvents)).get();
        // 2 doses per day x 7 days = 14 doses
        expect(doses.length, 14);

        // Re-running generation does not create duplicates
        await repo.generateRollingDoses(
          personId: personId,
          startDate: start,
          days: 7,
        );
        final dosesAfterSecondRun = await (db.select(db.doseEvents)).get();
        expect(dosesAfterSecondRun.length, 14);
      },
    );

    test('markTaken decrements stock and records taken time', () async {
      final doseId = await db
          .into(db.doseEvents)
          .insert(
            DoseEventsCompanion.insert(
              personId: personId,
              scheduleId: Value<int?>(schedId),
              medicineId: medId,
              plannedAt: DateTime(2026, 11, 28, 8, 0),
              amount: const Value<double>(1.0),
            ),
          );

      final medBefore = await (db.select(
        db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(medId))).getSingle();
      expect(medBefore.stockCount, 10.0);

      final takenTime = DateTime(2026, 11, 28, 8, 10);
      await repo.markTaken(doseId, takenAt: takenTime);

      final medAfter = await (db.select(
        db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(medId))).getSingle();
      expect(medAfter.stockCount, 9.0);

      final doseAfter = await (db.select(
        db.doseEvents,
      )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();
      expect(doseAfter.status, 'taken');
      expect(doseAfter.takenAt, takenTime);
      expect(
        doseAfter.plannedAt,
        DateTime(2026, 11, 28, 8, 0),
      ); // Never overwritten
    });

    test('undoDose restores stock and resets status to pending', () async {
      final doseId = await db
          .into(db.doseEvents)
          .insert(
            DoseEventsCompanion.insert(
              personId: personId,
              scheduleId: Value<int?>(schedId),
              medicineId: medId,
              plannedAt: DateTime(2026, 11, 28, 8, 0),
              amount: const Value<double>(1.0),
            ),
          );

      await repo.markTaken(doseId);
      var med = await (db.select(
        db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(medId))).getSingle();
      expect(med.stockCount, 9.0);

      await repo.undoDose(doseId);

      med = await (db.select(
        db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(medId))).getSingle();
      expect(med.stockCount, 10.0);

      final dose = await (db.select(
        db.doseEvents,
      )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();
      expect(dose.status, 'pending');
      expect(dose.takenAt, isNull);
    });

    test(
      'snoozeDose updates snoozedUntil without overwriting plannedAt',
      () async {
        final doseId = await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: personId,
                scheduleId: Value<int?>(schedId),
                medicineId: medId,
                plannedAt: DateTime(2026, 11, 28, 13, 30),
              ),
            );

        await repo.snoozeDose(doseId, duration: const Duration(minutes: 10));

        final dose = await (db.select(
          db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();
        expect(dose.plannedAt, DateTime(2026, 11, 28, 13, 30));
        expect(dose.snoozedUntil, isNotNull);
      },
    );

    test(
      'reconcileMissedDoses transitions overdue doses past grace window',
      () async {
        final plannedTime = DateTime(2026, 11, 28, 8, 0);

        final doseId = await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: personId,
                scheduleId: Value<int?>(schedId),
                medicineId: medId,
                plannedAt: plannedTime,
              ),
            );

        // Check at 8:30 (within 60m grace window): should stay pending
        int missed = await repo.reconcileMissedDoses(
          personId: personId,
          graceMinutes: 60,
          currentTime: DateTime(2026, 11, 28, 8, 30),
        );
        expect(missed, 0);

        // Check at 9:05 (past 60m grace window): should become missed
        missed = await repo.reconcileMissedDoses(
          personId: personId,
          graceMinutes: 60,
          currentTime: DateTime(2026, 11, 28, 9, 5),
        );
        expect(missed, 1);

        final dose = await (db.select(
          db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();
        expect(dose.status, 'missed');
      },
    );
  });
}
