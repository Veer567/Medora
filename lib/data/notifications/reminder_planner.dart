import '../database/app_database.dart';

/// The three notification actions, per MEDIREM_SPEC.md 3.8.
enum ReminderAction { taken, snooze, skip }

/// Tunables for reminder scheduling. Kept in one place so tests and the
/// scheduler agree on the same numbers.
class ReminderConfig {
  const ReminderConfig._();

  /// How far ahead we materialise + schedule doses.
  static const int horizonDays = 7;

  /// Hard cap on simultaneously scheduled reminders. iOS allows only 64
  /// pending local notifications, so we stay comfortably under that and
  /// top up from the foreground / action handlers as doses are resolved.
  static const int maxScheduled = 60;

  /// If the furthest scheduled reminder is nearer than this, we warn the user
  /// in-app that reminders will soon run out (open the app to top up).
  static const Duration runsOutThreshold = Duration(days: 3);

  /// Snooze length, per spec ("Snooze 10 min").
  static const Duration snoozeDuration = Duration(minutes: 10);

  /// Reserved notification id for the dev "test reminder" so it is never
  /// mistaken for a dose notification during reconcile.
  static const int devTestNotificationId = 100100100;
}

/// A single dose that should have a scheduled reminder. The notification id is
/// the [DoseEvent.id] so the scheduled set maps 1:1 onto database rows and
/// reconcile can diff cleanly.
class ReminderTarget {
  const ReminderTarget({
    required this.doseId,
    required this.personId,
    required this.medicineId,
    required this.fireAt,
  });

  final int doseId;
  final int personId;
  final int medicineId;
  final DateTime fireAt;

  @override
  bool operator ==(Object other) =>
      other is ReminderTarget &&
      other.doseId == doseId &&
      other.fireAt == fireAt;

  @override
  int get hashCode => Object.hash(doseId, fireAt);
}

/// The difference between what is scheduled and what should be scheduled.
class ReconcilePlan {
  const ReconcilePlan({required this.toCancel, required this.toSchedule});

  /// Notification ids currently scheduled that no longer correspond to a
  /// pending dose (taken/skipped/missed/deleted) and must be cancelled.
  final List<int> toCancel;

  /// Doses that should be (re)scheduled. Rescheduling an already-scheduled id
  /// simply replaces it, so this is safe to apply unconditionally.
  final List<ReminderTarget> toSchedule;
}

/// Pure scheduling logic. No plugin calls, no I/O — fully unit-testable.
class ReminderPlanner {
  const ReminderPlanner();

  /// The time a dose's reminder should fire: its snooze target when snoozed
  /// into the future, otherwise its planned time. [DoseEvent.plannedAt] is
  /// never used as the fire time when a live snooze exists, but it is also
  /// never mutated (adherence always uses plannedAt).
  static DateTime fireTimeFor(DoseEvent dose, DateTime now) {
    final DateTime? snoozed = dose.snoozedUntil;
    if (snoozed != null && snoozed.isAfter(now)) {
      return snoozed;
    }
    return dose.plannedAt;
  }

  /// Chooses which doses to schedule: only `pending` doses whose fire time is
  /// still in the future, soonest first, capped at [maxCount]. Taken, skipped
  /// and missed doses are excluded.
  List<ReminderTarget> selectTargets(
    List<DoseEvent> doses, {
    required DateTime now,
    int maxCount = ReminderConfig.maxScheduled,
  }) {
    final List<ReminderTarget> targets = <ReminderTarget>[];
    for (final DoseEvent dose in doses) {
      if (dose.status != 'pending') {
        continue;
      }
      final DateTime fireAt = fireTimeFor(dose, now);
      if (!fireAt.isAfter(now)) {
        continue;
      }
      targets.add(
        ReminderTarget(
          doseId: dose.id,
          personId: dose.personId,
          medicineId: dose.medicineId,
          fireAt: fireAt,
        ),
      );
    }
    targets.sort(
      (ReminderTarget a, ReminderTarget b) => a.fireAt.compareTo(b.fireAt),
    );
    if (targets.length > maxCount) {
      return targets.sublist(0, maxCount);
    }
    return targets;
  }

  /// The furthest-out scheduled reminder, or null if none.
  DateTime? horizonEnd(List<ReminderTarget> targets) {
    if (targets.isEmpty) {
      return null;
    }
    return targets
        .map((ReminderTarget t) => t.fireAt)
        .reduce((DateTime a, DateTime b) => a.isAfter(b) ? a : b);
  }

  /// Whether to warn that reminders will run out soon: there are reminders,
  /// but the furthest one is nearer than [ReminderConfig.runsOutThreshold].
  bool runsOutSoon(List<ReminderTarget> targets, {required DateTime now}) {
    final DateTime? end = horizonEnd(targets);
    if (end == null) {
      return false;
    }
    return end.isBefore(now.add(ReminderConfig.runsOutThreshold));
  }

  /// Diffs the desired [targets] against the currently [scheduledIds] to
  /// produce cancels + (re)schedules. Idempotent.
  ReconcilePlan reconcile({
    required List<ReminderTarget> targets,
    required Set<int> scheduledIds,
  }) {
    final Set<int> targetIds = targets
        .map((ReminderTarget t) => t.doseId)
        .toSet();
    final List<int> toCancel = scheduledIds
        .where((int id) => !targetIds.contains(id))
        .toList();
    return ReconcilePlan(toCancel: toCancel, toSchedule: targets);
  }
}
