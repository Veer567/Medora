import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/data/security/app_lock_service.dart';
import 'package:medirem/data/security/backup_service.dart';

class _MockAuthGateway implements LocalAuthGateway {
  _MockAuthGateway({this.result = true});
  bool result;

  @override
  Future<bool> canCheckDeviceAuth() async => true;

  @override
  Future<bool> authenticate({required String localizedReason}) async => result;
}

void main() {
  late AppDatabase db;
  late BackupService backup;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    backup = BackupService(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedRichData(AppDatabase targetDb) async {
    final SettingsRepository settings = SettingsRepository(targetDb);
    await settings.setOwnerName('Veer');
    await settings.setGraceWindowMinutes(90);
    await settings.setMyPharmacy(name: 'Shree Medical', phone: '+919820012345');

    final int momId = await PersonRepository(targetDb).addPerson('Mom');
    final int med1 = await targetDb
        .into(targetDb.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: 1,
            name: 'Amlodipine',
            strength: '5 mg',
            genericName: 'Amlodipine besylate',
            colorHex: '#4F7CAC',
            shape: 'capsule',
            stockCount: const Value<double>(25),
          ),
        );
    final int med2 = await targetDb
        .into(targetDb.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: momId,
            name: 'Dolo 650',
            strength: '650 mg',
            genericName: 'Paracetamol',
            colorHex: '#7DB36B',
            shape: 'tablet',
            isAsNeeded: const Value<bool>(true),
            maxDosesPerDay: const Value<int?>(4),
            stockCount: const Value<double>(12),
          ),
        );
    await targetDb
        .into(targetDb.schedules)
        .insert(
          SchedulesCompanion.insert(
            personId: 1,
            medicineId: med1,
            times: '["08:00"]',
            startDate: DateTime(2026, 11, 20),
          ),
        );
    final DateTime dPlanned = DateTime(2026, 11, 23, 8, 0);
    await targetDb
        .into(targetDb.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: 1,
            medicineId: med1,
            plannedAt: dPlanned,
            logicalDate: SlotCalculator.logicalDateKey(dPlanned),
            status: const Value<String>('taken'),
            takenAt: Value<DateTime?>(DateTime(2026, 11, 23, 8, 5)),
          ),
        );
    await targetDb
        .into(targetDb.asNeededLogs)
        .insert(
          AsNeededLogsCompanion.insert(
            personId: momId,
            medicineId: med2,
            loggedAt: DateTime(2026, 11, 23, 14, 0),
            logicalDate: '2026-11-23',
            amount: const Value<double>(1),
          ),
        );
  }

  group('BackupService (Spec §3.15)', () {
    test(
      'round-trips multiple people, medicines, doses, PRN logs, and settings',
      () async {
        await seedRichData(db);
        final DateTime now = DateTime(2026, 11, 24, 10, 0);
        final String encrypted = await backup.createEncryptedBackup(
          'correct horse battery staple',
          now: now,
        );

        expect(encrypted.startsWith(BackupService.headerPrefix), isTrue);
        // Plaintext medicine/person details never leak in the wire payload.
        expect(encrypted.contains('Amlodipine'), isFalse);
        expect(encrypted.contains('Shree Medical'), isFalse);

        // Restore into a second clean DB (initially containing dummy data).
        final AppDatabase db2 = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db2.close);
        await db2
            .into(db2.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'OldDummyMed',
                strength: '1 mg',
                genericName: 'dummy',
                colorHex: '#EDE7D6',
                shape: 'tablet',
              ),
            );

        final BackupService backup2 = BackupService(db2);
        final BackupPreview preview = await backup2.previewRestore(
          encrypted,
          'correct horse battery staple',
        );
        expect(preview.personCount, 2);
        expect(preview.medicineCount, 2);
        expect(preview.doseCount, 1);

        await backup2.applyRestore(preview, now: now);

        final List<Person> restoredPeople = await db2.select(db2.persons).get();
        expect(restoredPeople.map((Person p) => p.name), <String>[
          'Veer',
          'Mom',
        ]);
        final List<Medicine> restoredMeds = await db2
            .select(db2.medicines)
            .get();
        expect(
          restoredMeds.any((Medicine m) => m.name == 'OldDummyMed'),
          isFalse,
        );
        expect(restoredMeds.map((Medicine m) => m.name).toSet(), <String>{
          'Amlodipine',
          'Dolo 650',
        });
        final List<AsNeededLog> prn = await db2.select(db2.asNeededLogs).get();
        expect(prn.length, 1);
        final UserSetting s = await db2.select(db2.userSettings).getSingle();
        expect(s.myPharmacyName, 'Shree Medical');
        expect(s.graceWindowMinutes, 90);
        expect(s.lastBackupDate, now);
      },
    );

    test(
      'wrong passphrase, tampered, truncated, wrong version, and oversized give the same error and leave data untouched',
      () async {
        await seedRichData(db);
        final String valid = await backup.createEncryptedBackup(
          'my secret phrase',
        );

        Future<void> expectSameError(Future<Object?> call) async {
          await expectLater(
            call,
            throwsA(
              isA<BackupException>().having(
                (BackupException e) => e.message,
                'message',
                "That passphrase or backup didn't work.",
              ),
            ),
          );
        }

        // Wrong passphrase
        await expectSameError(backup.previewRestore(valid, 'wrong passphrase'));

        // Tampered ciphertext byte
        final Uint8List bytes = base64Decode(valid.substring(6));
        bytes[bytes.length - 20] ^= 0xFF;
        final String tampered = 'MRBK1.${base64Encode(bytes)}';
        await expectSameError(
          backup.previewRestore(tampered, 'my secret phrase'),
        );

        // Truncated file
        await expectSameError(
          backup.previewRestore(valid.substring(0, 30), 'my secret phrase'),
        );

        // Wrong version
        await expectSameError(
          backup.previewRestore(
            valid.replaceFirst('MRBK1.', 'MRBK2.'),
            'my secret phrase',
          ),
        );

        // Oversized file (> 5 MB)
        final String oversized = 'MRBK1.${'A' * (5 * 1024 * 1024 + 10)}';
        await expectSameError(
          backup.previewRestore(oversized, 'my secret phrase'),
        );

        // Existing data remains completely untouched after failed attempts.
        final List<Medicine> meds = await db.select(db.medicines).get();
        expect(meds.length, 2);
      },
    );
  });

  group('AppLockController (Spec §3.11 & Master Rule 7)', () {
    test(
      'locks on cold start and re-locks only after configured background delay',
      () async {
        final _MockAuthGateway gw = _MockAuthGateway(result: true);
        final AppLockController controller = AppLockController(gateway: gw);

        controller.syncSettings(enabled: true, delaySeconds: 60);
        expect(controller.isLocked, isTrue);

        final bool unlocked = await controller.unlock();
        expect(unlocked, isTrue);
        expect(controller.isLocked, isFalse);

        // Short background (< 60 s) stays unlocked.
        final DateTime t0 = DateTime(2026, 11, 24, 12, 0, 0);
        controller.onBackgrounded(t0);
        controller.onResumed(t0.add(const Duration(seconds: 20)));
        expect(controller.isLocked, isFalse);

        // Longer background (>= 60 s) locks again.
        controller.onBackgrounded(t0);
        controller.onResumed(t0.add(const Duration(seconds: 65)));
        expect(controller.isLocked, isTrue);
      },
    );
  });
}
