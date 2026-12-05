import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../repositories/person_repository.dart';
import '../repositories/slot_calculator.dart';

final backupServiceProvider = Provider<BackupService>((Ref ref) {
  return BackupService(ref.watch(databaseProvider));
});

/// Single non-specific error returned for any failure during restore
/// (Spec §3.15: never reveal whether passphrase, version, or MAC failed).
class BackupException implements Exception {
  const BackupException([
    this.message = "That passphrase or backup didn't work.",
  ]);

  final String message;

  @override
  String toString() => message;
}

class BackupPreview {
  const BackupPreview({
    required this.medicineCount,
    required this.doseCount,
    required this.personCount,
    required this.exportedAt,
    required Object payload,
  }) : _payload = payload;

  final int medicineCount;
  final int doseCount;
  final int personCount;
  final DateTime exportedAt;
  final Object _payload;
}

/// Encrypted passphrase-protected backup and restore (MEDIREM_SPEC.md §3.15).
///
/// Format: `MRBK1.<base64(salt[16] || nonce[12] || cipherText || mac[16])>`
/// KDF: Argon2id (OWASP 19 MiB, 2 iterations, parallelism 1, 256-bit key)
/// Cipher: AES-256-GCM authenticated encryption.
class BackupService {
  BackupService(this._db, {Random? random})
    : _random = random ?? Random.secure();

  static const String headerPrefix = 'MRBK1.';
  static const int formatVersion = 1;
  static const int minPassphraseLength = 8;

  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int macLength = 16;
  static const int maxEncodedBytes = 5 * 1024 * 1024; // 5 MB

  static const int maxPersons = PersonRepository.maxPersons;
  static const int maxMedicines = 500;
  static const int maxSchedules = 1000;
  static const int maxDoses = 20000;
  static const int maxAsNeededLogs = 10000;

  // OWASP Password Storage recommendation minimum memory-hard Argon2id profile.
  static const int kdfMemoryKiB = 19456;
  static const int kdfIterations = 2;
  static const int kdfParallelism = 1;
  static const int kdfHashLength = 32;

  static final Argon2id _kdf = Argon2id(
    parallelism: kdfParallelism,
    memory: kdfMemoryKiB,
    iterations: kdfIterations,
    hashLength: kdfHashLength,
  );

  static final AesGcm _cipher = AesGcm.with256bits();

  final AppDatabase _db;
  final Random _random;

  static String _sanitizeText(
    Object? raw, {
    int maxLen = 120,
    String fallback = '',
  }) {
    if (raw is! String) {
      return fallback;
    }
    final String clean = raw
        .replaceAll(RegExp('[<>&"\'`]'), '')
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ')
        .trim();
    if (clean.isEmpty) {
      return fallback;
    }
    if (clean.length <= maxLen) {
      return clean;
    }
    return clean.substring(0, maxLen).trim();
  }

  Uint8List _randomBytes(int length) {
    final Uint8List out = Uint8List(length);
    for (int i = 0; i < length; i++) {
      out[i] = _random.nextInt(256);
    }
    return out;
  }

  /// Exports and encrypts all user data into an `MRBK1.` backup string.
  /// Never writes plaintext or keys to disk or logs.
  Future<String> createEncryptedBackup(
    String passphrase, {
    DateTime? now,
  }) async {
    if (passphrase.length < minPassphraseLength) {
      throw const BackupException('Use at least 8 characters.');
    }

    final DateTime exportedAt = now ?? DateTime.now();
    final List<Person> people = await _db.select(_db.persons).get();
    final List<Medicine> medicines = await _db.select(_db.medicines).get();
    final List<Schedule> schedules = await _db.select(_db.schedules).get();
    final List<DoseEvent> doses = await _db.select(_db.doseEvents).get();
    final List<AsNeededLog> asNeeded = await _db.select(_db.asNeededLogs).get();
    final UserSetting? settings = await (_db.select(
      _db.userSettings,
    )..limit(1)).getSingleOrNull();

    final Map<String, dynamic> payload = <String, dynamic>{
      'v': formatVersion,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'persons': people
          .map(
            (Person p) => <String, dynamic>{
              'id': p.id,
              'name': p.name,
              'avatar': p.avatar,
              'isOwner': p.isOwner,
              'filledUntilDate': p.filledUntilDate,
              'weekRefillReminderAt': p.weekRefillReminderAt
                  ?.toUtc()
                  .toIso8601String(),
              'followUpSlotMask': p.followUpSlotMask,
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
              'pausedUntil': m.pausedUntil?.toUtc().toIso8601String(),
              'previousStatus': m.previousStatus,
              'keepHomeTime': m.keepHomeTime,
              'homeTimeZoneId': m.homeTimeZoneId,
              'refillThresholdDays': m.refillThresholdDays,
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
              'startDate': s.startDate.toUtc().toIso8601String(),
              'endDate': s.endDate?.toUtc().toIso8601String(),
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
              'plannedAt': d.plannedAt.toUtc().toIso8601String(),
              'logicalDate': d.logicalDate,
              'timeZoneId': d.timeZoneId,
              'amount': d.amount,
              'status': d.status,
              'takenAt': d.takenAt?.toUtc().toIso8601String(),
              'recordedAt': d.recordedAt?.toUtc().toIso8601String(),
              'snoozedUntil': d.snoozedUntil?.toUtc().toIso8601String(),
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
              'loggedAt': a.loggedAt.toUtc().toIso8601String(),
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
              'lockScreenPrivacy': settings.lockScreenPrivacy,
              'themeMode': settings.themeMode,
              'timeFormat': settings.timeFormat,
              'simpleMode': settings.simpleMode,
              'soundEnabled': settings.soundEnabled,
              'reducedMotion': settings.reducedMotion,
            }
          : null,
    };

    final List<int> plaintext = utf8.encode(jsonEncode(payload));
    final Uint8List salt = _randomBytes(saltLength);
    final Uint8List nonce = _randomBytes(nonceLength);

    final SecretKey key = await _kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );

    final SecretBox box = await _cipher.encrypt(
      plaintext,
      secretKey: key,
      nonce: nonce,
    );

    final BytesBuilder out = BytesBuilder(copy: false)
      ..add(salt)
      ..add(box.nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);

    return '$headerPrefix${base64Encode(out.toBytes())}';
  }

  /// Decrypts and validates a backup string without altering any database rows.
  /// Any failure (passphrase, version, truncation, tampering, malformed schema)
  /// throws the exact same [BackupException].
  Future<BackupPreview> previewRestore(
    String rawBackup,
    String passphrase,
  ) async {
    final String trimmed = rawBackup.trim();
    if (passphrase.isEmpty ||
        trimmed.isEmpty ||
        utf8.encode(trimmed).length > maxEncodedBytes ||
        !trimmed.startsWith(headerPrefix)) {
      throw const BackupException();
    }

    late final Uint8List rawBytes;
    try {
      rawBytes = base64Decode(trimmed.substring(headerPrefix.length));
    } catch (_) {
      throw const BackupException();
    }

    if (rawBytes.length <= saltLength + nonceLength + macLength) {
      throw const BackupException();
    }

    final Uint8List salt = rawBytes.sublist(0, saltLength);
    final Uint8List nonce = rawBytes.sublist(
      saltLength,
      saltLength + nonceLength,
    );
    final int macStart = rawBytes.length - macLength;
    final Uint8List cipherText = rawBytes.sublist(
      saltLength + nonceLength,
      macStart,
    );
    final Uint8List macBytes = rawBytes.sublist(macStart);

    late final List<int> clearBytes;
    try {
      final SecretKey key = await _kdf.deriveKey(
        secretKey: SecretKey(utf8.encode(passphrase)),
        nonce: salt,
      );
      clearBytes = await _cipher.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
        secretKey: key,
      );
    } catch (_) {
      throw const BackupException();
    }

    try {
      final dynamic decoded = jsonDecode(utf8.decode(clearBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const BackupException();
      }
      final _ValidatedBackupPayload parsed = _validatePayload(decoded);
      return BackupPreview(
        medicineCount: parsed.medicines.length,
        doseCount: parsed.doseEvents.length,
        personCount: parsed.persons.length,
        exportedAt: parsed.exportedAt,
        payload: parsed,
      );
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException();
    }
  }

  /// Atomically replaces local data with [preview] inside a single database
  /// transaction. Failures leave existing data untouched.
  Future<void> applyRestore(BackupPreview preview, {DateTime? now}) async {
    final _ValidatedBackupPayload data =
        preview._payload as _ValidatedBackupPayload;
    await _db.transaction(() async {
      await _db.delete(_db.asNeededLogs).go();
      await _db.delete(_db.doseEvents).go();
      await _db.delete(_db.schedules).go();
      await _db.delete(_db.medicines).go();
      await _db.delete(_db.persons).go();
      await _db.delete(_db.userSettings).go();

      final Map<int, int> personIdMap = <int, int>{};
      int? ownerNewId;
      for (final _BackupPerson p in data.persons) {
        final int newId = await _db
            .into(_db.persons)
            .insert(
              PersonsCompanion.insert(
                name: p.name,
                avatar: Value<String?>(p.avatar),
                isOwner: Value<bool>(p.isOwner),
                filledUntilDate: Value<String?>(p.filledUntilDate),
                weekRefillReminderAt: Value<DateTime?>(p.weekRefillReminderAt),
                followUpSlotMask: Value<int>(p.followUpSlotMask),
              ),
            );
        personIdMap[p.id] = newId;
        if (p.isOwner) {
          ownerNewId ??= newId;
        }
      }
      ownerNewId ??= personIdMap.values.first;

      final Map<int, int> medIdMap = <int, int>{};
      for (final _BackupMedicine m in data.medicines) {
        final int targetPersonId = personIdMap[m.personId] ?? ownerNewId;
        final int newId = await _db
            .into(_db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: targetPersonId,
                name: m.name,
                strength: m.strength,
                genericName: m.genericName,
                colorHex: m.colorHex,
                shape: m.shape,
                doseAmount: Value<double>(m.doseAmount),
                unit: Value<String>(m.unit),
                isAsNeeded: Value<bool>(m.isAsNeeded),
                minGapHours: Value<int?>(m.minGapHours),
                maxDosesPerDay: Value<int?>(m.maxDosesPerDay),
                instructions: Value<String>(m.instructions),
                stockCount: Value<double>(m.stockCount),
                status: Value<String>(m.status),
                pausedUntil: Value<DateTime?>(m.pausedUntil),
                previousStatus: Value<String?>(m.previousStatus),
                keepHomeTime: Value<bool>(m.keepHomeTime),
                homeTimeZoneId: Value<String?>(m.homeTimeZoneId),
                refillThresholdDays: Value<int?>(m.refillThresholdDays),
              ),
            );
        medIdMap[m.id] = newId;
      }

      final Map<int, int> schedIdMap = <int, int>{};
      for (final _BackupSchedule s in data.schedules) {
        final int? mappedMedId = medIdMap[s.medicineId];
        if (mappedMedId == null) {
          continue;
        }
        final int targetPersonId = personIdMap[s.personId] ?? ownerNewId;
        final int newId = await _db
            .into(_db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: targetPersonId,
                medicineId: mappedMedId,
                times: s.timesJson,
                timeZoneId: Value<String>(s.timeZoneId),
                ruleType: Value<String>(s.ruleType),
                weekdaysMask: Value<int?>(s.weekdaysMask),
                everyN: Value<int?>(s.everyN),
                courseDays: Value<int?>(s.courseDays),
                startDate: s.startDate,
                endDate: Value<DateTime?>(s.endDate),
              ),
            );
        schedIdMap[s.id] = newId;
      }

      for (final _BackupDose d in data.doseEvents) {
        final int? mappedMedId = medIdMap[d.medicineId];
        if (mappedMedId == null) {
          continue;
        }
        final int targetPersonId = personIdMap[d.personId] ?? ownerNewId;
        final int? mappedSchedId = d.scheduleId != null
            ? schedIdMap[d.scheduleId!]
            : null;
        await _db
            .into(_db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: targetPersonId,
                scheduleId: Value<int?>(mappedSchedId),
                medicineId: mappedMedId,
                plannedAt: d.plannedAt,
                logicalDate: d.logicalDate,
                timeZoneId: Value<String>(d.timeZoneId),
                amount: Value<double>(d.amount),
                status: Value<String>(d.status),
                takenAt: Value<DateTime?>(d.takenAt),
                recordedAt: Value<DateTime?>(d.recordedAt),
                snoozedUntil: Value<DateTime?>(d.snoozedUntil),
                isEdited: Value<bool>(d.isEdited),
              ),
            );
      }

      for (final _BackupAsNeeded a in data.asNeededLogs) {
        final int? mappedMedId = medIdMap[a.medicineId];
        if (mappedMedId == null) {
          continue;
        }
        final int targetPersonId = personIdMap[a.personId] ?? ownerNewId;
        await _db
            .into(_db.asNeededLogs)
            .insert(
              AsNeededLogsCompanion.insert(
                personId: targetPersonId,
                medicineId: mappedMedId,
                loggedAt: a.loggedAt,
                logicalDate: a.logicalDate,
                amount: Value<double>(a.amount),
              ),
            );
      }

      await _db
          .into(_db.userSettings)
          .insert(
            data.settingsCompanion(restoredBackupDate: now ?? data.exportedAt),
          );
    });
  }

  static _ValidatedBackupPayload _validatePayload(Map<String, dynamic> map) {
    if (map['v'] != formatVersion) {
      throw const BackupException();
    }
    final DateTime? exportedAt = DateTime.tryParse(
      map['exportedAt']?.toString() ?? '',
    )?.toLocal();
    if (exportedAt == null) {
      throw const BackupException();
    }

    final dynamic rawPersons = map['persons'];
    final dynamic rawMeds = map['medicines'];
    final dynamic rawSchedules = map['schedules'];
    final dynamic rawDoses = map['doseEvents'];
    final dynamic rawAsNeeded = map['asNeededLogs'];

    if (rawPersons is! List ||
        rawMeds is! List ||
        rawSchedules is! List ||
        rawDoses is! List ||
        rawAsNeeded is! List) {
      throw const BackupException();
    }

    if (rawPersons.length > maxPersons ||
        rawMeds.length > maxMedicines ||
        rawSchedules.length > maxSchedules ||
        rawDoses.length > maxDoses ||
        rawAsNeeded.length > maxAsNeededLogs) {
      throw const BackupException();
    }

    final List<_BackupPerson> persons = <_BackupPerson>[];
    final Set<int> seenPersonIds = <int>{};
    bool hasOwner = false;
    for (final dynamic item in rawPersons) {
      if (item is! Map<String, dynamic>) {
        throw const BackupException();
      }
      final int? id = _asInt(item['id']);
      final String name = PersonRepository.sanitizeName(
        item['name']?.toString() ?? '',
      );
      if (id == null || name.isEmpty || !seenPersonIds.add(id)) {
        throw const BackupException();
      }
      final bool isOwner = item['isOwner'] == true;
      if (isOwner) {
        hasOwner = true;
      }
      persons.add(
        _BackupPerson(
          id: id,
          name: name,
          avatar: _sanitizeText(item['avatar'], maxLen: 16),
          isOwner: isOwner,
          filledUntilDate: _isDateKey(item['filledUntilDate'])
              ? item['filledUntilDate'] as String
              : null,
          weekRefillReminderAt: _asDateTime(item['weekRefillReminderAt']),
          followUpSlotMask: (_asInt(item['followUpSlotMask']) ?? 0).clamp(0, 7),
        ),
      );
    }
    if (persons.isEmpty) {
      persons.add(
        const _BackupPerson(id: 1, name: 'Me', avatar: '', isOwner: true),
      );
    } else if (!hasOwner) {
      final _BackupPerson first = persons.first;
      persons[0] = _BackupPerson(
        id: first.id,
        name: first.name,
        avatar: first.avatar,
        isOwner: true,
        filledUntilDate: first.filledUntilDate,
        weekRefillReminderAt: first.weekRefillReminderAt,
        followUpSlotMask: first.followUpSlotMask,
      );
    }

    final List<_BackupMedicine> medicines = <_BackupMedicine>[];
    final Set<int> seenMedIds = <int>{};
    const Set<String> allowedShapes = <String>{'capsule', 'tablet', 'oval'};
    const Set<String> allowedStatuses = <String>{
      'active',
      'paused',
      'finished',
      'archived',
    };
    const Set<String> allowedUnits = <String>{
      'tablet',
      'capsule',
      'ml',
      'drop',
      'puff',
      'injection',
      'patch',
      'sachet',
    };
    final RegExp hexPattern = RegExp(r'^#[0-9A-Fa-f]{6}$');

    for (final dynamic item in rawMeds) {
      if (item is! Map<String, dynamic>) {
        throw const BackupException();
      }
      final int? id = _asInt(item['id']);
      final int? personId = _asInt(item['personId']);
      final String name = _sanitizeText(item['name'], maxLen: 60);
      if (id == null ||
          personId == null ||
          name.isEmpty ||
          !seenMedIds.add(id)) {
        throw const BackupException();
      }
      final String colorHex = item['colorHex']?.toString() ?? '#4F7CAC';
      final String shape = item['shape']?.toString() ?? 'capsule';
      final String unit = item['unit']?.toString() ?? 'tablet';
      final String status = item['status']?.toString() ?? 'active';
      final double doseAmount = (_asDouble(item['doseAmount']) ?? 1.0).clamp(
        0.5,
        20.0,
      );
      final double stockCount = (_asDouble(item['stockCount']) ?? 0.0).clamp(
        0.0,
        10000.0,
      );

      medicines.add(
        _BackupMedicine(
          id: id,
          personId: seenPersonIds.contains(personId)
              ? personId
              : persons.first.id,
          name: name,
          strength: _sanitizeText(item['strength'], maxLen: 32),
          genericName: _sanitizeText(item['genericName'], maxLen: 60),
          colorHex: hexPattern.hasMatch(colorHex) ? colorHex : '#4F7CAC',
          shape: allowedShapes.contains(shape) ? shape : 'capsule',
          doseAmount: doseAmount,
          unit: allowedUnits.contains(unit) ? unit : 'tablet',
          isAsNeeded: item['isAsNeeded'] == true,
          minGapHours: _asInt(item['minGapHours'])?.clamp(0, 72),
          maxDosesPerDay: _asInt(item['maxDosesPerDay'])?.clamp(1, 24),
          instructions: _sanitizeText(item['instructions'], maxLen: 120),
          stockCount: stockCount,
          status: allowedStatuses.contains(status) ? status : 'active',
          pausedUntil: _asDateTime(item['pausedUntil']),
          previousStatus: allowedStatuses.contains(item['previousStatus'])
              ? item['previousStatus'] as String
              : null,
          keepHomeTime: item['keepHomeTime'] == true,
          homeTimeZoneId: _sanitizeText(item['homeTimeZoneId'], maxLen: 64),
          refillThresholdDays: _asInt(
            item['refillThresholdDays'],
          )?.clamp(1, 30),
        ),
      );
    }

    final List<_BackupSchedule> schedules = <_BackupSchedule>[];
    final RegExp hmPattern = RegExp(r'^\d{2}:\d{2}$');
    const Set<String> allowedRules = <String>{
      'daily',
      'weekdays',
      'everyNDays',
      'courseDays',
    };
    for (final dynamic item in rawSchedules) {
      if (item is! Map<String, dynamic>) {
        throw const BackupException();
      }
      final int? id = _asInt(item['id']);
      final int? personId = _asInt(item['personId']);
      final int? medicineId = _asInt(item['medicineId']);
      final DateTime? startDate = _asDateTime(item['startDate']);
      if (id == null ||
          personId == null ||
          medicineId == null ||
          startDate == null) {
        throw const BackupException();
      }
      final dynamic timesDecoded = jsonDecode(
        item['times']?.toString() ?? '[]',
      );
      if (timesDecoded is! List ||
          timesDecoded.isEmpty ||
          !timesDecoded.every(
            (dynamic t) => t is String && hmPattern.hasMatch(t),
          )) {
        throw const BackupException();
      }
      final String ruleType = item['ruleType']?.toString() ?? 'daily';
      schedules.add(
        _BackupSchedule(
          id: id,
          personId: seenPersonIds.contains(personId)
              ? personId
              : persons.first.id,
          medicineId: medicineId,
          timesJson: jsonEncode(timesDecoded),
          timeZoneId: _sanitizeText(
            item['timeZoneId'],
            maxLen: 64,
            fallback: 'UTC',
          ),
          ruleType: allowedRules.contains(ruleType) ? ruleType : 'daily',
          weekdaysMask: _asInt(item['weekdaysMask'])?.clamp(1, 127),
          everyN: _asInt(item['everyN'])?.clamp(2, 30),
          courseDays: _asInt(item['courseDays'])?.clamp(1, 365),
          startDate: startDate,
          endDate: _asDateTime(item['endDate']),
        ),
      );
    }

    final List<_BackupDose> doseEvents = <_BackupDose>[];
    final RegExp logicalDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    const Set<String> allowedDoseStatus = <String>{
      'pending',
      'taken',
      'skipped',
      'missed',
    };
    for (final dynamic item in rawDoses) {
      if (item is! Map<String, dynamic>) {
        throw const BackupException();
      }
      final int? personId = _asInt(item['personId']);
      final int? medicineId = _asInt(item['medicineId']);
      final DateTime? plannedAt = _asDateTime(item['plannedAt']);
      final String logicalDate = item['logicalDate']?.toString() ?? '';
      final String status = item['status']?.toString() ?? 'pending';
      if (personId == null ||
          medicineId == null ||
          plannedAt == null ||
          !logicalDatePattern.hasMatch(logicalDate) ||
          !allowedDoseStatus.contains(status)) {
        throw const BackupException();
      }
      doseEvents.add(
        _BackupDose(
          personId: seenPersonIds.contains(personId)
              ? personId
              : persons.first.id,
          scheduleId: _asInt(item['scheduleId']),
          medicineId: medicineId,
          plannedAt: plannedAt,
          logicalDate: logicalDate,
          timeZoneId: _sanitizeText(
            item['timeZoneId'],
            maxLen: 64,
            fallback: 'UTC',
          ),
          amount: (_asDouble(item['amount']) ?? 1.0).clamp(0.5, 20.0),
          status: status,
          takenAt: _asDateTime(item['takenAt']),
          recordedAt: _asDateTime(item['recordedAt']),
          snoozedUntil: _asDateTime(item['snoozedUntil']),
          isEdited: item['isEdited'] == true,
        ),
      );
    }

    final List<_BackupAsNeeded> asNeededLogs = <_BackupAsNeeded>[];
    for (final dynamic item in rawAsNeeded) {
      if (item is! Map<String, dynamic>) {
        throw const BackupException();
      }
      final int? personId = _asInt(item['personId']);
      final int? medicineId = _asInt(item['medicineId']);
      final DateTime? loggedAt = _asDateTime(item['loggedAt']);
      final String logicalDate = item['logicalDate']?.toString() ?? '';
      if (personId == null ||
          medicineId == null ||
          loggedAt == null ||
          !logicalDatePattern.hasMatch(logicalDate)) {
        throw const BackupException();
      }
      asNeededLogs.add(
        _BackupAsNeeded(
          personId: seenPersonIds.contains(personId)
              ? personId
              : persons.first.id,
          medicineId: medicineId,
          loggedAt: loggedAt,
          logicalDate: logicalDate,
          amount: (_asDouble(item['amount']) ?? 1.0).clamp(0.5, 20.0),
        ),
      );
    }

    final Map<String, dynamic>? rawSettings =
        map['settings'] is Map<String, dynamic>
        ? map['settings'] as Map<String, dynamic>
        : null;

    return _ValidatedBackupPayload(
      exportedAt: exportedAt,
      persons: persons,
      medicines: medicines,
      schedules: schedules,
      doseEvents: doseEvents,
      asNeededLogs: asNeededLogs,
      rawSettings: rawSettings,
    );
  }

  static int? _asInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return null;
  }

  static double? _asDouble(Object? raw) {
    if (raw is num) return raw.toDouble();
    return null;
  }

  static bool _isDateKey(Object? raw) {
    return raw is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw);
  }

  static DateTime? _asDateTime(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}

class _BackupPerson {
  const _BackupPerson({
    required this.id,
    required this.name,
    required this.avatar,
    required this.isOwner,
    this.filledUntilDate,
    this.weekRefillReminderAt,
    this.followUpSlotMask = 0,
  });

  final int id;
  final String name;
  final String avatar;
  final bool isOwner;
  final String? filledUntilDate;
  final DateTime? weekRefillReminderAt;
  final int followUpSlotMask;
}

class _BackupMedicine {
  const _BackupMedicine({
    required this.id,
    required this.personId,
    required this.name,
    required this.strength,
    required this.genericName,
    required this.colorHex,
    required this.shape,
    required this.doseAmount,
    required this.unit,
    required this.isAsNeeded,
    required this.minGapHours,
    required this.maxDosesPerDay,
    required this.instructions,
    required this.stockCount,
    required this.status,
    required this.pausedUntil,
    required this.previousStatus,
    required this.keepHomeTime,
    required this.homeTimeZoneId,
    required this.refillThresholdDays,
  });

  final int id;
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
  final String status;
  final DateTime? pausedUntil;
  final String? previousStatus;
  final bool keepHomeTime;
  final String homeTimeZoneId;
  final int? refillThresholdDays;
}

class _BackupSchedule {
  const _BackupSchedule({
    required this.id,
    required this.personId,
    required this.medicineId,
    required this.timesJson,
    required this.timeZoneId,
    required this.ruleType,
    required this.weekdaysMask,
    required this.everyN,
    required this.courseDays,
    required this.startDate,
    required this.endDate,
  });

  final int id;
  final int personId;
  final int medicineId;
  final String timesJson;
  final String timeZoneId;
  final String ruleType;
  final int? weekdaysMask;
  final int? everyN;
  final int? courseDays;
  final DateTime startDate;
  final DateTime? endDate;
}

class _BackupDose {
  const _BackupDose({
    required this.personId,
    required this.scheduleId,
    required this.medicineId,
    required this.plannedAt,
    required this.logicalDate,
    required this.timeZoneId,
    required this.amount,
    required this.status,
    required this.takenAt,
    required this.recordedAt,
    required this.snoozedUntil,
    required this.isEdited,
  });

  final int personId;
  final int? scheduleId;
  final int medicineId;
  final DateTime plannedAt;
  final String logicalDate;
  final String timeZoneId;
  final double amount;
  final String status;
  final DateTime? takenAt;
  final DateTime? recordedAt;
  final DateTime? snoozedUntil;
  final bool isEdited;
}

class _BackupAsNeeded {
  const _BackupAsNeeded({
    required this.personId,
    required this.medicineId,
    required this.loggedAt,
    required this.logicalDate,
    required this.amount,
  });

  final int personId;
  final int medicineId;
  final DateTime loggedAt;
  final String logicalDate;
  final double amount;
}

class _ValidatedBackupPayload {
  const _ValidatedBackupPayload({
    required this.exportedAt,
    required this.persons,
    required this.medicines,
    required this.schedules,
    required this.doseEvents,
    required this.asNeededLogs,
    required this.rawSettings,
  });

  final DateTime exportedAt;
  final List<_BackupPerson> persons;
  final List<_BackupMedicine> medicines;
  final List<_BackupSchedule> schedules;
  final List<_BackupDose> doseEvents;
  final List<_BackupAsNeeded> asNeededLogs;
  final Map<String, dynamic>? rawSettings;

  UserSettingsCompanion settingsCompanion({
    required DateTime restoredBackupDate,
  }) {
    final Map<String, dynamic> s = rawSettings ?? const <String, dynamic>{};
    final int dayStart = SlotCalculator.clampDayStartMinutes(
      BackupService._asInt(s['dayStartMinutes']) ??
          SlotCalculator.defaultDayStartMinutes,
    );
    final int grace = (BackupService._asInt(s['graceWindowMinutes']) ?? 60)
        .clamp(15, 240);
    final int repeatCount = (BackupService._asInt(s['repeatCount']) ?? 2).clamp(
      0,
      3,
    );
    final int repeatInterval =
        (BackupService._asInt(s['repeatIntervalMinutes']) ?? 10).clamp(5, 30);

    final RegExp hmPattern = RegExp(r'^\d{2}:\d{2}$');
    String hm(String key, String fallback) {
      final Object? v = s[key];
      return (v is String && hmPattern.hasMatch(v)) ? v : fallback;
    }

    const Set<String> sounds = <String>{'chime', 'bell', 'soft'};
    final String sound = sounds.contains(s['reminderSound'])
        ? s['reminderSound'] as String
        : 'chime';

    const Set<String> tzModes = <String>{'ask', 'follow', 'home'};
    final String tzMode = tzModes.contains(s['tzChangeMode'])
        ? s['tzChangeMode'] as String
        : 'ask';

    const Set<String> themes = <String>{'system', 'light', 'dark'};
    final String themeMode = themes.contains(s['themeMode'])
        ? s['themeMode'] as String
        : 'system';

    const Set<String> formats = <String>{'system', '12h', '24h'};
    final String timeFormat = formats.contains(s['timeFormat'])
        ? s['timeFormat'] as String
        : 'system';

    final String ownerName = PersonRepository.sanitizeName(
      s['ownerName']?.toString() ?? persons.first.name,
    );
    final String pharmName = BackupService._sanitizeText(
      s['myPharmacyName'],
      maxLen: 40,
    );
    final String pharmPhone = (s['myPharmacyPhone']?.toString() ?? '')
        .replaceAll(RegExp(r'[^0-9+ ]'), '');

    return UserSettingsCompanion(
      ownerName: Value<String>(ownerName.isEmpty ? 'Me' : ownerName),
      dayStartMinutes: Value<int>(dayStart),
      defaultMorningTime: Value<String>(hm('defaultMorningTime', '08:00')),
      defaultAfternoonTime: Value<String>(hm('defaultAfternoonTime', '13:30')),
      defaultEveningTime: Value<String>(hm('defaultEveningTime', '20:00')),
      defaultNightTime: Value<String>(hm('defaultNightTime', '21:30')),
      graceWindowMinutes: Value<int>(grace),
      repeatCount: Value<int>(repeatCount),
      repeatIntervalMinutes: Value<int>(repeatInterval),
      reminderSound: Value<String>(sound),
      vibrateEnabled: Value<bool>(s['vibrateEnabled'] != false),
      refillAlertsEnabled: Value<bool>(s['refillAlertsEnabled'] != false),
      refillAlertTime: Value<String>(hm('refillAlertTime', '09:00')),
      myPharmacyName: Value<String?>(pharmName.isEmpty ? null : pharmName),
      myPharmacyPhone: Value<String?>(pharmPhone.isEmpty ? null : pharmPhone),
      tzChangeMode: Value<String>(tzMode),
      lockScreenPrivacy: Value<bool>(s['lockScreenPrivacy'] != false),
      appLockEnabled: const Value<bool>(false),
      appLockDelaySeconds: const Value<int>(0),
      onboardingCompleted: const Value<bool>(true),
      themeMode: Value<String>(themeMode),
      timeFormat: Value<String>(timeFormat),
      simpleMode: Value<bool>(s['simpleMode'] == true),
      soundEnabled: Value<bool>(s['soundEnabled'] != false),
      reducedMotion: Value<bool>(s['reducedMotion'] == true),
      lastBackupDate: Value<DateTime?>(restoredBackupDate),
    );
  }
}
