import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';

void main() {
  group('Database Migration Setup', () {
    test(
      'Initial schema version is 1 and onCreate seeds owner and user settings',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());

        expect(db.schemaVersion, 6);

        // Verify tables and initial seeds created by onCreate
        final persons = await db.select(db.persons).get();
        expect(persons.length, 1);
        expect(persons.first.name, 'Me');
        expect(persons.first.isOwner, true);
        expect(persons.first.filledUntilDate, isNull);
        expect(persons.first.weekRefillReminderAt, isNull);
        expect(persons.first.followUpSlotMask, 0);

        final settings = await db.select(db.userSettings).get();
        expect(settings.length, 1);
        expect(settings.first.lockScreenPrivacy, true);
        expect(settings.first.appLockEnabled, false);
        expect(settings.first.appLockDelaySeconds, 0);
        expect(settings.first.onboardingCompleted, false);
        expect(settings.first.soundEnabled, true);
        expect(settings.first.reducedMotion, false);
        expect(settings.first.dayStartMinutes, 240);
        expect(settings.first.themeMode, 'system');
        expect(settings.first.timeFormat, 'system');
        expect(settings.first.easyModeEnabled, false);
        expect(settings.first.easyHelperName, isNull);
        expect(settings.first.easyHelperPhone, isNull);
        expect(settings.first.easyNotifyHelperOnMissed, true);
        expect(settings.first.easyAutoReadAloud, false);
        expect(settings.first.scanAskBeforeUpload, true);

        await db.close();
      },
    );

    test(
      'v1 to v2 upgrade adds appLockDelaySeconds and onboardingCompleted',
      () async {
        final rawExecutor = NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
            CREATE TABLE persons (
              id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
              name TEXT NOT NULL,
              avatar TEXT NULL,
              is_owner INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL DEFAULT (strftime('%s','now'))
            );
            CREATE TABLE user_settings (
              id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
              owner_name TEXT NOT NULL DEFAULT 'Veer',
              day_start_minutes INTEGER NOT NULL DEFAULT 240,
              default_morning_time TEXT NOT NULL DEFAULT '08:00',
              default_afternoon_time TEXT NOT NULL DEFAULT '13:30',
              default_evening_time TEXT NOT NULL DEFAULT '20:00',
              default_night_time TEXT NOT NULL DEFAULT '21:30',
              grace_window_minutes INTEGER NOT NULL DEFAULT 60,
              repeat_count INTEGER NOT NULL DEFAULT 2,
              repeat_interval_minutes INTEGER NOT NULL DEFAULT 10,
              reminder_sound TEXT NOT NULL DEFAULT 'chime',
              vibrate_enabled INTEGER NOT NULL DEFAULT 1,
              refill_alerts_enabled INTEGER NOT NULL DEFAULT 1,
              refill_thresholds_days TEXT NOT NULL DEFAULT '[5,2]',
              refill_alert_time TEXT NOT NULL DEFAULT '09:00',
              my_pharmacy_name TEXT NULL,
              my_pharmacy_phone TEXT NULL,
              tz_change_mode TEXT NOT NULL DEFAULT 'ask',
              home_time_zone_id TEXT NULL,
              last_known_time_zone_id TEXT NULL,
              lock_screen_privacy INTEGER NOT NULL DEFAULT 1,
              app_lock_enabled INTEGER NOT NULL DEFAULT 0,
              theme_mode TEXT NOT NULL DEFAULT 'system',
              time_format TEXT NOT NULL DEFAULT 'system',
              simple_mode INTEGER NOT NULL DEFAULT 0,
              sound_enabled INTEGER NOT NULL DEFAULT 1,
              reduced_motion INTEGER NOT NULL DEFAULT 0,
              last_backup_date INTEGER NULL,
              backup_nudge_dismissed_at INTEGER NULL
            );
            INSERT INTO persons (id, name, is_owner) VALUES (1, 'Me', 1);
            INSERT INTO user_settings (id, owner_name) VALUES (1, 'Sam');
            PRAGMA user_version = 1;
          ''');
          },
        );
        final db = AppDatabase.forTesting(rawExecutor);
        final settings = await db.select(db.userSettings).getSingle();
        expect(settings.ownerName, 'Sam');
        expect(settings.appLockDelaySeconds, 0);
        expect(settings.onboardingCompleted, false);
        final upgradedPersons = await db.select(db.persons).get();
        expect(upgradedPersons.single.filledUntilDate, isNull);
        expect(upgradedPersons.single.weekRefillReminderAt, isNull);
        expect(upgradedPersons.single.followUpSlotMask, 0);
        await db.close();
      },
    );
  });
}
