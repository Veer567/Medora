import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../security/database_key_manager.dart';

final dataManagementRepositoryProvider = Provider<DataManagementRepository>((
  Ref ref,
) {
  final db = ref.watch(databaseProvider);
  final keyManager = ref.watch(databaseKeyManagerProvider);
  return DataManagementRepository(db, keyManager);
});

/// Handles Master Rule 9 & Spec 3.15:
/// - "export my data" (JSON format MRBK1)
/// - "delete all my data" (complete purge of tables, files, and encryption keys)
class DataManagementRepository {
  DataManagementRepository(this._db, this._keyManager);

  final AppDatabase _db;
  final DatabaseKeyManager _keyManager;

  /// Exports all database data as structured JSON.
  Future<String> exportAllDataAsJson() async {
    final people = await _db.select(_db.persons).get();
    final medicines = await _db.select(_db.medicines).get();
    final schedules = await _db.select(_db.schedules).get();
    final doses = await _db.select(_db.doseEvents).get();
    final asNeeded = await _db.select(_db.asNeededLogs).get();
    final settings = await _db.select(_db.userSettings).getSingleOrNull();

    final Map<String, dynamic> exportMap = <String, dynamic>{
      'version': 'MRBK1',
      'exportedAt': DateTime.now().toIso8601String(),
      'persons': people
          .map(
            (p) => <String, dynamic>{
              'id': p.id,
              'name': p.name,
              'avatar': p.avatar,
              'isOwner': p.isOwner,
              'createdAt': p.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'medicines': medicines
          .map(
            (m) => <String, dynamic>{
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
              'instructions': m.instructions,
              'stockCount': m.stockCount,
              'status': m.status,
              'pausedUntil': m.pausedUntil?.toIso8601String(),
              'previousStatus': m.previousStatus,
              'createdAt': m.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'schedules': schedules
          .map(
            (s) => <String, dynamic>{
              'id': s.id,
              'medicineId': s.medicineId,
              'times': s.times,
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
            (d) => <String, dynamic>{
              'id': d.id,
              'personId': d.personId,
              'scheduleId': d.scheduleId,
              'medicineId': d.medicineId,
              'plannedAt': d.plannedAt.toIso8601String(),
              'amount': d.amount,
              'status': d.status,
              'takenAt': d.takenAt?.toIso8601String(),
              'recordedAt': d.recordedAt?.toIso8601String(),
              'snoozedUntil': d.snoozedUntil?.toIso8601String(),
            },
          )
          .toList(),
      'asNeededLogs': asNeeded
          .map(
            (a) => <String, dynamic>{
              'id': a.id,
              'personId': a.personId,
              'medicineId': a.medicineId,
              'loggedAt': a.loggedAt.toIso8601String(),
              'amount': a.amount,
            },
          )
          .toList(),
      'settings': settings != null
          ? <String, dynamic>{
              'ownerName': settings.ownerName,
              'morningSlotStart': settings.morningSlotStart,
              'afternoonSlotStart': settings.afternoonSlotStart,
              'eveningSlotStart': settings.eveningSlotStart,
              'nightSlotStart': settings.nightSlotStart,
              'soundEnabled': settings.soundEnabled,
              'lockScreenPrivacy': settings.lockScreenPrivacy,
              'reducedMotion': settings.reducedMotion,
              'graceWindowMinutes': settings.graceWindowMinutes,
              'lastBackupDate': settings.lastBackupDate?.toIso8601String(),
            }
          : null,
    };

    return const JsonEncoder.withIndent('  ').convert(exportMap);
  }

  /// Completely deletes all data, wipes tables, deletes database file, and removes the secure encryption key.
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

    if (dbFile != null && await dbFile.exists()) {
      await dbFile.delete();
    }
  }
}
