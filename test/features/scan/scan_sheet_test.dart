import 'package:camera/camera.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/medicines/data/indian_medicine_catalog.dart';
import 'package:medirem/features/scan/presentation/widgets/scan_sheet.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/week/application/week_providers.dart';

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

  Widget buildHarness({required Widget child, bool wrapInRouter = false}) {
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
        overrides: [
          databaseProvider.overrideWithValue(db),
          reducedMotionProvider.overrideWithValue(true),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      );
    }

    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        reducedMotionProvider.overrideWithValue(true),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('viewfinder -> sample -> review -> edit -> Fill my tray', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() => IndianMedicineCatalog().loadAll());
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildHarness(
        wrapInRouter: true,
        child: const ScanSheet(disableCamera: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Scan a prescription'), findsOneWidget);
    expect(
      find.text('Reading handwriting and printed text...'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Try sample'));
    await tester.tap(find.text('Try sample'));
    await tester.pumpAndSettle();

    expect(find.text('Found 4 medicines'), findsOneWidget);
    expect(find.text('Check each one, then fill your tray.'), findsOneWidget);
    expect(find.text('Heads up'), findsOneWidget);
    expect(
      find.textContaining('Check with your doctor or pharmacist'),
      findsOneWidget,
    );

    // Edit the first row's name.
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Times of day'), findsOneWidget);

    await tester.tap(find.text('Fill my tray'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    final List<Medicine> saved =
        await tester.runAsync(() => db.select(db.medicines).get()) ??
        <Medicine>[];
    expect(saved.length, 4);
    expect(find.text('TodayScreen'), findsOneWidget);
    await cleanup(tester);
  });

  testWidgets('handles camera permission denial gracefully', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() => IndianMedicineCatalog().loadAll());
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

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
    expect(find.text('Type or paste text'), findsOneWidget);
    await cleanup(tester);
  });

  testWidgets('text entry fallback parses prescription and opens review', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() => IndianMedicineCatalog().loadAll());
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildHarness(child: const ScanSheet(disableCamera: true)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Type or paste text'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Tab Telma 40 mg 1-0-0 x 10 days',
    );
    await tester.tap(find.text('Read prescription'));
    await tester.pumpAndSettle();

    expect(find.text('Found 1 medicine'), findsOneWidget);
    expect(find.textContaining('Telma'), findsOneWidget);
    await cleanup(tester);
  });

  testWidgets('renders cleanly at 200% text scale on 360dp screen', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() => IndianMedicineCatalog().loadAll());
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
        child: buildHarness(
          child: const ScanSheet(
            disableCamera: true,
            initialOcrText:
                'Tab Dolo 650 mg 1-0-1 x 5 days\nTab UnknownXyz 123',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Found 2 medicines'), findsOneWidget);
    expect(find.text('Needs review'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });

  testWidgets('Fill my tray sets week mode and refill trigger', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() => IndianMedicineCatalog().loadAll());
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    late ProviderContainer container;
    final GoRouter router = GoRouter(
      initialLocation: '/scan',
      routes: <RouteBase>[
        GoRoute(
          path: '/scan',
          builder: (_, _) => const Scaffold(
            body: ScanSheet(
              disableCamera: true,
              initialOcrText: 'Tab Dolo 650 mg 1-0-1 x 5 days',
            ),
          ),
        ),
        GoRoute(
          path: '/today',
          builder: (_, _) => const Scaffold(body: Text('Today')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          reducedMotionProvider.overrideWithValue(true),
        ],
        child: Consumer(
          builder: (BuildContext context, WidgetRef ref, _) {
            return MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Element rootElement = tester.element(find.byType(MaterialApp));
    container = ProviderScope.containerOf(rootElement);

    await tester.tap(find.text('Fill my tray'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(container.read(todayViewModeProvider), TodayViewMode.week);
    expect(container.read(weekRefillTriggerProvider), greaterThan(0));
    await cleanup(tester);
  });
}
