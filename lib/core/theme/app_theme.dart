import 'package:flutter/material.dart';
import 'app_typography.dart';
import 'medirem_theme_tokens.dart';

/// App-wide ThemeData factory configuring Material with MediRem Design System.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const tokens = MediRemThemeTokens.light;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTypography.fontDMSans,
      scaffoldBackgroundColor: tokens.bg,
      colorScheme: ColorScheme.light(
        surface: tokens.card,
        onSurface: tokens.ink,
        primary: tokens.ink,
        onPrimary: tokens.on,
        outline: tokens.line,
        error: tokens.miss,
        onError: tokens.on,
      ),
      extensions: const <ThemeExtension<dynamic>>[tokens],
    );
  }

  static ThemeData get darkTheme {
    const tokens = MediRemThemeTokens.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: AppTypography.fontDMSans,
      scaffoldBackgroundColor: tokens.bg,
      colorScheme: ColorScheme.dark(
        surface: tokens.card,
        onSurface: tokens.ink,
        primary: tokens.ink,
        onPrimary: tokens.on,
        outline: tokens.line,
        error: tokens.miss,
        onError: tokens.on,
      ),
      extensions: const <ThemeExtension<dynamic>>[tokens],
    );
  }
}
