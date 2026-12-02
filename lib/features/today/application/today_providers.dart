import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/medicine_repository.dart';
import '../../../data/repositories/settings_repository.dart';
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

/// Simple mode (≈1.25x text + larger targets). Transient this phase; persisted
/// in Settings in Phase 5.
final simpleModeProvider = NotifierProvider<SimpleModeNotifier, bool>(
  SimpleModeNotifier.new,
);

class SimpleModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final personsStreamProvider = StreamProvider<List<Person>>((Ref ref) {
  final AppDatabase db = ref.watch(databaseProvider);
  return db.select(db.persons).watch();
});

final userSettingsStreamProvider = StreamProvider<UserSetting?>((Ref ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

final todayDosesProvider = StreamProvider.autoDispose<List<DoseEvent>>((
  Ref ref,
) {
  final int personId = ref.watch(selectedPersonProvider);
  final DateTime now = ref.watch(clockProvider)();
  return ref
      .watch(doseRepositoryProvider)
      .watchTodayDoses(personId: personId, date: now);
});

final todayMedicinesProvider = StreamProvider.autoDispose<List<Medicine>>((
  Ref ref,
) {
  final int personId = ref.watch(selectedPersonProvider);
  return ref
      .watch(medicineRepositoryProvider)
      .watchMedicines(personId: personId);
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

/// Reduced-motion preference (from settings; defaults to false).
final reducedMotionProvider = Provider.autoDispose<bool>((Ref ref) {
  return ref.watch(userSettingsStreamProvider).value?.reducedMotion ?? false;
});

/// Lid-sound preference (from settings; defaults to true).
final soundEnabledProvider = Provider.autoDispose<bool>((Ref ref) {
  return ref.watch(userSettingsStreamProvider).value?.soundEnabled ?? true;
});
