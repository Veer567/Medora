import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/dev/dev_data_viewer_screen.dart';
import '../../features/family/presentation/family_screen.dart';
import '../../features/gallery/presentation/gallery_screen.dart';
import '../../features/insights/presentation/insights_screen.dart';
import '../../features/medicines/presentation/medicines_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/reminders/presentation/reminders_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/today/presentation/today_screen.dart';

final appRouterProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: '/today',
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
        path: '/gallery',
        name: 'gallery',
        builder: (BuildContext context, GoRouterState state) =>
            const GalleryScreen(),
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
