import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/medicine_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../today/application/today_providers.dart';
import '../../today/application/today_view_model.dart';

/// Whether Easy mode (Spec §3.27) is currently active.
final easyModeEnabledProvider = Provider<bool>((Ref ref) {
  return ref.watch(userSettingsStreamProvider).value?.easyModeEnabled ?? false;
});

/// Ephemeral unlock state for `/easy-helper` (cleared whenever leaving Helper
/// settings or toggling Easy mode).
final easyHelperUnlockProvider =
    NotifierProvider<EasyHelperUnlockNotifier, bool>(
      EasyHelperUnlockNotifier.new,
    );

class EasyHelperUnlockNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void unlock() => state = true;
  void lock() => state = false;
}

class EasyLastTakenState {
  const EasyLastTakenState({required this.doseIds});

  final List<int> doseIds;
}

/// Tracks the most recently taken group in Easy mode so the green
/// "Taken. Well done!" card and "Oops, undo" button stay visible persistently
/// until the user taps Undo or takes another action (no vanishing snackbar).
final easyLastTakenProvider =
    NotifierProvider<EasyLastTakenNotifier, EasyLastTakenState?>(
      EasyLastTakenNotifier.new,
    );

class EasyLastTakenNotifier extends Notifier<EasyLastTakenState?> {
  @override
  EasyLastTakenState? build() => null;

  void recordTaken(List<int> doseIds) {
    if (doseIds.isEmpty) {
      state = null;
      return;
    }
    state = EasyLastTakenState(doseIds: List<int>.unmodifiable(doseIds));
  }

  void clear() => state = null;
}

class EasyReminderLaunchPayload {
  const EasyReminderLaunchPayload({
    this.plannedEpochSeconds,
    this.isTest = false,
  });

  final int? plannedEpochSeconds;
  final bool isTest;
}

/// Pending full-screen reminder payload when the user taps a dose notification
/// or opens "Send a test full-screen reminder" in Easy mode.
final easyReminderLaunchProvider =
    NotifierProvider<EasyReminderLaunchNotifier, EasyReminderLaunchPayload?>(
      EasyReminderLaunchNotifier.new,
    );

class EasyReminderLaunchNotifier extends Notifier<EasyReminderLaunchPayload?> {
  @override
  EasyReminderLaunchPayload? build() => null;

  void openForEpoch(int? plannedEpochSeconds, {bool isTest = false}) {
    state = EasyReminderLaunchPayload(
      plannedEpochSeconds: plannedEpochSeconds,
      isTest: isTest,
    );
  }

  void clear() => state = null;
}

enum EasyTimelineStatus { taken, missed, done, later }

class EasyTimelineGroup {
  const EasyTimelineGroup({
    required this.plannedAt,
    required this.doses,
    required this.status,
  });

  final DateTime plannedAt;
  final List<DoseVm> doses;
  final EasyTimelineStatus status;

  String get medicineNames =>
      doses.map((DoseVm d) => d.medicine.name).join(', ');
}

class EasyOwnerTodayState {
  const EasyOwnerTodayState({
    required this.owner,
    required this.missedGroups,
    required this.nextPendingGroup,
    required this.isNextDue,
    required this.timelineGroups,
    required this.showTakenWellDone,
    required this.lastTakenDoseIds,
  });

  final Person? owner;
  final List<DoseGroupVm> missedGroups;
  final DoseGroupVm? nextPendingGroup;
  final bool isNextDue;
  final List<EasyTimelineGroup> timelineGroups;
  final bool showTakenWellDone;
  final List<int> lastTakenDoseIds;

  bool get allDoneForToday => missedGroups.isEmpty && nextPendingGroup == null;
}

/// Owner person's scheduled doses (excluding PRN/as-needed and non-owner
/// people, per Spec §3.27).
final easyOwnerDosesStreamProvider =
    StreamProvider.autoDispose<List<DoseEvent>>((Ref ref) {
      final List<Person> persons =
          ref.watch(personsStreamProvider).value ?? const <Person>[];
      final Person owner = persons.firstWhere(
        (Person p) => p.isOwner,
        orElse: () => persons.isNotEmpty
            ? persons.first
            : Person(
                id: 1,
                name: 'Me',
                isOwner: true,
                followUpSlotMask: 0,
                createdAt: DateTime(2026),
              ),
      );
      final DateTime now = ref.watch(clockProvider)();
      final int dayStart =
          ref.watch(userSettingsStreamProvider).value?.dayStartMinutes ??
          SlotCalculator.defaultDayStartMinutes;
      return ref
          .watch(doseRepositoryProvider)
          .watchTodayDoses(
            personId: owner.id,
            date: now,
            dayStartMinutes: dayStart,
          );
    });

final easyOwnerMedicinesStreamProvider =
    StreamProvider.autoDispose<List<Medicine>>((Ref ref) {
      final List<Person> persons =
          ref.watch(personsStreamProvider).value ?? const <Person>[];
      final Person owner = persons.firstWhere(
        (Person p) => p.isOwner,
        orElse: () => persons.isNotEmpty
            ? persons.first
            : Person(
                id: 1,
                name: 'Me',
                isOwner: true,
                followUpSlotMask: 0,
                createdAt: DateTime(2026),
              ),
      );
      return ref
          .watch(medicineRepositoryProvider)
          .watchMedicines(personId: owner.id);
    });

/// Derived Easy home view state (Spec §3.27 & medirem-demo.html).
final easyOwnerTodayProvider = Provider.autoDispose<EasyOwnerTodayState?>((
  Ref ref,
) {
  final List<DoseEvent>? doses = ref.watch(easyOwnerDosesStreamProvider).value;
  final List<Medicine>? meds = ref
      .watch(easyOwnerMedicinesStreamProvider)
      .value;
  final List<Person> persons =
      ref.watch(personsStreamProvider).value ?? const <Person>[];
  final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
  final DateTime now = ref.watch(clockProvider)();
  final EasyLastTakenState? lastTaken = ref.watch(easyLastTakenProvider);

  if (doses == null || meds == null) {
    return null;
  }

  final Person? owner = persons.where((Person p) => p.isOwner).firstOrNull;
  // Filter strictly to active scheduled medicines (no PRN/as-needed).
  final List<Medicine> scheduledActiveMeds = meds
      .where((Medicine m) => m.status == 'active' && !m.isAsNeeded)
      .toList(growable: false);
  final TodayView today = buildTodayView(
    doses: doses,
    medicines: scheduledActiveMeds,
    now: now,
    settings: settings,
  );

  // Gather all DoseVms sorted by plannedAt ascending across the logical day.
  final List<DoseVm> allVms = today.slots.expand((SlotVm s) => s.doses).toList()
    ..sort((DoseVm a, DoseVm b) {
      final int cmp = a.dose.plannedAt.compareTo(b.dose.plannedAt);
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });

  // Check whether the persistent "Taken. Well done!" card still applies.
  final Map<int, DoseVm> vmById = <int, DoseVm>{
    for (final DoseVm vm in allVms) vm.id: vm,
  };
  final List<int> validLastIds = lastTaken?.doseIds ?? const <int>[];
  final bool showTakenWellDone =
      validLastIds.isNotEmpty &&
      validLastIds.every(
        (int id) => vmById[id]?.status == DoseDisplayStatus.taken,
      );

  // Group into exact plannedAt groups.
  final Map<int, List<DoseVm>> byEpoch = <int, List<DoseVm>>{};
  final List<int> orderedEpochs = <int>[];
  for (final DoseVm vm in allVms) {
    final int key = vm.dose.plannedAt.millisecondsSinceEpoch ~/ 1000;
    if (!byEpoch.containsKey(key)) {
      orderedEpochs.add(key);
      byEpoch[key] = <DoseVm>[];
    }
    byEpoch[key]!.add(vm);
  }

  final List<DoseGroupVm> missedGroups = <DoseGroupVm>[];
  DoseGroupVm? nextPendingGroup;
  final List<EasyTimelineGroup> timeline = <EasyTimelineGroup>[];

  for (final int key in orderedEpochs) {
    final List<DoseVm> groupDoses = byEpoch[key]!;
    final DateTime plannedAt = groupDoses.first.dose.plannedAt;

    final List<DoseVm> missedInGroup = groupDoses
        .where((DoseVm d) => d.status == DoseDisplayStatus.missed)
        .toList(growable: false);
    if (missedInGroup.isNotEmpty) {
      missedGroups.add(DoseGroupVm(plannedAt: plannedAt, doses: missedInGroup));
    }

    final List<DoseVm> pendingInGroup = groupDoses
        .where((DoseVm d) => d.status == DoseDisplayStatus.pending)
        .toList(growable: false);
    if (nextPendingGroup == null && pendingInGroup.isNotEmpty) {
      nextPendingGroup = DoseGroupVm(
        plannedAt: plannedAt,
        doses: pendingInGroup,
      );
    }

    final EasyTimelineStatus status;
    if (groupDoses.every((DoseVm d) => d.status == DoseDisplayStatus.taken)) {
      status = EasyTimelineStatus.taken;
    } else if (missedInGroup.isNotEmpty) {
      status = EasyTimelineStatus.missed;
    } else if (groupDoses.every(
      (DoseVm d) =>
          d.status != DoseDisplayStatus.pending &&
          d.status != DoseDisplayStatus.missed,
    )) {
      status = EasyTimelineStatus.done;
    } else {
      status = EasyTimelineStatus.later;
    }

    timeline.add(
      EasyTimelineGroup(
        plannedAt: plannedAt,
        doses: groupDoses,
        status: status,
      ),
    );
  }

  final bool isNextDue =
      nextPendingGroup != null && !nextPendingGroup.plannedAt.isAfter(now);

  return EasyOwnerTodayState(
    owner: owner,
    missedGroups: missedGroups,
    nextPendingGroup: nextPendingGroup,
    isNextDue: isNextDue,
    timelineGroups: timeline,
    showTakenWellDone: showTakenWellDone,
    lastTakenDoseIds: showTakenWellDone ? validLastIds : const <int>[],
  );
});
