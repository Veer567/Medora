import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/easy_mode/data/helper_pin_service.dart';
import '../database/app_database.dart';
import '../security/database_key_manager.dart';

final dataManagementRepositoryProvider = Provider<DataManagementRepository>((
  Ref ref,
) {
  final db = ref.watch(databaseProvider);
  final keyManager = ref.watch(databaseKeyManagerProvider);
  final pinService = ref.watch(helperPinServiceProvider);
  return DataManagementRepository(db, keyManager, pinService: pinService);
});

/// Handles Master Rule 9:
/// - "export my data" (JSON export; encrypted `.mrbackup` MRBK1 arrives in Phase 5)
/// - "delete all my data" (complete purge of tables, files, and encryption keys)
class DataManagementRepository {
  DataManagementRepository(
    this._db,
    this._keyManager, {
    HelperPinService? pinService,
  }) : _pinService = pinService;

  final AppDatabase _db;
  final DatabaseKeyManager _keyManager;
  final HelperPinService? _pinService;

  /// Exports all database data as structured JSON.
  Future<String> exportAllDataAsJson() async {
    final List<Person> people = await _db.select(_db.persons).get();
    final List<Medicine> medicines = await _db.select(_db.medicines).get();
    final List<Schedule> schedules = await _db.select(_db.schedules).get();
    final List<DoseEvent> doses = await _db.select(_db.doseEvents).get();
    final List<AsNeededLog> asNeeded = await _db.select(_db.asNeededLogs).get();
    final UserSetting? settings = await (_db.select(
      _db.userSettings,
    )..limit(1)).getSingleOrNull();

    final Map<String, dynamic> exportMap = <String, dynamic>{
      'format': 'medirem-json-v1',
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'persons': people
          .map(
            (Person p) => <String, dynamic>{
              'id': p.id,
              'name': p.name,
              'avatar': p.avatar,
              'isOwner': p.isOwner,
              'filledUntilDate': p.filledUntilDate,
              'weekRefillReminderAt': p.weekRefillReminderAt?.toIso8601String(),
              'followUpSlotMask': p.followUpSlotMask,
              'createdAt': p.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'medicines': medicines
          .map(
            (Medicine m) => <String, dynamic>{
              'id': m.id,
              'personId': m.personId,
              'name': m.name,
              'strength': m.strength,
              'genericName': m.genericName,
              'colorHex': m.colorHex,
              'shape': m.shape,
              'doseAmount': m.doseAmount,
              'unit': m.unit,
              'isAsNeeded': m.isAsNeeded,
              'minGapHours': m.minGapHours,
              'maxDosesPerDay': m.maxDosesPerDay,
              'instructions': m.instructions,
              'stockCount': m.stockCount,
              'status': m.status,
              'pausedUntil': m.pausedUntil?.toIso8601String(),
              'previousStatus': m.previousStatus,
              'keepHomeTime': m.keepHomeTime,
              'homeTimeZoneId': m.homeTimeZoneId,
              'refillThresholdDays': m.refillThresholdDays,
              'lastRefillAlertThreshold': m.lastRefillAlertThreshold,
              'zeroStockAlertSent': m.zeroStockAlertSent,
              'refillSnoozedUntil': m.refillSnoozedUntil?.toIso8601String(),
              'createdAt': m.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'schedules': schedules
          .map(
            (Schedule s) => <String, dynamic>{
              'id': s.id,
              'personId': s.personId,
              'medicineId': s.medicineId,
              'times': s.times,
              'timeZoneId': s.timeZoneId,
              'ruleType': s.ruleType,
              'weekdaysMask': s.weekdaysMask,
              'everyN': s.everyN,
              'courseDays': s.courseDays,
              'startDate': s.startDate.toIso8601String(),
              'endDate': s.endDate?.toIso8601String(),
            },
          )
          .toList(),
      'doseEvents': doses
          .map(
            (DoseEvent d) => <String, dynamic>{
              'id': d.id,
              'personId': d.personId,
              'scheduleId': d.scheduleId,
              'medicineId': d.medicineId,
              'plannedAt': d.plannedAt.toIso8601String(),
              'logicalDate': d.logicalDate,
              'timeZoneId': d.timeZoneId,
              'amount': d.amount,
              'status': d.status,
              'takenAt': d.takenAt?.toIso8601String(),
              'recordedAt': d.recordedAt?.toIso8601String(),
              'snoozedUntil': d.snoozedUntil?.toIso8601String(),
              'isEdited': d.isEdited,
            },
          )
          .toList(),
      'asNeededLogs': asNeeded
          .map(
            (AsNeededLog a) => <String, dynamic>{
              'id': a.id,
              'personId': a.personId,
              'medicineId': a.medicineId,
              'loggedAt': a.loggedAt.toIso8601String(),
              'logicalDate': a.logicalDate,
              'amount': a.amount,
            },
          )
          .toList(),
      'settings': settings != null
          ? <String, dynamic>{
              'ownerName': settings.ownerName,
              'dayStartMinutes': settings.dayStartMinutes,
              'defaultMorningTime': settings.defaultMorningTime,
              'defaultAfternoonTime': settings.defaultAfternoonTime,
              'defaultEveningTime': settings.defaultEveningTime,
              'defaultNightTime': settings.defaultNightTime,
              'graceWindowMinutes': settings.graceWindowMinutes,
              'repeatCount': settings.repeatCount,
              'repeatIntervalMinutes': settings.repeatIntervalMinutes,
              'reminderSound': settings.reminderSound,
              'vibrateEnabled': settings.vibrateEnabled,
              'refillAlertsEnabled': settings.refillAlertsEnabled,
              'refillThresholdsDays': settings.refillThresholdsDays,
              'refillAlertTime': settings.refillAlertTime,
              'myPharmacyName': settings.myPharmacyName,
              'myPharmacyPhone': settings.myPharmacyPhone,
              'tzChangeMode': settings.tzChangeMode,
              'homeTimeZoneId': settings.homeTimeZoneId,
              'lastKnownTimeZoneId': settings.lastKnownTimeZoneId,
              'lockScreenPrivacy': settings.lockScreenPrivacy,
              'appLockEnabled': settings.appLockEnabled,
              'appLockDelaySeconds': settings.appLockDelaySeconds,
              'onboardingCompleted': settings.onboardingCompleted,
              'themeMode': settings.themeMode,
              'timeFormat': settings.timeFormat,
              'simpleMode': settings.simpleMode,
              'soundEnabled': settings.soundEnabled,
              'reducedMotion': settings.reducedMotion,
              'easyModeEnabled': settings.easyModeEnabled,
              'easyHelperName': settings.easyHelperName,
              'easyHelperPhone': settings.easyHelperPhone,
              'easyNotifyHelperOnMissed': settings.easyNotifyHelperOnMissed,
              'easyAutoReadAloud': settings.easyAutoReadAloud,
              'scanAskBeforeUpload': settings.scanAskBeforeUpload,
              'lastBackupDate': settings.lastBackupDate?.toIso8601String(),
              'backupNudgeDismissedAt': settings.backupNudgeDismissedAt
                  ?.toIso8601String(),
            }
          : null,
    };

    return const JsonEncoder.withIndent('  ').convert(exportMap);
  }

  /// Completely deletes all data, wipes tables, deletes database file, and
  /// removes the secure encryption key.
  Future<void> deleteAllData({File? dbFile}) async {
    await _db.transaction(() async {
      await _db.delete(_db.asNeededLogs).go();
      await _db.delete(_db.doseEvents).go();
      await _db.delete(_db.schedules).go();
      await _db.delete(_db.medicines).go();
      await _db.delete(_db.persons).go();
      await _db.delete(_db.userSettings).go();
    });

    await _keyManager.deleteKey();
    await _pinService?.clearAll();

    if (dbFile != null && await dbFile.exists()) {
      await dbFile.delete();
    }
  }
}
