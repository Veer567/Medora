import 'dart:convert';
import 'dart:ui' show Color;

import '../../../core/formatting/time_formatter.dart';
import '../../../core/theme/color_hex.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../today/application/today_view_model.dart';

/// A single pill rendered inside a Week grid compartment (Spec §3.2).
class WeekPillVm {
  const WeekPillVm({
    required this.medicineId,
    required this.medicineName,
    required this.color,
    required this.shape,
    required this.logicalMinutes,
  });

  final int medicineId;
  final String medicineName;
  final Color color;
  final PillShape shape;
  final int logicalMinutes;
}

/// One compartment `(dayIndex 0..6, slotIndex 0..3)` in the 7×4 Week grid.
class WeekCellVm {
  const WeekCellVm({
    required this.dayIndex,
    required this.slotIndex,
    required this.isToday,
    required this.isFilled,
    required this.isDone,
    required this.pills,
  });

  final int dayIndex;
  final int slotIndex;
  final bool isToday;
  final bool isFilled;
  final bool isDone;
  final List<WeekPillVm> pills;

  /// Stagger step `dayIndex * 4 + slotIndex` for `45 ms × step` drop delay.
  int get staggerIndex => dayIndex * 4 + slotIndex;
}

/// One column in the 7-day Week view. Column 0 is always the live logical today.
class WeekDayVm {
  const WeekDayVm({
    required this.dayIndex,
    required this.logicalDate,
    required this.dateKey,
    required this.weekdayLabel,
    required this.dayNumber,
    required this.isToday,
    required this.isFilled,
    required this.slots,
  });

  final int dayIndex;
  final DateTime logicalDate;
  final String dateKey;
  final String weekdayLabel;
  final String dayNumber;
  final bool isToday;
  final bool isFilled;
  final List<WeekCellVm> slots;
}

/// Derived view state for the Today → Week tray and refill ritual (Spec §3.2).
class WeekViewVm {
  const WeekViewVm({
    required this.weekSubtitle,
    required this.days,
    required this.emptyDaysCount,
    required this.filledFutureDaysCount,
    required this.nextRefillReminderAt,
  });

  final String weekSubtitle;
  final List<WeekDayVm> days;
  final int emptyDaysCount;
  final int filledFutureDaysCount;
  final DateTime? nextRefillReminderAt;

  bool get isTrayFilled => emptyDaysCount == 0;
}

/// Computes the next Saturday-evening refill reminder instant strictly after [now].
///
/// Uses the user's configured `defaultEveningTime` (clamped into Evening
/// `17:00..20:59`, default `20:00`) on the upcoming Saturday among `today + 1..7`.
/// When today is Saturday, this picks next Saturday (`+7` days) because the
/// user just filled the tray for the coming 6 days.
DateTime computeNextSaturdayEvening(DateTime now, {UserSetting? settings}) {
  final int dayStart =
      settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
  final DateTime logicalToday = SlotCalculator.logicalDateOf(
    now,
    dayStartMinutes: dayStart,
  );

  DateTime targetSaturday = logicalToday.add(const Duration(days: 7));
  for (int offset = 1; offset <= 7; offset++) {
    final DateTime candidate = DateTime(
      logicalToday.year,
      logicalToday.month,
      logicalToday.day + offset,
    );
    if (candidate.weekday == DateTime.saturday) {
      targetSaturday = candidate;
      break;
    }
  }

  final int parsedMins =
      SlotCalculator.parseHmToMinutes(
        settings?.defaultEveningTime ?? '20:00',
      ) ??
      20 * 60;
  final int clampedEveningMins = parsedMins.clamp(17 * 60, 20 * 60 + 59);
  return DateTime(
    targetSaturday.year,
    targetSaturday.month,
    targetSaturday.day,
    clampedEveningMins ~/ 60,
    clampedEveningMins % 60,
  );
}

/// Returns the `'YYYY-MM-DD'` logical date key covering today + 6 future days.
String computeFilledUntilDateKey(DateTime now, {UserSetting? settings}) {
  final int dayStart =
      settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
  final DateTime logicalToday = SlotCalculator.logicalDateOf(
    now,
    dayStartMinutes: dayStart,
  );
  return SlotCalculator.formatDateKey(
    DateTime(logicalToday.year, logicalToday.month, logicalToday.day + 6),
  );
}

List<String> _decodeScheduleTimes(String rawJson) {
  try {
    final dynamic decoded = jsonDecode(rawJson);
    if (decoded is List) {
      return decoded.map((dynamic e) => e.toString()).toList(growable: false);
    }
  } catch (_) {}
  return const <String>['08:00'];
}

/// Derives the 7×4 Week tray state from [person], [medicines], [schedules],
/// and live [todayView] (Spec §3.2, §3.10, §3.14, §3.21).
WeekViewVm buildWeekView({
  required Person? person,
  required List<Medicine> medicines,
  required List<Schedule> schedules,
  required TodayView? todayView,
  required UserSetting? settings,
  required DateTime now,
}) {
  final int dayStart =
      settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
  final DateTime logicalToday = SlotCalculator.logicalDateOf(
    now,
    dayStartMinutes: dayStart,
  );
  final String weekSubtitle =
      'Week of ${TimeFormatter.formatMonthDay(logicalToday)}';

  final Map<int, Medicine> activeMedById = <int, Medicine>{
    for (final Medicine m in medicines)
      if (m.status == 'active' && !m.isAsNeeded) m.id: m,
  };
  final Map<int, List<Schedule>> schedulesByMed = <int, List<Schedule>>{};
  for (final Schedule s in schedules) {
    if (activeMedById.containsKey(s.medicineId)) {
      schedulesByMed.putIfAbsent(s.medicineId, () => <Schedule>[]).add(s);
    }
  }

  final String? filledUntilKey = person?.filledUntilDate;
  final List<WeekDayVm> days = <WeekDayVm>[];
  int emptyDaysCount = 0;

  for (int d = 0; d < 7; d++) {
    final DateTime date = DateTime(
      logicalToday.year,
      logicalToday.month,
      logicalToday.day + d,
    );
    final String dateKey = SlotCalculator.formatDateKey(date);
    final bool isToday = d == 0;
    final bool isFilled = isToday
        ? true
        : (filledUntilKey != null && dateKey.compareTo(filledUntilKey) <= 0);
    if (!isToday && !isFilled) {
      emptyDaysCount++;
    }

    final List<WeekCellVm> slots = <WeekCellVm>[];
    for (int s = 0; s < 4; s++) {
      if (isToday) {
        final SlotVm? todaySlot = todayView?.slots[s];
        final bool isDone = todaySlot?.isDone ?? false;
        final List<WeekPillVm> todayPills = <WeekPillVm>[];
        if (!isDone && todaySlot != null) {
          for (final DoseVm doseVm in todaySlot.unresolved) {
            todayPills.add(
              WeekPillVm(
                medicineId: doseVm.medicine.id,
                medicineName: doseVm.medicine.name,
                color: colorFromHex(doseVm.medicine.colorHex),
                shape: PillShape.fromString(doseVm.medicine.shape),
                logicalMinutes: SlotCalculator.logicalMinutesOf(
                  doseVm.dose.plannedAt,
                  dayStartMinutes: dayStart,
                ),
              ),
            );
          }
        }
        slots.add(
          WeekCellVm(
            dayIndex: d,
            slotIndex: s,
            isToday: true,
            isFilled: true,
            isDone: isDone,
            pills: todayPills,
          ),
        );
      } else if (!isFilled) {
        slots.add(
          WeekCellVm(
            dayIndex: d,
            slotIndex: s,
            isToday: false,
            isFilled: false,
            isDone: false,
            pills: const <WeekPillVm>[],
          ),
        );
      } else {
        final List<WeekPillVm> planned = <WeekPillVm>[];
        for (final Medicine med in activeMedById.values) {
          final List<Schedule> medScheds =
              schedulesByMed[med.id] ?? const <Schedule>[];
          for (final Schedule sched in medScheds) {
            if (!DoseRepository.appliesOnDay(sched, date)) {
              continue;
            }
            for (final String hm in _decodeScheduleTimes(sched.times)) {
              final int? parsedMins = SlotCalculator.parseHmToMinutes(hm);
              if (parsedMins == null) {
                continue;
              }
              if (SlotCalculator.slotOfMinutes(
                    parsedMins,
                    dayStartMinutes: dayStart,
                  ) !=
                  s) {
                continue;
              }
              final int logicalMins = parsedMins < dayStart
                  ? parsedMins + 1440
                  : parsedMins;
              planned.add(
                WeekPillVm(
                  medicineId: med.id,
                  medicineName: med.name,
                  color: colorFromHex(med.colorHex),
                  shape: PillShape.fromString(med.shape),
                  logicalMinutes: logicalMins,
                ),
              );
            }
          }
        }
        planned.sort((WeekPillVm a, WeekPillVm b) {
          final int cmp = a.logicalMinutes.compareTo(b.logicalMinutes);
          return cmp != 0 ? cmp : a.medicineId.compareTo(b.medicineId);
        });
        slots.add(
          WeekCellVm(
            dayIndex: d,
            slotIndex: s,
            isToday: false,
            isFilled: true,
            isDone: false,
            pills: planned,
          ),
        );
      }
    }

    days.add(
      WeekDayVm(
        dayIndex: d,
        logicalDate: date,
        dateKey: dateKey,
        weekdayLabel: TimeFormatter.formatWeekdayShort(date),
        dayNumber: '${date.day}',
        isToday: isToday,
        isFilled: isFilled,
        slots: slots,
      ),
    );
  }

  return WeekViewVm(
    weekSubtitle: weekSubtitle,
    days: days,
    emptyDaysCount: emptyDaysCount,
    filledFutureDaysCount: 6 - emptyDaysCount,
    nextRefillReminderAt:
        person?.weekRefillReminderAt != null &&
            person!.weekRefillReminderAt!.isAfter(now)
        ? person.weekRefillReminderAt
        : null,
  );
}
