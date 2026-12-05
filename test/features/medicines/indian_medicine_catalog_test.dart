import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/medicines/data/indian_medicine_catalog.dart';
import 'package:medirem/features/medicines/presentation/medicines_screen.dart';
import 'package:medirem/features/medicines/presentation/widgets/add_edit_medicine_sheet.dart';
import 'package:medirem/features/medicines/presentation/widgets/medicine_info_sheet.dart';
import 'package:medirem/features/today/application/today_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('IndianMedicineCatalog (bundled ~150 Indian brands)', () {
    test(
      'bundled JSON loads >= 150 entries and every entry carries non-advice disclaimer',
      () async {
        final IndianMedicineCatalog catalog = IndianMedicineCatalog();
        final List<IndianMedicineEntry> entries = await catalog.loadAll();

        expect(entries.length, greaterThanOrEqualTo(150));
        for (final IndianMedicineEntry entry in entries) {
          expect(entry.brand, isNotEmpty);
          expect(entry.genericName, isNotEmpty);
          expect(entry.ingredients, isNotEmpty);
          expect(entry.summary, isNotEmpty);
          expect(
            entry.notice.toLowerCase(),
            contains('informational, not advice'),
          );
        }
      },
    );

    test(
      'lookupBestMatch resolves exact brands, brands with strength, and generic names',
      () async {
        final IndianMedicineCatalog catalog = IndianMedicineCatalog();

        final IndianMedicineEntry? dolo = await catalog.lookupBestMatch(
          'Dolo 650',
        );
        expect(dolo?.genericName, 'Paracetamol');

        final IndianMedicineEntry? met = await catalog.lookupBestMatch(
          'Metformin 500 mg',
        );
        expect(met?.genericName, contains('Metformin'));

        final IndianMedicineEntry? vitD = await catalog.lookupBestMatch(
          'Uprise-D3 60K',
        );
        expect(vitD?.genericName, 'Cholecalciferol');

        final IndianMedicineEntry? miss = await catalog.lookupBestMatch(
          'CompletelyUnknownBrand999',
        );
        expect(miss, isNull);
      },
    );
  });

  group('MedicineInfoSheet & MedicinesScreen catalog integration', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'MedicineInfoSheet searches offline catalog and renders friendly empty state on miss',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(450, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.runAsync(() => IndianMedicineCatalog().loadAll());
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(body: MedicineInfoSheet()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Medicine info guide'), findsOneWidget);
        expect(find.text('Dolo 650'), findsOneWidget);
        expect(find.text('Informational, not advice'), findsWidgets);

        await tester.enterText(find.byType(TextField), 'Pan-D');
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Pantoprazole + Domperidone'),
          findsOneWidget,
        );

        await tester.enterText(find.byType(TextField), 'NoSuchMedZzz');
        await tester.pumpAndSettle();
        expect(
          find.text('No match in the offline medicine guide'),
          findsOneWidget,
        );

        await tester.tap(find.text('Clear search'));
        await tester.pumpAndSettle();
        expect(find.text('Dolo 650'), findsOneWidget);
      },
    );

    testWidgets(
      'MedicinesScreen expanded card shows catalog summary + Informational, not advice tag',
      (WidgetTester tester) async {
        await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Pan-D',
                strength: '40 mg',
                genericName: 'Pantoprazole + Domperidone',
                colorHex: '#C9C34A',
                shape: 'capsule',
                stockCount: const Value<double>(20),
              ),
            );

        tester.view.physicalSize = const Size(450, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.runAsync(() => IndianMedicineCatalog().loadAll());
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(
                () => DateTime(2026, 11, 23, 13, 30),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const MedicinesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.textContaining('Pan-D', findRichText: true));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Reduces stomach acid and nausea'),
          findsOneWidget,
        );
        expect(find.text('Informational, not advice'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );

    testWidgets(
      'AddEditMedicineSheet resolves Indian brand ingredient to flag active duplicate with doctor/pharmacist wording',
      (WidgetTester tester) async {
        await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Crocin',
                strength: '500 mg',
                genericName: 'Paracetamol',
                colorHex: '#EDE7D6',
                shape: 'tablet',
              ),
            );

        tester.view.physicalSize = const Size(500, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(
                () => DateTime(2026, 11, 23, 13, 30),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Consumer(
                builder: (BuildContext ctx, WidgetRef ref, _) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () =>
                        showAddEditMedicineSheet(ctx, ref, personId: 1),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, 'Dolo 650');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Offline guide · Paracetamol'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Double-check with your doctor or pharmacist'),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  });
}
