import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/gallery/presentation/gallery_screen.dart';
import '../../features/medicines/presentation/medicines_screen.dart';
import '../../features/reminders/presentation/reminders_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import '../../data/dev/dev_data_viewer_screen.dart';

final appRouterProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: '/today',
    routes: <RouteBase>[
      GoRoute(
        path: '/today',
        name: 'today',
        builder: (BuildContext context, GoRouterState state) =>
            const TodayScreen(),
      ),
      GoRoute(
        path: '/gallery',
        name: 'gallery',
        builder: (BuildContext context, GoRouterState state) =>
            const GalleryScreen(),
      ),
      GoRoute(
        path: '/medicines',
        name: 'medicines',
        builder: (BuildContext context, GoRouterState state) =>
            const MedicinesScreen(),
      ),
      GoRoute(
        path: '/reminders',
        name: 'reminders',
        builder: (BuildContext context, GoRouterState state) =>
            const RemindersScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsScreen(),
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
