import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/dev/demo_seed.dart';
import 'package:medirem/data/repositories/data_management_repository.dart';
import 'package:medirem/data/security/database_key_manager.dart';

class FakeDatabaseKeyManager extends DatabaseKeyManager {
  const FakeDatabaseKeyManager();

  @override
  Future<String> getOrCreateKey() async => 'test_key';

  @override
  Future<void> deleteKey() async {}
}

void main() {
  group('DemoSeed and DataManagementRepository', () {
    late AppDatabase db;
    late DataManagementRepository repo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = DataManagementRepository(db, const FakeDatabaseKeyManager());
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'DemoSeed populates exactly 4 medicines and 5 doses matching demo',
      () async {
        await DemoSeed.seedDemoData(db);

        final meds = await (db.select(db.medicines)).get();
        expect(meds.length, 4);

        final names = meds.map((m) => m.name).toList();
        expect(
          names,
          containsAll(<String>[
            'Metformin',
            'Vitamin D3',
            'Amlodipine',
            'Atorvastatin',
          ]),
        );

        final doses = await (db.select(db.doseEvents)).get();
        expect(doses.length, 5);

        final takenDoses = doses.where((d) => d.status == 'taken').toList();
        final pendingDoses = doses.where((d) => d.status == 'pending').toList();
        expect(takenDoses.length, 2); // 8:00 Metformin, 8:00 Vitamin D3
        expect(
          pendingDoses.length,
          3,
        ); // 13:30 Amlodipine, 20:00 Atorvastatin, 21:30 Metformin
      },
    );

    test('exportAllDataAsJson produces valid structured JSON', () async {
      await DemoSeed.seedDemoData(db);
      final jsonOutput = await repo.exportAllDataAsJson();

      expect(jsonOutput, contains('"format": "medirem-json-v1"'));
      expect(jsonOutput, contains('"dayStartMinutes": 240'));
      expect(jsonOutput, contains('"logicalDate"'));
      expect(jsonOutput, contains('"name": "Metformin"'));
      expect(jsonOutput, contains('"name": "Amlodipine"'));
    });

    test('deleteAllData wipes all records', () async {
      await DemoSeed.seedDemoData(db);
      var meds = await (db.select(db.medicines)).get();
      expect(meds.length, 4);

      await repo.deleteAllData();

      meds = await (db.select(db.medicines)).get();
      expect(meds.isEmpty, isTrue);

      final doses = await (db.select(db.doseEvents)).get();
      expect(doses.isEmpty, isTrue);
    });
  });
}
