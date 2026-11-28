import 'dart:io';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('Database Encryption Acceptance Gate', () {
    late Directory tempDir;
    late File dbFile;
    const String correctKey =
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
    const String wrongKey =
        'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff';

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('medirem_enc_test_');
      dbFile = File('${tempDir.path}/test_encrypted.db');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      }
    });

    test(
      'Encrypted database file cannot be read without key or as plain SQLite',
      () async {
        // 1. Create and write to encrypted database using correct key
        final encryptedDb = AppDatabase.forTesting(
          AppDatabase.openEncryptedFile(dbFile, correctKey),
        );

        await encryptedDb
            .into(encryptedDb.persons)
            .insert(
              PersonsCompanion.insert(
                name: 'Secret Patient',
                isOwner: const Value<bool>(true),
              ),
            );

        final personsBeforeClose = await encryptedDb
            .select(encryptedDb.persons)
            .get();
        expect(
          personsBeforeClose.length,
          2,
        ); // 'Me' seeded by onCreate + 'Secret Patient'
        expect(
          personsBeforeClose.map((p) => p.name),
          contains('Secret Patient'),
        );

        await encryptedDb.close();

        // 2. Attempt to open the raw file directly using plain SQLite (no PRAGMA key)
        final rawSqliteDb = sqlite3.open(dbFile.path);
        expect(
          () => rawSqliteDb.select('SELECT * FROM persons;'),
          throwsA(isA<SqliteException>()),
          reason:
              'Reading encrypted database without PRAGMA key must fail as unreadable/non-database file',
        );
        rawSqliteDb.close();

        // 3. Attempt to open with WRONG key
        final wrongKeyDb = AppDatabase.forTesting(
          AppDatabase.openEncryptedFile(dbFile, wrongKey),
        );
        expect(
          () async => await wrongKeyDb.select(wrongKeyDb.persons).get(),
          throwsA(isA<SqliteException>()),
          reason: 'Reading encrypted database with wrong key must fail',
        );
        await wrongKeyDb.close();

        // 4. Re-open with CORRECT key: successfully decrypts and reads data
        final reopenedDb = AppDatabase.forTesting(
          AppDatabase.openEncryptedFile(dbFile, correctKey),
        );
        final personsAfterReopen = await reopenedDb
            .select(reopenedDb.persons)
            .get();
        expect(personsAfterReopen.length, 2);
        expect(
          personsAfterReopen.map((p) => p.name),
          contains('Secret Patient'),
        );
        await reopenedDb.close();
      },
    );
  });
}
