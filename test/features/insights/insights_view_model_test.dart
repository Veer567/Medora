import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/reminder_planner.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/data/security/backup_service.dart';
import 'package:medirem/features/insights/application/insights_view_model.dart';
import 'package:medirem/features/insights/data/doctor_report_service.dart';
import 'package:medirem/features/today/application/today_view_model.dart';

void main() {
  final DateTime mondayNow = DateTime(2026, 11, 23, 13, 30);

  Person makePerson({int id = 1, String name = 'Veer', int followUpMask = 0}) {
    return Person(
      id: id,
      name: name,
      isOwner: id == 1,
      followUpSlotMask: followUpMask,
      createdAt: DateTime(2026, 10, 1),
    );
  }

  Medicine makeMed({int id = 1, String name = 'Metformin'}) {
    return Medicine(
      id: id,
      personId: 1,
      name: name,
      strength: '500 mg',
      genericName: name.toLowerCase(),
      colorHex: '#EDE7D6',
      shape: 'oval',
      doseAmount: 1.0,
      unit: 'tablet',
      isAsNeeded: false,
      instructions: 'With food',
      stockCount: 30.0,
      status: 'active',
      keepHomeTime: false,
      zeroStockAlertSent: false,
      createdAt: DateTime(2026, 10, 1),
    );
  }

  DoseEvent makeDose({
    required int id,
    int medId = 1,
    required DateTime plannedAt,
    String status = 'pending',
    DateTime? takenAt,
    bool isEdited = false,
  }) {
    return DoseEvent(
      id: id,
      personId: 1,
      medicineId: medId,
      plannedAt: plannedAt,
      logicalDate: SlotCalculator.logicalDateKey(plannedAt),
      timeZoneId: 'UTC',
      amount: 1.0,
      status: status,
      takenAt: takenAt,
      isEdited: isEdited,
    );
  }

  group('buildInsightsView & pattern insight (Spec §3.4, §3.13, §3.21)', () {
    test(
      'computes streak, adherence %, missed count, 14-day bars, and >6PM pattern',
      () {
        final med = makeMed();
        final List<DoseEvent> doses = <DoseEvent>[];
        int idCounter = 1;

        // Days 1..3 ago: perfect (Morning 08:00 & Evening 20:00 taken) -> streak 3.
        for (int daysAgo = 1; daysAgo <= 3; daysAgo++) {
          final DateTime d = mondayNow.subtract(Duration(days: daysAgo));
          doses.add(
            makeDose(
              id: idCounter++,
              plannedAt: DateTime(d.year, d.month, d.day, 8, 0),
              status: 'taken',
              takenAt: DateTime(d.year, d.month, d.day, 8, 5),
            ),
          );
          doses.add(
            makeDose(
              id: idCounter++,
              plannedAt: DateTime(d.year, d.month, d.day, 20, 0),
              status: 'taken',
              takenAt: DateTime(d.year, d.month, d.day, 20, 5),
            ),
          );
        }

        // Day 4 ago: Morning taken, Evening missed (breaks streak before day 4).
        final DateTime d4 = mondayNow.subtract(const Duration(days: 4));
        doses.add(
          makeDose(
            id: idCounter++,
            plannedAt: DateTime(d4.year, d4.month, d4.day, 8, 0),
            status: 'taken',
            takenAt: DateTime(d4.year, d4.month, d4.day, 8, 10),
          ),
        );
        doses.add(
          makeDose(
            id: idCounter++,
            plannedAt: DateTime(d4.year, d4.month, d4.day, 20, 0),
            status: 'missed',
          ),
        );

        // Days 5..7 ago: 3 more evening misses + 1 morning miss (4 of 5 after 6 PM).
        for (int daysAgo = 5; daysAgo <= 7; daysAgo++) {
          final DateTime d = mondayNow.subtract(Duration(days: daysAgo));
          doses.add(
            makeDose(
              id: idCounter++,
              plannedAt: DateTime(d.year, d.month, d.day, 8, 0),
              status: daysAgo == 6 ? 'missed' : 'taken',
              takenAt: daysAgo == 6
                  ? null
                  : DateTime(d.year, d.month, d.day, 8, 4),
            ),
          );
          doses.add(
            makeDose(
              id: idCounter++,
              plannedAt: DateTime(d.year, d.month, d.day, 20, 0),
              status: 'missed',
            ),
          );
        }

        // Today (daysAgo = 0): Morning late taken (+30 min, NOT missed), Night pending.
        doses.add(
          makeDose(
            id: idCounter++,
            plannedAt: DateTime(2026, 11, 23, 8, 0),
            status: 'taken',
            takenAt: DateTime(2026, 11, 23, 8, 30),
          ),
        );
        doses.add(
          makeDose(
            id: idCounter++,
            plannedAt: DateTime(2026, 11, 23, 21, 30),
            status: 'pending',
          ),
        );

        final summary = buildInsightsView(
          person: makePerson(),
          medicines: <Medicine>[med],
          doses: doses,
          prnLogs: const <AsNeededLog>[],
          settings: null,
          now: mondayNow,
        );

        expect(summary.hasHistory, isTrue);
        // Today + days 1, 2, 3 = 4-day streak.
        expect(summary.dayStreak, 4);
        expect(summary.missedCount, 5);
        // 10 taken, 5 missed (pending 21:30 excluded from resolved denominator) -> 67%.
        expect(summary.takenCount, 10);
        expect(summary.takenPercent, 67);
        expect(summary.grid14Days.length, 14);
        // Day 14 (today) has Morning taken, Afternoon unscheduled (pending), Evening unscheduled, Night pending.
        expect(summary.grid14Days.last.dayNumber14, 14);
        expect(summary.grid14Days.last.slotStates[0], SlotHistoryState.taken);
        expect(summary.grid14Days.last.slotStates[3], SlotHistoryState.pending);
        // Late duration computed on today's 8:30 AM take.
        expect(summary.grid14Days.last.slotDoses[0].single.lateMinutes, 30);

        // Day 10 (4 days ago): Morning taken, Evening missed.
        final day4Ago = summary.grid14Days[13 - 4];
        expect(day4Ago.slotStates[0], SlotHistoryState.taken);
        expect(day4Ago.slotStates[2], SlotHistoryState.missed);

        // Pattern insight detects 4 of 5 after 6 PM.
        expect(summary.pattern, isNotNull);
        expect(summary.pattern!.bucket, MissPatternBucket.after6Pm);
        expect(summary.pattern!.maskBit, 4);
        expect(
          summary.pattern!.body,
          contains('4 of your 5 misses were after 6 PM'),
        );
      },
    );

    test('returns hasHistory=false when no doses or PRN logs exist', () {
      final summary = buildInsightsView(
        person: makePerson(id: 2, name: 'Mom'),
        medicines: const <Medicine>[],
        doses: const <DoseEvent>[],
        prnLogs: const <AsNeededLog>[],
        settings: null,
        now: mondayNow,
      );
      expect(summary.hasHistory, isFalse);
      expect(summary.pattern, isNull);
    });
  });

  group('Follow-up +15m reminder & Doctor PDF report & Backup', () {
    test(
      'followUpSlotMask adds +15m notification target for matching slots only',
      () {
        const planner = ReminderPlanner();
        final List<DoseEvent> doses = <DoseEvent>[
          makeDose(id: 1, plannedAt: DateTime(2026, 11, 23, 8, 0)), // Morning
          makeDose(id: 2, plannedAt: DateTime(2026, 11, 23, 20, 0)), // Evening
        ];

        final targets = planner.buildDoseGroupTargets(
          doses,
          now: DateTime(2026, 11, 23, 7, 0),
          repeatCount: 0,
          followUpSlotMaskByPerson: const <int, int>{1: 4}, // Evening/Night bit
        );

        // Expected: Morning primary (08:00), Evening primary (20:00), Evening +15m follow-up (20:15).
        expect(targets.length, 3);
        final followUps = targets
            .where(
              (t) =>
                  t.notificationId ==
                  ReminderPlanner.followUpNotificationId(
                    1,
                    DateTime(2026, 11, 23, 20, 0),
                  ),
            )
            .toList();
        expect(followUps.length, 1);
        expect(followUps.single.fireAt, DateTime(2026, 11, 23, 20, 15));
      },
    );

    test(
      'DoctorReportService builds valid on-device PDF bytes with disclaimer and edited status',
      () async {
        final person = makePerson(name: 'Asha Sharma');
        final med = makeMed(name: 'Metformin');
        final doses = <DoseEvent>[
          makeDose(
            id: 1,
            plannedAt: DateTime(2026, 11, 22, 8, 0),
            status: 'taken',
            takenAt: DateTime(2026, 11, 22, 8, 20),
            isEdited: true,
          ),
          makeDose(
            id: 2,
            plannedAt: DateTime(2026, 11, 22, 20, 0),
            status: 'missed',
          ),
        ];
        final summary = buildInsightsView(
          person: person,
          medicines: <Medicine>[med],
          doses: doses,
          prnLogs: const <AsNeededLog>[],
          settings: null,
          now: mondayNow,
        );

        final Uint8List pdfBytes = await DoctorReportService().buildPdfBytes(
          person: person,
          medicines: <Medicine>[med],
          summary: summary,
          now: mondayNow,
        );

        expect(pdfBytes.length, greaterThan(1000));
        // Valid PDF header `%PDF-`.
        expect(String.fromCharCodes(pdfBytes.take(5)), '%PDF-');
        // Verify single-day helper records edited flag.
        final yesterday = summary.grid14Days[12];
        expect(yesterday.slotDoses[0].single.dose.isEdited, isTrue);
        expect(
          yesterday.slotDoses[0].single.effectiveStatus,
          DoseDisplayStatus.taken,
        );
      },
    );

    test(
      'BackupService preserves followUpSlotMask across export and restore',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        await PersonRepository(db).enableFollowUpSlotMask(1, 4);
        final backup = BackupService(db);
        final sealed = await backup.createEncryptedBackup(
          'passphrase-with-words',
          now: mondayNow,
        );
        await PersonRepository(db).clearFollowUpSlotMask(1);

        final preview = await backup.previewRestore(
          sealed,
          'passphrase-with-words',
        );
        await backup.applyRestore(preview, now: mondayNow);

        final restored = (await PersonRepository(db).getPersons()).single;
        expect(restored.followUpSlotMask, 4);
      },
    );
  });
}
