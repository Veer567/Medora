import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((Ref ref) {
  final db = ref.watch(databaseProvider);
  return SettingsRepository(db);
});

/// Reads/writes the single [UserSettings] row. Phase 3 only needs the
/// reminder-related fields (lock-screen privacy, sound, grace window); the full
/// Settings screen arrives in Phase 5.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// The settings row. The row is seeded on database creation, but we fall back
  /// to inserting defaults if it is ever missing.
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

  Future<void> setLockScreenPrivacy(bool value) async {
    final UserSetting s = await getSettings();
    await (_db.update(_db.userSettings)
          ..where(($UserSettingsTable t) => t.id.equals(s.id)))
        .write(UserSettingsCompanion(lockScreenPrivacy: Value<bool>(value)));
  }

  Future<void> setSoundEnabled(bool value) async {
    final UserSetting s = await getSettings();
    await (_db.update(_db.userSettings)
          ..where(($UserSettingsTable t) => t.id.equals(s.id)))
        .write(UserSettingsCompanion(soundEnabled: Value<bool>(value)));
  }

  Future<void> setGraceWindowMinutes(int minutes) async {
    final UserSetting s = await getSettings();
    await (_db.update(_db.userSettings)
          ..where(($UserSettingsTable t) => t.id.equals(s.id)))
        .write(UserSettingsCompanion(graceWindowMinutes: Value<int>(minutes)));
  }
}
