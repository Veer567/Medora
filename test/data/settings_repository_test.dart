import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/formatting/time_formatter.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/settings_repository.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('defaults match updated Spec 3.11 & 3.21-3.25', () async {
    final UserSetting s = await repo.getSettings();
    expect(s.lockScreenPrivacy, isTrue);
    expect(s.soundEnabled, isTrue);
    expect(s.graceWindowMinutes, 60);
    expect(s.dayStartMinutes, 240);
    expect(s.defaultMorningTime, '08:00');
    expect(s.defaultAfternoonTime, '13:30');
    expect(s.defaultEveningTime, '20:00');
    expect(s.defaultNightTime, '21:30');
    expect(s.repeatCount, 2);
    expect(s.repeatIntervalMinutes, 10);
    expect(s.reminderSound, 'chime');
    expect(s.vibrateEnabled, isTrue);
    expect(s.refillAlertsEnabled, isTrue);
    expect(s.refillThresholdsDays, '[5,2]');
    expect(s.refillAlertTime, '09:00');
    expect(s.tzChangeMode, 'ask');
    expect(s.themeMode, 'system');
    expect(s.timeFormat, 'system');
    expect(s.appLockEnabled, isFalse);
  });

  test('setters persist and clamp bounds', () async {
    await repo.setLockScreenPrivacy(false);
    await repo.setSoundEnabled(false);
    await repo.setGraceWindowMinutes(90);
    await repo.setDayStartMinutes(999); // clamps to 360 (06:00)
    await repo.setDefaultSlotTime(0, 13 * 60); // clamps Morning to 11:30
    await repo.setThemeMode('dark');
    await repo.setTimeFormat(TimeFormatPreference.h24);
    await repo.setMyPharmacy(name: 'Shree Medical', phone: '+91 9876543210');

    final UserSetting s = await repo.getSettings();
    expect(s.lockScreenPrivacy, isFalse);
    expect(s.soundEnabled, isFalse);
    expect(s.graceWindowMinutes, 90);
    expect(s.dayStartMinutes, 360);
    expect(s.defaultMorningTime, '11:30');
    expect(s.themeMode, 'dark');
    expect(s.timeFormat, '24h');
    expect(s.myPharmacyName, 'Shree Medical');
    expect(s.myPharmacyPhone, '+91 9876543210');
  });
}
