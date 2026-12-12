import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/features/easy_mode/application/easy_mode_providers.dart';
import 'package:medirem/features/shell/presentation/app_shell.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/l10n/app_localizations.dart';

class _FixedSimpleModeNotifier extends SimpleModeNotifier {
  @override
  bool build() => false;
}

void main() {
  group('AppLocalizations (en / hi / gu)', () {
    test('supportedLocales includes English, Hindi, and Gujarati', () {
      expect(
        AppLocalizations.supportedLocales.map((Locale l) => l.languageCode),
        containsAll(<String>['en', 'hi', 'gu']),
      );
    });

    test(
      'all three locales provide core navigation and privacy strings',
      () async {
        for (final String code in <String>['en', 'hi', 'gu']) {
          final AppLocalizations l10n = await AppLocalizations.delegate.load(
            Locale(code),
          );
          expect(l10n.navToday, isNotEmpty, reason: 'navToday in $code');
          expect(
            l10n.navMedicines,
            isNotEmpty,
            reason: 'navMedicines in $code',
          );
          expect(l10n.navInsights, isNotEmpty, reason: 'navInsights in $code');
          expect(l10n.navFamily, isNotEmpty, reason: 'navFamily in $code');
          expect(l10n.slotMorning, isNotEmpty, reason: 'slotMorning in $code');
          expect(
            l10n.medicalDisclaimerBody,
            isNotEmpty,
            reason: 'medicalDisclaimerBody in $code',
          );
          expect(
            l10n.widgetHiddenMedicineName,
            isNotEmpty,
            reason: 'widgetHiddenMedicineName in $code',
          );
        }
      },
    );
  });

  group('AppShell localization rendering', () {
    Future<void> pumpShellForLocale(
      WidgetTester tester,
      Locale locale, {
      required List<String> expectedLabels,
    }) async {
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
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final String label in expectedLabels) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }

    testWidgets('renders English bottom bar cleanly', (WidgetTester tester) {
      return pumpShellForLocale(
        tester,
        const Locale('en'),
        expectedLabels: <String>['Today', 'Medicines', 'Insights', 'Family'],
      );
    });

    testWidgets('renders Hindi bottom bar without overflow', (
      WidgetTester tester,
    ) {
      return pumpShellForLocale(
        tester,
        const Locale('hi'),
        expectedLabels: <String>['आज', 'दवाइयाँ', 'रिपोर्ट', 'परिवार'],
      );
    });

    testWidgets('renders Gujarati bottom bar without overflow', (
      WidgetTester tester,
    ) {
      return pumpShellForLocale(
        tester,
        const Locale('gu'),
        expectedLabels: <String>['આજે', 'દવાઓ', 'માહિતી', 'પરિવાર'],
      );
    });
  });
}
