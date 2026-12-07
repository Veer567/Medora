import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/features/onboarding/presentation/onboarding_screen.dart';
import 'package:medirem/features/settings/presentation/settings_screen.dart';
import 'package:medirem/features/settings/presentation/widgets/legal_and_info_sheets.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/today/presentation/today_screen.dart';
import 'package:medirem/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedSampleDose() async {
    final int medId = await db
        .into(db.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: 1,
            name: 'Dolo 650',
            strength: '650 mg',
            genericName: 'paracetamol',
            colorHex: '#2F7D4F',
            shape: 'tablet',
          ),
        );
    final DateTime planned = DateTime(2026, 12, 7, 8, 0);
    await db
        .into(db.doseEvents)
        .insert(
          DoseEventsCompanion.insert(
            personId: 1,
            medicineId: medId,
            plannedAt: planned,
            logicalDate: SlotCalculator.logicalDateKey(planned),
            status: const Value<String>('pending'),
          ),
        );
  }

  Widget wrapScaled({
    required Widget child,
    double textScale = 2.0,
    ThemeData? theme,
  }) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 13, 30)),
        reducedMotionProvider.overrideWithValue(true),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.lightTheme,
        home: Builder(
          builder: (BuildContext context) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child,
            );
          },
        ),
      ),
    );
  }

  testWidgets(
    'TodayScreen renders at 200% text scale cleanly and satisfies tap targets',
    (WidgetTester tester) async {
      await seedSampleDose();
      final SemanticsHandle handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(wrapScaled(child: const TodayScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      } finally {
        handle.dispose();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }
    },
  );

  testWidgets(
    'SettingsScreen renders Appearance & Language switcher at 200% scale cleanly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapScaled(child: const SettingsScreen(), theme: AppTheme.darkTheme),
      );
      await tester.pumpAndSettle();

      final Finder appearanceRow = find.text('Appearance');
      await tester.scrollUntilVisible(
        appearanceRow,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(appearanceRow);
      await tester.pumpAndSettle();
      await tester.tap(appearanceRow);
      await tester.pumpAndSettle();

      final Finder languageLabel = find.text('Language');
      await tester.scrollUntilVisible(
        languageLabel,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(languageLabel);
      await tester.pumpAndSettle();
      expect(languageLabel, findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'OnboardingScreen Step 1 shows medical disclaimer and passes tap targets',
    (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          wrapScaled(
            textScale: 1.5,
            child: const OnboardingScreen(requestSystemPermissions: false),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(kMedicalDisclaimerText), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      } finally {
        handle.dispose();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }
    },
  );
}
