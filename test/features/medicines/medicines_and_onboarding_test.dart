import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/core/widgets/pill_view.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/features/medicines/presentation/medicines_screen.dart';
import 'package:medirem/features/medicines/presentation/widgets/add_edit_medicine_sheet.dart';
import 'package:medirem/features/onboarding/presentation/onboarding_screen.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/today/presentation/today_screen.dart';

final DateTime _now = DateTime(2026, 11, 23, 13, 30);

Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('MedicinesScreen & Refill sheet (Spec §3.3, §3.14, §3.23)', () {
    testWidgets(
      'shows mini pills capped at 14 +N, Low/Ran out/Finished tags, and Refill increments stock',
      (WidgetTester tester) async {
        await SettingsRepository(
          db,
        ).setMyPharmacy(name: 'Shree Medical', phone: '+919820012345');
        final int m1 = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Metformin',
                strength: '500 mg',
                genericName: 'Metformin',
                colorHex: '#EDE7D6',
                shape: 'oval',
                stockCount: const Value<double>(20),
              ),
            );
        await db
            .into(db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: 1,
                medicineId: m1,
                times: '["08:00"]',
                startDate: DateTime(2026, 11, 1),
              ),
            );
        final int mLow = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Amlodipine',
                strength: '5 mg',
                genericName: 'Amlodipine',
                colorHex: '#4F7CAC',
                shape: 'capsule',
                stockCount: const Value<double>(3),
              ),
            );
        await db
            .into(db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: 1,
                medicineId: mLow,
                times: '["13:30"]',
                startDate: DateTime(2026, 11, 1),
              ),
            );
        await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Azithromycin',
                strength: '500 mg',
                genericName: 'Azithromycin',
                colorHex: '#B493D9',
                shape: 'tablet',
                status: const Value<String>('finished'),
                stockCount: const Value<double>(0),
              ),
            );

        tester.view.physicalSize = const Size(500, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(() => _now),
              reducedMotionProvider.overrideWithValue(true),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const MedicinesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('2 active. Tap one to read it in plain words.'),
          findsOneWidget,
        );
        expect(find.text('+6'), findsOneWidget); // 20 - 14
        expect(find.text('Low'), findsOneWidget);
        expect(find.text('Finished'), findsNWidgets(2)); // section header + tag
        expect(find.byType(PillView), findsWidgets);

        // Expand Amlodipine -> tap Refill -> inspect My pharmacy + Sample Results + I refilled
        await tester.tap(find.textContaining('Amlodipine', findRichText: true));
        await tester.pumpAndSettle();
        expect(find.text('Refill'), findsOneWidget);

        await tester.tap(find.text('Refill'));
        await tester.pumpAndSettle();

        expect(find.text('Refill Amlodipine'), findsOneWidget);
        expect(find.text('Shree Medical'), findsOneWidget);
        expect(
          find.text('NEARBY · SAMPLE RESULTS (LIVE IN PHASE 8)'),
          findsOneWidget,
        );

        await tester.tap(find.text('I refilled'));
        await tester.pumpAndSettle();

        final Medicine refreshed = await (db.select(
          db.medicines,
        )..where(($MedicinesTable t) => t.id.equals(mLow))).getSingle();
        expect(refreshed.stockCount, 33.0);

        await _disposeTree(tester);
      },
    );

    testWidgets(
      'Add/Edit sheet validates empty name and warns on duplicate active medicine',
      (WidgetTester tester) async {
        await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Dolo 650',
                strength: '650 mg',
                genericName: 'Paracetamol',
                colorHex: '#7DB36B',
                shape: 'tablet',
              ),
            );

        tester.view.physicalSize = const Size(500, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(() => _now),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: Consumer(
                  builder: (BuildContext ctx, WidgetRef ref, _) =>
                      ElevatedButton(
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

        // Empty name validation
        await tester.ensureVisible(find.text('Add to my tray'));
        await tester.tap(find.text('Add to my tray'));
        await tester.pumpAndSettle();
        expect(find.text('Enter a medicine name.'), findsOneWidget);

        // Type existing active name -> duplicate warning appears
        await tester.enterText(find.byType(TextField).first, 'Dolo 650');
        await tester.pumpAndSettle();
        expect(
          find.textContaining('You already have an active "Dolo 650"'),
          findsOneWidget,
        );

        await _disposeTree(tester);
      },
    );
  });

  group('OnboardingScreen (Spec §3.9)', () {
    testWidgets('walks 3 steps and persists owner name & selected medicines', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => _now),
            reducedMotionProvider.overrideWithValue(true),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const OnboardingScreen(
              isReplay: true,
              requestSystemPermissions: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Asha');
      await tester.tap(find.text("Let's fill yours"));
      await tester.pumpAndSettle();

      expect(find.text("What's in your box?"), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('When should I remind you?'), findsOneWidget);
      expect(find.text('One thing to allow'), findsOneWidget);

      await tester.tap(find.text('Open my tray'));
      await tester.pumpAndSettle();

      final UserSetting s = await db.select(db.userSettings).getSingle();
      expect(s.onboardingCompleted, isTrue);
      expect(s.ownerName, 'Asha');
      final List<Medicine> saved = await db.select(db.medicines).get();
      expect(saved.length, 2); // Pre-selected Metformin & Amlodipine

      await _disposeTree(tester);
    });
  });

  group(
    'Today Phase 5 integration (People, Backup Nudge, Low Stock, PRN Limit)',
    () {
      testWidgets(
        'person switching scopes Today and PRN daily limit shows neutral confirmation',
        (WidgetTester tester) async {
          final int momId = await PersonRepository(db).addPerson('Mom');
          await db
              .into(db.medicines)
              .insert(
                MedicinesCompanion.insert(
                  personId: 1,
                  name: 'Dolo 650',
                  strength: '650 mg',
                  genericName: 'Paracetamol',
                  colorHex: '#7DB36B',
                  shape: 'tablet',
                  isAsNeeded: const Value<bool>(true),
                  maxDosesPerDay: const Value<int?>(1),
                  stockCount: const Value<double>(10),
                ),
              );
          await db
              .into(db.medicines)
              .insert(
                MedicinesCompanion.insert(
                  personId: momId,
                  name: 'Telmisartan',
                  strength: '40 mg',
                  genericName: 'Telmisartan',
                  colorHex: '#E8A33D',
                  shape: 'tablet',
                  stockCount: const Value<double>(2),
                ),
              );

          tester.view.physicalSize = const Size(500, 1400);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                databaseProvider.overrideWithValue(db),
                clockProvider.overrideWithValue(() => _now),
                reducedMotionProvider.overrideWithValue(true),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const TodayScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Owner has Dolo 650 PRN (0 of 1 today).
          expect(find.text('As needed'), findsOneWidget);
          expect(
            find.textContaining('Dolo 650', findRichText: true),
            findsOneWidget,
          );
          await tester.tap(find.text('Log a dose'));
          await tester.pumpAndSettle();
          expect(find.textContaining('1 of 1 today'), findsWidgets);

          // Tapping again when limit reached opens neutral confirmation sheet.
          await tester.tap(find.text('Log a dose'));
          await tester.pumpAndSettle();
          expect(find.text('Daily limit reached'), findsOneWidget);
          await tester.tap(find.text('Log it'));
          await tester.pumpAndSettle();
          expect(find.textContaining('2 of 1 today'), findsWidgets);

          // Switching person to Mom changes tray title & shows Mom's low-stock card.
          await tester.tap(find.text('Mom'));
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pumpAndSettle();
          expect(find.text("Mom's tray"), findsOneWidget);
          expect(find.text('Telmisartan is running low'), findsOneWidget);

          await _disposeTree(tester);
        },
      );
    },
  );
}
