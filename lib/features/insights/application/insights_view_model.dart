import 'dart:ui' show Color;

import '../../../core/formatting/time_formatter.dart';
import '../../../core/theme/color_hex.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../today/application/today_view_model.dart';

/// Slot bar state in the 14-day Insights grid (Spec §3.4 & §3.21).
enum SlotHistoryState { taken, missed, pending }

///dominant miss pattern bucket for the follow-up reminder card (Spec §3.4).
enum MissPatternBucket { after6Pm, morning, afternoon }

class InsightDoseItem {
  const InsightDoseItem({
    required this.dose,
    required this.medicine,
    required this.effectiveStatus,
    required this.slotIndex,
    required this.pillColor,
    required this.pillShape,
    this.lateMinutes,
  });

  final DoseEvent dose;
  final Medicine medicine;
  final DoseDisplayStatus effectiveStatus;
  final int slotIndex;
  final Color pillColor;
  final PillShape pillShape;
  final int? lateMinutes;
}

class InsightDayVm {
  const InsightDayVm({
    required this.logicalDate,
    required this.dateKey,
    required this.dayNumber14,
    required this.weekdayInitial,
    required this.daysAgo,
    required this.slotStates,
    required this.slotDoses,
  });

  final DateTime logicalDate;
  final String dateKey;

  /// `1..14` in the 14-day grid (0 for earlier days in the 30-day PDF window).
  final int dayNumber14;
  final String weekdayInitial;
  final int daysAgo;
  final List<SlotHistoryState> slotStates; // length 4 (Morning..Night)
  final List<List<InsightDoseItem>> slotDoses; // length 4

  /// Spec §3.21: forgetting/editing is allowed within the last 7 logical days.
  bool get canEditForgottenDoses => daysAgo >= 0 && daysAgo <= 7;
}

class InsightPatternVm {
  const InsightPatternVm({
    required this.bucket,
    required this.maskBit,
    required this.headline,
    required this.body,
    required this.isFollowUpEnabled,
  });

  final MissPatternBucket bucket;
  final int maskBit;
  final String headline;
  final String body;
  final bool isFollowUpEnabled;
}

class InsightsSummaryVm {
  const InsightsSummaryVm({
    required this.hasHistory,
    required this.dayStreak,
    required this.takenPercent,
    required this.missedCount,
    required this.takenCount,
    required this.skippedCount,
    required this.grid14Days,
    required this.window30Days,
    this.pattern,
  });

  final bool hasHistory;
  final int dayStreak;
  final int takenPercent;
  final int missedCount;
  final int takenCount;
  final int skippedCount;
  final List<InsightDayVm> grid14Days;
  final List<InsightDayVm> window30Days;
  final InsightPatternVm? pattern;
}

/// Resolves whether a historical/today [DoseEvent] is taken, skipped, missed,
/// or still pending at [now] (Spec §3.13 & §3.21).
DoseDisplayStatus resolveDoseHistoryStatus(
  DoseEvent d, {
  required DateTime now,
  required String currentLogicalKey,
  required int graceMinutes,
}) {
  switch (d.status) {
    case 'taken':
      return DoseDisplayStatus.taken;
    case 'skipped':
      return DoseDisplayStatus.skipped;
    case 'missed':
      return DoseDisplayStatus.missed;
    case 'pending':
    default:
      final bool previousDay = d.logicalDate.compareTo(currentLogicalKey) < 0;
      final bool pastGrace = d.plannedAt.isBefore(
        now.subtract(Duration(minutes: graceMinutes)),
      );
      return (previousDay || pastGrace)
          ? DoseDisplayStatus.missed
          : DoseDisplayStatus.pending;
  }
}

/// Builds a single day's 4-slot breakdown for [logicalDateKey] (reused by both
/// Insights day detail and Today → Yesterday).
InsightDayVm buildSingleDayVm({
  required DateTime logicalDate,
  required String logicalDateKey,
  required int dayNumber14,
  required int daysAgo,
  required List<DoseEvent> dayDoses,
  required Map<int, Medicine> medById,
  required UserSetting? settings,
  required DateTime now,
}) {
  final int dayStart =
      settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
  final int grace = settings?.graceWindowMinutes ?? 60;
  final String currentLogicalKey = SlotCalculator.logicalDateKey(
    now,
    dayStartMinutes: dayStart,
  );

  final List<List<InsightDoseItem>> slotDoses =
      List<List<InsightDoseItem>>.generate(4, (_) => <InsightDoseItem>[]);

  for (final DoseEvent d in dayDoses) {
    final Medicine? med = medById[d.medicineId];
    if (med == null) {
      continue;
    }
    final int slot = SlotCalculator.slotOf(
      d.plannedAt,
      dayStartMinutes: dayStart,
    );
    final DoseDisplayStatus eff = resolveDoseHistoryStatus(
      d,
      now: now,
      currentLogicalKey: currentLogicalKey,
      graceMinutes: grace,
    );
    int? lateMinutes;
    if (eff == DoseDisplayStatus.taken && d.takenAt != null) {
      final int diff = d.takenAt!.difference(d.plannedAt).inMinutes;
      if (diff > 15) {
        lateMinutes = diff;
      }
    }
    slotDoses[slot].add(
      InsightDoseItem(
        dose: d,
        medicine: med,
        effectiveStatus: eff,
        slotIndex: slot,
        pillColor: colorFromHex(med.colorHex),
        pillShape: PillShape.fromString(med.shape),
        lateMinutes: lateMinutes,
      ),
    );
  }

  for (final List<InsightDoseItem> items in slotDoses) {
    items.sort((InsightDoseItem a, InsightDoseItem b) {
      final int cmp = a.dose.plannedAt.compareTo(b.dose.plannedAt);
      return cmp != 0 ? cmp : a.dose.id.compareTo(b.dose.id);
    });
  }

  final List<SlotHistoryState> slotStates = <SlotHistoryState>[];
  for (int s = 0; s < 4; s++) {
    final List<InsightDoseItem> items = slotDoses[s];
    if (items.isEmpty) {
      slotStates.add(SlotHistoryState.pending);
      continue;
    }
    final bool anyMissed = items.any(
      (InsightDoseItem i) => i.effectiveStatus == DoseDisplayStatus.missed,
    );
    final bool anyPending = items.any(
      (InsightDoseItem i) => i.effectiveStatus == DoseDisplayStatus.pending,
    );
    final bool anyTaken = items.any(
      (InsightDoseItem i) => i.effectiveStatus == DoseDisplayStatus.taken,
    );
    if (anyMissed) {
      slotStates.add(SlotHistoryState.missed);
    } else if (anyPending) {
      slotStates.add(SlotHistoryState.pending);
    } else if (anyTaken) {
      slotStates.add(SlotHistoryState.taken);
    } else {
      slotStates.add(SlotHistoryState.pending);
    }
  }

  final String weekday = TimeFormatter.formatWeekdayShort(logicalDate);
  final String initial = weekday.isNotEmpty ? weekday[0].toUpperCase() : '?';

  return InsightDayVm(
    logicalDate: logicalDate,
    dateKey: logicalDateKey,
    dayNumber14: dayNumber14,
    weekdayInitial: initial,
    daysAgo: daysAgo,
    slotStates: slotStates,
    slotDoses: slotDoses,
  );
}

/// Computes all Insights metrics, the 14-day bar grid, the 30-day window for the
/// doctor report, and the actionable miss-pattern insight (Spec §3.4 & §3.21).
InsightsSummaryVm buildInsightsView({
  required Person? person,
  required List<Medicine> medicines,
  required List<DoseEvent> doses,
  required List<AsNeededLog> prnLogs,
  required UserSetting? settings,
  required DateTime now,
}) {
  final int dayStart =
      settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
  final DateTime logicalToday = SlotCalculator.logicalDateOf(
    now,
    dayStartMinutes: dayStart,
  );
  final String todayKey = SlotCalculator.formatDateKey(logicalToday);

  final Map<int, Medicine> medById = <int, Medicine>{
    for (final Medicine m in medicines) m.id: m,
  };

  // Group doses strictly inside the 30-logical-day window [today-29 .. today].
  final DateTime start30 = DateTime(
    logicalToday.year,
    logicalToday.month,
    logicalToday.day - 29,
  );
  final String start30Key = SlotCalculator.formatDateKey(start30);

  final Map<String, List<DoseEvent>> dosesByDay = <String, List<DoseEvent>>{};
  bool hasAnyWindowDoses = false;
  for (final DoseEvent d in doses) {
    if (d.logicalDate.compareTo(start30Key) < 0 ||
        d.logicalDate.compareTo(todayKey) > 0) {
      continue;
    }
    if (!medById.containsKey(d.medicineId)) {
      continue;
    }
    hasAnyWindowDoses = true;
    dosesByDay.putIfAbsent(d.logicalDate, () => <DoseEvent>[]).add(d);
  }

  final bool hasHistory = hasAnyWindowDoses || prnLogs.isNotEmpty;

  final List<InsightDayVm> window30Days = <InsightDayVm>[];
  int takenCount = 0;
  int missedCount = 0;
  int skippedCount = 0;
  final List<InsightDoseItem> allMissed = <InsightDoseItem>[];

  for (int i = 0; i < 30; i++) {
    final int daysAgo = 29 - i;
    final DateTime dayDate = DateTime(
      logicalToday.year,
      logicalToday.month,
      logicalToday.day - daysAgo,
    );
    final String key = SlotCalculator.formatDateKey(dayDate);
    final int day14 = daysAgo < 14 ? (14 - daysAgo) : 0;
    final InsightDayVm dayVm = buildSingleDayVm(
      logicalDate: dayDate,
      logicalDateKey: key,
      dayNumber14: day14,
      daysAgo: daysAgo,
      dayDoses: dosesByDay[key] ?? const <DoseEvent>[],
      medById: medById,
      settings: settings,
      now: now,
    );
    window30Days.add(dayVm);

    for (final List<InsightDoseItem> slotItems in dayVm.slotDoses) {
      for (final InsightDoseItem item in slotItems) {
        switch (item.effectiveStatus) {
          case DoseDisplayStatus.taken:
            takenCount++;
            break;
          case DoseDisplayStatus.missed:
            missedCount++;
            allMissed.add(item);
            break;
          case DoseDisplayStatus.skipped:
            skippedCount++;
            break;
          case DoseDisplayStatus.pending:
            break;
        }
      }
    }
  }

  final int resolvedDenominator = takenCount + missedCount + skippedCount;
  final int takenPercent = resolvedDenominator == 0
      ? 0
      : ((takenCount / resolvedDenominator) * 100).round().clamp(0, 100);

  final int streak = _computeDayStreak(window30Days);
  final InsightPatternVm? pattern = _computePattern(
    allMissed: allMissed,
    dayStartMinutes: dayStart,
    followUpMask: person?.followUpSlotMask ?? 0,
  );

  final List<InsightDayVm> grid14Days = window30Days.sublist(16);

  return InsightsSummaryVm(
    hasHistory: hasHistory,
    dayStreak: streak,
    takenPercent: takenPercent,
    missedCount: missedCount,
    takenCount: takenCount,
    skippedCount: skippedCount,
    grid14Days: grid14Days,
    window30Days: window30Days,
    pattern: pattern,
  );
}

int _computeDayStreak(List<InsightDayVm> window30Days) {
  int streak = 0;
  for (int i = window30Days.length - 1; i >= 0; i--) {
    final InsightDayVm day = window30Days[i];
    int taken = 0;
    int missed = 0;
    int pending = 0;
    int skipped = 0;
    for (final List<InsightDoseItem> items in day.slotDoses) {
      for (final InsightDoseItem item in items) {
        switch (item.effectiveStatus) {
          case DoseDisplayStatus.taken:
            taken++;
            break;
          case DoseDisplayStatus.missed:
            missed++;
            break;
          case DoseDisplayStatus.pending:
            pending++;
            break;
          case DoseDisplayStatus.skipped:
            skipped++;
            break;
        }
      }
    }
    if (missed > 0) {
      break;
    }
    final int total = taken + missed + pending + skipped;
    if (total == 0) {
      // Unscheduled / rest day (e.g., before starting or alternate-day gap).
      continue;
    }
    if (taken > 0) {
      streak++;
    } else if (day.daysAgo == 0 && pending > 0) {
      // Today hasn't finished yet and has no missed doses.
      continue;
    } else {
      break;
    }
  }
  return streak;
}

InsightPatternVm? _computePattern({
  required List<InsightDoseItem> allMissed,
  required int dayStartMinutes,
  required int followUpMask,
}) {
  final int total = allMissed.length;
  if (total < 2) {
    return null;
  }

  int after6Pm = 0;
  int eveningNightSlot = 0;
  int morning = 0;
  int afternoon = 0;
  final int dayStartHour = dayStartMinutes ~/ 60;

  for (final InsightDoseItem item in allMissed) {
    final int h = item.dose.plannedAt.hour;
    if (h >= 18 || h < dayStartHour) {
      after6Pm++;
    }
    if (item.slotIndex >= 2) {
      eveningNightSlot++;
    } else if (item.slotIndex == 0) {
      morning++;
    } else if (item.slotIndex == 1) {
      afternoon++;
    }
  }

  if (after6Pm * 2 > total) {
    return InsightPatternVm(
      bucket: MissPatternBucket.after6Pm,
      maskBit: 4,
      headline: 'Evenings and nights are the tricky part',
      body:
          '$after6Pm of your $total misses were after 6 PM. Want a second nudge 15 minutes later?',
      isFollowUpEnabled: (followUpMask & 4) != 0,
    );
  }
  if (eveningNightSlot * 2 > total) {
    return InsightPatternVm(
      bucket: MissPatternBucket.after6Pm,
      maskBit: 4,
      headline: 'Evenings and nights are the tricky part',
      body:
          '$eveningNightSlot of your $total misses were in the evening or night. Want a second nudge 15 minutes later?',
      isFollowUpEnabled: (followUpMask & 4) != 0,
    );
  }
  if (morning * 2 > total) {
    return InsightPatternVm(
      bucket: MissPatternBucket.morning,
      maskBit: 1,
      headline: 'Mornings are the tricky part',
      body:
          '$morning of your $total misses were in the morning. Want a second nudge 15 minutes later?',
      isFollowUpEnabled: (followUpMask & 1) != 0,
    );
  }
  if (afternoon * 2 > total) {
    return InsightPatternVm(
      bucket: MissPatternBucket.afternoon,
      maskBit: 2,
      headline: 'Afternoons are the tricky part',
      body:
          '$afternoon of your $total misses were in the afternoon. Want a second nudge 15 minutes later?',
      isFollowUpEnabled: (followUpMask & 2) != 0,
    );
  }
  return null;
}
