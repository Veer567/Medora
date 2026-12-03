import 'dart:math';

import '../database/app_database.dart';
import '../repositories/medicine_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/slot_calculator.dart';

/// A single medicine needing a refill notification.
class RefillAlertItem {
  const RefillAlertItem({
    required this.medicine,
    required this.daysLeft,
    required this.isZeroStock,
  });

  final Medicine medicine;
  final int? daysLeft;
  final bool isZeroStock;
}

/// DB state updates produced by evaluating a medicine's refill state machine
/// (Spec 3.23).
class RefillMedicineStateUpdate {
  const RefillMedicineStateUpdate({
    required this.medicineId,
    required this.lastRefillAlertThreshold,
    required this.zeroStockAlertSent,
    required this.refillSnoozedUntil,
  });

  final int medicineId;
  final int? lastRefillAlertThreshold;
  final bool zeroStockAlertSent;
  final DateTime? refillSnoozedUntil;
}

/// A merged same-day refill notification for one person (Spec 3.23).
class RefillNotificationGroup {
  const RefillNotificationGroup({
    required this.notificationId,
    required this.personId,
    required this.fireAt,
    required this.items,
  });

  final int notificationId;
  final int personId;
  final DateTime fireAt;
  final List<RefillAlertItem> items;

  /// Opaque payload: `r:<personId>:<YYYY-MM-DD>:<medId1,medId2,...>`.
  /// Carries zero medicine or person names (Security Rule 5).
  String get payload {
    final String dateKey = SlotCalculator.formatDateKey(fireAt);
    final String ids = items
        .map((RefillAlertItem e) => e.medicine.id)
        .join(',');
    return 'r:$personId:$dateKey:$ids';
  }
}

class RefillEvaluationResult {
  const RefillEvaluationResult({
    required this.groups,
    required this.stateUpdates,
  });

  final List<RefillNotificationGroup> groups;
  final List<RefillMedicineStateUpdate> stateUpdates;
}

/// Pure refill-alert state machine and same-day grouper (MEDIREM_SPEC.md §3.23).
class RefillAlertPlanner {
  const RefillAlertPlanner();

  static const int baseNotificationId = 50000000;

  /// Deterministic positive 32-bit notification ID per `(personId, calendarDay)`.
  static int notificationIdFor(int personId, DateTime day) {
    final int epochDay =
        DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return baseNotificationId + (personId % 100) * 10000 + (epochDay % 10000);
  }

  /// Next occurrence of [alertTimeHm] strictly after [now].
  static DateTime nextAlertInstant(DateTime now, String alertTimeHm) {
    final int mins = SlotCalculator.parseHmToMinutes(alertTimeHm) ?? 9 * 60;
    final int hour = mins ~/ 60;
    final int minute = mins % 60;
    final DateTime today = DateTime(now.year, now.month, now.day, hour, minute);
    if (today.isAfter(now)) {
      return today;
    }
    return DateTime(now.year, now.month, now.day + 1, hour, minute);
  }

  /// Next day's [alertTimeHm] for the "Remind me tomorrow" action (Spec 3.23).
  static DateTime tomorrowAlertInstant(DateTime now, String alertTimeHm) {
    final int mins = SlotCalculator.parseHmToMinutes(alertTimeHm) ?? 9 * 60;
    return DateTime(now.year, now.month, now.day + 1, mins ~/ 60, mins % 60);
  }

  /// Effective descending thresholds for [med] (Spec 3.23).
  static List<int> effectiveThresholds(Medicine med, UserSetting settings) {
    if (med.isAsNeeded) {
      return <int>[max(1, med.refillThresholdDays ?? 5)];
    }
    final List<int> global = SettingsRepository.parseRefillThresholds(
      settings.refillThresholdsDays,
    );
    final int? override = med.refillThresholdDays;
    if (override == null || override <= 0) {
      return global;
    }
    return <int>[override, ...global.where((int t) => t < override)];
  }

  /// Evaluates all medicines, advances the once-per-crossing state machine, and
  /// merges same-day alerts per person.
  RefillEvaluationResult evaluate({
    required List<Medicine> medicines,
    required List<Schedule> schedules,
    required UserSetting settings,
    required DateTime now,
  }) {
    if (!settings.refillAlertsEnabled) {
      return const RefillEvaluationResult(
        groups: <RefillNotificationGroup>[],
        stateUpdates: <RefillMedicineStateUpdate>[],
      );
    }

    final Map<int, List<Schedule>> schedByMed = <int, List<Schedule>>{};
    for (final Schedule s in schedules) {
      schedByMed.putIfAbsent(s.medicineId, () => <Schedule>[]).add(s);
    }

    final List<RefillMedicineStateUpdate> updates =
        <RefillMedicineStateUpdate>[];
    final Map<(int, String), List<({RefillAlertItem item, DateTime fireAt})>>
    byPersonDay =
        <(int, String), List<({RefillAlertItem item, DateTime fireAt})>>{};

    for (final Medicine med in medicines) {
      if (med.status != 'active') {
        continue; // paused, finished, archived never alert
      }
      final List<Schedule> medScheds = schedByMed[med.id] ?? <Schedule>[];
      final int? daysLeft = MedicineRepository.computeDaysLeft(med, medScheds);
      final List<int> thresholds = effectiveThresholds(med, settings);
      final int remaining = med.isAsNeeded
          ? med.stockCount.floor()
          : (daysLeft ?? 0);

      final bool isZero = med.stockCount <= 0;
      final bool zeroCrossed = isZero && !med.zeroStockAlertSent;

      int? lowestCrossed;
      for (final int t in thresholds) {
        if (remaining <= t) {
          lowestCrossed = t;
        }
      }
      final bool thresholdCrossed =
          lowestCrossed != null &&
          (med.lastRefillAlertThreshold == null ||
              lowestCrossed < med.lastRefillAlertThreshold!);

      DateTime? fireAt;
      if (zeroCrossed || thresholdCrossed) {
        fireAt = nextAlertInstant(now, settings.refillAlertTime);
        updates.add(
          RefillMedicineStateUpdate(
            medicineId: med.id,
            lastRefillAlertThreshold:
                lowestCrossed ?? med.lastRefillAlertThreshold,
            zeroStockAlertSent: isZero ? true : med.zeroStockAlertSent,
            refillSnoozedUntil: fireAt,
          ),
        );
      } else if (med.refillSnoozedUntil != null &&
          med.refillSnoozedUntil!.isAfter(now)) {
        fireAt = med.refillSnoozedUntil!;
      }

      if (fireAt != null) {
        final String dayKey = SlotCalculator.formatDateKey(fireAt);
        byPersonDay
            .putIfAbsent((
              med.personId,
              dayKey,
            ), () => <({RefillAlertItem item, DateTime fireAt})>[])
            .add((
              item: RefillAlertItem(
                medicine: med,
                daysLeft: daysLeft,
                isZeroStock: isZero,
              ),
              fireAt: fireAt,
            ));
      }
    }

    final List<RefillNotificationGroup> groups = <RefillNotificationGroup>[];
    for (final entry in byPersonDay.entries) {
      final int personId = entry.key.$1;
      final List<({RefillAlertItem item, DateTime fireAt})> rawItems =
          entry.value
            ..sort((a, b) => a.item.medicine.id.compareTo(b.item.medicine.id));
      DateTime earliest = rawItems.first.fireAt;
      for (final r in rawItems) {
        if (r.fireAt.isBefore(earliest)) {
          earliest = r.fireAt;
        }
      }
      groups.add(
        RefillNotificationGroup(
          notificationId: notificationIdFor(personId, earliest),
          personId: personId,
          fireAt: earliest,
          items: rawItems.map((r) => r.item).toList(growable: false),
        ),
      );
    }

    groups.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return RefillEvaluationResult(groups: groups, stateUpdates: updates);
  }
}
