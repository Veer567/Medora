import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/home_widget/home_widget_service.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<Person> addPerson(String name) async {
    final int id = await PersonRepository(db).addPerson(name);
    return (db.select(
      db.persons,
    )..where(($PersonsTable t) => t.id.equals(id))).getSingle();
  }

  Future<Medicine> addMedicine({
    required int personId,
    required String name,
    required String strength,
    required String colorHex,
  }) async {
    final int id = await db
        .into(db.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: personId,
            name: name,
            strength: strength,
            genericName: name.toLowerCase(),
            colorHex: colorHex,
            shape: 'tablet',
          ),
        );
    return (db.select(
      db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(id))).getSingle();
  }

  Future<DoseEvent> addDose({
    required int personId,
    required int medicineId,
    required DateTime plannedAt,
    String status = 'pending',
  }) async {
    final int id = await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: personId,
            medicineId: medicineId,
            plannedAt: plannedAt,
            logicalDate: SlotCalculator.logicalDateKey(plannedAt),
            status: Value<String>(status),
          ),
        );
    return (db.select(
      db.doseEvents,
    )..where(($DoseEventsTable t) => t.id.equals(id))).getSingle();
  }

  group('HomeWidgetSnapshot.compute', () {
    final DateTime now = DateTime(2026, 12, 7, 7, 30);

    test(
      'hides medicine and person names when lockScreenPrivacy is ON',
      () async {
        final Person mom = await addPerson('Mom');
        final Medicine med = await addMedicine(
          personId: mom.id,
          name: 'Dolo 650',
          strength: '650 mg',
          colorHex: '#2F7D4F',
        );
        final DoseEvent dose = await addDose(
          personId: mom.id,
          medicineId: med.id,
          plannedAt: DateTime(2026, 12, 7, 8, 0),
        );
        final UserSetting settings = await SettingsRepository(db).getSettings();
        expect(settings.lockScreenPrivacy, isTrue);

        final HomeWidgetSnapshot snap = HomeWidgetSnapshot.compute(
          doses: <DoseEvent>[dose],
          medicines: <Medicine>[med],
          person: mom,
          multiPerson: true,
          settings: settings,
          now: now,
        );

        expect(snap.hasPendingDose, isTrue);
        expect(snap.titleLabel, 'Your next pill');
        expect(snap.personLabel, isEmpty);
        expect(snap.nextLabel, contains('8:00'));
        expect(snap.doseIdsCsv, dose.id.toString());
        expect(snap.pillColorHex, '#2F7D4F');
      },
    );

    test(
      'shows medicine details and person name when lockScreenPrivacy is OFF',
      () async {
        await SettingsRepository(db).setLockScreenPrivacy(false);
        final Person mom = await addPerson('Mom');
        final Medicine med = await addMedicine(
          personId: mom.id,
          name: 'Metformin',
          strength: '500 mg',
          colorHex: '#E6A23C',
        );
        final DoseEvent dose = await addDose(
          personId: mom.id,
          medicineId: med.id,
          plannedAt: DateTime(2026, 12, 7, 20, 15),
        );
        final UserSetting settings = await SettingsRepository(db).getSettings();

        final HomeWidgetSnapshot snap = HomeWidgetSnapshot.compute(
          doses: <DoseEvent>[dose],
          medicines: <Medicine>[med],
          person: mom,
          multiPerson: true,
          settings: settings,
          now: now,
          systemUses24Hour: true,
        );

        expect(snap.hasPendingDose, isTrue);
        expect(snap.titleLabel, 'Metformin 500 mg');
        expect(snap.personLabel, 'Mom');
        expect(snap.nextLabel, 'Next · 20:15');
      },
    );

    test('groups simultaneous pending doses within one minute', () async {
      await SettingsRepository(db).setLockScreenPrivacy(false);
      final Person owner = (await PersonRepository(db).getPersons()).first;
      final Medicine m1 = await addMedicine(
        personId: owner.id,
        name: 'Amlodipine',
        strength: '5 mg',
        colorHex: '#4F7CAC',
      );
      final Medicine m2 = await addMedicine(
        personId: owner.id,
        name: 'Atorvastatin',
        strength: '10 mg',
        colorHex: '#94A65C',
      );
      final DoseEvent d1 = await addDose(
        personId: owner.id,
        medicineId: m1.id,
        plannedAt: DateTime(2026, 12, 7, 8, 0),
      );
      final DoseEvent d2 = await addDose(
        personId: owner.id,
        medicineId: m2.id,
        plannedAt: DateTime(2026, 12, 7, 8, 0),
      );
      final UserSetting settings = await SettingsRepository(db).getSettings();

      final HomeWidgetSnapshot snap = HomeWidgetSnapshot.compute(
        doses: <DoseEvent>[d1, d2],
        medicines: <Medicine>[m1, m2],
        person: owner,
        multiPerson: false,
        settings: settings,
        now: now,
      );

      expect(snap.hasPendingDose, isTrue);
      expect(snap.titleLabel, '2 medicines');
      expect(snap.doseIdsCsv, '${d1.id},${d2.id}');
    });

    test('renders empty vs all-caught-up states cleanly', () async {
      await SettingsRepository(db).setLockScreenPrivacy(false);
      final Person owner = (await PersonRepository(db).getPersons()).first;
      final Medicine med = await addMedicine(
        personId: owner.id,
        name: 'Vitamin D3',
        strength: '',
        colorHex: '#E6A23C',
      );
      final UserSetting settings = await SettingsRepository(db).getSettings();

      final HomeWidgetSnapshot emptySnap = HomeWidgetSnapshot.compute(
        doses: const <DoseEvent>[],
        medicines: <Medicine>[med],
        person: owner,
        multiPerson: false,
        settings: settings,
        now: now,
      );
      expect(emptySnap.hasPendingDose, isFalse);
      expect(emptySnap.nextLabel, 'No doses scheduled');
      expect(emptySnap.titleLabel, 'Tap to add medicines');

      final DoseEvent doneDose = await addDose(
        personId: owner.id,
        medicineId: med.id,
        plannedAt: DateTime(2026, 12, 7, 8, 0),
        status: 'taken',
      );
      final HomeWidgetSnapshot caughtUpSnap = HomeWidgetSnapshot.compute(
        doses: <DoseEvent>[doneDose],
        medicines: <Medicine>[med],
        person: owner,
        multiPerson: false,
        settings: settings,
        now: now,
      );
      expect(caughtUpSnap.hasPendingDose, isFalse);
      expect(caughtUpSnap.nextLabel, 'All caught up today');
      expect(caughtUpSnap.titleLabel, 'Today\'s tray is done');
    });
  });

  test(
    'HomeWidgetService.syncFromDatabase completes safely headlessly',
    () async {
      await expectLater(
        HomeWidgetService.syncFromDatabase(db, updateNative: false),
        completes,
      );
    },
  );
}
