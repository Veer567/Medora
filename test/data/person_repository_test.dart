import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/person_repository.dart';

void main() {
  group('PersonRepository (Spec 3.16)', () {
    late AppDatabase db;
    late PersonRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = PersonRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('sanitizeName strips markup and caps at 24 characters', () {
      expect(
        PersonRepository.sanitizeName('  <b>Mom</b> & "Dad"  '),
        'bMom/b  Dad',
      );
      expect(
        PersonRepository.sanitizeName('ABCDEFGHIJKLMNOPQRSTUVWXYZ1234').length,
        24,
      );
    });

    test(
      'enforces maximum of 6 people and protects owner from removal',
      () async {
        // Owner already seeded at id 1
        for (int i = 2; i <= 6; i++) {
          await repo.addPerson('Person $i');
        }
        expect((await repo.getPersons()).length, 6);
        await expectLater(() => repo.addPerson('Person 7'), throwsStateError);
        await expectLater(() => repo.removePerson(1), throwsStateError);
      },
    );

    test('removePerson cascades medicines, schedules, and doses', () async {
      final int momId = await repo.addPerson('Mom');
      final int medId = await db
          .into(db.medicines)
          .insert(
            MedicinesCompanion.insert(
              personId: momId,
              name: 'Telmisartan',
              strength: '40 mg',
              genericName: 'Telmisartan',
              colorHex: '#4F7CAC',
              shape: 'tablet',
            ),
          );
      final int schedId = await db
          .into(db.schedules)
          .insert(
            SchedulesCompanion.insert(
              personId: momId,
              medicineId: medId,
              times: '["08:00"]',
              startDate: DateTime(2026, 11, 28),
            ),
          );
      await db
          .into(db.doseEvents)
          .insert(
            DoseEventsCompanion.insert(
              personId: momId,
              scheduleId: Value<int?>(schedId),
              medicineId: medId,
              plannedAt: DateTime(2026, 11, 28, 8, 0),
              logicalDate: '2026-11-28',
            ),
          );

      await repo.removePerson(momId);

      expect(await repo.getPerson(momId), isNull);
      expect(await db.select(db.medicines).get(), isEmpty);
      expect(await db.select(db.schedules).get(), isEmpty);
      expect(await db.select(db.doseEvents).get(), isEmpty);
    });
  });
}
