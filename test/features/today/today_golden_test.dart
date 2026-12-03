import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/today/presentation/today_screen.dart';

final DateTime _now = DateTime(2026, 11, 23, 13, 30); // Monday afternoon
DateTime _at(int h, int m) => DateTime(_now.year, _now.month, _now.day, h, m);

Future<int> _med(
  AppDatabase db,
  String name,
  String color,
  String shape, {
  String instructions = '',
}) {
  return db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: name,
          strength: '5 mg',
          genericName: name.toLowerCase(),
          colorHex: color,
          shape: shape,
          instructions: Value<String>(instructions),
          stockCount: const Value<double>(30),
        ),
      );
}

Future<void> _dose(
  AppDatabase db,
  int medId,
  DateTime at, {
  String status = 'pending',
  DateTime? takenAt,
}) async {
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: medId,
          plannedAt: at,
          logicalDate: SlotCalculator.logicalDateKey(at),
          amount: const Value<double>(1),
          status: Value<String>(status),
          takenAt: Value<DateTime?>(takenAt),
        ),
      );
}

/// Seeds: Metformin 08:00 (morning), Amlodipine 13:30 (afternoon),
/// Vitamin D 20:00 (evening). [allDone] marks every dose taken.
Future<void> _seed(AppDatabase db, {bool allDone = false}) async {
  await SettingsRepository(db).setLastBackupDate(_now);
  final int m1 = await _med(db, 'Metformin', '#EDE7D6', 'oval');
  final int m2 = await _med(db, 'Amlodipine', '#4F7CAC', 'capsule');
  final int m3 = await _med(db, 'Vitamin D3', '#E8A33D', 'tablet');
  await _dose(db, m1, _at(8, 0), status: 'taken', takenAt: _at(8, 2));
  await _dose(
    db,
    m2,
    _at(13, 30),
    status: allDone ? 'taken' : 'pending',
    takenAt: allDone ? _at(13, 31) : null,
  );
  await _dose(
    db,
    m3,
    _at(20, 0),
    status: allDone ? 'taken' : 'pending',
    takenAt: allDone ? _at(20, 1) : null,
  );
}

Future<void> _pumpGolden(
  WidgetTester tester, {
  required AppDatabase db,
  required bool dark,
  double textScale = 1.0,
  bool simpleMode = false,
}) async {
  tester.view.physicalSize = const Size(400, 1500);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => _now),
        reducedMotionProvider.overrideWithValue(true),
        simpleModeProvider.overrideWith(() => _FixedSimpleMode(simpleMode)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        builder: (BuildContext ctx, Widget? child) => MediaQuery(
          data: MediaQuery.of(
            ctx,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const TodayScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _FixedSimpleMode extends SimpleModeNotifier {
  _FixedSimpleMode(this._value);
  final bool _value;
  @override
  bool build() => _value;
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

  testWidgets('Golden: Today afternoon-due (light)', (
    WidgetTester tester,
  ) async {
    await _seed(db);
    await _pumpGolden(tester, db: db, dark: false);
    await expectLater(
      find.byType(TodayScreen),
      matchesGoldenFile('goldens/today_afternoon_due_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Today afternoon-due (dark)', (
    WidgetTester tester,
  ) async {
    await _seed(db);
    await _pumpGolden(tester, db: db, dark: true);
    await expectLater(
      find.byType(TodayScreen),
      matchesGoldenFile('goldens/today_afternoon_due_dark.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Today afternoon-due (light, 1.5x text)', (
    WidgetTester tester,
  ) async {
    await _seed(db);
    await _pumpGolden(tester, db: db, dark: false, textScale: 1.5);
    await expectLater(
      find.byType(TodayScreen),
      matchesGoldenFile('goldens/today_afternoon_due_light_1_5x.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Today all done (light)', (WidgetTester tester) async {
    await _seed(db, allDone: true);
    await _pumpGolden(tester, db: db, dark: false);
    await expectLater(
      find.byType(TodayScreen),
      matchesGoldenFile('goldens/today_all_done_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Today simple mode (light)', (WidgetTester tester) async {
    await _seed(db);
    // Simple mode ≈1.25x (the shell applies this scale in the real app).
    await _pumpGolden(
      tester,
      db: db,
      dark: false,
      simpleMode: true,
      textScale: 1.25,
    );
    await expectLater(
      find.byType(TodayScreen),
      matchesGoldenFile('goldens/today_simple_mode_light.png'),
    );
    await _dispose(tester);
  });

  testWidgets('Golden: Today grouped + compact tray (light)', (
    WidgetTester tester,
  ) async {
    final int m1 = await _med(
      db,
      'Metformin',
      '#EDE7D6',
      'oval',
      instructions: 'With food',
    );
    final int m2 = await _med(
      db,
      'Amlodipine',
      '#4F7CAC',
      'capsule',
      instructions: 'Any time',
    );
    final int m3 = await _med(
      db,
      'Vitamin D3',
      '#E8A33D',
      'tablet',
      instructions: 'With food',
    );
    final int m4 = await _med(
      db,
      'Levothyroxine',
      '#D46A5E',
      'tablet',
      instructions: 'Empty stomach',
    );
    await _dose(db, m1, _at(13, 30));
    await _dose(db, m2, _at(13, 30));
    await _dose(db, m3, _at(13, 30));
    await _dose(db, m4, _at(13, 30));

    await _pumpGolden(tester, db: db, dark: false);
    await expectLater(
      find.byType(TodayScreen),
      matchesGoldenFile('goldens/today_grouped_compact_light.png'),
    );
    await _dispose(tester);
  });
}
