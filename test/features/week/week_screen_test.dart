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
import 'package:medirem/features/week/presentation/widgets/week_tray_view.dart';

final DateTime _mondayNow = DateTime(2026, 11, 23, 13, 30);

Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _seedForWeek(AppDatabase db) async {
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
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
    'Week toggle, Refill tray animation, DB persistence, and Saturday reminder (Spec §3.2)',
    (WidgetTester tester) async {
      await _seedForWeek(db);

      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => _mondayNow),
            reducedMotionProvider.overrideWithValue(false),
            soundEnabledProvider.overrideWithValue(false),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const TodayScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      // Tap Week in DayWeekSegment (exits Day's sway loop, so Week settles cleanly).
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();

      expect(find.text("This week's tray"), findsOneWidget);
      expect(find.text('Week of 23 November'), findsOneWidget);
      expect(find.text('6 days still empty'), findsOneWidget);
      expect(find.text('Refill tray'), findsOneWidget);
      expect(find.byType(WeekTrayView), findsOneWidget);

      // Tap Refill tray -> animates staggered drops & persists filledUntilDate.
      await tester.tap(find.text('Refill tray'));
      await tester.pumpAndSettle();

      expect(find.text('Tray filled for 6 days'), findsOneWidget);
      expect(
        find.textContaining('Next refill: Saturday evening'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Tray filled for 6 days · refill reminder set'),
        findsOneWidget,
      );

      final Person? owner = await PersonRepository(db).getPerson(1);
      expect(owner?.filledUntilDate, '2026-11-29');
      expect(owner?.weekRefillReminderAt, DateTime(2026, 11, 28, 20, 0));

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Reduced-motion refill completes immediately & Week scopes per person at 200% text on 360dp width',
    (WidgetTester tester) async {
      await _seedForWeek(db);
      await PersonRepository(db).addPerson('Mom');

      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => _mondayNow),
            reducedMotionProvider.overrideWithValue(true),
            soundEnabledProvider.overrideWithValue(false),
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

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(find.text("This week's tray"), findsOneWidget);

      // Instant fill under reducedMotion: true (scroll down at 200% text scale).
      await tester.ensureVisible(find.text('Refill tray'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Refill tray'));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Tray filled for 6 days'), findsOneWidget);

      // Switching person to Mom scopes Week view cleanly and shows Mom's empty week.
      await tester.drag(find.byType(ListView).first, const Offset(0, 900));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mom'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.text("Mom's week tray"), findsOneWidget);
      await tester.ensureVisible(find.text('6 days still empty'));
      await tester.pumpAndSettle();
      expect(find.text('6 days still empty'), findsOneWidget);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Multi-pill Week cells (2 pills & 5 pills) fit cleanly at 320px phone width without overflow',
    (WidgetTester tester) async {
      await SettingsRepository(db).setLastBackupDate(_mondayNow);
      for (int i = 0; i < 5; i++) {
        final int medId = await db
            .into(db.medicines)
            .insert(
              MedicinesCompanion.insert(
                personId: 1,
                name: 'Med$i',
                strength: '10 mg',
                genericName: 'med$i',
                colorHex: i.isEven ? '#4F7CAC' : '#E8A33D',
                shape: i.isEven ? 'capsule' : 'oval',
                stockCount: const Value<double>(30),
              ),
            );
        await db
            .into(db.schedules)
            .insert(
              SchedulesCompanion.insert(
                personId: 1,
                medicineId: medId,
                times: i < 2 ? '["08:00","13:30"]' : '["08:00"]',
                startDate: DateTime(2026, 11, 23),
              ),
            );
        await db
            .into(db.doseEvents)
            .insert(
              DoseEventsCompanion.insert(
                personId: 1,
                medicineId: medId,
                plannedAt: DateTime(2026, 11, 23, 8, 0),
                logicalDate: SlotCalculator.logicalDateKey(
                  DateTime(2026, 11, 23, 8, 0),
                ),
              ),
            );
      }

      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => _mondayNow),
            reducedMotionProvider.overrideWithValue(true),
            soundEnabledProvider.overrideWithValue(false),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const TodayScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Refill tray'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Refill tray'));
      await tester.pumpAndSettle();

      expect(find.text('Tray filled for 6 days'), findsOneWidget);
      expect(find.text('+2'), findsWidgets);

      await _disposeTree(tester);
    },
  );
}
