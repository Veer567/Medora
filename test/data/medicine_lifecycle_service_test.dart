import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/notification_service.dart';
import 'package:medirem/data/repositories/dose_repository.dart';
import 'package:medirem/data/repositories/medicine_lifecycle_service.dart';
import 'package:medirem/data/repositories/medicine_repository.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';

void main() {
  late AppDatabase db;
  late MedicineRepository medRepo;
  late DoseRepository doseRepo;
  late MedicineLifecycleService lifecycle;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    medRepo = MedicineRepository(db);
    doseRepo = DoseRepository(db);
    final SettingsRepository settingsRepo = SettingsRepository(db);
    lifecycle = MedicineLifecycleService(
      db: db,
      medicineRepo: medRepo,
      doseRepo: doseRepo,
      personRepo: PersonRepository(db),
      settingsRepo: settingsRepo,
      notifications: NotificationService(
        db: db,
        doseRepo: doseRepo,
        medRepo: medRepo,
        settingsRepo: settingsRepo,
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('new medicine skips past times on day 0 (Spec §9.2)', () async {
    final DateTime now = DateTime(2026, 11, 23, 13, 40);
    final MedicineSaveResult res = await lifecycle.saveMedicine(
      const MedicineSaveInput(
        personId: 1,
        name: 'Metformin',
        strength: '500 mg',
        genericName: 'Metformin',
        colorHex: '#EDE7D6',
        shape: 'oval',
        doseAmount: 1.0,
        unit: 'tablet',
        isAsNeeded: false,
        instructions: 'After food',
        stockCount: 30,
        timesHm: <String>['08:00', '20:00'],
      ),
      now: now,
    );

    expect(res.firstPlannedDose, DateTime(2026, 11, 23, 20, 0));
    final List<DoseEvent> today = await doseRepo.getDosesForLogicalDate(
      personId: 1,
      logicalDateKey: SlotCalculator.logicalDateKey(now),
    );
    // Only 20:00 is scheduled for today; 08:00 is not created as a past/missed dose.
    expect(today.length, 1);
    expect(today.single.plannedAt.hour, 20);
  });

  test(
    'editing medicine applies from now on and preserves past taken doses (Spec §3.14)',
    () async {
      final DateTime morning = DateTime(2026, 11, 23, 8, 0);
      final MedicineSaveResult created = await lifecycle.saveMedicine(
        const MedicineSaveInput(
          personId: 1,
          name: 'Amlodipine',
          strength: '5 mg',
          genericName: 'Amlodipine',
          colorHex: '#4F7CAC',
          shape: 'capsule',
          doseAmount: 1.0,
          unit: 'tablet',
          isAsNeeded: false,
          instructions: '',
          stockCount: 30,
          timesHm: <String>['08:00', '20:00'],
        ),
        now: DateTime(2026, 11, 23, 7, 0),
      );

      final List<DoseEvent> initialToday = await doseRepo
          .getDosesForLogicalDate(
            personId: 1,
            logicalDateKey: SlotCalculator.logicalDateKey(morning),
          );
      final DoseEvent morningDose = initialToday.firstWhere(
        (DoseEvent d) => d.plannedAt.hour == 8,
      );
      await doseRepo.markTaken(
        morningDose.id,
        takenAt: DateTime(2026, 11, 23, 8, 3),
      );

      // Edit at 13:30: change times from 08:00 + 20:00 to 09:00 + 21:00.
      await lifecycle.saveMedicine(
        MedicineSaveInput(
          existingMedicineId: created.medicineId,
          personId: 1,
          name: 'Amlodipine',
          strength: '10 mg',
          genericName: 'Amlodipine',
          colorHex: '#4F7CAC',
          shape: 'capsule',
          doseAmount: 1.0,
          unit: 'tablet',
          isAsNeeded: false,
          instructions: '',
          stockCount: 29,
          timesHm: const <String>['09:00', '21:00'],
        ),
        now: DateTime(2026, 11, 23, 13, 30),
      );

      final List<DoseEvent> afterEdit = await doseRepo.getDosesForLogicalDate(
        personId: 1,
        logicalDateKey: SlotCalculator.logicalDateKey(morning),
      );
      expect(
        afterEdit.any(
          (DoseEvent d) => d.id == morningDose.id && d.status == 'taken',
        ),
        isTrue,
      );
      expect(afterEdit.any((DoseEvent d) => d.plannedAt.hour == 20), isFalse);
      expect(
        afterEdit.any(
          (DoseEvent d) => d.plannedAt.hour == 21 && d.status == 'pending',
        ),
        isTrue,
      );
    },
  );

  test(
    'pause, resume, finish, archive, restore, and deleteForever maintain active-only invariants',
    () async {
      final DateTime t0 = DateTime(2026, 11, 23, 7, 0);
      final MedicineSaveResult res = await lifecycle.saveMedicine(
        const MedicineSaveInput(
          personId: 1,
          name: 'Vitamin D3',
          strength: '60000 IU',
          genericName: 'Cholecalciferol',
          colorHex: '#E8A33D',
          shape: 'oval',
          doseAmount: 1.0,
          unit: 'capsule',
          isAsNeeded: false,
          instructions: '',
          stockCount: 10,
          timesHm: <String>['08:00', '20:00'],
        ),
        now: t0,
      );

      // Duplicate check catches matching active medicine.
      final Medicine? dup = await medRepo.findDuplicateActive(
        1,
        name: 'vitamin d3',
      );
      expect(dup?.id, res.medicineId);

      // Pause clears pending doses and leaves medicine paused.
      await lifecycle.pauseMedicine(
        res.medicineId,
        now: DateTime(2026, 11, 23, 9, 0),
      );
      expect((await medRepo.getMedicine(res.medicineId))!.status, 'paused');
      expect(await db.select(db.doseEvents).get(), isEmpty);

      // Resume at 13:00 creates only the remaining 20:00 dose for today.
      await lifecycle.resumeMedicine(
        res.medicineId,
        now: DateTime(2026, 11, 23, 13, 0),
      );
      expect((await medRepo.getMedicine(res.medicineId))!.status, 'active');
      final List<DoseEvent> todayAfterResume = await doseRepo
          .getDosesForLogicalDate(personId: 1, logicalDateKey: '2026-11-23');
      expect(todayAfterResume.single.plannedAt.hour, 20);

      // Finish then Archive then Restore -> restores to 'finished' (previousStatus!).
      await lifecycle.finishMedicine(res.medicineId, now: t0);
      expect((await medRepo.getMedicine(res.medicineId))!.status, 'finished');
      await lifecycle.archiveMedicine(res.medicineId, now: t0);
      expect((await medRepo.getMedicine(res.medicineId))!.status, 'archived');
      await lifecycle.restoreArchivedMedicine(res.medicineId, now: t0);
      expect((await medRepo.getMedicine(res.medicineId))!.status, 'finished');

      // Permanent delete purges medicine, schedules, and doses.
      await lifecycle.deleteForever(res.medicineId, now: t0);
      expect(await medRepo.getMedicine(res.medicineId), isNull);
      expect(await db.select(db.schedules).get(), isEmpty);
    },
  );
}
