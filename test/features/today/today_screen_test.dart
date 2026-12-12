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
import 'package:medirem/features/today/presentation/widgets/today_header.dart';

final DateTime _now = DateTime(2026, 11, 23, 13, 30); // Monday afternoon

Future<int> _addMed(
  AppDatabase db, {
  required String name,
  String shape = 'capsule',
  String instructions = '',
  double stockCount = 30,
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
          instructions: Value<String>(instructions),
          stockCount: Value<double>(stockCount),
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

  testWidgets(
    'group Take all takes every pending dose and single Undo restores all',
    (WidgetTester tester) async {
      final int m1 = await _addMed(db, name: 'Amlodipine', stockCount: 30);
      final int m2 = await _addMed(
        db,
        name: 'Metformin',
        shape: 'oval',
        stockCount: 20,
      );
      await _addDose(db, medicineId: m1, plannedAt: _at(13, 30));
      await _addDose(db, medicineId: m2, plannedAt: _at(13, 30));

      await _launch(tester, db);

      expect(find.text('1:30 PM · 2 medicines'), findsOneWidget);
      expect(find.text('Take all'), findsOneWidget);

      await tester.tap(find.text('Take all'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('2 medicines taken'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.text('Change time'), findsNWidgets(2));

      List<Medicine> medsAfterTake = await db.select(db.medicines).get();
      expect(
        medsAfterTake.firstWhere((Medicine m) => m.id == m1).stockCount,
        29,
      );
      expect(
        medsAfterTake.firstWhere((Medicine m) => m.id == m2).stockCount,
        19,
      );

      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Take all'), findsOneWidget);
      medsAfterTake = await db.select(db.medicines).get();
      expect(
        medsAfterTake.firstWhere((Medicine m) => m.id == m1).stockCount,
        30,
      );
      expect(
        medsAfterTake.firstWhere((Medicine m) => m.id == m2).stockCount,
        20,
      );

      await tester.pump(const Duration(seconds: 5));
      await _disposeTree(tester);
    },
  );

  testWidgets(
    'shows neutral notice when grouped doses have conflicting instructions',
    (WidgetTester tester) async {
      final int m1 = await _addMed(
        db,
        name: 'Metformin',
        instructions: 'With food',
      );
      final int m2 = await _addMed(
        db,
        name: 'Levothyroxine',
        instructions: 'Empty stomach',
      );
      await _addDose(db, medicineId: m1, plannedAt: _at(13, 30));
      await _addDose(db, medicineId: m2, plannedAt: _at(13, 30));

      await _launch(tester, db);

      expect(
        find.text('These have different instructions. Check each one.'),
        findsOneWidget,
      );

      await _disposeTree(tester);
    },
  );

  testWidgets('compact compartment grid summarizes 4, 6, and 8 pills', (
    WidgetTester tester,
  ) async {
    for (int i = 1; i <= 4; i++) {
      final int id = await _addMed(db, name: 'AfternoonMed$i');
      await _addDose(db, medicineId: id, plannedAt: _at(13, 30));
    }
    for (int i = 1; i <= 6; i++) {
      final int id = await _addMed(db, name: 'EveningMed$i');
      await _addDose(db, medicineId: id, plannedAt: _at(20, 0));
    }
    for (int i = 1; i <= 8; i++) {
      final int id = await _addMed(db, name: 'NightMed$i');
      await _addDose(db, medicineId: id, plannedAt: _at(22, 0));
    }

    await _launch(tester, db);

    expect(find.text('4 pills'), findsOneWidget);
    await tester.tap(find.text('EVENING'));
    await tester.pumpAndSettle();
    expect(find.text('6 pills'), findsOneWidget);
    await tester.tap(find.text('NIGHT'));
    await tester.pumpAndSettle();
    expect(find.text('8 pills (6 shown)'), findsOneWidget);

    await _disposeTree(tester);
  });

  testWidgets(
    'uses 2x2 tray grid at 200% text scale without clipping on 360dp phone',
    (WidgetTester tester) async {
      final int m1 = await _addMed(db, name: 'Amlodipine');
      final int m2 = await _addMed(db, name: 'Vitamin D3', shape: 'tablet');
      await _addDose(db, medicineId: m1, plannedAt: _at(13, 30));
      await _addDose(db, medicineId: m2, plannedAt: _at(20, 0));

      tester.view.physicalSize = const Size(360, 800);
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
            builder: (BuildContext ctx, Widget? child) => MediaQuery(
              data: MediaQuery.of(
                ctx,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            ),
            home: const TodayScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Offset morningPos = tester.getTopLeft(find.text('MORNING'));
      final Offset afternoonPos = tester.getTopLeft(find.text('AFTERNOON'));
      final Offset eveningPos = tester.getTopLeft(find.text('EVENING'));
      final Offset nightPos = tester.getTopLeft(find.text('NIGHT'));
      expect(afternoonPos.dx, greaterThan(morningPos.dx + 40));
      expect(afternoonPos.dy, closeTo(morningPos.dy, 10));
      expect(eveningPos.dy, greaterThan(morningPos.dy + 40));
      expect(nightPos.dx, greaterThan(eveningPos.dx + 40));
      expect(nightPos.dy, closeTo(eveningPos.dy, 10));
      expect(tester.takeException(), isNull);

      await _disposeTree(tester);
    },
  );

  testWidgets('tapping Yesterday opens real DayDetailSheet for previous day', (
    WidgetTester tester,
  ) async {
    final int m1 = await _addMed(db, name: 'Amlodipine');
    await _addDose(db, medicineId: m1, plannedAt: _at(13, 30));

    await _launch(tester, db);

    await tester.tap(find.text('Yesterday'));
    await tester.pumpAndSettle();

    expect(find.text('Sunday, 22 November'), findsOneWidget);
    expect(find.textContaining('Yesterday'), findsWidgets);

    await _disposeTree(tester);
  });

  testWidgets(
    'TodayHeader trailing enlarge icon aligns flush to 20dp right margin',
    (WidgetTester tester) async {
      for (final ({Size size, double scale}) cfg
          in <({Size size, double scale})>[
            (size: const Size(412, 915), scale: 1.0),
            (size: const Size(360, 800), scale: 2.0),
          ]) {
        tester.view.physicalSize = cfg.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            builder: (BuildContext ctx, Widget? child) => MediaQuery(
              data: MediaQuery.of(
                ctx,
              ).copyWith(textScaler: TextScaler.linear(cfg.scale)),
              child: child!,
            ),
            home: Scaffold(
              body: TodayHeader(
                dateLabel: 'Monday, 23 November',
                title: 'Good afternoon',
                subtitle: '1 pill left in today\'s tray',
                simpleModeOn: false,
                onSettings: () {},
                onNearbyPharmacies: () {},
                onToggleSimple: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Rect headerRect = tester.getRect(find.byType(TodayHeader));
        final Finder enlargeChip = find.ancestor(
          of: find.text('Aa'),
          matching: find.byType(GestureDetector),
        );
        final Rect enlargeRect = tester.getRect(enlargeChip.first);
        expect(enlargeRect.right, closeTo(headerRect.right - 20.0, 0.5));
        expect(tester.takeException(), isNull);
      }
    },
  );
}
