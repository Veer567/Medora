import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/today/presentation/today_screen.dart';

final DateTime _now = DateTime(2026, 11, 23, 13, 30); // Monday afternoon

Future<int> _addMed(
  AppDatabase db, {
  required String name,
  String shape = 'capsule',
}) {
  return db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: name,
          strength: '5 mg',
          genericName: name.toLowerCase(),
          colorHex: '#4F7CAC',
          shape: shape,
          stockCount: const Value<double>(30),
        ),
      );
}

Future<void> _addDose(
  AppDatabase db, {
  required int medicineId,
  required DateTime plannedAt,
  String status = 'pending',
  DateTime? takenAt,
}) async {
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: medicineId,
          plannedAt: plannedAt,
          logicalDate: SlotCalculator.logicalDateKey(plannedAt),
          amount: const Value<double>(1),
          status: Value<String>(status),
          takenAt: Value<DateTime?>(takenAt),
        ),
      );
}

DateTime _at(int h, int m) => DateTime(_now.year, _now.month, _now.day, h, m);

Widget _harness(AppDatabase db) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => _now),
      reducedMotionProvider.overrideWithValue(true),
    ],
    child: MaterialApp(theme: AppTheme.lightTheme, home: const TodayScreen()),
  );
}

/// Dispose the widget tree and flush drift's stream-cancel timers so the test
/// framework doesn't report them as pending.
Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  // Elapse fake time so drift's zero-duration stream-close timers fire.
  await tester.pump(const Duration(seconds: 1));
}

/// Launches Today in a tall viewport so the whole screen is on-screen (taps
/// don't miss off-screen buttons).
Future<void> _launch(WidgetTester tester, AppDatabase db) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_harness(db));
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('renders compartment states (morning done, afternoon due)', (
    WidgetTester tester,
  ) async {
    final int metformin = await _addMed(db, name: 'Metformin', shape: 'oval');
    final int amlodipine = await _addMed(db, name: 'Amlodipine');
    await _addDose(
      db,
      medicineId: metformin,
      plannedAt: _at(8, 0),
      status: 'taken',
      takenAt: _at(8, 2),
    );
    await _addDose(db, medicineId: amlodipine, plannedAt: _at(13, 30));

    await _launch(tester, db);

    expect(find.text('MORNING'), findsOneWidget);
    expect(find.text('done'), findsOneWidget);
    expect(find.text('Amlodipine'), findsWidgets);
    expect(find.text('Taken'), findsOneWidget);

    await _disposeTree(tester);
  });

  testWidgets('Taken then Undo restores the pending dose', (
    WidgetTester tester,
  ) async {
    final int amlodipine = await _addMed(db, name: 'Amlodipine');
    await _addDose(db, medicineId: amlodipine, plannedAt: _at(13, 30));

    await _launch(tester, db);

    await tester.tap(find.text('Taken'));
    // Pump fixed durations (not pumpAndSettle, which would elapse past the
    // 4.2 s Undo snackbar).
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Taken state is unique: shows a "Change time" link + the Undo snackbar.
    expect(find.text('Change time'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Back to a pending dose with the Taken button.
    expect(find.text('Taken'), findsOneWidget);
    // Let the snackbar's remaining timer expire before disposing.
    await tester.pump(const Duration(seconds: 5));

    await _disposeTree(tester);
  });

  testWidgets('completing a slot auto-advances to the next pending slot', (
    WidgetTester tester,
  ) async {
    final int amlodipine = await _addMed(db, name: 'Amlodipine');
    final int vitd = await _addMed(db, name: 'VitaminD', shape: 'tablet');
    await _addDose(db, medicineId: amlodipine, plannedAt: _at(13, 30));
    await _addDose(db, medicineId: vitd, plannedAt: _at(20, 0));

    await _launch(tester, db);

    await tester.tap(find.text('Taken'));
    await tester.pumpAndSettle();

    expect(find.text('VitaminD'), findsWidgets);

    await _disposeTree(tester);
  });

  testWidgets('a past-grace pending dose shows the missed card', (
    WidgetTester tester,
  ) async {
    final int metformin = await _addMed(db, name: 'Metformin', shape: 'oval');
    await _addDose(db, medicineId: metformin, plannedAt: _at(8, 0));

    await _launch(tester, db);

    expect(find.text('Missed at 8:00 AM'), findsOneWidget);
    expect(find.text('I took it'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await _disposeTree(tester);
  });
}
