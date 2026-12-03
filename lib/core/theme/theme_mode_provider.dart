import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/settings_repository.dart';
import '../../features/today/application/today_providers.dart';

/// Provider for app theme mode (system, light, dark), synced to UserSettings.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    return fromStorage(settings?.themeMode);
  }

  static ThemeMode fromStorage(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static String toStorage(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  void toggleDark(bool isDark) {
    setMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  void setMode(ThemeMode mode) {
    state = mode;
    unawaited(
      ref.read(settingsRepositoryProvider).setThemeMode(toStorage(mode)),
    );
  }
}
