import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/notification_service.dart';
import 'package:medirem/data/notifications/reminder_planner.dart';
import 'package:medirem/data/repositories/dose_repository.dart';
import 'package:medirem/data/repositories/settings_repository.dart';

void main() {
  late AppDatabase db;
  late DoseRepository repo;
  late SettingsRepository settingsRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DoseRepository(db);
    settingsRepo = SettingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<(int doseId, int medId)> seedPendingDose({
    int personId = 1,
    double stock = 10.0,
    DateTime? plannedAt,
  }) async {
    final int medId = await db
        .into(db.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: personId,
            name: 'Amlodipine',
            strength: '5 mg',
            genericName: 'amlodipine',
            colorHex: '#4F7CAC',
            shape: 'capsule',
            stockCount: Value<double>(stock),
          ),
        );
    final DateTime time = plannedAt ?? DateTime(2026, 11, 28, 8, 0);
    final int doseId = await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: personId,
            medicineId: medId,
            plannedAt: time,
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

  test(
    'applyGroupAction Take all acts only on target person and time',
    () async {
      final int momId = await db
          .into(db.persons)
          .insert(PersonsCompanion.insert(name: 'Mom'));
      final DateTime slot = DateTime(2026, 11, 28, 8, 0);
      final (int d1, int m1) = await seedPendingDose(
        personId: 1,
        stock: 10,
        plannedAt: slot,
      );
      final (int d2, int m2) = await seedPendingDose(
        personId: 1,
        stock: 8,
        plannedAt: slot,
      );
      final (int momDose, int _) = await seedPendingDose(
        personId: momId,
        stock: 5,
        plannedAt: slot,
      );

      await applyGroupAction(
        db,
        repo,
        ParsedDoseGroupPayload(
          personId: 1,
          plannedEpochSeconds: slot.millisecondsSinceEpoch ~/ 1000,
        ),
        ReminderAction.takeAll,
      );

      expect(
        (await (db.select(
          db.doseEvents,
        )..where((t) => t.id.equals(d1))).getSingle()).status,
        'taken',
      );
      expect(
        (await (db.select(
          db.doseEvents,
        )..where((t) => t.id.equals(d2))).getSingle()).status,
        'taken',
      );
      expect(
        (await (db.select(
          db.doseEvents,
        )..where((t) => t.id.equals(momDose))).getSingle()).status,
        'pending', // Mom's dose at same time untouched!
      );
      expect(
        (await (db.select(
          db.medicines,
        )..where((t) => t.id.equals(m1))).getSingle()).stockCount,
        9.0,
      );
      expect(
        (await (db.select(
          db.medicines,
        )..where((t) => t.id.equals(m2))).getSingle()).stockCount,
        7.0,
      );
    },
  );

  test('applyGroupAction Skip all and Snooze update group doses', () async {
    final DateTime slot = DateTime(2026, 11, 28, 20, 0);
    final (int d1, int _) = await seedPendingDose(personId: 1, plannedAt: slot);
    final (int d2, int _) = await seedPendingDose(personId: 1, plannedAt: slot);
    final group = ParsedDoseGroupPayload(
      personId: 1,
      plannedEpochSeconds: slot.millisecondsSinceEpoch ~/ 1000,
    );

    await applyGroupAction(db, repo, group, ReminderAction.snooze);
    expect(
      (await (db.select(
        db.doseEvents,
      )..where((t) => t.id.equals(d1))).getSingle()).snoozedUntil,
      isNotNull,
    );

    await applyGroupAction(db, repo, group, ReminderAction.skipAll);
    expect(
      (await (db.select(
        db.doseEvents,
      )..where((t) => t.id.equals(d2))).getSingle()).status,
      'skipped',
    );
  });

  test(
    'applyRefillTomorrowAction snoozes listed medicines to tomorrow at alert time',
    () async {
      final (int _, int m1) = await seedPendingDose(personId: 1, stock: 2);
      final DateTime now = DateTime(2026, 11, 28, 10, 0);
      await applyRefillTomorrowAction(
        db,
        settingsRepo,
        ParsedRefillPayload(
          personId: 1,
          dateKey: '2026-11-28',
          medicineIds: <int>[m1],
        ),
        now: now,
      );
      final Medicine med = await (db.select(
        db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(m1))).getSingle();
      expect(med.refillSnoozedUntil, DateTime(2026, 11, 29, 9, 0));
    },
  );
}
