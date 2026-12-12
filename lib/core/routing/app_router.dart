import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/dev/dev_data_viewer_screen.dart';
import '../../features/easy_mode/application/easy_mode_providers.dart';
import '../../features/easy_mode/presentation/easy_helper_settings_screen.dart';
import '../../features/easy_mode/presentation/easy_reminder_screen.dart';
import '../../features/easy_mode/presentation/easy_setup_wizard_screen.dart';
import '../../features/family/presentation/family_screen.dart';
import '../../features/gallery/presentation/gallery_screen.dart';
import '../../features/insights/presentation/insights_screen.dart';
import '../../features/medicines/presentation/medicines_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/pharmacies/presentation/nearby_pharmacies_screen.dart';
import '../../features/reminders/presentation/reminders_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/today/presentation/today_screen.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((Ref ref) {
  final _RouterRefreshNotifier refreshListenable = _RouterRefreshNotifier();
  ref.onDispose(refreshListenable.dispose);
  ref.listen<bool>(
    easyModeEnabledProvider,
    (_, _) => refreshListenable.refresh(),
  );
  ref.listen<bool>(
    easyHelperUnlockProvider,
    (_, _) => refreshListenable.refresh(),
  );

  return GoRouter(
    initialLocation: '/today',
    refreshListenable: refreshListenable,
    redirect: (BuildContext context, GoRouterState state) {
      final bool easy = ref.read(easyModeEnabledProvider);
      final String path = state.uri.path;
      if (!easy) {
        if (path == '/easy-helper') {
          return '/settings';
        }
        return null;
      }

      // Spec §3.27: In Easy mode, Medicines, Insights, Family, Scan, Settings
      // and advanced pages must be completely unreachable. Helper settings /
      // contact edit require PIN verification.
      if (path == '/today' || path == '/easy-reminder') {
        return null;
      }
      if ((path == '/easy-helper' || path == '/easy-setup') &&
          ref.read(easyHelperUnlockProvider)) {
        return null;
      }
      return '/today';
    },
    routes: <RouteBase>[
      // The 5-slot bottom-nav shell (Scan is a button, not a branch).
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell shell,
            ) => AppShell(navigationShell: shell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/today',
                name: 'today',
                builder: (BuildContext context, GoRouterState state) =>
                    const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/medicines',
                name: 'medicines',
                builder: (BuildContext context, GoRouterState state) =>
                    const MedicinesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/insights',
                name: 'insights',
                builder: (BuildContext context, GoRouterState state) =>
                    const InsightsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/family',
                name: 'family',
                builder: (BuildContext context, GoRouterState state) =>
                    const FamilyScreen(),
              ),
            ],
          ),
        ],
      ),
      // Top-level routes pushed over the shell.
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (BuildContext context, GoRouterState state) {
          final bool isReplay = state.uri.queryParameters['replay'] == '1';
          return OnboardingScreen(isReplay: isReplay);
        },
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsScreen(),
      ),
      GoRoute(
        path: '/reminders',
        name: 'reminders',
        builder: (BuildContext context, GoRouterState state) =>
            const RemindersScreen(),
      ),
      GoRoute(
        path: '/pharmacies',
        name: 'pharmacies',
        builder: (BuildContext context, GoRouterState state) =>
            const NearbyPharmaciesScreen(),
      ),
      GoRoute(
        path: '/gallery',
        name: 'gallery',
        builder: (BuildContext context, GoRouterState state) =>
            const GalleryScreen(),
      ),
      GoRoute(
        path: '/easy-setup',
        name: 'easy-setup',
        builder: (BuildContext context, GoRouterState state) {
          final bool editOnly = state.uri.queryParameters['edit'] == '1';
          return EasyModeSetupScreen(editContactOnly: editOnly);
        },
      ),
      GoRoute(
        path: '/easy-helper',
        name: 'easy-helper',
        builder: (BuildContext context, GoRouterState state) =>
            const EasyHelperSettingsScreen(),
      ),
      GoRoute(
        path: '/easy-reminder',
        name: 'easy-reminder',
        builder: (BuildContext context, GoRouterState state) =>
            const EasyReminderScreen(),
      ),
      GoRoute(
        path: '/dev-data',
        name: 'dev-data',
        builder: (BuildContext context, GoRouterState state) =>
            const DevDataViewerScreen(),
      ),
    ],
  );
});
