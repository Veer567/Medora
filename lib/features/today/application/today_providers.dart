import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/time_formatter.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/medicine_repository.dart';
import '../../../data/repositories/person_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import 'today_view_model.dart';

/// Injectable "now" so slot/greeting/missed logic is deterministic in tests.
final clockProvider = Provider<DateTime Function()>((Ref ref) => DateTime.now);

/// The person whose tray is shown. Defaults to the owner (seeded id 1).
final selectedPersonProvider = NotifierProvider<SelectedPersonNotifier, int>(
  SelectedPersonNotifier.new,
);

class SelectedPersonNotifier extends Notifier<int> {
  @override
  int build() => 1;

  void select(int personId) => state = personId;
}

/// Simple mode (≈1.25x text + larger targets), persisted in UserSettings.
final simpleModeProvider = NotifierProvider<SimpleModeNotifier, bool>(
  SimpleModeNotifier.new,
);

class SimpleModeNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(userSettingsStreamProvider).value?.simpleMode ?? false;
  }

  void toggle() {
    final bool next = !state;
    state = next;
    unawaited(ref.read(settingsRepositoryProvider).setSimpleMode(next));
  }

  void setEnabled(bool enabled) {
    state = enabled;
    unawaited(ref.read(settingsRepositoryProvider).setSimpleMode(enabled));
  }
}

final personsStreamProvider = StreamProvider<List<Person>>((Ref ref) {
  return ref.watch(personRepositoryProvider).watchPersons();
});

final userSettingsStreamProvider = StreamProvider<UserSetting?>((Ref ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

final todayDosesProvider = StreamProvider.autoDispose<List<DoseEvent>>((
  Ref ref,
) {
  final int personId = ref.watch(selectedPersonProvider);
  final DateTime now = ref.watch(clockProvider)();
  final int dayStart =
      ref.watch(userSettingsStreamProvider).value?.dayStartMinutes ??
      SlotCalculator.defaultDayStartMinutes;
  return ref
      .watch(doseRepositoryProvider)
      .watchTodayDoses(
        personId: personId,
        date: now,
        dayStartMinutes: dayStart,
      );
});

final todayMedicinesProvider = StreamProvider.autoDispose<List<Medicine>>((
  Ref ref,
) {
  final int personId = ref.watch(selectedPersonProvider);
  return ref
      .watch(medicineRepositoryProvider)
      .watchMedicines(personId: personId);
});

final todaySchedulesProvider = StreamProvider.autoDispose<List<Schedule>>((
  Ref ref,
) {
  final int personId = ref.watch(selectedPersonProvider);
  return ref
      .watch(medicineRepositoryProvider)
      .watchSchedules(personId: personId);
});

final todayAsNeededLogsProvider = StreamProvider.autoDispose<List<AsNeededLog>>(
  (Ref ref) {
    final int personId = ref.watch(selectedPersonProvider);
    return ref
        .watch(doseRepositoryProvider)
        .watchAsNeededLogsForPerson(personId);
  },
);

final hasAnyTakenDoseProvider = StreamProvider.autoDispose<bool>((Ref ref) {
  final AppDatabase db = ref.watch(databaseProvider);
  return (db.select(db.doseEvents)
        ..where(($DoseEventsTable t) => t.status.equals('taken'))
        ..limit(1))
      .watch()
      .map((List<DoseEvent> rows) => rows.isNotEmpty);
});

/// Combined Today view, or null while the underlying streams are first loading.
final todayViewProvider = Provider.autoDispose<TodayView?>((Ref ref) {
  final List<DoseEvent>? doses = ref.watch(todayDosesProvider).value;
  final List<Medicine>? meds = ref.watch(todayMedicinesProvider).value;
  final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
  final DateTime now = ref.watch(clockProvider)();
  if (doses == null || meds == null) {
    return null;
  }
  return buildTodayView(
    doses: doses,
    medicines: meds,
    settings: settings,
    now: now,
  );
});

/// Time format preference (System / 12-hour / 24-hour) per Spec 3.24.
final timeFormatPreferenceProvider = Provider.autoDispose<TimeFormatPreference>(
  (Ref ref) {
    final String? raw = ref.watch(userSettingsStreamProvider).value?.timeFormat;
    return TimeFormatPreference.fromStorage(raw);
  },
);

/// Reduced-motion preference (from settings; defaults to false).
final reducedMotionProvider = Provider.autoDispose<bool>((Ref ref) {
  return ref.watch(userSettingsStreamProvider).value?.reducedMotion ?? false;
});

/// Lid-sound preference (from settings; defaults to true).
final soundEnabledProvider = Provider.autoDispose<bool>((Ref ref) {
  return ref.watch(userSettingsStreamProvider).value?.soundEnabled ?? true;
});
