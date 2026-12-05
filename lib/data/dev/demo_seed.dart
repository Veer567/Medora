import 'dart:convert';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import '../repositories/slot_calculator.dart';

/// Dev-only demo seed data matching docs/reference/medirem-demo.html.
/// Strictly excluded from release builds.
class DemoSeed {
  DemoSeed._();

  static Future<void> seedDemoData(
    AppDatabase db, {
    bool includeHistory = false,
  }) async {
    final existingMeds = await db.select(db.medicines).get();
    if (existingMeds.isNotEmpty) {
      return;
    }

    var owner = await (db.select(
      db.persons,
    )..where(($PersonsTable t) => t.isOwner.equals(true))).getSingleOrNull();
    if (owner == null) {
      final ownerId = await db
          .into(db.persons)
          .insert(
            PersonsCompanion.insert(
              name: 'Veer',
              isOwner: const Value<bool>(true),
            ),
          );
      owner = await (db.select(
        db.persons,
      )..where(($PersonsTable t) => t.id.equals(ownerId))).getSingle();
    }

    final int personId = owner.id;
    final DateTime now = DateTime.now();
    final DateTime logicalToday = SlotCalculator.logicalDateOf(now);
    final String logicalKey = SlotCalculator.formatDateKey(logicalToday);

    // 1. Metformin 500 mg
    final int m1 = await db
        .into(db.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: personId,
            name: 'Metformin',
            strength: '500 mg',
            genericName: 'Metformin hydrochloride',
            colorHex: '#EDE7D6',
            shape: 'oval',
            doseAmount: const Value<double>(1.0),
            unit: const Value<String>('tablet'),
            instructions: const Value<String>(
              'Take with food to avoid an upset stomach.',
            ),
            stockCount: const Value<double>(24.0),
          ),
        );

    // 2. Vitamin D3 60,000 IU
    final int m2 = await db
        .into(db.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: personId,
            name: 'Vitamin D3',
            strength: '60,000 IU',
            genericName: 'Cholecalciferol',
            colorHex: '#E8A33D',
            shape: 'oval',
            doseAmount: const Value<double>(1.0),
            unit: const Value<String>('capsule'),
            instructions: const Value<String>(
              'Supports bones. Often taken once a week.',
            ),
            stockCount: const Value<double>(9.0),
          ),
        );

    // 3. Amlodipine 5 mg
    final int m3 = await db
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
            unit: const Value<String>('tablet'),
            instructions: const Value<String>(
              'Keeps blood pressure steady. Take at the same time every day.',
            ),
            stockCount: const Value<double>(4.0),
          ),
        );

    // 4. Atorvastatin 10 mg
    final int m4 = await db
        .into(db.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: personId,
            name: 'Atorvastatin',
            strength: '10 mg',
            genericName: 'Atorvastatin calcium',
            colorHex: '#E27D8F',
            shape: 'tablet',
            doseAmount: const Value<double>(1.0),
            unit: const Value<String>('tablet'),
            instructions: const Value<String>(
              'Lowers cholesterol. Best taken after dinner.',
            ),
            stockCount: const Value<double>(18.0),
          ),
        );

    // Schedules
    final int s1 = await db
        .into(db.schedules)
        .insert(
          SchedulesCompanion.insert(
            personId: personId,
            medicineId: m1,
            times: jsonEncode(<String>['08:00', '21:30']),
            startDate: logicalToday,
          ),
        );

    final int s2 = await db
        .into(db.schedules)
        .insert(
          SchedulesCompanion.insert(
            personId: personId,
            medicineId: m2,
            times: jsonEncode(<String>['08:00']),
            startDate: logicalToday,
          ),
        );

    final int s3 = await db
        .into(db.schedules)
        .insert(
          SchedulesCompanion.insert(
            personId: personId,
            medicineId: m3,
            times: jsonEncode(<String>['13:30']),
            startDate: logicalToday,
          ),
        );

    final int s4 = await db
        .into(db.schedules)
        .insert(
          SchedulesCompanion.insert(
            personId: personId,
            medicineId: m4,
            times: jsonEncode(<String>['20:00']),
            startDate: logicalToday,
          ),
        );

    // Seed Demo DoseEvents for Today
    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: personId,
            scheduleId: Value<int?>(s1),
            medicineId: m1,
            plannedAt: DateTime(
              logicalToday.year,
              logicalToday.month,
              logicalToday.day,
              8,
              0,
            ),
            logicalDate: logicalKey,
            status: const Value<String>('taken'),
            takenAt: Value<DateTime?>(
              DateTime(
                logicalToday.year,
                logicalToday.month,
                logicalToday.day,
                8,
                5,
              ),
            ),
            recordedAt: Value<DateTime?>(
              DateTime(
                logicalToday.year,
                logicalToday.month,
                logicalToday.day,
                8,
                5,
              ),
            ),
          ),
        );

    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: personId,
            scheduleId: Value<int?>(s2),
            medicineId: m2,
            plannedAt: DateTime(
              logicalToday.year,
              logicalToday.month,
              logicalToday.day,
              8,
              0,
            ),
            logicalDate: logicalKey,
            status: const Value<String>('taken'),
            takenAt: Value<DateTime?>(
              DateTime(
                logicalToday.year,
                logicalToday.month,
                logicalToday.day,
                8,
                6,
              ),
            ),
            recordedAt: Value<DateTime?>(
              DateTime(
                logicalToday.year,
                logicalToday.month,
                logicalToday.day,
                8,
                6,
              ),
            ),
          ),
        );

    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: personId,
            scheduleId: Value<int?>(s3),
            medicineId: m3,
            plannedAt: DateTime(
              logicalToday.year,
              logicalToday.month,
              logicalToday.day,
              13,
              30,
            ),
            logicalDate: logicalKey,
            status: const Value<String>('pending'),
          ),
        );

    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: personId,
            scheduleId: Value<int?>(s4),
            medicineId: m4,
            plannedAt: DateTime(
              logicalToday.year,
              logicalToday.month,
              logicalToday.day,
              20,
              0,
            ),
            logicalDate: logicalKey,
            status: const Value<String>('pending'),
          ),
        );

    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: personId,
            scheduleId: Value<int?>(s1),
            medicineId: m1,
            plannedAt: DateTime(
              logicalToday.year,
              logicalToday.month,
              logicalToday.day,
              21,
              30,
            ),
            logicalDate: logicalKey,
            status: const Value<String>('pending'),
          ),
        );

    // Seed 13 prior days of dev history when [includeHistory] is true so
    // Insights stats, 14-day grid, missed-pattern card, and PDF can be previewed.
    if (!includeHistory) {
      return;
    }
    for (int daysAgo = 1; daysAgo <= 13; daysAgo++) {
      final DateTime d = DateTime(
        logicalToday.year,
        logicalToday.month,
        logicalToday.day - daysAgo,
      );
      final String dKey = SlotCalculator.formatDateKey(d);
      final List<(int medId, int schedId, int h, int m, String status)>
      slots = <(int, int, int, int, String)>[
        (m1, s1, 8, 0, daysAgo == 10 ? 'missed' : 'taken'),
        (m3, s3, 13, 30, 'taken'),
        (
          m4,
          s4,
          20,
          0,
          (daysAgo == 1 || daysAgo == 4 || daysAgo == 8) ? 'missed' : 'taken',
        ),
        (m1, s1, 21, 30, (daysAgo == 2 || daysAgo == 6) ? 'missed' : 'taken'),
      ];
      for (final (medId, schedId, h, min, status) in slots) {
        final DateTime planned = DateTime(d.year, d.month, d.day, h, min);
        final bool isTaken = status == 'taken';
        await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: personId,
                scheduleId: Value<int?>(schedId),
                medicineId: medId,
                plannedAt: planned,
                logicalDate: dKey,
                status: Value<String>(status),
                takenAt: Value<DateTime?>(
                  isTaken ? planned.add(const Duration(minutes: 5)) : null,
                ),
                recordedAt: Value<DateTime?>(
                  isTaken ? planned.add(const Duration(minutes: 5)) : null,
                ),
              ),
            );
      }
    }
  }
}
