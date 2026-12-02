import 'dart:convert';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/dose_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  group('DoseRepository', () {
    late AppDatabase db;
    late DoseRepository repo;
    late int personId;
    late int medId;
    late int schedId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = DoseRepository(db);

      // Owner id 1 is seeded by onCreate, add second or fetch owner
      final owner = await (db.select(
        db.persons,
      )..where(($PersonsTable t) => t.isOwner.equals(true))).getSingle();
      personId = owner.id;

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
              personId: personId,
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
        final start = DateTime(2026, 11, 28, 5, 0);
        await repo.generateRollingDoses(
          personId: personId,
          startDate: start,
          days: 7,
        );

        final doses = await (db.select(db.doseEvents)).get();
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

    test(
      'skipPastOnFirstDay prevents creating already-missed doses for new meds (Spec 9.2)',
      () async {
        // Added at 13:40 with 08:00 and 20:00 times -> 08:00 today skipped
        await repo.generateRollingDoses(
          personId: personId,
          startDate: DateTime(2026, 11, 28, 13, 40),
          days: 2,
          skipPastOnFirstDay: true,
        );

        final doses =
            await (db.select(db.doseEvents)
                  ..orderBy(<OrderingTerm Function($DoseEventsTable)>[
                    ($DoseEventsTable t) => OrderingTerm.asc(t.plannedAt),
                  ]))
                .get();
        expect(doses.length, 3); // 20:00 today, 08:00 + 20:00 tomorrow
        expect(doses.first.plannedAt, DateTime(2026, 11, 28, 20, 0));
      },
    );

    test(
      'everyNDays stays accurate across DST transitions (Spec 3.21 & 3.25)',
      () async {
        // Spring forward in America/New_York is 2026-03-08 (23-hour day).
        final int dstMedId = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: personId,
                name: 'Levothyroxine',
                strength: '50 mcg',
                genericName: 'Levothyroxine',
                colorHex: '#EDE7D6',
                shape: 'tablet',
                stockCount: const Value<double>(30.0),
              ),
            );
        await db
            .into(db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: personId,
                medicineId: dstMedId,
                times: jsonEncode(<String>['08:00']),
                timeZoneId: const Value<String>('America/New_York'),
                ruleType: const Value<String>('everyNDays'),
                everyN: const Value<int>(2),
                startDate: DateTime(2026, 3, 7),
              ),
            );

        await repo.generateRollingDoses(
          personId: personId,
          startDate: DateTime(2026, 3, 7, 6, 0),
          days: 5,
          currentTimeZoneId: 'America/New_York',
        );

        final doses =
            await (db.select(db.doseEvents)
                  ..where(($DoseEventsTable t) => t.medicineId.equals(dstMedId))
                  ..orderBy(<OrderingTerm Function($DoseEventsTable)>[
                    ($DoseEventsTable t) => OrderingTerm.asc(t.plannedAt),
                  ]))
                .get();
        // Should apply on Mar 7, Mar 9, Mar 11 (skipping Mar 8 & Mar 10).
        expect(doses.map((DoseEvent d) => d.logicalDate).toList(), <String>[
          '2026-03-07',
          '2026-03-09',
          '2026-03-11',
        ]);
      },
    );

    test(
      'keepHomeTime anchors plannedAt to homeTimeZoneId when travelling (Spec 3.25)',
      () async {
        final int homeMedId = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: personId,
                name: 'Tacrolimus',
                strength: '1 mg',
                genericName: 'Tacrolimus',
                colorHex: '#E8A33D',
                shape: 'capsule',
                keepHomeTime: const Value<bool>(true),
                homeTimeZoneId: const Value<String?>('Asia/Kolkata'),
                stockCount: const Value<double>(20.0),
              ),
            );
        await db
            .into(db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: personId,
                medicineId: homeMedId,
                times: jsonEncode(<String>['08:00']),
                timeZoneId: const Value<String>('Asia/Kolkata'),
                startDate: DateTime(2026, 11, 28),
              ),
            );

        await repo.generateRollingDoses(
          personId: personId,
          startDate: DateTime(2026, 11, 28, 6, 0),
          days: 1,
          currentTimeZoneId: 'Europe/London',
        );

        final doses = await (db.select(
          db.doseEvents,
        )..where(($DoseEventsTable t) => t.medicineId.equals(homeMedId))).get();
        expect(doses.length, 1);
        expect(doses.single.timeZoneId, 'Asia/Kolkata');
        // 08:00 IST == 02:30 UTC
        expect(doses.single.plannedAt.toUtc().hour, 2);
        expect(doses.single.plannedAt.toUtc().minute, 30);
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
              logicalDate: '2026-11-28',
              amount: const Value<double>(1.0),
            ),
          );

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
      expect(doseAfter.plannedAt, DateTime(2026, 11, 28, 8, 0));
    });

    test(
      'markManyTaken and undoManyDoses update group & stock atomically',
      () async {
        final int med2Id = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: personId,
                name: 'Calcium',
                strength: '500 mg',
                genericName: 'Calcium carbonate',
                colorHex: '#B493D9',
                shape: 'oval',
                doseAmount: const Value<double>(0.5),
                stockCount: const Value<double>(5.0),
              ),
            );
        final int d1 = await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: personId,
                medicineId: medId,
                plannedAt: DateTime(2026, 11, 28, 20, 0),
                logicalDate: '2026-11-28',
                amount: const Value<double>(1.0),
              ),
            );
        final int d2 = await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: personId,
                medicineId: med2Id,
                plannedAt: DateTime(2026, 11, 28, 20, 0),
                logicalDate: '2026-11-28',
                amount: const Value<double>(0.5),
              ),
            );

        await repo.markManyTaken(<int>[d1, d2]);
        expect(
          (await (db.select(
                db.medicines,
              )..where(($MedicinesTable t) => t.id.equals(medId))).getSingle())
              .stockCount,
          9.0,
        );
        expect(
          (await (db.select(
                db.medicines,
              )..where(($MedicinesTable t) => t.id.equals(med2Id))).getSingle())
              .stockCount,
          4.5,
        );

        await repo.undoManyDoses(<int>[d1, d2]);
        expect(
          (await (db.select(
                db.medicines,
              )..where(($MedicinesTable t) => t.id.equals(medId))).getSingle())
              .stockCount,
          10.0,
        );
        expect(
          (await (db.select(
                db.medicines,
              )..where(($MedicinesTable t) => t.id.equals(med2Id))).getSingle())
              .stockCount,
          5.0,
        );
      },
    );

    test('undoDose restores stock and resets status to pending', () async {
      final doseId = await db
          .into(db.doseEvents)
          .insert(
            DoseEventsCompanion.insert(
              personId: personId,
              scheduleId: Value<int?>(schedId),
              medicineId: medId,
              plannedAt: DateTime(2026, 11, 28, 8, 0),
              logicalDate: '2026-11-28',
              amount: const Value<double>(1.0),
            ),
          );

      await repo.markTaken(doseId);
      await repo.undoDose(doseId);

      final med = await (db.select(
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
                logicalDate: '2026-11-28',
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
      'reconcileMissedDoses handles both grace window and logical-day rollover (Spec 3.21)',
      () async {
        // Night dose at 03:30 belonging to logical day 2026-11-28
        final int nightId = await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: personId,
                scheduleId: Value<int?>(schedId),
                medicineId: medId,
                plannedAt: DateTime(2026, 11, 29, 3, 30),
                logicalDate: '2026-11-28',
              ),
            );

        // At 03:50 on 2026-11-29 (still logical day 2026-11-28, inside 60m grace): pending
        int missed = await repo.reconcileMissedDoses(
          personId: personId,
          graceMinutes: 60,
          dayStartMinutes: 240,
          currentTime: DateTime(2026, 11, 29, 3, 50),
        );
        expect(missed, 0);

        // At 04:01 on 2026-11-29 (new logical day 2026-11-29): rollover marks missed
        missed = await repo.reconcileMissedDoses(
          personId: personId,
          graceMinutes: 60,
          dayStartMinutes: 240,
          currentTime: DateTime(2026, 11, 29, 4, 1),
        );
        expect(missed, 1);

        final dose = await (db.select(
          db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(nightId))).getSingle();
        expect(dose.status, 'missed');
      },
    );

    test(
      'logAsNeededDose counts doses by logical day (post-midnight stays on previous day)',
      () async {
        final int prnId = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: personId,
                name: 'Paracetamol',
                strength: '500 mg',
                genericName: 'Paracetamol',
                colorHex: '#7DB36B',
                shape: 'tablet',
                isAsNeeded: const Value<bool>(true),
                maxDosesPerDay: const Value<int?>(4),
                stockCount: const Value<double>(10.0),
              ),
            );

        await repo.logAsNeededDose(
          personId: personId,
          medicineId: prnId,
          amount: 1.0,
          loggedAt: DateTime(2026, 11, 28, 22, 0),
        );
        await repo.logAsNeededDose(
          personId: personId,
          medicineId: prnId,
          amount: 1.0,
          loggedAt: DateTime(2026, 11, 29, 1, 30),
        );

        expect(
          await repo.getAsNeededCountForLogicalDay(
            medicineId: prnId,
            logicalDateKey: '2026-11-28',
          ),
          2,
        );
        expect(
          await repo.getAsNeededCountForLogicalDay(
            medicineId: prnId,
            logicalDateKey: SlotCalculator.logicalDateKey(
              DateTime(2026, 11, 29, 4, 5),
            ),
          ),
          0,
        );
      },
    );
  });
}
