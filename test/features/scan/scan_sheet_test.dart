import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/features/medicines/data/indian_medicine_catalog.dart';
import 'package:medirem/features/scan/data/handwriting_ai_gateway.dart';
import 'package:medirem/features/scan/presentation/widgets/scan_sheet.dart';
import 'package:medirem/features/settings/presentation/settings_screen.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/l10n/app_localizations.dart';

class _SpyHandwritingAiGateway implements HandwritingAiGateway {
  int callCount = 0;
  ScanUploadConsent? lastConsent;

  @override
  Future<AiScanParseResult> readHandwriting({
    required Uint8List croppedPngBytes,
    required ScanUploadConsent? consent,
  }) async {
    callCount++;
    lastConsent = consent;
    if (consent == null || !consent.granted) {
      return const AiScanParseResult.consentRequired();
    }
    return const AiScanParseResult.notAvailableYet();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> cleanup(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Widget buildHarness({
    required Widget child,
    bool wrapInRouter = false,
    HandwritingAiGateway? aiGateway,
  }) {
    final overrides = [
      databaseProvider.overrideWithValue(db),
      reducedMotionProvider.overrideWithValue(true),
      if (aiGateway != null)
        handwritingAiGatewayProvider.overrideWithValue(aiGateway),
    ];

    if (wrapInRouter) {
      final GoRouter router = GoRouter(
        initialLocation: '/scan',
        routes: <RouteBase>[
          GoRoute(
            path: '/scan',
            builder: (_, _) => Scaffold(body: child),
          ),
          GoRoute(
            path: '/today',
            builder: (_, _) => const Scaffold(body: Text('TodayScreen')),
          ),
        ],
      );
      return ProviderScope(
        overrides: overrides,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
    }

    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'Printed scan requires explicit I checked this; unticked lines are never added',
    (WidgetTester tester) async {
      await tester.runAsync(() => IndianMedicineCatalog().loadAll());
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildHarness(
          wrapInRouter: true,
          child: const ScanSheet(disableCamera: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Scan a prescription'), findsOneWidget);
      expect(find.textContaining('Crop to one medicine line'), findsOneWidget);

      await tester.tap(find.text('Printed strip'));
      await tester.pumpAndSettle();

      expect(find.text('Check each medicine'), findsOneWidget);
      // All 3 printed lines start unticked -> CTA disabled ("Tick the lines you checked").
      expect(find.text('Tick the lines you checked'), findsOneWidget);
      expect(find.text('Looks right'), findsWidgets);

      // Tick ONLY the first line ("I checked this") — leave the other 2 unticked.
      final Finder firstCheck = find.text('I checked this').first;
      await tester.ensureVisible(firstCheck);
      await tester.pumpAndSettle();
      await tester.tap(firstCheck);
      await tester.pumpAndSettle();
      expect(find.text('Add 1 medicine'), findsOneWidget);

      await tester.tap(find.text('Add 1 medicine'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      final List<Medicine> saved =
          await tester.runAsync(() => db.select(db.medicines).get()) ??
          <Medicine>[];
      expect(saved.length, 1);
      expect(saved.first.name, contains('Dolo'));
      expect(find.text('TodayScreen'), findsOneWidget);
      await cleanup(tester);
    },
  );

  testWidgets(
    'Handwritten triage -> Consent sheet blocks all AI calls until Send photo is tapped',
    (WidgetTester tester) async {
      await tester.runAsync(() => IndianMedicineCatalog().loadAll());
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final _SpyHandwritingAiGateway spy = _SpyHandwritingAiGateway();

      await tester.pumpWidget(
        buildHarness(
          aiGateway: spy,
          child: const ScanSheet(disableCamera: true),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Handwritten'));
      await tester.pumpAndSettle();

      // Triage appears; zero network/AI calls have occurred.
      expect(find.text('This looks handwritten'), findsOneWidget);
      expect(spy.callCount, 0);

      // Tapping Read with AI opens Consent sheet first; still 0 AI calls.
      await tester.tap(find.text('Read with AI'));
      await tester.pumpAndSettle();
      expect(find.text('Send this photo to be read?'), findsOneWidget);
      expect(spy.callCount, 0);

      // Declining ("Don't send") returns to triage with 0 calls.
      await tester.tap(find.text("Don't send"));
      await tester.pumpAndSettle();
      expect(find.text('This looks handwritten'), findsOneWidget);
      expect(spy.callCount, 0);

      // Tapping Read with AI -> Send photo records consent and reaches Phase 9 stub.
      await tester.tap(find.text('Read with AI'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send photo'));
      await tester.pumpAndSettle();

      expect(spy.callCount, 1);
      expect(spy.lastConsent?.granted, isTrue);
      expect(find.text('AI reading is not available yet'), findsOneWidget);

      await cleanup(tester);
    },
  );

  testWidgets(
    'Type it instead filters catalog, sanitizes custom entry, and adds checked line',
    (WidgetTester tester) async {
      await tester.runAsync(() => IndianMedicineCatalog().loadAll());
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildHarness(child: const ScanSheet(disableCamera: true)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Type it instead'));
      await tester.pumpAndSettle();

      expect(find.text('Type the medicine'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '<b>HerbalMed</b>');
      await tester.pumpAndSettle();

      expect(find.text('Use "HerbalMed" as typed'), findsOneWidget);
      await tester.tap(find.text('Use "HerbalMed" as typed'));
      await tester.pumpAndSettle();

      expect(find.text('Check each medicine'), findsOneWidget);
      expect(find.text('Typed by you'), findsOneWidget);
      expect(find.text('HerbalMed'), findsNWidgets(2));
      expect(find.text('Add 1 medicine'), findsOneWidget);
      await cleanup(tester);
    },
  );

  testWidgets('Settings Privacy sub-page toggles "Ask me every time"', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          reminderHealthCheckerProvider.overrideWithValue(
            () async => const ReminderHealthStatus(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(includeDeveloperInDebug: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Privacy and security'));
    await tester.pumpAndSettle();

    expect(find.text('Ask me every time'), findsOneWidget);
    await tester.tap(find.text('Ask me every time'));
    await tester.pumpAndSettle();

    final UserSetting updated = await SettingsRepository(db).getSettings();
    expect(updated.scanAskBeforeUpload, isFalse);
    await cleanup(tester);
  });

  testWidgets(
    'handles camera permission denial & 200% text scaling on 360dp phone cleanly',
    (WidgetTester tester) async {
      await tester.runAsync(() => IndianMedicineCatalog().loadAll());
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildHarness(
          child: ScanSheet(
            cameraLoader: () async {
              throw CameraException('CameraAccessDenied', 'Permission denied');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Camera access was denied'), findsOneWidget);
      expect(find.text('Retry camera'), findsOneWidget);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: buildHarness(
            child: const ScanSheet(
              disableCamera: true,
              initialOcrText:
                  'Tab Dolo 650 mg 1-0-1 x 5 days\nTab UnknownXyz 123\nSyp. ??? 5 ml SOS',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Check each medicine'), findsOneWidget);
      expect(find.text('Check this'), findsOneWidget);
      expect(find.textContaining("Couldn't read"), findsOneWidget);
      expect(tester.takeException(), isNull);
      await cleanup(tester);
    },
  );
}
