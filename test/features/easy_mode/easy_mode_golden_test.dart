import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/features/easy_mode/presentation/easy_help_screen.dart';
import 'package:medirem/features/easy_mode/presentation/easy_home_screen.dart';
import 'package:medirem/features/easy_mode/presentation/easy_reminder_screen.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/l10n/app_localizations.dart';

Future<void> _seedEasyDemoData(AppDatabase db, DateTime now) async {
  await SettingsRepository(db).setEasyModeConfig(
    enabled: true,
    helperName: 'Priya',
    helperPhone: '+919876543210',
  );

  final DateTime morning = DateTime(now.year, now.month, now.day, 8, 0);
  final DateTime evening = DateTime(now.year, now.month, now.day, 20, 0);

  final int m1 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Metformin',
          strength: '500 mg',
          genericName: 'metformin',
          colorHex: '#7DB36B',
          shape: 'tablet',
          instructions: const Value<String>('After food'),
          stockCount: const Value<double>(20),
        ),
      );
  final int m2 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Amlodipine',
          strength: '5 mg',
          genericName: 'amlodipine',
          colorHex: '#4F7CAC',
          shape: 'capsule',
          stockCount: const Value<double>(20),
        ),
      );
  final int m3 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Atorvastatin',
          strength: '10 mg',
          genericName: 'atorvastatin',
          colorHex: '#E27D8F',
          shape: 'tablet',
          instructions: const Value<String>('At bedtime'),
          stockCount: const Value<double>(20),
        ),
      );

  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m1,
          plannedAt: morning,
          logicalDate: SlotCalculator.logicalDateKey(morning),
          status: const Value<String>('taken'),
        ),
      );
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m2,
          plannedAt: now,
          logicalDate: SlotCalculator.logicalDateKey(now),
          status: const Value<String>('pending'),
        ),
      );
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m3,
          plannedAt: evening,
          logicalDate: SlotCalculator.logicalDateKey(evening),
          status: const Value<String>('pending'),
        ),
      );
}

void main() {
  final DateTime now = DateTime(2026, 11, 23, 13, 30);

  for (final (String name, ThemeData theme) in <(String, ThemeData)>[
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('EasyHomeScreen golden ($name)', (WidgetTester tester) async {
      final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await _seedEasyDemoData(db, now);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => now),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const EasyHomeScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/easy_home_$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('EasyHelpScreen golden ($name)', (WidgetTester tester) async {
      final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await _seedEasyDemoData(db, now);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => now),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const EasyHelpScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/easy_help_$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('EasyReminderScreen golden ($name)', (
      WidgetTester tester,
    ) async {
      final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await _seedEasyDemoData(db, now);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => now),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const EasyReminderScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/easy_reminder_$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
