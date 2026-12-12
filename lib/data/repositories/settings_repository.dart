import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatting/time_formatter.dart';
import '../database/app_database.dart';
import 'person_repository.dart';
import 'slot_calculator.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((Ref ref) {
  final db = ref.watch(databaseProvider);
  return SettingsRepository(db);
});

/// Reads/writes the single [UserSettings] row (MEDIREM_SPEC.md §3.11, §3.15,
/// §3.21–§3.25).
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// The settings row. Seeded on database creation, with fallback insert if missing.
  Future<UserSetting> getSettings() async {
    final UserSetting? row = await (_db.select(
      _db.userSettings,
    )..limit(1)).getSingleOrNull();
    if (row != null) {
      return row;
    }
    final int id = await _db
        .into(_db.userSettings)
        .insert(const UserSettingsCompanion());
    return (_db.select(
      _db.userSettings,
    )..where(($UserSettingsTable t) => t.id.equals(id))).getSingle();
  }

  Stream<UserSetting?> watchSettings() {
    return (_db.select(_db.userSettings)..limit(1)).watchSingleOrNull();
  }

  Future<void> _write(UserSettingsCompanion companion) async {
    final UserSetting s = await getSettings();
    await (_db.update(
      _db.userSettings,
    )..where(($UserSettingsTable t) => t.id.equals(s.id))).write(companion);
  }

  Future<void> setOwnerName(String rawName) async {
    final String clean = PersonRepository.sanitizeName(rawName);
    if (clean.isEmpty) {
      return;
    }
    await _db.transaction(() async {
      await _write(UserSettingsCompanion(ownerName: Value<String>(clean)));
      final Person? owner = await (_db.select(
        _db.persons,
      )..where(($PersonsTable t) => t.isOwner.equals(true))).getSingleOrNull();
      if (owner != null) {
        await (_db.update(_db.persons)
              ..where(($PersonsTable t) => t.id.equals(owner.id)))
            .write(PersonsCompanion(name: Value<String>(clean)));
      }
    });
  }

  Future<void> setDayStartMinutes(int minutes) async {
    final int clamped = SlotCalculator.clampDayStartMinutes(minutes);
    await _write(UserSettingsCompanion(dayStartMinutes: Value<int>(clamped)));
  }

  /// Updates a slot's quick-start default time (`0..3`), clamped within that
  /// slot's boundaries per Spec 8 item 14.
  Future<void> setDefaultSlotTime(
    int slotIndex,
    int minutesFromMidnight,
  ) async {
    final UserSetting s = await getSettings();
    final String clamped = SlotCalculator.clampSlotDefaultHm(
      slotIndex,
      minutesFromMidnight,
      dayStartMinutes: s.dayStartMinutes,
    );
    switch (slotIndex) {
      case 0:
        await _write(
          UserSettingsCompanion(defaultMorningTime: Value<String>(clamped)),
        );
        break;
      case 1:
        await _write(
          UserSettingsCompanion(defaultAfternoonTime: Value<String>(clamped)),
        );
        break;
      case 2:
        await _write(
          UserSettingsCompanion(defaultEveningTime: Value<String>(clamped)),
        );
        break;
      case 3:
        await _write(
          UserSettingsCompanion(defaultNightTime: Value<String>(clamped)),
        );
        break;
    }
  }

  Future<void> setGraceWindowMinutes(int minutes) {
    final int clamped = minutes.clamp(15, 240);
    return _write(
      UserSettingsCompanion(graceWindowMinutes: Value<int>(clamped)),
    );
  }

  Future<void> setRepeatConfig({int? repeatCount, int? intervalMinutes}) {
    return _write(
      UserSettingsCompanion(
        repeatCount: repeatCount != null
            ? Value<int>(repeatCount.clamp(0, 3))
            : const Value<int>.absent(),
        repeatIntervalMinutes: intervalMinutes != null
            ? Value<int>(intervalMinutes.clamp(5, 30))
            : const Value<int>.absent(),
      ),
    );
  }

  Future<void> setReminderSound(String sound) {
    const Set<String> allowed = <String>{'chime', 'bell', 'soft'};
    final String normalized = allowed.contains(sound) ? sound : 'chime';
    return _write(
      UserSettingsCompanion(reminderSound: Value<String>(normalized)),
    );
  }

  Future<void> setVibrateEnabled(bool value) {
    return _write(UserSettingsCompanion(vibrateEnabled: Value<bool>(value)));
  }

  Future<void> setRefillAlertsConfig({
    bool? enabled,
    List<int>? thresholdsDays,
    String? alertTimeHm,
  }) {
    Value<String> thresholdsVal = const Value<String>.absent();
    if (thresholdsDays != null && thresholdsDays.isNotEmpty) {
      final List<int> sorted =
          thresholdsDays.where((int d) => d >= 1 && d <= 30).toSet().toList()
            ..sort((int a, int b) => b.compareTo(a));
      if (sorted.isNotEmpty) {
        thresholdsVal = Value<String>(jsonEncode(sorted));
      }
    }
    return _write(
      UserSettingsCompanion(
        refillAlertsEnabled: enabled != null
            ? Value<bool>(enabled)
            : const Value<bool>.absent(),
        refillThresholdsDays: thresholdsVal,
        refillAlertTime: alertTimeHm != null
            ? Value<String>(alertTimeHm)
            : const Value<String>.absent(),
      ),
    );
  }

  Future<void> setMyPharmacy({String? name, String? phone}) {
    return _write(
      UserSettingsCompanion(
        myPharmacyName: Value<String?>(name),
        myPharmacyPhone: Value<String?>(phone),
      ),
    );
  }

  Future<void> setTzChangeMode(String mode) {
    const Set<String> allowed = <String>{'ask', 'follow', 'home'};
    final String normalized = allowed.contains(mode) ? mode : 'ask';
    return _write(
      UserSettingsCompanion(tzChangeMode: Value<String>(normalized)),
    );
  }

  Future<void> setTimeZones({String? homeZoneId, String? lastKnownZoneId}) {
    return _write(
      UserSettingsCompanion(
        homeTimeZoneId: homeZoneId != null
            ? Value<String?>(homeZoneId)
            : const Value<String?>.absent(),
        lastKnownTimeZoneId: lastKnownZoneId != null
            ? Value<String?>(lastKnownZoneId)
            : const Value<String?>.absent(),
      ),
    );
  }

  Future<void> setLockScreenPrivacy(bool value) {
    return _write(UserSettingsCompanion(lockScreenPrivacy: Value<bool>(value)));
  }

  Future<void> setAppLockEnabled(bool value) {
    return _write(UserSettingsCompanion(appLockEnabled: Value<bool>(value)));
  }

  Future<void> setAppLockDelaySeconds(int seconds) {
    final int normalized = seconds.clamp(0, 3600);
    return _write(
      UserSettingsCompanion(appLockDelaySeconds: Value<int>(normalized)),
    );
  }

  Future<void> setScanAskBeforeUpload(bool value) {
    return _write(
      UserSettingsCompanion(scanAskBeforeUpload: Value<bool>(value)),
    );
  }

  Future<void> setOnboardingCompleted(bool value) {
    return _write(
      UserSettingsCompanion(onboardingCompleted: Value<bool>(value)),
    );
  }

  Future<void> setThemeMode(String mode) {
    const Set<String> allowed = <String>{'system', 'light', 'dark'};
    final String normalized = allowed.contains(mode) ? mode : 'system';
    return _write(UserSettingsCompanion(themeMode: Value<String>(normalized)));
  }

  Future<void> setTimeFormat(TimeFormatPreference preference) {
    return _write(
      UserSettingsCompanion(timeFormat: Value<String>(preference.storageValue)),
    );
  }

  Future<void> setSimpleMode(bool value) {
    return _write(UserSettingsCompanion(simpleMode: Value<bool>(value)));
  }

  Future<void> setSoundEnabled(bool value) {
    return _write(UserSettingsCompanion(soundEnabled: Value<bool>(value)));
  }

  Future<void> setReducedMotion(bool value) {
    return _write(UserSettingsCompanion(reducedMotion: Value<bool>(value)));
  }

  /// Sanitizes helper phone input while keeping '+' and spaces cleanly.
  static String sanitizeHelperPhone(String rawPhone) {
    final String cleaned = rawPhone
        .replaceAll(RegExp(r'[^0-9+ ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length <= 20) return cleaned;
    return cleaned.substring(0, 20).trim();
  }

  /// Updates Easy mode settings (Spec §3.27).
  /// When enabling Easy mode, applies stronger reminder defaults
  /// (repeat 3 times every 10 minutes, vibration on).
  Future<void> setEasyModeConfig({
    bool? enabled,
    String? helperName,
    String? helperPhone,
    bool? notifyHelperOnMissed,
    bool? autoReadAloud,
  }) async {
    final String? cleanName = helperName != null
        ? PersonRepository.sanitizeName(helperName)
        : null;
    final String? cleanPhone = helperPhone != null
        ? sanitizeHelperPhone(helperPhone)
        : null;
    await _write(
      UserSettingsCompanion(
        easyModeEnabled: enabled != null
            ? Value<bool>(enabled)
            : const Value<bool>.absent(),
        easyHelperName: cleanName != null
            ? Value<String?>(cleanName.isEmpty ? null : cleanName)
            : const Value<String?>.absent(),
        easyHelperPhone: cleanPhone != null
            ? Value<String?>(cleanPhone.isEmpty ? null : cleanPhone)
            : const Value<String?>.absent(),
        easyNotifyHelperOnMissed: notifyHelperOnMissed != null
            ? Value<bool>(notifyHelperOnMissed)
            : const Value<bool>.absent(),
        easyAutoReadAloud: autoReadAloud != null
            ? Value<bool>(autoReadAloud)
            : const Value<bool>.absent(),
        repeatCount: enabled == true
            ? const Value<int>(3)
            : const Value<int>.absent(),
        repeatIntervalMinutes: enabled == true
            ? const Value<int>(10)
            : const Value<int>.absent(),
        vibrateEnabled: enabled == true
            ? const Value<bool>(true)
            : const Value<bool>.absent(),
      ),
    );
  }

  Future<void> setLastBackupDate(DateTime? date) {
    return _write(
      UserSettingsCompanion(lastBackupDate: Value<DateTime?>(date)),
    );
  }

  Future<void> setBackupNudgeDismissedAt(DateTime? date) {
    return _write(
      UserSettingsCompanion(backupNudgeDismissedAt: Value<DateTime?>(date)),
    );
  }

  /// Parses `UserSetting.refillThresholdsDays` JSON into sorted descending list.
  static List<int> parseRefillThresholds(String rawJson) {
    try {
      final dynamic decoded = jsonDecode(rawJson);
      if (decoded is List) {
        final List<int> values =
            decoded
                .map((dynamic e) => int.tryParse(e.toString()))
                .whereType<int>()
                .where((int d) => d >= 1 && d <= 30)
                .toSet()
                .toList()
              ..sort((int a, int b) => b.compareTo(a));
        if (values.isNotEmpty) {
          return values;
        }
      }
    } catch (_) {}
    return <int>[5, 2];
  }
}
