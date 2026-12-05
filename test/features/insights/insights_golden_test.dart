import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/features/insights/presentation/insights_screen.dart';
import 'package:medirem/features/today/application/today_providers.dart';

final DateTime _now = DateTime(2026, 11, 23, 13, 30);

Future<void> _seedRichInsights(AppDatabase db) async {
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
          stockCount: const Value<double>(24),
        ),
      );
  final int m2 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Atorvastatin',
          strength: '10 mg',
          genericName: 'Atorvastatin',
          colorHex: '#E27D8F',
          shape: 'tablet',
          stockCount: const Value<double>(18),
        ),
      );

  for (int daysAgo = 1; daysAgo <= 13; daysAgo++) {
    final DateTime d = _now.subtract(Duration(days: daysAgo));
    final String key = SlotCalculator.formatDateKey(d);
    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: 1,
            medicineId: m1,
            plannedAt: DateTime(d.year, d.month, d.day, 8, 0),
            logicalDate: key,
            status: Value<String>(daysAgo == 10 ? 'missed' : 'taken'),
            takenAt: Value<DateTime?>(
              daysAgo == 10 ? null : DateTime(d.year, d.month, d.day, 8, 4),
            ),
          ),
        );
    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: 1,
            medicineId: m2,
            plannedAt: DateTime(d.year, d.month, d.day, 20, 0),
            logicalDate: key,
            status: Value<String>(
              (daysAgo == 4 || daysAgo == 7 || daysAgo == 11)
                  ? 'missed'
                  : 'taken',
            ),
            takenAt: Value<DateTime?>(
              (daysAgo == 4 || daysAgo == 7 || daysAgo == 11)
                  ? null
                  : DateTime(d.year, d.month, d.day, 20, 5),
            ),
          ),
        );
  }
  // Today: morning taken, night pending.
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m1,
          plannedAt: DateTime(2026, 11, 23, 8, 0),
          logicalDate: SlotCalculator.formatDateKey(_now),
          status: const Value<String>('taken'),
          takenAt: Value<DateTime?>(DateTime(2026, 11, 23, 8, 5)),
        ),
      );
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m2,
          plannedAt: DateTime(2026, 11, 23, 21, 30),
          logicalDate: SlotCalculator.formatDateKey(_now),
          status: const Value<String>('pending'),
        ),
      );
}

Future<void> _pumpGolden(
  WidgetTester tester, {
  required AppDatabase db,
  required bool dark,
}) async {
  tester.view.physicalSize = const Size(400, 1020);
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
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: const InsightsScreen(),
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

  testWidgets('insights_light', (WidgetTester tester) async {
    await _seedRichInsights(db);
    await _pumpGolden(tester, db: db, dark: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/insights_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('insights_dark', (WidgetTester tester) async {
    await _seedRichInsights(db);
    await _pumpGolden(tester, db: db, dark: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/insights_dark.png'),
    );
    await _dispose(tester);
  });

  testWidgets('insights_empty_light', (WidgetTester tester) async {
    await _pumpGolden(tester, db: db, dark: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/insights_empty_light.png'),
    );
    await _dispose(tester);
  });
}
