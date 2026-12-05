import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/medicine_repository.dart';
import '../../../data/repositories/person_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../today/application/today_providers.dart';
import '../data/doctor_report_service.dart';
import 'insights_view_model.dart';

/// Watches all [DoseEvent] rows for the selected person.
final personAllDosesProvider = StreamProvider.autoDispose<List<DoseEvent>>((
  Ref ref,
) {
  final int personId = ref.watch(selectedPersonProvider);
  return ref.watch(doseRepositoryProvider).watchAllDosesForPerson(personId);
});

/// Watches all [DoseEvent] rows for a specific `(personId, logicalDateKey)`.
final logicalDayDosesProvider = StreamProvider.autoDispose
    .family<List<DoseEvent>, ({int personId, String dateKey})>((
      Ref ref,
      ({int personId, String dateKey}) key,
    ) {
      return ref
          .watch(doseRepositoryProvider)
          .watchLogicalDayDoses(
            personId: key.personId,
            logicalDateKey: key.dateKey,
          );
    });

/// Derived 14-day grid, 30-day metrics, and miss-pattern insight for the
/// selected person (Spec §3.4 & §3.21).
final insightsSummaryProvider = Provider.autoDispose<InsightsSummaryVm?>((
  Ref ref,
) {
  final int personId = ref.watch(selectedPersonProvider);
  final List<Person>? persons = ref.watch(personsStreamProvider).value;
  final List<Medicine>? medicines = ref.watch(todayMedicinesProvider).value;
  final List<DoseEvent>? doses = ref.watch(personAllDosesProvider).value;
  final List<AsNeededLog>? prnLogs = ref.watch(todayAsNeededLogsProvider).value;
  final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
  final DateTime now = ref.watch(clockProvider)();

  if (medicines == null || doses == null || prnLogs == null) {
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

  return buildInsightsView(
    person: person,
    medicines: medicines,
    doses: doses,
    prnLogs: prnLogs,
    settings: settings,
    now: now,
  );
});

final doctorReportServiceProvider = Provider<DoctorReportService>((Ref ref) {
  return DoctorReportService();
});

final insightsActionServiceProvider = Provider<InsightsActionService>((
  Ref ref,
) {
  return InsightsActionService(ref);
});

class InsightsActionService {
  InsightsActionService(this._ref);

  final Ref _ref;

  /// Enables the 15-minute follow-up reminder bit for [maskBit] on [personId]
  /// and reconciles scheduled reminders (Spec §3.4).
  Future<void> enablePatternFollowUp({
    required int personId,
    required int maskBit,
    DateTime? now,
  }) async {
    await _ref
        .read(personRepositoryProvider)
        .enableFollowUpSlotMask(personId, maskBit);
    await _bestEffortReconcile(now);
  }

  /// Logs a forgotten dose from within the last 7 logical days, marking it as
  /// `taken` + `isEdited: true` without touching `plannedAt` (Spec §3.21).
  Future<void> logForgottenDose({
    required int doseId,
    required DateTime takenAt,
    DateTime? now,
  }) async {
    await _ref
        .read(doseRepositoryProvider)
        .markTaken(doseId, takenAt: takenAt, markEdited: true);
    await _bestEffortReconcile(now);
  }

  /// Logs an entire missed slot's forgotten doses at [takenAt], marked edited.
  Future<void> logForgottenDoses({
    required List<int> doseIds,
    required DateTime takenAt,
    DateTime? now,
  }) async {
    await _ref
        .read(doseRepositoryProvider)
        .markManyTaken(doseIds, takenAt: takenAt, markEdited: true);
    await _bestEffortReconcile(now);
  }

  /// Updates an already-taken dose's actual taken time (stock unchanged,
  /// `plannedAt` preserved, `isEdited: true`).
  Future<void> editTakenDoseTime({
    required int doseId,
    required DateTime takenAt,
  }) async {
    await _ref
        .read(doseRepositoryProvider)
        .updateTakenTime(doseId, takenAt, markEdited: true);
  }

  Future<void> _bestEffortReconcile(DateTime? now) async {
    try {
      await _ref
          .read(notificationServiceProvider)
          .reconcileAll(now: now ?? _ref.read(clockProvider)());
    } catch (_) {
      // Safe in headless widget tests / when OS alarm permission is absent.
    }
  }

  /// Helper matching MedicineRepository + SlotCalculator date math.
  Future<List<Schedule>> schedulesForMedicine(int medicineId) {
    return _ref
        .read(medicineRepositoryProvider)
        .getSchedulesForMedicine(medicineId);
  }

  DateTime resolveCandidateInstant({
    required DateTime logicalDate,
    required int hour,
    required int minute,
    required int dayStartMinutes,
  }) {
    return SlotCalculator.resolvePlannedDateTime(
      logicalDate,
      hour,
      minute,
      dayStartMinutes: dayStartMinutes,
    );
  }
}
