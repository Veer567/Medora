import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/medicine_repository.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/features/insights/data/doctor_report_service.dart';
import 'package:medirem/features/insights/presentation/insights_screen.dart';
import 'package:medirem/features/today/application/today_providers.dart';

final DateTime _now = DateTime(2026, 11, 23, 13, 30);

class _RecordingPdfShareGateway implements PdfShareGateway {
  Uint8List? sharedBytes;
  String? sharedFilename;

  @override
  Future<void> sharePdf({
    required Uint8List bytes,
    required String filename,
  }) async {
    sharedBytes = bytes;
    sharedFilename = filename;
  }
}

Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Future<(int medId, DoseEvent olderMissed, DoseEvent recentMissed)>
_seedInsights(AppDatabase db) async {
  final int m1 = await db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: 1,
          name: 'Atorvastatin',
          strength: '10 mg',
          genericName: 'Atorvastatin calcium',
          colorHex: '#E27D8F',
          shape: 'tablet',
          stockCount: const Value<double>(18),
        ),
      );

  // Days 1, 2, 3, 4 ago: 3 evening misses within 7 days + 1 older (10 days ago) miss.
  for (int daysAgo = 1; daysAgo <= 3; daysAgo++) {
    final DateTime d = _now.subtract(Duration(days: daysAgo));
    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: 1,
            medicineId: m1,
            plannedAt: DateTime(d.year, d.month, d.day, 20, 0),
            logicalDate: SlotCalculator.formatDateKey(d),
            status: Value<String>(daysAgo == 1 ? 'taken' : 'missed'),
            takenAt: Value<DateTime?>(
              daysAgo == 1 ? DateTime(d.year, d.month, d.day, 20, 4) : null,
            ),
          ),
        );
  }

  final DateTime d5 = _now.subtract(const Duration(days: 5));
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m1,
          plannedAt: DateTime(d5.year, d5.month, d5.day, 20, 0),
          logicalDate: SlotCalculator.formatDateKey(d5),
          status: const Value<String>('missed'),
        ),
      );

  final DateTime d10 = _now.subtract(const Duration(days: 10));
  await db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: 1,
          medicineId: m1,
          plannedAt: DateTime(d10.year, d10.month, d10.day, 20, 0),
          logicalDate: SlotCalculator.formatDateKey(d10),
          status: const Value<String>('missed'),
        ),
      );

  final List<DoseEvent> all = await db.select(db.doseEvents).get();
  final DoseEvent recentMissed = all.firstWhere(
    (DoseEvent d) => d.logicalDate == SlotCalculator.formatDateKey(d5),
  );
  final DoseEvent olderMissed = all.firstWhere(
    (DoseEvent d) => d.logicalDate == SlotCalculator.formatDateKey(d10),
  );
  return (m1, olderMissed, recentMissed);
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
    'Insights empty state, person switching, Turn on +15m, DayDetail log/edit rules, and PDF export',
    (WidgetTester tester) async {
      final (medId, _, _) = await _seedInsights(db);
      await PersonRepository(db).addPerson('Mom');
      final _RecordingPdfShareGateway pdfGateway = _RecordingPdfShareGateway();

      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => _now),
            reducedMotionProvider.overrideWithValue(true),
            pdfShareGatewayProvider.overrideWithValue(pdfGateway),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const InsightsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Pattern insight appears (4 of 4 misses after 6 PM -> Turn on button).
      expect(find.text('Every day is four compartments'), findsOneWidget);
      expect(
        find.text('Evenings and nights are the tricky part'),
        findsOneWidget,
      );
      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();

      expect(find.text('15-minute follow-up reminder is on'), findsOneWidget);
      final Person? owner = await PersonRepository(db).getPerson(1);
      expect(owner?.followUpSlotMask, 4);

      // Dismiss the follow-up snackbar so it doesn't cover the bottom button.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Export 30-day PDF -> calls share gateway cleanly with %PDF- bytes.
      await tester.ensureVisible(
        find.text('Export 30-day report for my doctor'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export 30-day report for my doctor'));
      await tester.pumpAndSettle();

      expect(pdfGateway.sharedBytes, isNotNull);
      expect(String.fromCharCodes(pdfGateway.sharedBytes!.take(5)), '%PDF-');
      expect(pdfGateway.sharedFilename, 'medirem-report-me-2026-11-23.pdf');

      // Tap Day 4 (10 days ago, older than 7 days) -> read-only explanation.
      await tester.ensureVisible(
        find.bySemanticsLabel('Day 4, tap for details'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Day 4, tap for details'));
      await tester.pumpAndSettle();

      expect(
        find.text("Older than 7 days, so it can't be changed."),
        findsOneWidget,
      );
      expect(find.text('I did take it. Log it...'), findsNothing);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Tap Day 9 (5 days ago, within 7 days) -> log forgotten dose, marks edited, decrements stock!
      await tester.tap(find.bySemanticsLabel('Day 9, tap for details'));
      await tester.pumpAndSettle();
      expect(find.text('I did take it. Log it...'), findsOneWidget);
      await tester.tap(find.text('I did take it. Log it...'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.textContaining('edited'), findsWidgets);
      final Medicine? updatedMed = await MedicineRepository(
        db,
      ).getMedicine(medId);
      expect(updatedMed?.stockCount, 17.0); // 18 -> 17
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Switch to Mom -> shows "No history yet".
      await tester.ensureVisible(find.text('Mom'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mom'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.text('No history yet'), findsOneWidget);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'InsightsScreen handles 200% text scale on 360dp phone without overflow',
    (WidgetTester tester) async {
      await _seedInsights(db);

      tester.view.physicalSize = const Size(360, 820);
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
            home: const InsightsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('Every day is four compartments'), findsOneWidget);

      await _disposeTree(tester);
    },
  );
}
