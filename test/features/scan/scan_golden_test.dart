import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/core/theme/medirem_theme_tokens.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/medicines/data/indian_medicine_catalog.dart';
import 'package:medirem/features/scan/presentation/widgets/scan_sheet.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const String sampleReviewText = '''
Tab Dolo 650 mg  1-0-1  After food x 5 days
Cap Pan-D  1-0-0  Before breakfast x 7 days
Syp. ??? 5 ml SOS
''';

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<AppDatabase> pumpScan(
    WidgetTester tester, {
    required bool dark,
    String? initialOcrText,
  }) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.runAsync(() async {
      await IndianMedicineCatalog().loadAll();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          reducedMotionProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          home: Scaffold(
            backgroundColor: dark
                ? MediRemThemeTokens.dark.bg
                : MediRemThemeTokens.light.bg,
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ScanSheet(
                disableCamera: true,
                initialOcrText: initialOcrText,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return db;
  }

  testWidgets('scan viewfinder light', (WidgetTester tester) async {
    await pumpScan(tester, dark: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/scan_viewfinder_light.png'),
    );
    await disposeTree(tester);
  });

  testWidgets('scan viewfinder dark', (WidgetTester tester) async {
    await pumpScan(tester, dark: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/scan_viewfinder_dark.png'),
    );
    await disposeTree(tester);
  });

  testWidgets('scan review light', (WidgetTester tester) async {
    await pumpScan(tester, dark: false, initialOcrText: sampleReviewText);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/scan_review_light.png'),
    );
    await disposeTree(tester);
  });

  testWidgets('scan review dark', (WidgetTester tester) async {
    await pumpScan(tester, dark: true, initialOcrText: sampleReviewText);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/scan_review_dark.png'),
    );
    await disposeTree(tester);
  });

  testWidgets('scan triage light', (WidgetTester tester) async {
    await pumpScan(tester, dark: false);
    await tester.tap(find.text('Handwritten'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/scan_triage_light.png'),
    );
    await disposeTree(tester);
  });

  testWidgets('scan consent light', (WidgetTester tester) async {
    await pumpScan(tester, dark: false);
    await tester.tap(find.text('Handwritten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read with AI'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/scan_consent_light.png'),
    );
    await disposeTree(tester);
  });
}
