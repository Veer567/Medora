import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../security/database_key_manager.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    Persons,
    Medicines,
    Schedules,
    DoseEvents,
    AsNeededLogs,
    UserSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e])
    : super(e ?? _openDefaultEncryptedConnection());

  /// Named constructor for testing with in-memory or custom executor
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      // Seed default owner ("Me")
      await into(persons).insert(
        PersonsCompanion.insert(name: 'Me', isOwner: const Value<bool>(true)),
      );
      // Seed default settings
      await into(userSettings).insert(const UserSettingsCompanion());
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(userSettings, userSettings.appLockDelaySeconds);
        await m.addColumn(userSettings, userSettings.onboardingCompleted);
      }
      if (from < 3) {
        await m.addColumn(persons, persons.filledUntilDate);
        await m.addColumn(persons, persons.weekRefillReminderAt);
      }
      if (from < 4) {
        await m.addColumn(persons, persons.followUpSlotMask);
      }
      if (from < 5) {
        await m.addColumn(userSettings, userSettings.easyModeEnabled);
        await m.addColumn(userSettings, userSettings.easyHelperName);
        await m.addColumn(userSettings, userSettings.easyHelperPhone);
        await m.addColumn(userSettings, userSettings.easyNotifyHelperOnMissed);
        await m.addColumn(userSettings, userSettings.easyAutoReadAloud);
      }
      if (from < 6) {
        await m.addColumn(userSettings, userSettings.scanAskBeforeUpload);
      }
    },
  );

  static QueryExecutor _openDefaultEncryptedConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'medirem_encrypted.db'));

      const keyManager = DatabaseKeyManager();
      final String key = await keyManager.getOrCreateKey();

      return NativeDatabase.createInBackground(
        file,
        setup: (rawDb) {
          rawDb.execute("PRAGMA key = '$key';");
        },
      );
    });
  }

  /// Opens an encrypted connection to a specific file with a provided key.
  static QueryExecutor openEncryptedFile(File file, String key) {
    return NativeDatabase(
      file,
      setup: (rawDb) {
        rawDb.execute("PRAGMA key = '$key';");
      },
    );
  }
}

/// Riverpod provider for the app database singleton.
final databaseProvider = Provider<AppDatabase>((Ref ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});
