import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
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

  test('defaults: lock-screen privacy ON, grace window 60 min', () async {
    final UserSetting s = await repo.getSettings();
    expect(s.lockScreenPrivacy, isTrue);
    expect(s.soundEnabled, isTrue);
    expect(s.graceWindowMinutes, 60);
  });

  test('setLockScreenPrivacy persists', () async {
    await repo.setLockScreenPrivacy(false);
    expect((await repo.getSettings()).lockScreenPrivacy, isFalse);
  });

  test('setSoundEnabled persists', () async {
    await repo.setSoundEnabled(false);
    expect((await repo.getSettings()).soundEnabled, isFalse);
  });

  test('setGraceWindowMinutes persists', () async {
    await repo.setGraceWindowMinutes(90);
    expect((await repo.getSettings()).graceWindowMinutes, 90);
  });
}
