import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Supported in-app language codes (Phase 11: English, Hindi, Gujarati).
enum AppLanguage {
  system('system', 'System'),
  en('en', 'English'),
  hi('hi', 'हिन्दी'),
  gu('gu', 'ગુજરાતી');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;

  static AppLanguage fromCode(String? code) {
    switch (code) {
      case 'en':
        return AppLanguage.en;
      case 'hi':
        return AppLanguage.hi;
      case 'gu':
        return AppLanguage.gu;
      case 'system':
      default:
        return AppLanguage.system;
    }
  }

  Locale? get toLocale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.en => const Locale('en'),
    AppLanguage.hi => const Locale('hi'),
    AppLanguage.gu => const Locale('gu'),
  };
}

const String _kLocaleStorageKey = 'medirem_app_language_v1';

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

class AppLanguageNotifier extends Notifier<AppLanguage> {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  bool _loaded = false;

  @override
  AppLanguage build() {
    if (!_loaded) {
      _loaded = true;
      unawaited(_restore());
    }
    return AppLanguage.system;
  }

  Future<void> _restore() async {
    try {
      final String? saved = await _storage.read(key: _kLocaleStorageKey);
      if (saved != null) {
        final AppLanguage parsed = AppLanguage.fromCode(saved);
        if (parsed != state) state = parsed;
      }
    } catch (_) {
      // Headless tests / platforms without secure store fall back to system.
    }
  }

  Future<void> select(AppLanguage language) async {
    state = language;
    try {
      await _storage.write(key: _kLocaleStorageKey, value: language.code);
    } catch (_) {}
  }
}
