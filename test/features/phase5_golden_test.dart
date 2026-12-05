import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/medicines/presentation/medicines_screen.dart';
import 'package:medirem/features/onboarding/presentation/onboarding_screen.dart';
import 'package:medirem/features/settings/presentation/settings_screen.dart';
import 'package:medirem/features/today/application/today_providers.dart';

final DateTime _now = DateTime(2026, 11, 23, 13, 30);

Future<void> _seedSample(AppDatabase db) async {
  final int m1 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Metformin',
          strength: '500 mg',
          genericName: 'Metformin hydrochloride',
          colorHex: '#EDE7D6',
          shape: 'oval',
          instructions: const Value<String>('Take after food.'),
          stockCount: const Value<double>(22),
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
  final int m2 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Amlodipine',
          strength: '5 mg',
          genericName: 'Amlodipine besylate',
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
          medicineId: m2,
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
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required AppDatabase db,
  required Widget home,
  required bool dark,
  Size size = const Size(400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => _now),
        reducedMotionProvider.overrideWithValue(true),
        reminderHealthCheckerProvider.overrideWithValue(
          () async => const ReminderHealthStatus(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _dispose(WidgetTester tester) async {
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

  testWidgets('Golden: Medicines screen (light)', (WidgetTester tester) async {
    await _seedSample(db);
    await _pumpScreen(
      tester,
      db: db,
      home: const MedicinesScreen(),
      dark: false,
    );
    await expectLater(
      find.byType(MedicinesScreen),
      matchesGoldenFile('goldens/medicines_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Medicines screen (dark)', (WidgetTester tester) async {
    await _seedSample(db);
    await _pumpScreen(
      tester,
      db: db,
      home: const MedicinesScreen(),
      dark: true,
    );
    await expectLater(
      find.byType(MedicinesScreen),
      matchesGoldenFile('goldens/medicines_dark.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Settings screen (light)', (WidgetTester tester) async {
    await _seedSample(db);
    await _pumpScreen(
      tester,
      db: db,
      home: const SettingsScreen(includeDeveloperInDebug: false),
      dark: false,
      size: const Size(400, 960),
    );
    await expectLater(
      find.byType(SettingsScreen),
      matchesGoldenFile('goldens/settings_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Settings screen (dark)', (WidgetTester tester) async {
    await _seedSample(db);
    await _pumpScreen(
      tester,
      db: db,
      home: const SettingsScreen(includeDeveloperInDebug: false),
      dark: true,
      size: const Size(400, 960),
    );
    await expectLater(
      find.byType(SettingsScreen),
      matchesGoldenFile('goldens/settings_dark.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Onboarding Step 1 (light)', (WidgetTester tester) async {
    await _pumpScreen(
      tester,
      db: db,
      home: const OnboardingScreen(requestSystemPermissions: false),
      dark: false,
    );
    await expectLater(
      find.byType(OnboardingScreen),
      matchesGoldenFile('goldens/onboarding_step1_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Onboarding Step 2 (dark)', (WidgetTester tester) async {
    await _pumpScreen(
      tester,
      db: db,
      home: const OnboardingScreen(requestSystemPermissions: false),
      dark: true,
    );
    await tester.tap(find.text("Let's fill yours"));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(OnboardingScreen),
      matchesGoldenFile('goldens/onboarding_step2_dark.png'),
    );
    await _dispose(tester);
  });
}
