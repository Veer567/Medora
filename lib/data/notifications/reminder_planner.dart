import '../database/app_database.dart';
import '../repositories/slot_calculator.dart';
import 'refill_alert_planner.dart';

/// All notification actions across single doses, grouped doses, and refill alerts
/// (MEDIREM_SPEC.md §3.8, §3.20, §3.23).
enum ReminderAction {
  taken,
  snooze,
  skip,
  takeAll,
  skipAll,
  refillFind,
  refillDone,
  refillSee,
  refillTomorrow,
}

enum NotificationTargetKind { doseGroup, doseRepeat, refill, weekRefill }

/// Tunables for reminder scheduling.
class ReminderConfig {
  const ReminderConfig._();

  /// How far ahead we materialise + schedule doses.
  static const int horizonDays = 7;

  /// Hard cap on simultaneously scheduled reminders. iOS allows 64 pending
  /// local notifications, so we stay comfortably under that across dose groups,
  /// repeats, and refill alerts, topping up from foreground & action handlers.
  static const int maxScheduled = 60;

  /// If the furthest scheduled reminder is nearer than this, warn in-app.
  static const Duration runsOutThreshold = Duration(days: 3);

  /// Snooze length, per spec ("Snooze 10 min").
  static const Duration snoozeDuration = Duration(minutes: 10);

  /// Reserved notification id for the dev "test reminder".
  static const int devTestNotificationId = 100100100;
}

/// Parsed opaque dose-group payload (`g:<personId>:<epochSeconds>`).
class ParsedDoseGroupPayload {
  const ParsedDoseGroupPayload({
    required this.personId,
    required this.plannedEpochSeconds,
  });

  final int personId;
  final int plannedEpochSeconds;
}

/// Parsed opaque refill payload (`r:<personId>:<YYYY-MM-DD>:<medId1,medId2>`).
class ParsedRefillPayload {
  const ParsedRefillPayload({
    required this.personId,
    required this.dateKey,
    required this.medicineIds,
  });

  final int personId;
  final String dateKey;
  final List<int> medicineIds;
}

/// A grouped dose reminder (primary or repeat) for one `(personId, plannedAt)`
/// slot (Spec 3.20 & 3.22).
class DoseGroupTarget {
  const DoseGroupTarget({
    required this.notificationId,
    required this.personId,
    required this.plannedAt,
    required this.fireAt,
    required this.doseIds,
    required this.medicineIds,
    required this.repeatIndex,
    required this.repeatTotal,
    required this.repeatIntervalMinutes,
  });

  final int notificationId;
  final int personId;
  final DateTime plannedAt;
  final DateTime fireAt;
  final List<int> doseIds;
  final List<int> medicineIds;
  final int repeatIndex; // 0 = primary, 1..3 = repeat
  final int repeatTotal;
  final int repeatIntervalMinutes;

  bool get isRepeat => repeatIndex > 0;
  bool get isMultiMedicine => doseIds.length > 1;

  /// Opaque payload carrying only numeric personId + epoch seconds (Security Rule 5).
  String get payload =>
      'g:$personId:${plannedAt.millisecondsSinceEpoch ~/ 1000}';
}

/// Scheduled Saturday-evening reminder to refill a person's weekly tray
/// (MEDIREM_SPEC.md §3.2). Disjoint notification ID range `60_000_000+`.
class WeekRefillTarget {
  const WeekRefillTarget({required this.personId, required this.fireAt});

  final int personId;
  final DateTime fireAt;

  int get notificationId => 60000000 + personId;

  /// Opaque payload carrying only personId and date (`w:<personId>:<YYYY-MM-DD>`).
  String get payload {
    final String y = fireAt.year.toString().padLeft(4, '0');
    final String m = fireAt.month.toString().padLeft(2, '0');
    final String d = fireAt.day.toString().padLeft(2, '0');
    return 'w:$personId:$y-$m-$d';
  }
}

/// Unified scheduled notification entry competing for the 60-notification budget.
class ScheduledNotificationTarget {
  const ScheduledNotificationTarget._({
    required this.id,
    required this.kind,
    required this.personId,
    required this.fireAt,
    required this.payload,
    this.doseGroup,
    this.refillGroup,
    this.weekRefill,
  });

  factory ScheduledNotificationTarget.doseGroup(DoseGroupTarget group) {
    return ScheduledNotificationTarget._(
      id: group.notificationId,
      kind: group.isRepeat
          ? NotificationTargetKind.doseRepeat
          : NotificationTargetKind.doseGroup,
      personId: group.personId,
      fireAt: group.fireAt,
      payload: group.payload,
      doseGroup: group,
    );
  }

  factory ScheduledNotificationTarget.refill(RefillNotificationGroup refill) {
    return ScheduledNotificationTarget._(
      id: refill.notificationId,
      kind: NotificationTargetKind.refill,
      personId: refill.personId,
      fireAt: refill.fireAt,
      payload: refill.payload,
      refillGroup: refill,
    );
  }

  factory ScheduledNotificationTarget.weekRefill(WeekRefillTarget target) {
    return ScheduledNotificationTarget._(
      id: target.notificationId,
      kind: NotificationTargetKind.weekRefill,
      personId: target.personId,
      fireAt: target.fireAt,
      payload: target.payload,
      weekRefill: target,
    );
  }

  final int id;
  final NotificationTargetKind kind;
  final int personId;
  final DateTime fireAt;
  final String payload;
  final DoseGroupTarget? doseGroup;
  final RefillNotificationGroup? refillGroup;
  final WeekRefillTarget? weekRefill;
}

/// The difference between what is scheduled and what should be scheduled.
class ReconcilePlan {
  const ReconcilePlan({required this.toCancel, required this.toSchedule});

  final List<int> toCancel;
  final List<ScheduledNotificationTarget> toSchedule;
}

/// Pure scheduling logic for grouped doses, repeats, refills, and the 60-slot
/// pending-notification budget (MEDIREM_SPEC.md §3.20, §3.22, §3.23).
class ReminderPlanner {
  const ReminderPlanner();

  /// Deterministic 32-bit positive notification ID per `(personId, plannedAt,
  /// repeatIndex)`. Disjoint from `devTestNotificationId` and refill IDs (`50M+`).
  static int groupNotificationId(
    int personId,
    DateTime plannedAt, {
    int repeatIndex = 0,
  }) {
    final int minuteBucket =
        (plannedAt.toUtc().millisecondsSinceEpoch ~/ 60000) % 525600;
    return 100000 +
        (personId % 10) * 2102400 +
        minuteBucket * 4 +
        repeatIndex.clamp(0, 3);
  }

  /// Disjoint notification ID (`70M+`) for +15-min pattern-insight follow-up
  /// nudges (Spec §3.4).
  static int followUpNotificationId(int personId, DateTime plannedAt) {
    final int minuteBucket =
        (plannedAt.toUtc().millisecondsSinceEpoch ~/ 60000) % 525600;
    return 70000000 + (personId % 10) * 600000 + minuteBucket;
  }

  static String encodeDoseGroupPayload(int personId, DateTime plannedAt) {
    return 'g:$personId:${plannedAt.millisecondsSinceEpoch ~/ 1000}';
  }

  static ParsedDoseGroupPayload? parseDoseGroupPayload(String? payload) {
    if (payload == null || !payload.startsWith('g:')) {
      return null;
    }
    final List<String> parts = payload.split(':');
    if (parts.length != 3) {
      return null;
    }
    final int? personId = int.tryParse(parts[1]);
    final int? epochSec = int.tryParse(parts[2]);
    if (personId == null || epochSec == null) {
      return null;
    }
    return ParsedDoseGroupPayload(
      personId: personId,
      plannedEpochSeconds: epochSec,
    );
  }

  static ParsedRefillPayload? parseRefillPayload(String? payload) {
    if (payload == null || !payload.startsWith('r:')) {
      return null;
    }
    final List<String> parts = payload.split(':');
    if (parts.length != 4) {
      return null;
    }
    final int? personId = int.tryParse(parts[1]);
    if (personId == null) {
      return null;
    }
    final List<int> medIds = parts[3]
        .split(',')
        .map(int.tryParse)
        .whereType<int>()
        .toList();
    if (medIds.isEmpty) {
      return null;
    }
    return ParsedRefillPayload(
      personId: personId,
      dateKey: parts[2],
      medicineIds: medIds,
    );
  }

  /// Base fire time for a single dose: active `snoozedUntil` or `plannedAt`.
  static DateTime fireTimeFor(DoseEvent dose, DateTime now) {
    final DateTime? snoozed = dose.snoozedUntil;
    if (snoozed != null && snoozed.isAfter(now)) {
      return snoozed;
    }
    return dose.plannedAt;
  }

  /// Derives grouped dose targets (primary + repeat notifications) from
  /// pending [doses]. Resolved/missed/taken/skipped doses are excluded.
  List<DoseGroupTarget> buildDoseGroupTargets(
    List<DoseEvent> doses, {
    required DateTime now,
    int repeatCount = 2,
    int repeatIntervalMinutes = 10,
    Map<int, int> followUpSlotMaskByPerson = const <int, int>{},
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
  }) {
    final int clampedRepeats = repeatCount.clamp(0, 3);
    final int clampedInterval = repeatIntervalMinutes.clamp(5, 30);

    final Map<(int, int), List<DoseEvent>> grouped =
        <(int, int), List<DoseEvent>>{};
    for (final DoseEvent d in doses) {
      if (d.status != 'pending') {
        continue;
      }
      final int epochSec = d.plannedAt.millisecondsSinceEpoch ~/ 1000;
      grouped.putIfAbsent((d.personId, epochSec), () => <DoseEvent>[]).add(d);
    }

    final List<DoseGroupTarget> out = <DoseGroupTarget>[];
    for (final List<DoseEvent> members in grouped.values) {
      members.sort((a, b) => a.id.compareTo(b.id));
      final int personId = members.first.personId;
      final DateTime plannedAt = members.first.plannedAt;

      // If any member has a future snooze, use the earliest active snooze.
      DateTime? snoozedFire;
      for (final DoseEvent m in members) {
        final DateTime? s = m.snoozedUntil;
        if (s != null && s.isAfter(now)) {
          if (snoozedFire == null || s.isBefore(snoozedFire)) {
            snoozedFire = s;
          }
        }
      }
      final DateTime baseFire = snoozedFire ?? plannedAt;

      final List<int> doseIds = members
          .map((DoseEvent m) => m.id)
          .toList(growable: false);
      final List<int> medIds = members
          .map((DoseEvent m) => m.medicineId)
          .toList(growable: false);

      if (baseFire.isAfter(now)) {
        out.add(
          DoseGroupTarget(
            notificationId: groupNotificationId(personId, plannedAt),
            personId: personId,
            plannedAt: plannedAt,
            fireAt: baseFire,
            doseIds: doseIds,
            medicineIds: medIds,
            repeatIndex: 0,
            repeatTotal: clampedRepeats,
            repeatIntervalMinutes: clampedInterval,
          ),
        );
      }

      for (int r = 1; r <= clampedRepeats; r++) {
        final DateTime repeatAt = baseFire.add(
          Duration(minutes: r * clampedInterval),
        );
        if (!repeatAt.isAfter(now)) {
          continue;
        }
        out.add(
          DoseGroupTarget(
            notificationId: groupNotificationId(
              personId,
              plannedAt,
              repeatIndex: r,
            ),
            personId: personId,
            plannedAt: plannedAt,
            fireAt: repeatAt,
            doseIds: doseIds,
            medicineIds: medIds,
            repeatIndex: r,
            repeatTotal: clampedRepeats,
            repeatIntervalMinutes: clampedInterval,
          ),
        );
      }

      // Dedicated +15-minute follow-up nudge from Insights pattern (Spec §3.4).
      final int followUpMask = followUpSlotMaskByPerson[personId] ?? 0;
      if (followUpMask != 0) {
        final int slot = SlotCalculator.slotOf(
          plannedAt,
          dayStartMinutes: dayStartMinutes,
        );
        final int slotBit = slot == 0 ? 1 : (slot == 1 ? 2 : 4);
        if ((followUpMask & slotBit) != 0) {
          final DateTime followUpAt = baseFire.add(const Duration(minutes: 15));
          final bool coveredByRepeat =
              clampedRepeats > 0 &&
              List<int>.generate(
                clampedRepeats,
                (int idx) => (idx + 1) * clampedInterval,
              ).contains(15);
          if (!coveredByRepeat && followUpAt.isAfter(now)) {
            out.add(
              DoseGroupTarget(
                notificationId: followUpNotificationId(personId, plannedAt),
                personId: personId,
                plannedAt: plannedAt,
                fireAt: followUpAt,
                doseIds: doseIds,
                medicineIds: medIds,
                repeatIndex: 1,
                repeatTotal: clampedRepeats > 0 ? clampedRepeats : 1,
                repeatIntervalMinutes: 15,
              ),
            );
          }
        }
      }
    }

    out.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return out;
  }

  /// Combines grouped dose targets, repeat targets, refill alerts, and weekly
  /// tray refill reminders into a single chronological queue capped at
  /// [maxCount] (default 60 for iOS).
  List<ScheduledNotificationTarget> selectUnifiedTargets({
    required List<DoseEvent> doses,
    required DateTime now,
    int repeatCount = 2,
    int repeatIntervalMinutes = 10,
    List<RefillNotificationGroup> refillGroups =
        const <RefillNotificationGroup>[],
    List<WeekRefillTarget> weekRefills = const <WeekRefillTarget>[],
    Map<int, int> followUpSlotMaskByPerson = const <int, int>{},
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
    int maxCount = ReminderConfig.maxScheduled,
  }) {
    final List<DoseGroupTarget> doseGroups = buildDoseGroupTargets(
      doses,
      now: now,
      repeatCount: repeatCount,
      repeatIntervalMinutes: repeatIntervalMinutes,
      followUpSlotMaskByPerson: followUpSlotMaskByPerson,
      dayStartMinutes: dayStartMinutes,
    );

    final List<ScheduledNotificationTarget> combined =
        <ScheduledNotificationTarget>[
          for (final DoseGroupTarget g in doseGroups)
            ScheduledNotificationTarget.doseGroup(g),
          for (final RefillNotificationGroup r in refillGroups)
            if (r.fireAt.isAfter(now)) ScheduledNotificationTarget.refill(r),
          for (final WeekRefillTarget w in weekRefills)
            if (w.fireAt.isAfter(now))
              ScheduledNotificationTarget.weekRefill(w),
        ];

    combined.sort((a, b) {
      final int cmp = a.fireAt.compareTo(b.fireAt);
      if (cmp != 0) {
        return cmp;
      }
      final int kindCmp = a.kind.index.compareTo(b.kind.index);
      if (kindCmp != 0) {
        return kindCmp;
      }
      return a.id.compareTo(b.id);
    });

    if (combined.length > maxCount) {
      return combined.sublist(0, maxCount);
    }
    return combined;
  }

  /// The furthest-out scheduled primary/repeat reminder, or null if none.
  DateTime? horizonEnd(List<ScheduledNotificationTarget> targets) {
    DateTime? latest;
    for (final ScheduledNotificationTarget t in targets) {
      if (t.kind == NotificationTargetKind.refill ||
          t.kind == NotificationTargetKind.weekRefill) {
        continue;
      }
      if (latest == null || t.fireAt.isAfter(latest)) {
        latest = t.fireAt;
      }
    }
    return latest;
  }

  bool runsOutSoon(
    List<ScheduledNotificationTarget> targets, {
    required DateTime now,
  }) {
    final DateTime? end = horizonEnd(targets);
    if (end == null) {
      return false;
    }
    return end.isBefore(now.add(ReminderConfig.runsOutThreshold));
  }

  /// Diffs desired [targets] against currently [scheduledIds]. Idempotent.
  ReconcilePlan reconcile({
    required List<ScheduledNotificationTarget> targets,
    required Set<int> scheduledIds,
  }) {
    final Set<int> targetIds = targets
        .map((ScheduledNotificationTarget t) => t.id)
        .toSet();
    final List<int> toCancel = scheduledIds
        .where((int id) => !targetIds.contains(id))
        .toList();
    return ReconcilePlan(toCancel: toCancel, toSchedule: targets);
  }
}
