import 'package:flutter/material.dart';
import 'medirem_theme_tokens.dart';

/// Typography definitions matching docs/MEDIREM_SPEC.md:
/// - Headings: Fraunces 700, letter-spacing -0.02em
/// - Body and UI: DM Sans 400/500/700
/// - Scale: Title 30, Section 17, Body 15, Small 13, Micro 10
class AppTypography {
  AppTypography._();

  static const String fontFraunces = 'Fraunces';
  static const String fontDMSans = 'DMSans';

  /// Title: 30 px, Fraunces 700, letterSpacing -0.02em
  static TextStyle title(MediRemThemeTokens tokens) => TextStyle(
    fontFamily: fontFraunces,
    fontWeight: FontWeight.w700,
    fontSize: 30.0,
    height: 1.08,
    letterSpacing: -0.6, // -0.02em on 30px
    color: tokens.ink,
  );

  /// Serif Section / Header: 18-20 px, Fraunces 700
  static TextStyle serifHeader(MediRemThemeTokens tokens) => TextStyle(
    fontFamily: fontFraunces,
    fontWeight: FontWeight.w700,
    fontSize: 18.0,
    height: 1.2,
    letterSpacing: -0.36,
    color: tokens.ink,
  );

  /// Section: 17 px, DM Sans 700
  static TextStyle section(MediRemThemeTokens tokens) => TextStyle(
    fontFamily: fontDMSans,
    fontWeight: FontWeight.w700,
    fontSize: 17.0,
    height: 1.3,
    color: tokens.ink,
  );

  /// Body: 15 px, DM Sans 500
  static TextStyle body(MediRemThemeTokens tokens) => TextStyle(
    fontFamily: fontDMSans,
    fontWeight: FontWeight.w500,
    fontSize: 15.0,
    height: 1.45,
    color: tokens.ink,
  );

  /// Body Bold: 15 px, DM Sans 700
  static TextStyle bodyBold(MediRemThemeTokens tokens) => TextStyle(
    fontFamily: fontDMSans,
    fontWeight: FontWeight.w700,
    fontSize: 15.0,
    height: 1.45,
    color: tokens.ink,
  );

  /// Small: 13 px, DM Sans 400/500
  static TextStyle small(MediRemThemeTokens tokens) => TextStyle(
    fontFamily: fontDMSans,
    fontWeight: FontWeight.w500,
    fontSize: 13.0,
    height: 1.4,
    color: tokens.mute,
  );

  /// Small Bold: 13 px, DM Sans 700
  static TextStyle smallBold(MediRemThemeTokens tokens) => TextStyle(
    fontFamily: fontDMSans,
    fontWeight: FontWeight.w700,
    fontSize: 13.0,
    height: 1.4,
    color: tokens.ink,
  );

  /// Micro: 10 px, DM Sans 700, all-caps, tracked
  static TextStyle micro(MediRemThemeTokens tokens) => TextStyle(
    fontFamily: fontDMSans,
    fontWeight: FontWeight.w700,
    fontSize: 10.0,
    height: 1.2,
    letterSpacing: 0.4, // +0.04em
    color: tokens.mute,
  );
}
