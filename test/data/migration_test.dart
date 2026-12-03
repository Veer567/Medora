import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';

void main() {
  group('Database Migration Setup', () {
    test(
      'Initial schema version is 1 and onCreate seeds owner and user settings',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());

        expect(db.schemaVersion, 1);

        // Verify tables and initial seeds created by onCreate
        final persons = await db.select(db.persons).get();
        expect(persons.length, 1);
        expect(persons.first.name, 'Me');
        expect(persons.first.isOwner, true);

        final settings = await db.select(db.userSettings).get();
        expect(settings.length, 1);
        expect(settings.first.lockScreenPrivacy, true);
        expect(settings.first.soundEnabled, true);
        expect(settings.first.reducedMotion, false);
        expect(settings.first.dayStartMinutes, 240);
        expect(settings.first.themeMode, 'system');
        expect(settings.first.timeFormat, 'system');

        await db.close();
      },
    );
  });
}
