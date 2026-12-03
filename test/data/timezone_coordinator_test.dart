import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/timezone_coordinator.dart';
import 'package:medirem/data/repositories/dose_repository.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  group('TimezoneCoordinator (Spec 3.25)', () {
    late AppDatabase db;
    late SettingsRepository settingsRepo;
    late DoseRepository doseRepo;
    const TimezoneCoordinator coordinator = TimezoneCoordinator();

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      settingsRepo = SettingsRepository(db);
      doseRepo = DoseRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('first run records homeTimeZoneId and lastKnownTimeZoneId', () async {
      final TimeZoneChangeInfo? info = await coordinator.checkAndHandleChange(
        db: db,
        settingsRepo: settingsRepo,
        doseRepo: doseRepo,
        currentZoneId: 'Asia/Kolkata',
      );
      expect(info, isNull);
      final UserSetting s = await settingsRepo.getSettings();
      expect(s.homeTimeZoneId, 'Asia/Kolkata');
      expect(s.lastKnownTimeZoneId, 'Asia/Kolkata');
    });

    test(
      'travel in ask mode returns change prompt; follow remaps non-home meds only',
      () async {
        await settingsRepo.setTimeZones(
          homeZoneId: 'Asia/Kolkata',
          lastKnownZoneId: 'Asia/Kolkata',
        );
        await settingsRepo.setTzChangeMode('ask');

        final int normalMedId = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Metformin',
                strength: '500 mg',
                genericName: 'metformin',
                colorHex: '#EDE7D6',
                shape: 'oval',
                keepHomeTime: const Value<bool>(false),
              ),
            );
        final int homeMedId = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Tacrolimus',
                strength: '1 mg',
                genericName: 'tacrolimus',
                colorHex: '#E8A33D',
                shape: 'capsule',
                keepHomeTime: const Value<bool>(true),
                homeTimeZoneId: const Value<String?>('Asia/Kolkata'),
              ),
            );

        await db
            .into(db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: 1,
                medicineId: normalMedId,
                times: jsonEncode(<String>['08:00']),
                timeZoneId: const Value<String>('Asia/Kolkata'),
                startDate: DateTime(2026, 11, 28),
              ),
            );
        await db
            .into(db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: 1,
                medicineId: homeMedId,
                times: jsonEncode(<String>['08:00']),
                timeZoneId: const Value<String>('Asia/Kolkata'),
                startDate: DateTime(2026, 11, 28),
              ),
            );

        final tz.Location ist = tz.getLocation('Asia/Kolkata');
        final tz.TZDateTime ist8am = tz.TZDateTime(ist, 2026, 11, 29, 8, 0);

        await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: 1,
                medicineId: normalMedId,
                plannedAt: ist8am,
                logicalDate: '2026-11-29',
                timeZoneId: const Value<String>('Asia/Kolkata'),
              ),
            );
        await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: 1,
                medicineId: homeMedId,
                plannedAt: ist8am,
                logicalDate: '2026-11-29',
                timeZoneId: const Value<String>('Asia/Kolkata'),
              ),
            );

        // Travel to London -> returns prompt
        final TimeZoneChangeInfo? prompt = await coordinator
            .checkAndHandleChange(
              db: db,
              settingsRepo: settingsRepo,
              doseRepo: doseRepo,
              currentZoneId: 'Europe/London',
            );
        expect(prompt, isNotNull);
        expect(prompt!.previousZoneId, 'Asia/Kolkata');
        expect(prompt.newZoneId, 'Europe/London');

        // User picks "Same clock times here"
        await coordinator.applyFollowPhone(
          db: db,
          settingsRepo: settingsRepo,
          doseRepo: doseRepo,
          newZoneId: 'Europe/London',
          now: DateTime(2026, 11, 28, 12, 0),
        );

        final DoseEvent normalAfter =
            await (db.select(db.doseEvents)..where(
                  ($DoseEventsTable t) =>
                      t.medicineId.equals(normalMedId) &
                      t.logicalDate.equals('2026-11-29'),
                ))
                .getSingle();
        final DoseEvent homeAfter =
            await (db.select(db.doseEvents)..where(
                  ($DoseEventsTable t) =>
                      t.medicineId.equals(homeMedId) &
                      t.logicalDate.equals('2026-11-29'),
                ))
                .getSingle();

        // Normal med shifted to 08:00 London time (08:00 UTC)
        expect(normalAfter.timeZoneId, 'Europe/London');
        expect(normalAfter.plannedAt.toUtc().hour, 8);
        expect(normalAfter.plannedAt.toUtc().minute, 0);

        // Keep-home-time med stayed at 08:00 IST (02:30 UTC)
        expect(homeAfter.timeZoneId, 'Asia/Kolkata');
        expect(homeAfter.plannedAt.toUtc().hour, 2);
        expect(homeAfter.plannedAt.toUtc().minute, 30);
      },
    );
  });
}
