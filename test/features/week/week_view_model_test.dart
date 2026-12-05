import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/notification_service.dart';
import 'package:medirem/data/notifications/reminder_planner.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/data/security/backup_service.dart';
import 'package:medirem/features/today/application/today_view_model.dart';
import 'package:medirem/features/week/application/week_view_model.dart';

void main() {
  final DateTime mondayNow = DateTime(2026, 11, 23, 13, 30);

  Person makePerson({
    int id = 1,
    String name = 'Me',
    String? filledUntilDate,
    DateTime? weekRefillReminderAt,
  }) {
    return Person(
      id: id,
      name: name,
      isOwner: id == 1,
      filledUntilDate: filledUntilDate,
      weekRefillReminderAt: weekRefillReminderAt,
      followUpSlotMask: 0,
      createdAt: DateTime(2026, 11, 1),
    );
  }

  Medicine makeMed({
    required int id,
    String name = 'Metformin',
    String colorHex = '#EDE7D6',
    String shape = 'oval',
    bool isAsNeeded = false,
    String status = 'active',
  }) {
    return Medicine(
      id: id,
      personId: 1,
      name: name,
      strength: '500 mg',
      genericName: name.toLowerCase(),
      colorHex: colorHex,
      shape: shape,
      doseAmount: 1.0,
      unit: 'tablet',
      isAsNeeded: isAsNeeded,
      instructions: '',
      stockCount: 30.0,
      status: status,
      keepHomeTime: false,
      zeroStockAlertSent: false,
      createdAt: DateTime(2026, 11, 1),
    );
  }

  Schedule makeSched({
    required int id,
    required int medicineId,
    String times = '["08:00"]',
    String ruleType = 'daily',
    int? weekdaysMask,
    int? everyN,
    int? courseDays,
    DateTime? startDate,
  }) {
    return Schedule(
      id: id,
      personId: 1,
      medicineId: medicineId,
      times: times,
      timeZoneId: 'UTC',
      ruleType: ruleType,
      weekdaysMask: weekdaysMask,
      everyN: everyN,
      courseDays: courseDays,
      startDate: startDate ?? DateTime(2026, 11, 23),
    );
  }

  group('buildWeekView (Spec §3.2, §3.10, §3.14, §3.21)', () {
    test(
      'today column shows done check & pending pills; days 1..6 empty before refill',
      () {
        final medMorning = makeMed(id: 1, name: 'Metformin');
        final medAfternoon = makeMed(
          id: 2,
          name: 'Amlodipine',
          colorHex: '#4F7CAC',
          shape: 'capsule',
        );
        final doseMorning = DoseEvent(
          id: 10,
          personId: 1,
          medicineId: 1,
          plannedAt: DateTime(2026, 11, 23, 8, 0),
          logicalDate: '2026-11-23',
          timeZoneId: 'UTC',
          amount: 1.0,
          status: 'taken',
          takenAt: DateTime(2026, 11, 23, 8, 5),
          isEdited: false,
        );
        final doseAfternoon = DoseEvent(
          id: 11,
          personId: 1,
          medicineId: 2,
          plannedAt: DateTime(2026, 11, 23, 13, 30),
          logicalDate: '2026-11-23',
          timeZoneId: 'UTC',
          amount: 1.0,
          status: 'pending',
          isEdited: false,
        );

        final todayView = buildTodayView(
          doses: <DoseEvent>[doseMorning, doseAfternoon],
          medicines: <Medicine>[medMorning, medAfternoon],
          settings: null,
          now: mondayNow,
        );

        final week = buildWeekView(
          person: makePerson(),
          medicines: <Medicine>[medMorning, medAfternoon],
          schedules: <Schedule>[
            makeSched(id: 1, medicineId: 1, times: '["08:00"]'),
            makeSched(id: 2, medicineId: 2, times: '["13:30"]'),
          ],
          todayView: todayView,
          settings: null,
          now: mondayNow,
        );

        expect(week.weekSubtitle, 'Week of 23 November');
        expect(week.emptyDaysCount, 6);
        expect(week.isTrayFilled, isFalse);

        // Day 0 is live.
        expect(week.days[0].isToday, isTrue);
        expect(week.days[0].slots[0].isDone, isTrue);
        expect(week.days[0].slots[0].pills, isEmpty);
        expect(week.days[0].slots[1].isDone, isFalse);
        expect(week.days[0].slots[1].pills.length, 1);
        expect(week.days[0].slots[1].pills.single.medicineName, 'Amlodipine');

        // Future days 1..6 are empty until refilled.
        for (int d = 1; d <= 6; d++) {
          expect(week.days[d].isFilled, isFalse);
          for (int s = 0; s < 4; s++) {
            expect(week.days[d].slots[s].pills, isEmpty);
          }
        }
      },
    );

    test(
      'filled week applies schedule rules, excludes paused/PRN, maps post-midnight to NIGHT',
      () {
        // Filled through Sunday 2026-11-29 (days 1..6).
        final filledPerson = makePerson(
          filledUntilDate: '2026-11-29',
          weekRefillReminderAt: DateTime(2026, 11, 28, 20, 0),
        );
        final medDaily = makeMed(id: 1, name: 'Metformin');
        // Weekdays: Wed (bit 2 = 4) and Sat (bit 5 = 32) -> mask 36.
        final medWedSat = makeMed(id: 2, name: 'Vitamin D3');
        // Night post-midnight 00:30 every 2 days from Mon 23 (Mon, Wed, Fri, Sun).
        final medNight = makeMed(id: 3, name: 'NightMed');
        final medPaused = makeMed(id: 4, name: 'PausedMed', status: 'paused');
        final medPrn = makeMed(id: 5, name: 'Dolo 650', isAsNeeded: true);

        final week = buildWeekView(
          person: filledPerson,
          medicines: <Medicine>[
            medDaily,
            medWedSat,
            medNight,
            medPaused,
            medPrn,
          ],
          schedules: <Schedule>[
            makeSched(id: 1, medicineId: 1, times: '["08:00"]'),
            makeSched(
              id: 2,
              medicineId: 2,
              times: '["13:30"]',
              ruleType: 'weekdays',
              weekdaysMask: 4 | 32, // Wed (idx 2) & Sat (idx 5)
            ),
            makeSched(
              id: 3,
              medicineId: 3,
              times: '["00:30"]',
              ruleType: 'everyNDays',
              everyN: 2,
              startDate: DateTime(2026, 11, 23),
            ),
            makeSched(id: 4, medicineId: 4, times: '["08:00"]'),
          ],
          todayView: buildTodayView(
            doses: const <DoseEvent>[],
            medicines: const <Medicine>[],
            settings: null,
            now: mondayNow,
          ),
          settings: null,
          now: mondayNow,
        );

        expect(week.isTrayFilled, isTrue);
        expect(week.emptyDaysCount, 0);

        // Day 1 = Tue 24: Daily in AM, no Wed/Sat, no Every-2-day Night.
        expect(week.days[1].slots[0].pills.map((p) => p.medicineName), <String>[
          'Metformin',
        ]);
        expect(week.days[1].slots[1].pills, isEmpty);
        expect(week.days[1].slots[3].pills, isEmpty);

        // Day 2 = Wed 25: Daily in AM, Vitamin D3 in NOON, NightMed 00:30 in NIGHT.
        expect(week.days[2].slots[0].pills.map((p) => p.medicineName), <String>[
          'Metformin',
        ]);
        expect(week.days[2].slots[1].pills.map((p) => p.medicineName), <String>[
          'Vitamin D3',
        ]);
        expect(week.days[2].slots[3].pills.map((p) => p.medicineName), <String>[
          'NightMed',
        ]);

        // Day 5 = Sat 28: Daily in AM, Vitamin D3 in NOON.
        expect(week.days[5].slots[1].pills.map((p) => p.medicineName), <String>[
          'Vitamin D3',
        ]);
      },
    );
  });

  group('computeNextSaturdayEvening & Saturday Reminder', () {
    test(
      'picks upcoming Saturday evening, advancing 7 days when today is Saturday',
      () {
        // Monday 2026-11-23 -> Saturday 2026-11-28 20:00
        expect(
          computeNextSaturdayEvening(DateTime(2026, 11, 23, 13, 30)),
          DateTime(2026, 11, 28, 20, 0),
        );
        // Friday 2026-11-27 -> Saturday 2026-11-28 20:00
        expect(
          computeNextSaturdayEvening(DateTime(2026, 11, 27, 9, 0)),
          DateTime(2026, 11, 28, 20, 0),
        );
        // Saturday 2026-12-05 -> NEXT Saturday 2026-12-12 20:00
        expect(
          computeNextSaturdayEvening(DateTime(2026, 12, 5, 13, 0)),
          DateTime(2026, 12, 12, 20, 0),
        );
        // Sunday 2026-12-06 -> Saturday 2026-12-12 20:00
        expect(
          computeNextSaturdayEvening(DateTime(2026, 12, 6, 10, 0)),
          DateTime(2026, 12, 12, 20, 0),
        );
      },
    );

    test(
      'ReminderPlanner includes WeekRefillTarget with opaque payload & privacy-respecting text',
      () {
        const planner = ReminderPlanner();
        final sat = DateTime(2026, 11, 28, 20, 0);
        final targets = planner.selectUnifiedTargets(
          doses: const <DoseEvent>[],
          now: mondayNow,
          weekRefills: <WeekRefillTarget>[
            WeekRefillTarget(personId: 2, fireAt: sat),
          ],
        );
        expect(targets.length, 1);
        expect(targets.single.kind, NotificationTargetKind.weekRefill);
        expect(targets.single.id, 60000002);
        expect(targets.single.payload, 'w:2:2026-11-28');
        // Does not trigger dose-horizon runsOutSoon on week refill alone.
        expect(planner.horizonEnd(targets), isNull);

        final mom = makePerson(id: 2, name: 'Mom');
        final masked = buildWeekRefillNotificationContent(
          person: mom,
          multiPerson: true,
          lockScreenPrivacy: true,
          hideNamesInText: true,
        );
        expect(masked.title, 'MediRem');
        expect(masked.body.contains('Mom'), isFalse);

        final visible = buildWeekRefillNotificationContent(
          person: mom,
          multiPerson: true,
          lockScreenPrivacy: true,
          hideNamesInText: false,
        );
        expect(visible.title, 'Mom: Refill your weekly tray');
      },
    );

    test(
      'PersonRepository & BackupService persist and round-trip filledUntilDate & reminder',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        final untilKey = computeFilledUntilDateKey(mondayNow);
        final satAt = computeNextSaturdayEvening(mondayNow);
        await PersonRepository(db).setWeekTrayFilled(
          personId: 1,
          filledUntilDate: untilKey,
          weekRefillReminderAt: satAt,
        );

        final backup = BackupService(db);
        final sealed = await backup.createEncryptedBackup(
          'correct horse battery staple',
          now: mondayNow,
        );
        await PersonRepository(db).clearWeekTrayFill(1);
        final cleared = await PersonRepository(db).getPerson(1);
        expect(cleared?.filledUntilDate, isNull);

        final preview = await backup.previewRestore(
          sealed,
          'correct horse battery staple',
        );
        await backup.applyRestore(preview, now: mondayNow);

        final restored = (await PersonRepository(db).getPersons()).single;
        expect(restored.filledUntilDate, untilKey);
        expect(
          SlotCalculator.formatDateKey(restored.weekRefillReminderAt!),
          '2026-11-28',
        );
      },
    );
  });
}
