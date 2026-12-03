import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/refill_alert_planner.dart';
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
  final DateTime now = DateTime(2026, 11, 28, 7, 0);

  group('Grouped notifications (Spec 3.20)', () {
    test(
      'groups 1, 3, and 6 medicines sharing (personId, plannedAt) into one target',
      () {
        for (final int count in <int>[1, 3, 6]) {
          final DateTime slot = now.add(const Duration(hours: 1));
          final List<DoseEvent> doses = List<DoseEvent>.generate(
            count,
            (int i) => _dose(
              id: i + 1,
              personId: 1,
              medicineId: 100 + i,
              plannedAt: slot,
            ),
          );
          final List<DoseGroupTarget> groups = planner.buildDoseGroupTargets(
            doses,
            now: now,
            repeatCount: 0,
          );
          expect(groups.length, 1);
          expect(groups.single.doseIds.length, count);
          expect(groups.single.isMultiMedicine, count > 1);
          expect(
            groups.single.notificationId,
            ReminderPlanner.groupNotificationId(1, slot),
          );
        }
      },
    );

    test(
      'never merges two different people at the exact same planned time',
      () {
        final DateTime slot = now.add(const Duration(hours: 1));
        final List<DoseGroupTarget> groups = planner.buildDoseGroupTargets(
          <DoseEvent>[
            _dose(id: 1, personId: 1, medicineId: 10, plannedAt: slot),
            _dose(id: 2, personId: 2, medicineId: 20, plannedAt: slot),
          ],
          now: now,
          repeatCount: 0,
        );
        expect(groups.length, 2);
        expect(groups.map((g) => g.personId).toSet(), <int>{1, 2});
        expect(groups.map((g) => g.notificationId).toSet().length, 2);
      },
    );

    test(
      'partial group resolution keeps remaining members under same group ID',
      () {
        final DateTime slot = now.add(const Duration(hours: 1));
        final List<DoseGroupTarget> before = planner.buildDoseGroupTargets(
          <DoseEvent>[
            _dose(id: 1, personId: 1, medicineId: 10, plannedAt: slot),
            _dose(id: 2, personId: 1, medicineId: 11, plannedAt: slot),
            _dose(id: 3, personId: 1, medicineId: 12, plannedAt: slot),
          ],
          now: now,
          repeatCount: 0,
        );
        final List<DoseGroupTarget> after = planner.buildDoseGroupTargets(
          <DoseEvent>[
            _dose(
              id: 1,
              personId: 1,
              medicineId: 10,
              plannedAt: slot,
              status: 'taken',
            ),
            _dose(id: 2, personId: 1, medicineId: 11, plannedAt: slot),
            _dose(id: 3, personId: 1, medicineId: 12, plannedAt: slot),
          ],
          now: now,
          repeatCount: 0,
        );
        expect(after.single.doseIds, <int>[2, 3]);
        expect(after.single.notificationId, before.single.notificationId);
      },
    );
  });

  group('Repeat reminders & pending budget (Spec 3.20 & 3.22)', () {
    test(
      'schedules primary + repeatCount repeats and cancels all on resolve',
      () {
        final DateTime slot = now.add(const Duration(hours: 1));
        final List<DoseEvent> pending = <DoseEvent>[
          _dose(id: 1, personId: 1, medicineId: 10, plannedAt: slot),
        ];
        final List<ScheduledNotificationTarget> targets = planner
            .selectUnifiedTargets(
              doses: pending,
              now: now,
              repeatCount: 2,
              repeatIntervalMinutes: 10,
            );
        expect(targets.length, 3);
        expect(targets[0].fireAt, slot);
        expect(targets[1].fireAt, slot.add(const Duration(minutes: 10)));
        expect(targets[2].fireAt, slot.add(const Duration(minutes: 20)));
        expect(targets.map((t) => t.id).toSet().length, 3);

        // Once resolved, reconcile cancels primary AND both repeats.
        final Set<int> currentlyScheduled = targets.map((t) => t.id).toSet();
        final List<ScheduledNotificationTarget> afterTaken = planner
            .selectUnifiedTargets(
              doses: <DoseEvent>[
                _dose(
                  id: 1,
                  personId: 1,
                  medicineId: 10,
                  plannedAt: slot,
                  status: 'taken',
                ),
              ],
              now: now,
              repeatCount: 2,
              repeatIntervalMinutes: 10,
            );
        expect(afterTaken, isEmpty);
        final ReconcilePlan plan = planner.reconcile(
          targets: afterTaken,
          scheduledIds: currentlyScheduled,
        );
        expect(plan.toCancel.toSet(), currentlyScheduled);
      },
    );

    test(
      'caps combined dose groups, repeats, and refills at 60 (iOS budget)',
      () {
        final List<DoseEvent> many = List<DoseEvent>.generate(
          30,
          (int i) => _dose(
            id: i + 1,
            personId: 1,
            medicineId: 1,
            plannedAt: now.add(Duration(hours: 30 - i)),
          ),
        );
        final List<ScheduledNotificationTarget> selected = planner
            .selectUnifiedTargets(
              doses: many,
              now: now,
              repeatCount: 2, // 30 * 3 = 90 candidates
              repeatIntervalMinutes: 10,
              refillGroups: <RefillNotificationGroup>[
                RefillNotificationGroup(
                  notificationId: 50010001,
                  personId: 1,
                  fireAt: now.add(const Duration(minutes: 30)),
                  items: const <RefillAlertItem>[],
                ),
              ],
            );
        expect(selected.length, ReminderConfig.maxScheduled);
        // Soonest notification (refill in 30 min) comes first.
        expect(selected.first.id, 50010001);
        for (int i = 0; i < selected.length - 1; i++) {
          expect(!selected[i].fireAt.isAfter(selected[i + 1].fireAt), isTrue);
        }
      },
    );

    test('snoozed dose shifts group fireAt while plannedAt stays intact', () {
      final DateTime planned = now.subtract(const Duration(minutes: 15));
      final DateTime snooze = now.add(const Duration(minutes: 10));
      final List<DoseGroupTarget> groups = planner.buildDoseGroupTargets(
        <DoseEvent>[
          _dose(
            id: 1,
            personId: 1,
            medicineId: 1,
            plannedAt: planned,
            snoozedUntil: snooze,
          ),
        ],
        now: now,
        repeatCount: 1,
        repeatIntervalMinutes: 10,
      );
      expect(groups.length, 2);
      expect(groups.first.fireAt, snooze);
      expect(groups.first.plannedAt, planned);
      expect(groups.last.fireAt, snooze.add(const Duration(minutes: 10)));
    });
  });

  group('Opaque payloads', () {
    test('dose group payload encodes/decodes with zero PII', () {
      final DateTime dt = DateTime(2026, 11, 28, 8, 0);
      final String payload = ReminderPlanner.encodeDoseGroupPayload(2, dt);
      expect(payload, startsWith('g:2:'));
      expect(RegExp(r'^g:\d+:\d+$').hasMatch(payload), isTrue);
      final ParsedDoseGroupPayload? parsed =
          ReminderPlanner.parseDoseGroupPayload(payload);
      expect(parsed, isNotNull);
      expect(parsed!.personId, 2);
      expect(parsed.plannedEpochSeconds, dt.millisecondsSinceEpoch ~/ 1000);
    });

    test('refill payload encodes/decodes opaque ids', () {
      final ParsedRefillPayload? parsed = ReminderPlanner.parseRefillPayload(
        'r:1:2026-11-28:3,7',
      );
      expect(parsed, isNotNull);
      expect(parsed!.personId, 1);
      expect(parsed.dateKey, '2026-11-28');
      expect(parsed.medicineIds, <int>[3, 7]);
    });
  });
}
