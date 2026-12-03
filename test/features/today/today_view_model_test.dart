import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/today/application/today_view_model.dart';

Medicine _med({
  int id = 1,
  String shape = 'capsule',
  String unit = 'tablet',
  String status = 'active',
  String instructions = '',
}) {
  return Medicine(
    id: id,
    personId: 1,
    name: 'Med$id',
    strength: '5 mg',
    genericName: 'gen',
    colorHex: '#4F7CAC',
    shape: shape,
    doseAmount: 1.0,
    unit: unit,
    isAsNeeded: false,
    instructions: instructions,
    stockCount: 10,
    status: status,
    keepHomeTime: false,
    zeroStockAlertSent: false,
    createdAt: DateTime(2026, 1, 1),
  );
}

DoseEvent _dose({
  required int id,
  required int medicineId,
  required DateTime plannedAt,
  String status = 'pending',
  DateTime? takenAt,
}) {
  return DoseEvent(
    id: id,
    personId: 1,
    medicineId: medicineId,
    plannedAt: plannedAt,
    logicalDate: '2026-11-23',
    timeZoneId: 'UTC',
    amount: 1.0,
    status: status,
    takenAt: takenAt,
    isEdited: false,
  );
}

void main() {
  final DateTime now = DateTime(2026, 11, 23, 13, 30); // Monday afternoon

  group('buildTodayView', () {
    test('groups doses into slots and derives done / pills-left', () {
      final List<Medicine> meds = <Medicine>[
        _med(id: 1),
        _med(id: 2),
        _med(id: 3),
      ];
      final List<DoseEvent> doses = <DoseEvent>[
        _dose(
          id: 10,
          medicineId: 1,
          plannedAt: DateTime(2026, 11, 23, 8, 0),
          status: 'taken',
          takenAt: DateTime(2026, 11, 23, 8, 2),
        ),
        _dose(id: 11, medicineId: 2, plannedAt: DateTime(2026, 11, 23, 13, 30)),
        _dose(id: 12, medicineId: 3, plannedAt: DateTime(2026, 11, 23, 20, 0)),
      ];
      final TodayView v = buildTodayView(
        doses: doses,
        medicines: meds,
        now: now,
      );

      expect(v.slots[0].isDone, isTrue); // morning taken
      expect(v.slots[1].unresolved.length, 1); // afternoon pending (due)
      expect(v.slots[2].unresolved.length, 1); // evening pending
      expect(v.slots[3].hasDoses, isFalse); // night empty
      expect(v.pillsLeft, 2);
      expect(v.missedCount, 0);
      expect(v.currentSlot, 1); // afternoon
      expect(v.firstActiveSlot, 1); // morning done -> afternoon first active
    });

    test('a pending dose past its grace window is shown missed', () {
      final List<Medicine> meds = <Medicine>[_med(id: 1)];
      final List<DoseEvent> doses = <DoseEvent>[
        _dose(id: 1, medicineId: 1, plannedAt: DateTime(2026, 11, 23, 8, 0)),
      ];
      final TodayView v = buildTodayView(
        doses: doses,
        medicines: meds,
        now: now,
      );
      // 08:00 + 60 min grace << 13:30 now -> missed.
      expect(v.slots[0].missedCount, 1);
      expect(v.missedCount, 1);
      expect(v.pillsLeft, 1); // missed still counts as "left"
    });

    test('excludes doses whose medicine is not active', () {
      final List<Medicine> meds = <Medicine>[_med(id: 1, status: 'paused')];
      final List<DoseEvent> doses = <DoseEvent>[
        _dose(id: 1, medicineId: 1, plannedAt: DateTime(2026, 11, 23, 13, 30)),
      ];
      final TodayView v = buildTodayView(
        doses: doses,
        medicines: meds,
        now: now,
      );
      expect(v.hasAnyDoses, isFalse);
    });

    test('taken more than 15 min late is flagged', () {
      final List<Medicine> meds = <Medicine>[_med(id: 1)];
      final List<DoseEvent> doses = <DoseEvent>[
        _dose(
          id: 1,
          medicineId: 1,
          plannedAt: DateTime(2026, 11, 23, 13, 0),
          status: 'taken',
          takenAt: DateTime(2026, 11, 23, 13, 25),
        ),
      ];
      final TodayView v = buildTodayView(
        doses: doses,
        medicines: meds,
        now: now,
      );
      expect(v.slots[1].doses.single.lateMinutes, 25);
    });

    test('groups doses by plannedAt and detects conflicting instructions', () {
      final List<Medicine> meds = <Medicine>[
        _med(id: 1, instructions: 'With food'),
        _med(id: 2, instructions: 'Empty stomach'),
        _med(id: 3, instructions: 'With food'),
      ];
      final List<DoseEvent> doses = <DoseEvent>[
        _dose(id: 1, medicineId: 1, plannedAt: DateTime(2026, 11, 23, 8, 0)),
        _dose(id: 2, medicineId: 2, plannedAt: DateTime(2026, 11, 23, 8, 0)),
        _dose(id: 3, medicineId: 3, plannedAt: DateTime(2026, 11, 23, 20, 0)),
      ];
      final TodayView v = buildTodayView(
        doses: doses,
        medicines: meds,
        now: DateTime(2026, 11, 23, 7, 30),
      );

      expect(v.slots[0].groups.length, 1);
      final DoseGroupVm morningGroup = v.slots[0].groups.single;
      expect(morningGroup.isMulti, isTrue);
      expect(morningGroup.pendingDoses.length, 2);
      expect(morningGroup.hasConflictingInstructions, isTrue);

      expect(v.slots[2].groups.single.isMulti, isFalse);
      expect(v.slots[2].groups.single.hasConflictingInstructions, isFalse);
    });

    test(
      'sorts post-midnight Night doses after 23:59 using logical minutes',
      () {
        final List<Medicine> meds = <Medicine>[_med(id: 1), _med(id: 2)];
        final List<DoseEvent> doses = <DoseEvent>[
          _dose(id: 1, medicineId: 1, plannedAt: DateTime(2026, 11, 24, 0, 30)),
          _dose(
            id: 2,
            medicineId: 2,
            plannedAt: DateTime(2026, 11, 23, 23, 30),
          ),
        ];
        final TodayView v = buildTodayView(
          doses: doses,
          medicines: meds,
          now: DateTime(2026, 11, 23, 21, 0),
        );

        expect(v.slots[3].doses.map((DoseVm d) => d.id).toList(), <int>[2, 1]);
      },
    );
  });

  group('formatting', () {
    test('formatAmount half-steps', () {
      expect(formatAmount(0.5), '½');
      expect(formatAmount(1), '1');
      expect(formatAmount(1.5), '1½');
      expect(formatAmount(2), '2');
    });
    test('unitLabel pluralises count units but not ml', () {
      expect(unitLabel(1, 'tablet'), 'tablet');
      expect(unitLabel(2, 'tablet'), 'tablets');
      expect(unitLabel(2, 'patch'), 'patches');
      expect(unitLabel(5, 'ml'), 'ml');
    });
    test('lateLabel', () {
      expect(lateLabel(20), '20 min late');
      expect(lateLabel(60), '1 h late');
      expect(lateLabel(85), '1 h 25 min late');
    });
    test('partOfDayGreeting respects dayStartMinutes', () {
      expect(partOfDayGreeting(DateTime(2026, 1, 1, 2, 30)), 'Good evening');
      expect(partOfDayGreeting(DateTime(2026, 1, 1, 4, 0)), 'Good morning');
      expect(partOfDayGreeting(DateTime(2026, 1, 1, 9)), 'Good morning');
      expect(partOfDayGreeting(DateTime(2026, 1, 1, 13)), 'Good afternoon');
      expect(partOfDayGreeting(DateTime(2026, 1, 1, 20)), 'Good evening');
    });
  });
}
