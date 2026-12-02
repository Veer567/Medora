import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/reminder_planner.dart';

DoseEvent _dose({
  required int id,
  required int personId,
  required int medicineId,
  required DateTime plannedAt,
  String status = 'pending',
  DateTime? snoozedUntil,
}) {
  return DoseEvent(
    id: id,
    personId: personId,
    medicineId: medicineId,
    plannedAt: plannedAt,
    logicalDate: '2026-11-28',
    timeZoneId: 'UTC',
    amount: 1.0,
    status: status,
    snoozedUntil: snoozedUntil,
    isEdited: false,
  );
}

void main() {
  const ReminderPlanner planner = ReminderPlanner();
  final DateTime now = DateTime(2026, 11, 28, 9, 0);

  group('ReminderPlanner.selectTargets', () {
    test('keeps only future pending doses; notification id == dose id', () {
      final List<DoseEvent> doses = <DoseEvent>[
        _dose(
          id: 1,
          personId: 1,
          medicineId: 10,
          plannedAt: now.add(const Duration(hours: 1)),
        ),
        _dose(
          id: 2,
          personId: 1,
          medicineId: 11,
          plannedAt: now.subtract(const Duration(hours: 1)),
        ),
        _dose(
          id: 3,
          personId: 1,
          medicineId: 12,
          plannedAt: now.add(const Duration(hours: 2)),
          status: 'taken',
        ),
        _dose(
          id: 4,
          personId: 1,
          medicineId: 13,
          plannedAt: now.add(const Duration(hours: 3)),
          status: 'missed',
        ),
        _dose(
          id: 5,
          personId: 1,
          medicineId: 14,
          plannedAt: now.add(const Duration(hours: 4)),
          status: 'skipped',
        ),
      ];
      final List<ReminderTarget> targets = planner.selectTargets(
        doses,
        now: now,
      );
      expect(targets.map((ReminderTarget t) => t.doseId).toList(), <int>[1]);
    });

    test('orders soonest-first and respects the cap', () {
      final List<DoseEvent> doses = List<DoseEvent>.generate(
        5,
        (int i) => _dose(
          id: i + 1,
          personId: 1,
          medicineId: 1,
          plannedAt: now.add(Duration(hours: 5 - i)),
        ),
      );
      final List<ReminderTarget> targets = planner.selectTargets(
        doses,
        now: now,
        maxCount: 3,
      );
      expect(targets.length, 3);
      for (int i = 0; i < targets.length - 1; i++) {
        expect(targets[i].fireAt.isBefore(targets[i + 1].fireAt), isTrue);
      }
    });
  });

  test('a snoozed dose fires at snoozedUntil (plannedAt untouched)', () {
    final DoseEvent d = _dose(
      id: 1,
      personId: 1,
      medicineId: 1,
      plannedAt: now.subtract(const Duration(minutes: 30)),
      snoozedUntil: now.add(const Duration(minutes: 10)),
    );
    expect(
      ReminderPlanner.fireTimeFor(d, now),
      now.add(const Duration(minutes: 10)),
    );
    final List<ReminderTarget> targets = planner.selectTargets(<DoseEvent>[
      d,
    ], now: now);
    expect(targets.single.fireAt, now.add(const Duration(minutes: 10)));
  });

  test('reconcile cancels stale ids, schedules targets, is idempotent', () {
    final List<DoseEvent> doses = <DoseEvent>[
      _dose(
        id: 1,
        personId: 1,
        medicineId: 1,
        plannedAt: now.add(const Duration(hours: 1)),
      ),
      _dose(
        id: 2,
        personId: 1,
        medicineId: 1,
        plannedAt: now.add(const Duration(hours: 2)),
      ),
    ];
    final List<ReminderTarget> targets = planner.selectTargets(doses, now: now);
    final ReconcilePlan plan = planner.reconcile(
      targets: targets,
      scheduledIds: <int>{2, 3, 4},
    );
    expect(plan.toCancel.toSet(), <int>{3, 4});
    expect(plan.toSchedule.map((ReminderTarget t) => t.doseId).toSet(), <int>{
      1,
      2,
    });

    // Idempotent: running again with the now-correct scheduled set cancels nothing.
    final ReconcilePlan plan2 = planner.reconcile(
      targets: targets,
      scheduledIds: <int>{1, 2},
    );
    expect(plan2.toCancel, isEmpty);
  });

  group('runsOutSoon', () {
    test('true when the furthest reminder is within 3 days', () {
      final List<ReminderTarget> targets = planner.selectTargets(<DoseEvent>[
        _dose(
          id: 1,
          personId: 1,
          medicineId: 1,
          plannedAt: now.add(const Duration(days: 2)),
        ),
      ], now: now);
      expect(planner.runsOutSoon(targets, now: now), isTrue);
    });

    test('false when reminders extend past 3 days', () {
      final List<ReminderTarget> targets = planner.selectTargets(<DoseEvent>[
        _dose(
          id: 1,
          personId: 1,
          medicineId: 1,
          plannedAt: now.add(const Duration(days: 6)),
        ),
      ], now: now);
      expect(planner.runsOutSoon(targets, now: now), isFalse);
    });

    test('false when there are no reminders at all', () {
      expect(planner.runsOutSoon(<ReminderTarget>[], now: now), isFalse);
    });
  });

  test('multi-person doses at the same time keep distinct ids and persons', () {
    final List<ReminderTarget> targets = planner.selectTargets(<DoseEvent>[
      _dose(
        id: 1,
        personId: 1,
        medicineId: 1,
        plannedAt: now.add(const Duration(hours: 1)),
      ),
      _dose(
        id: 2,
        personId: 2,
        medicineId: 2,
        plannedAt: now.add(const Duration(hours: 1)),
      ),
    ], now: now);
    expect(targets.map((ReminderTarget t) => t.doseId).toSet(), <int>{1, 2});
    expect(targets.map((ReminderTarget t) => t.personId).toSet(), <int>{1, 2});
  });
}
