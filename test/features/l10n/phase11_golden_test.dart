import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/easy_mode/application/easy_mode_providers.dart';
import 'package:medirem/features/settings/presentation/settings_screen.dart';
import 'package:medirem/features/shell/presentation/app_shell.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/l10n/app_localizations.dart';

class _FixedSimpleModeNotifier extends SimpleModeNotifier {
  @override
  bool build() => false;
}

Future<void> _pumpAppearance(
  WidgetTester tester,
  AppDatabase db, {
  required bool dark,
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 13, 30)),
        reducedMotionProvider.overrideWithValue(true),
        reminderHealthCheckerProvider.overrideWithValue(
          () async => const ReminderHealthStatus(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: const SettingsScreen(includeDeveloperInDebug: false),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final Finder appearance = find.text('Appearance');
  await tester.scrollUntilVisible(
    appearance,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(appearance);
  await tester.pumpAndSettle();
  await tester.tap(appearance);
  await tester.pumpAndSettle();
}

Future<void> _pumpShell(
  WidgetTester tester, {
  required Locale locale,
  required bool dark,
}) async {
  tester.view.physicalSize = const Size(400, 140);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final GoRouter router = GoRouter(
    initialLocation: '/today',
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) => AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/today',
                builder: (_, _) => const SizedBox.expand(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/medicines',
                builder: (_, _) => const SizedBox.expand(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/insights',
                builder: (_, _) => const SizedBox.expand(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/family',
                builder: (_, _) => const SizedBox.expand(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        simpleModeProvider.overrideWith(_FixedSimpleModeNotifier.new),
        easyModeEnabledProvider.overrideWithValue(false),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        routerConfig: router,
      ),
    ),
  );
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

  testWidgets('Golden: Settings Appearance with Language switcher (light)', (
    WidgetTester tester,
  ) async {
    await _pumpAppearance(tester, db, dark: false);
    await expectLater(
      find.byType(SettingsScreen),
      matchesGoldenFile('goldens/appearance_language_light.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Golden: Settings Appearance with Language switcher (dark)', (
    WidgetTester tester,
  ) async {
    await _pumpAppearance(tester, db, dark: true);
    await expectLater(
      find.byType(SettingsScreen),
      matchesGoldenFile('goldens/appearance_language_dark.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Golden: Hindi localized AppShell bottom bar (light)', (
    WidgetTester tester,
  ) async {
    await _pumpShell(tester, locale: const Locale('hi'), dark: false);
    await expectLater(
      find.byType(AppShell),
      matchesGoldenFile('goldens/shell_hi_light.png'),
    );
  });

  testWidgets('Golden: Gujarati localized AppShell bottom bar (dark)', (
    WidgetTester tester,
  ) async {
    await _pumpShell(tester, locale: const Locale('gu'), dark: true);
    await expectLater(
      find.byType(AppShell),
      matchesGoldenFile('goldens/shell_gu_dark.png'),
    );
  });
}
