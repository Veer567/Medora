import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../database/app_database.dart';
import '../home_widget/home_widget_service.dart';
import '../notifications/notification_service.dart';
import '../notifications/refill_alert_planner.dart';
import 'dose_repository.dart';
import 'medicine_repository.dart';
import 'person_repository.dart';
import 'settings_repository.dart';
import 'slot_calculator.dart';

final medicineLifecycleServiceProvider = Provider<MedicineLifecycleService>((
  Ref ref,
) {
  return MedicineLifecycleService(
    db: ref.watch(databaseProvider),
    medicineRepo: ref.watch(medicineRepositoryProvider),
    doseRepo: ref.watch(doseRepositoryProvider),
    personRepo: ref.watch(personRepositoryProvider),
    settingsRepo: ref.watch(settingsRepositoryProvider),
    notifications: ref.watch(notificationServiceProvider),
  );
});

class MedicineSaveInput {
  const MedicineSaveInput({
    this.existingMedicineId,
    required this.personId,
    required this.name,
    required this.strength,
    required this.genericName,
    required this.colorHex,
    required this.shape,
    required this.doseAmount,
    required this.unit,
    required this.isAsNeeded,
    this.minGapHours,
    this.maxDosesPerDay,
    required this.instructions,
    required this.stockCount,
    this.keepHomeTime = false,
    this.refillThresholdDays,
    this.timesHm = const <String>['08:00'],
    this.ruleType = 'daily',
    this.weekdaysMask,
    this.everyN,
    this.courseDays,
  });

  final int? existingMedicineId;
  final int personId;
  final String name;
  final String strength;
  final String genericName;
  final String colorHex;
  final String shape;
  final double doseAmount;
  final String unit;
  final bool isAsNeeded;
  final int? minGapHours;
  final int? maxDosesPerDay;
  final String instructions;
  final double stockCount;
  final bool keepHomeTime;
  final int? refillThresholdDays;
  final List<String> timesHm;
  final String ruleType;
  final int? weekdaysMask;
  final int? everyN;
  final int? courseDays;
}

class MedicineSaveResult {
  const MedicineSaveResult({
    required this.medicineId,
    required this.isEdit,
    required this.isAsNeeded,
    this.firstPlannedDose,
  });

  final int medicineId;
  final bool isEdit;
  final bool isAsNeeded;
  final DateTime? firstPlannedDose;
}

/// Coordinates multi-table medicine lifecycle actions (create, edit from now on,
/// pause/resume, finish/restart, archive/restore, refill, person removal) and
/// keeps upcoming DoseEvents and reminders synchronized (Spec §3.10, §3.14, §3.23).
class MedicineLifecycleService {
  MedicineLifecycleService({
    required AppDatabase db,
    required MedicineRepository medicineRepo,
    required DoseRepository doseRepo,
    required PersonRepository personRepo,
    required SettingsRepository settingsRepo,
    required NotificationService notifications,
  }) : _db = db,
       _medicineRepo = medicineRepo,
       _doseRepo = doseRepo,
       _personRepo = personRepo,
       _settingsRepo = settingsRepo,
       _notifications = notifications;

  final AppDatabase _db;
  final MedicineRepository _medicineRepo;
  final DoseRepository _doseRepo;
  final PersonRepository _personRepo;
  final SettingsRepository _settingsRepo;
  final NotificationService _notifications;

  Future<void> _bestEffortReconcile(DateTime now) async {
    try {
      await _notifications.reconcileAll(now: now);
    } catch (_) {
      // Never block DB saves when notification plugin is uninitialized in tests.
    }
    try {
      await HomeWidgetService.syncFromDatabase(_db, now: now);
    } catch (_) {
      // Never block DB saves when home widget channel is uninitialized in tests.
    }
  }

  /// Creates or edits a medicine + schedule.
  ///
  /// - New medicines skip past times today (`skipPastOnFirstDay: true`) per
  ///   Spec §9 item 2 so adding at 1:40 PM with an 8:00 AM dose starts tomorrow.
  /// - Editing applies **from now on** per Spec §3.14: taken/skipped/past missed
  ///   doses are never touched; pending doses on or after [now] (or unlogged
  ///   pending doses whose time changed) are removed and regenerated.
  Future<MedicineSaveResult> saveMedicine(
    MedicineSaveInput input, {
    DateTime? now,
    String? currentTimeZoneId,
  }) async {
    final DateTime current = now ?? DateTime.now();
    final UserSetting settings = await _settingsRepo.getSettings();
    final String zoneId =
        currentTimeZoneId ?? settings.lastKnownTimeZoneId ?? _safeLocalZone();
    final DateTime startDay = SlotCalculator.logicalDateOf(
      current,
      dayStartMinutes: settings.dayStartMinutes,
    );

    final int medId = await _db.transaction<int>(() async {
      return _writeMedicineAndScheduleInTx(
        input,
        settings: settings,
        current: current,
        startDay: startDay,
        zoneId: zoneId,
      );
    });

    if (!input.isAsNeeded) {
      final Medicine? savedMed = await _medicineRepo.getMedicine(medId);
      if (savedMed != null && savedMed.status == 'active') {
        await _doseRepo.generateRollingDoses(
          personId: input.personId,
          startDate: current,
          dayStartMinutes: settings.dayStartMinutes,
          currentTimeZoneId: zoneId,
          skipPastOnFirstDay: true,
        );
      }
    }

    await _bestEffortReconcile(current);

    final DateTime? firstUpcoming = await _nextPendingDoseForMedicine(
      medId,
      current,
    );
    return MedicineSaveResult(
      medicineId: medId,
      isEdit: input.existingMedicineId != null,
      isAsNeeded: input.isAsNeeded,
      firstPlannedDose: firstUpcoming,
    );
  }

  /// Saves multiple medicines + schedules in a single DB transaction, generating
  /// rolling doses once per person instead of N times. Set [reconcile] to false
  /// when the caller immediately triggers a full reconcile (e.g. Week tray fill).
  Future<List<int>> saveMedicinesBatch(
    List<MedicineSaveInput> inputs, {
    bool reconcile = true,
    DateTime? now,
    String? currentTimeZoneId,
  }) async {
    if (inputs.isEmpty) return const <int>[];
    final DateTime current = now ?? DateTime.now();
    final UserSetting settings = await _settingsRepo.getSettings();
    final String zoneId =
        currentTimeZoneId ?? settings.lastKnownTimeZoneId ?? _safeLocalZone();
    final DateTime startDay = SlotCalculator.logicalDateOf(
      current,
      dayStartMinutes: settings.dayStartMinutes,
    );

    final List<int> ids = await _db.transaction<List<int>>(() async {
      final List<int> created = <int>[];
      for (final MedicineSaveInput input in inputs) {
        created.add(
          await _writeMedicineAndScheduleInTx(
            input,
            settings: settings,
            current: current,
            startDay: startDay,
            zoneId: zoneId,
          ),
        );
      }
      return created;
    });

    final Set<int> personIdsWithSchedules = <int>{
      for (final MedicineSaveInput input in inputs)
        if (!input.isAsNeeded) input.personId,
    };
    for (final int personId in personIdsWithSchedules) {
      await _doseRepo.generateRollingDoses(
        personId: personId,
        startDate: current,
        dayStartMinutes: settings.dayStartMinutes,
        currentTimeZoneId: zoneId,
        skipPastOnFirstDay: true,
      );
    }

    if (reconcile) {
      await _bestEffortReconcile(current);
    }
    return ids;
  }

  Future<int> _writeMedicineAndScheduleInTx(
    MedicineSaveInput input, {
    required UserSetting settings,
    required DateTime current,
    required DateTime startDay,
    required String zoneId,
  }) async {
    final int id;
    if (input.existingMedicineId == null) {
      id = await _medicineRepo.createMedicine(
        MedicinesCompanion.insert(
          personId: input.personId,
          name: input.name.trim(),
          strength: input.strength.trim(),
          genericName: input.genericName.trim(),
          colorHex: input.colorHex,
          shape: input.shape,
          doseAmount: Value<double>(input.doseAmount),
          unit: Value<String>(input.unit),
          isAsNeeded: Value<bool>(input.isAsNeeded),
          minGapHours: Value<int?>(
            input.isAsNeeded && (input.minGapHours ?? 0) > 0
                ? input.minGapHours
                : null,
          ),
          maxDosesPerDay: Value<int?>(
            input.isAsNeeded && (input.maxDosesPerDay ?? 0) > 0
                ? input.maxDosesPerDay
                : null,
          ),
          instructions: Value<String>(input.instructions.trim()),
          stockCount: Value<double>(input.stockCount),
          keepHomeTime: Value<bool>(!input.isAsNeeded && input.keepHomeTime),
          homeTimeZoneId: Value<String?>(
            !input.isAsNeeded && input.keepHomeTime
                ? (settings.homeTimeZoneId ?? zoneId)
                : null,
          ),
          refillThresholdDays: Value<int?>(input.refillThresholdDays),
        ),
      );
    } else {
      id = input.existingMedicineId!;
      final Medicine? currentMed = await _medicineRepo.getMedicine(id);
      final bool stockRaised =
          currentMed != null && input.stockCount > currentMed.stockCount;
      await (_db.update(
        _db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(id))).write(
        MedicinesCompanion(
          name: Value<String>(input.name.trim()),
          strength: Value<String>(input.strength.trim()),
          genericName: Value<String>(input.genericName.trim()),
          colorHex: Value<String>(input.colorHex),
          shape: Value<String>(input.shape),
          doseAmount: Value<double>(input.doseAmount),
          unit: Value<String>(input.unit),
          isAsNeeded: Value<bool>(input.isAsNeeded),
          minGapHours: Value<int?>(
            input.isAsNeeded && (input.minGapHours ?? 0) > 0
                ? input.minGapHours
                : null,
          ),
          maxDosesPerDay: Value<int?>(
            input.isAsNeeded && (input.maxDosesPerDay ?? 0) > 0
                ? input.maxDosesPerDay
                : null,
          ),
          instructions: Value<String>(input.instructions.trim()),
          stockCount: Value<double>(input.stockCount),
          keepHomeTime: Value<bool>(!input.isAsNeeded && input.keepHomeTime),
          homeTimeZoneId: Value<String?>(
            !input.isAsNeeded && input.keepHomeTime
                ? (currentMed?.homeTimeZoneId ??
                      settings.homeTimeZoneId ??
                      zoneId)
                : null,
          ),
          refillThresholdDays: Value<int?>(input.refillThresholdDays),
          lastRefillAlertThreshold: stockRaised
              ? const Value<int?>(null)
              : const Value<int?>.absent(),
          zeroStockAlertSent: input.stockCount > 0
              ? const Value<bool>(false)
              : const Value<bool>.absent(),
          refillSnoozedUntil: stockRaised
              ? const Value<DateTime?>(null)
              : const Value<DateTime?>.absent(),
        ),
      );

      // Spec §3.14: never modify taken/skipped/missed history; clear pending
      // doses from now onwards and pending doses whose time was removed.
      await _clearPendingDosesOnEdit(
        id,
        now: current,
        todayLogicalKey: SlotCalculator.formatDateKey(startDay),
        keptTimesHm: input.isAsNeeded
            ? const <String>{}
            : input.timesHm.toSet(),
      );
      await (_db.delete(
        _db.schedules,
      )..where(($SchedulesTable t) => t.medicineId.equals(id))).go();
    }

    if (!input.isAsNeeded) {
      final List<String> cleanTimes =
          input.timesHm.where((String t) => t.isNotEmpty).toSet().toList()
            ..sort();
      await _db
          .into(_db.schedules)
          .insert(
            SchedulesCompanion.insert(
              personId: input.personId,
              medicineId: id,
              times: jsonEncode(cleanTimes),
              timeZoneId: Value<String>(zoneId),
              ruleType: Value<String>(input.ruleType),
              weekdaysMask: Value<int?>(
                input.ruleType == 'weekdays' ? input.weekdaysMask : null,
              ),
              everyN: Value<int?>(
                input.ruleType == 'everyNDays' ? input.everyN : null,
              ),
              courseDays: Value<int?>(
                input.ruleType == 'courseDays' ? input.courseDays : null,
              ),
              startDate: startDay,
            ),
          );
    }
    return id;
  }

  Future<void> pauseMedicine(
    int medicineId, {
    DateTime? until,
    DateTime? now,
  }) async {
    final DateTime current = now ?? DateTime.now();
    await _db.transaction(() async {
      await _medicineRepo.pauseMedicine(medicineId, until: until);
      await _clearAllPendingDoses(medicineId);
    });
    await _bestEffortReconcile(current);
  }

  Future<void> resumeMedicine(
    int medicineId, {
    DateTime? now,
    String? currentTimeZoneId,
  }) async {
    final DateTime current = now ?? DateTime.now();
    final Medicine? med = await _medicineRepo.getMedicine(medicineId);
    if (med == null) {
      return;
    }
    final UserSetting settings = await _settingsRepo.getSettings();
    final String zoneId =
        currentTimeZoneId ?? settings.lastKnownTimeZoneId ?? _safeLocalZone();
    await _medicineRepo.resumeMedicine(medicineId);
    await _doseRepo.generateRollingDoses(
      personId: med.personId,
      startDate: current,
      dayStartMinutes: settings.dayStartMinutes,
      currentTimeZoneId: zoneId,
      skipPastOnFirstDay: true,
    );
    await _bestEffortReconcile(current);
  }

  Future<void> finishMedicine(int medicineId, {DateTime? now}) async {
    final DateTime current = now ?? DateTime.now();
    await _db.transaction(() async {
      await _medicineRepo.finishMedicine(medicineId);
      await _clearAllPendingDoses(medicineId);
    });
    await _bestEffortReconcile(current);
  }

  Future<void> archiveMedicine(int medicineId, {DateTime? now}) async {
    final DateTime current = now ?? DateTime.now();
    await _db.transaction(() async {
      await _medicineRepo.archiveMedicine(medicineId);
      await _clearAllPendingDoses(medicineId);
    });
    await _bestEffortReconcile(current);
  }

  Future<void> restoreArchivedMedicine(
    int medicineId, {
    DateTime? now,
    String? currentTimeZoneId,
  }) async {
    final DateTime current = now ?? DateTime.now();
    await _medicineRepo.restoreMedicine(medicineId);
    final Medicine? restored = await _medicineRepo.getMedicine(medicineId);
    if (restored != null && restored.status == 'active') {
      final UserSetting settings = await _settingsRepo.getSettings();
      final String zoneId =
          currentTimeZoneId ?? settings.lastKnownTimeZoneId ?? _safeLocalZone();
      await _doseRepo.generateRollingDoses(
        personId: restored.personId,
        startDate: current,
        dayStartMinutes: settings.dayStartMinutes,
        currentTimeZoneId: zoneId,
        skipPastOnFirstDay: true,
      );
    }
    await _bestEffortReconcile(current);
  }

  Future<void> deleteForever(int medicineId, {DateTime? now}) async {
    await _medicineRepo.deleteForever(medicineId);
    await _bestEffortReconcile(now ?? DateTime.now());
  }

  Future<void> recordRefill(
    int medicineId,
    double addedAmount, {
    DateTime? now,
  }) async {
    await _medicineRepo.recordRefill(medicineId, addedAmount);
    await _bestEffortReconcile(now ?? DateTime.now());
  }

  Future<void> snoozeRefillTomorrow(int medicineId, {DateTime? now}) async {
    final DateTime current = now ?? DateTime.now();
    final UserSetting settings = await _settingsRepo.getSettings();
    final DateTime tomorrow = RefillAlertPlanner.tomorrowAlertInstant(
      current,
      settings.refillAlertTime,
    );
    await (_db.update(
      _db.medicines,
    )..where(($MedicinesTable t) => t.id.equals(medicineId))).write(
      MedicinesCompanion(refillSnoozedUntil: Value<DateTime?>(tomorrow)),
    );
    await _bestEffortReconcile(current);
  }

  Future<void> removePerson(int personId, {DateTime? now}) async {
    await _personRepo.removePerson(personId);
    await _bestEffortReconcile(now ?? DateTime.now());
  }

  Future<void> _clearPendingDosesOnEdit(
    int medicineId, {
    required DateTime now,
    required String todayLogicalKey,
    required Set<String> keptTimesHm,
  }) async {
    final List<DoseEvent> pending =
        await (_db.select(_db.doseEvents)..where(
              ($DoseEventsTable t) =>
                  t.medicineId.equals(medicineId) & t.status.equals('pending'),
            ))
            .get();
    for (final DoseEvent d in pending) {
      final String hm =
          '${d.plannedAt.hour.toString().padLeft(2, '0')}:'
          '${d.plannedAt.minute.toString().padLeft(2, '0')}';
      final bool isFuture = d.plannedAt.isAfter(now);
      final bool removedTodayOrFuture =
          d.logicalDate.compareTo(todayLogicalKey) >= 0 &&
          !keptTimesHm.contains(hm);
      if (isFuture || removedTodayOrFuture) {
        await (_db.delete(
          _db.doseEvents,
        )..where(($DoseEventsTable t) => t.id.equals(d.id))).go();
      }
    }
  }

  Future<void> _clearAllPendingDoses(int medicineId) async {
    await (_db.delete(_db.doseEvents)..where(
          ($DoseEventsTable t) =>
              t.medicineId.equals(medicineId) & t.status.equals('pending'),
        ))
        .go();
  }

  Future<DateTime?> _nextPendingDoseForMedicine(
    int medicineId,
    DateTime now,
  ) async {
    final DoseEvent? next =
        await (_db.select(_db.doseEvents)
              ..where(
                ($DoseEventsTable t) =>
                    t.medicineId.equals(medicineId) &
                    t.status.equals('pending') &
                    t.plannedAt.isBiggerThanValue(now),
              )
              ..orderBy(<OrderingTerm Function($DoseEventsTable)>[
                ($DoseEventsTable t) => OrderingTerm.asc(t.plannedAt),
              ])
              ..limit(1))
            .getSingleOrNull();
    return next?.plannedAt;
  }

  static String _safeLocalZone() {
    try {
      return tz.local.name;
    } catch (_) {
      return 'UTC';
    }
  }
}
