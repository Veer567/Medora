import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/today/presentation/today_screen.dart';
import 'package:medirem/features/week/application/week_providers.dart';

final DateTime _mondayNow = DateTime(2026, 11, 23, 13, 30);

class _FixedWeekMode extends TodayViewModeNotifier {
  @override
  TodayViewMode build() => TodayViewMode.week;
}

Future<void> _seedWeekGolden(AppDatabase db, {required bool filled}) async {
  await SettingsRepository(db).setLastBackupDate(_mondayNow);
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
          stockCount: const Value<double>(30),
        ),
      );
  await db
      .into(db.schedules)
      .insert(
        SchedulesCompanion.insert(
          personId: 1,
          medicineId: m1,
          times: '["08:00"]',
          startDate: DateTime(2026, 11, 23),
        ),
      );
  final int m2 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Amlodipine',
          strength: '5 mg',
          genericName: 'Amlodipine',
          colorHex: '#4F7CAC',
          shape: 'capsule',
          stockCount: const Value<double>(30),
        ),
      );
  await db
      .into(db.schedules)
      .insert(
        SchedulesCompanion.insert(
          personId: 1,
          medicineId: m2,
          times: '["13:30"]',
          startDate: DateTime(2026, 11, 23),
        ),
      );
  final int m3 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Vitamin D3',
          strength: '60,000 IU',
          genericName: 'Cholecalciferol',
          colorHex: '#E8A33D',
          shape: 'tablet',
          stockCount: const Value<double>(12),
        ),
      );
  await db
      .into(db.schedules)
      .insert(
        SchedulesCompanion.insert(
          personId: 1,
          medicineId: m3,
          times: '["20:00"]',
          ruleType: const Value<String>('weekdays'),
          weekdaysMask: const Value<int?>(4 | 32), // Wed & Sat
          startDate: DateTime(2026, 11, 23),
        ),
      );

  // Today: Morning taken (check), Afternoon pending.
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m1,
          plannedAt: DateTime(2026, 11, 23, 8, 0),
          logicalDate: SlotCalculator.logicalDateKey(
            DateTime(2026, 11, 23, 8, 0),
          ),
          status: const Value<String>('taken'),
          takenAt: Value<DateTime?>(DateTime(2026, 11, 23, 8, 2)),
        ),
      );
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m2,
          plannedAt: DateTime(2026, 11, 23, 13, 30),
          logicalDate: SlotCalculator.logicalDateKey(
            DateTime(2026, 11, 23, 13, 30),
          ),
        ),
      );

  if (filled) {
    await PersonRepository(db).setWeekTrayFilled(
      personId: 1,
      filledUntilDate: '2026-11-29',
      weekRefillReminderAt: DateTime(2026, 11, 28, 20, 0),
    );
  }
}

Future<void> _pumpWeekGolden(
  WidgetTester tester, {
  required AppDatabase db,
  required bool dark,
}) async {
  tester.view.physicalSize = const Size(400, 820);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => _mondayNow),
        reducedMotionProvider.overrideWithValue(true),
        soundEnabledProvider.overrideWithValue(false),
        todayViewModeProvider.overrideWith(_FixedWeekMode.new),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: const TodayScreen(),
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

  testWidgets('week_empty_light', (WidgetTester tester) async {
    await _seedWeekGolden(db, filled: false);
    await _pumpWeekGolden(tester, db: db, dark: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/week_empty_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('week_filled_light', (WidgetTester tester) async {
    await _seedWeekGolden(db, filled: true);
    await _pumpWeekGolden(tester, db: db, dark: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/week_filled_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('week_filled_dark', (WidgetTester tester) async {
    await _seedWeekGolden(db, filled: true);
    await _pumpWeekGolden(tester, db: db, dark: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/week_filled_dark.png'),
    );
    await _dispose(tester);
  });
}
