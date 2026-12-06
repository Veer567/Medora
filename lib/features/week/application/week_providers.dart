import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/person_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../today/application/today_providers.dart';
import '../../today/application/today_view_model.dart';
import 'week_view_model.dart';

/// Selected sub-view mode inside the Today tab: Day (default) or Week.
enum TodayViewMode { day, week }

final todayViewModeProvider =
    NotifierProvider<TodayViewModeNotifier, TodayViewMode>(
      TodayViewModeNotifier.new,
    );

class TodayViewModeNotifier extends Notifier<TodayViewMode> {
  @override
  TodayViewMode build() => TodayViewMode.day;

  void select(TodayViewMode mode) => state = mode;
}

/// One-shot trigger used by Scan to open Week view and run the tray-fill
/// animation after saving scanned medicines.
final weekRefillTriggerProvider =
    NotifierProvider<WeekRefillTriggerNotifier, int>(
      WeekRefillTriggerNotifier.new,
    );

class WeekRefillTriggerNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void trigger() => state = state + 1;

  void clear() => state = 0;
}

/// Combined 7-day tray view for the selected person (Spec §3.2).
final weekViewProvider = Provider.autoDispose<WeekViewVm?>((Ref ref) {
  final int personId = ref.watch(selectedPersonProvider);
  final List<Person>? persons = ref.watch(personsStreamProvider).value;
  final List<Medicine>? medicines = ref.watch(todayMedicinesProvider).value;
  final List<Schedule>? schedules = ref.watch(todaySchedulesProvider).value;
  final TodayView? todayView = ref.watch(todayViewProvider);
  final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
  final DateTime now = ref.watch(clockProvider)();

  if (medicines == null || schedules == null) {
    return null;
  }
  Person? person;
  if (persons != null) {
    for (final Person p in persons) {
      if (p.id == personId) {
        person = p;
        break;
      }
    }
  }
  return buildWeekView(
    person: person,
    medicines: medicines,
    schedules: schedules,
    todayView: todayView,
    settings: settings,
    now: now,
  );
});

final weekTrayServiceProvider = Provider<WeekTrayService>((Ref ref) {
  return WeekTrayService(ref);
});

/// Handles the weekly "Refill tray" ritual: persists `filledUntilDate`,
/// materialises the 7-day dose horizon, and schedules the Saturday evening
/// reminder via [NotificationService] (Spec §3.2).
class WeekTrayService {
  WeekTrayService(this._ref);

  final Ref _ref;

  Future<DateTime> refillTray({required int personId, DateTime? now}) async {
    final DateTime current = now ?? _ref.read(clockProvider)();
    final UserSetting? settings = _ref.read(userSettingsStreamProvider).value;
    final int dayStart =
        settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
    final String filledUntil = computeFilledUntilDateKey(
      current,
      settings: settings,
    );
    final DateTime nextSat = computeNextSaturdayEvening(
      current,
      settings: settings,
    );

    await _ref
        .read(personRepositoryProvider)
        .setWeekTrayFilled(
          personId: personId,
          filledUntilDate: filledUntil,
          weekRefillReminderAt: nextSat,
        );

    await _ref
        .read(doseRepositoryProvider)
        .generateRollingDoses(
          personId: personId,
          startDate: current,
          days: 7,
          dayStartMinutes: dayStart,
          skipPastOnFirstDay: true,
        );

    try {
      await _ref.read(notificationServiceProvider).reconcileAll(now: current);
    } catch (_) {
      // Best-effort in headless widget tests / platforms without notification plugin.
    }
    return nextSat;
  }

  Future<void> clearTrayFill({required int personId, DateTime? now}) async {
    await _ref.read(personRepositoryProvider).clearWeekTrayFill(personId);
    try {
      await _ref
          .read(notificationServiceProvider)
          .reconcileAll(now: now ?? _ref.read(clockProvider)());
    } catch (_) {}
  }
}
