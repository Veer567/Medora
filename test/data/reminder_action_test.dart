import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/notification_service.dart';
import 'package:medirem/data/notifications/reminder_planner.dart';
import 'package:medirem/data/repositories/dose_repository.dart';

/// Exercises the shared action logic used by the background isolate handler
/// (applyReminderAction) directly against an in-memory database.
void main() {
  late AppDatabase db;
  late DoseRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DoseRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<(int doseId, int medId)> seedPendingDose({double stock = 10.0}) async {
    // Person id 1 ("Me") is seeded by the migration's onCreate.
    final int medId = await db
        .into(db.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: 1,
            name: 'Amlodipine',
            strength: '5 mg',
            genericName: 'amlodipine',
            colorHex: '#4F7CAC',
            shape: 'capsule',
            stockCount: Value<double>(stock),
          ),
        );
    final int doseId = await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: 1,
            medicineId: medId,
            plannedAt: DateTime(2026, 11, 28, 8, 0),
            logicalDate: '2026-11-28',
            amount: const Value<double>(1.0),
          ),
        );
    return (doseId, medId);
  }

  test('Taken marks the dose taken and decrements stock', () async {
    final (int doseId, int medId) = await seedPendingDose(stock: 10);
    await applyReminderAction(repo, doseId, ReminderAction.taken);

    final DoseEvent dose = await (db.select(
      db.doseEvents,
    )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();
    final Medicine med = await (db.select(
      db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(medId))).getSingle();

    expect(dose.status, 'taken');
    expect(dose.takenAt, isNotNull);
    expect(med.stockCount, 9.0);
  });

  test('Skip marks the dose skipped and leaves stock alone', () async {
    final (int doseId, int medId) = await seedPendingDose(stock: 10);
    await applyReminderAction(repo, doseId, ReminderAction.skip);

    final DoseEvent dose = await (db.select(
      db.doseEvents,
    )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();
    final Medicine med = await (db.select(
      db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(medId))).getSingle();

    expect(dose.status, 'skipped');
    expect(med.stockCount, 10.0);
  });

  test(
    'Snooze keeps planned time + pending status, sets snoozedUntil',
    () async {
      final (int doseId, int _) = await seedPendingDose();
      final DateTime before = DateTime(2026, 11, 28, 8, 0);
      await applyReminderAction(repo, doseId, ReminderAction.snooze);

      final DoseEvent dose = await (db.select(
        db.doseEvents,
      )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingle();

      expect(dose.status, 'pending');
      expect(dose.plannedAt, before); // never overwritten
      expect(dose.snoozedUntil, isNotNull);
    },
  );
}
