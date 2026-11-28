import 'package:flutter/material.dart';

/// Strict ThemeExtension implementing the MediRem Design System tokens.
/// Tokens are defined in docs/MEDIREM_SPEC.md Section 2.
class MediRemThemeTokens extends ThemeExtension<MediRemThemeTokens> {
  const MediRemThemeTokens({
    required this.bg,
    required this.card,
    required this.ink,
    required this.mute,
    required this.line,
    required this.tray,
    required this.lid,
    required this.on,
    required this.ok,
    required this.soon,
    required this.miss,
    required this.mark,
    this.radiusTray = 22.0,
    this.radiusCompartment = 15.0,
    this.radiusCard = 18.0,
    this.radiusButton = 99.0,
    this.borderWidth = 1.5,
    this.selectedBorderWidth = 2.0,
  });

  final Color bg;
  final Color card;
  final Color ink;
  final Color mute;
  final Color line;
  final Color tray;
  final Color lid;
  final Color on;
  final Color ok;
  final Color soon;
  final Color miss;
  final Color mark;

  final double radiusTray;
  final double radiusCompartment;
  final double radiusCard;
  final double radiusButton;
  final double borderWidth;
  final double selectedBorderWidth;

  /// Light theme tokens per spec table
  static const MediRemThemeTokens light = MediRemThemeTokens(
    bg: Color(0xFFF2EFE7),
    card: Color(0xFFFBF9F3),
    ink: Color(0xFF1A1A18),
    mute: Color(0xFF6B685E),
    line: Color(0xFFDDD8CB),
    tray: Color(0xFFE6E1D4),
    lid: Color(0xFFCBC4B1),
    on: Color(0xFFF2EFE7),
    ok: Color(0xFF2F7D4F),
    soon: Color(0xFF8F5700),
    miss: Color(0xFFB4233F),
    mark: Color(0xFFFFE066),
  );

  /// Dark theme tokens per spec table
  static const MediRemThemeTokens dark = MediRemThemeTokens(
    bg: Color(0xFF161512),
    card: Color(0xFF201F1B),
    ink: Color(0xFFF1EEE6),
    mute: Color(0xFF9C988B),
    line: Color(0xFF34322C),
    tray: Color(0xFF2A2823),
    lid: Color(0xFF46423A),
    on: Color(0xFF161512),
    ok: Color(0xFF6FCF97),
    soon: Color(0xFFF0B04A),
    miss: Color(0xFFFF7A93),
    mark: Color(0xFFFFE066),
  );

  @override
  MediRemThemeTokens copyWith({
    Color? bg,
    Color? card,
    Color? ink,
    Color? mute,
    Color? line,
    Color? tray,
    Color? lid,
    Color? on,
    Color? ok,
    Color? soon,
    Color? miss,
    Color? mark,
    double? radiusTray,
    double? radiusCompartment,
    double? radiusCard,
    double? radiusButton,
    double? borderWidth,
    double? selectedBorderWidth,
  }) {
    return MediRemThemeTokens(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      mute: mute ?? this.mute,
      line: line ?? this.line,
      tray: tray ?? this.tray,
      lid: lid ?? this.lid,
      on: on ?? this.on,
      ok: ok ?? this.ok,
      soon: soon ?? this.soon,
      miss: miss ?? this.miss,
      mark: mark ?? this.mark,
      radiusTray: radiusTray ?? this.radiusTray,
      radiusCompartment: radiusCompartment ?? this.radiusCompartment,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusButton: radiusButton ?? this.radiusButton,
      borderWidth: borderWidth ?? this.borderWidth,
      selectedBorderWidth: selectedBorderWidth ?? this.selectedBorderWidth,
    );
  }

  @override
  MediRemThemeTokens lerp(
    covariant ThemeExtension<MediRemThemeTokens>? other,
    double t,
  ) {
    if (other is! MediRemThemeTokens) {
      return this;
    }
    return MediRemThemeTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
      line: Color.lerp(line, other.line, t)!,
      tray: Color.lerp(tray, other.tray, t)!,
      lid: Color.lerp(lid, other.lid, t)!,
      on: Color.lerp(on, other.on, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      soon: Color.lerp(soon, other.soon, t)!,
      miss: Color.lerp(miss, other.miss, t)!,
      mark: Color.lerp(mark, other.mark, t)!,
      radiusTray: radiusTray + (other.radiusTray - radiusTray) * t,
      radiusCompartment:
          radiusCompartment + (other.radiusCompartment - radiusCompartment) * t,
      radiusCard: radiusCard + (other.radiusCard - radiusCard) * t,
      radiusButton: radiusButton + (other.radiusButton - radiusButton) * t,
      borderWidth: borderWidth + (other.borderWidth - borderWidth) * t,
      selectedBorderWidth:
          selectedBorderWidth +
          (other.selectedBorderWidth - selectedBorderWidth) * t,
    );
  }
}

/// Convenience getter on BuildContext for quick access to theme tokens
extension MediRemThemeTokensExtension on BuildContext {
  MediRemThemeTokens get tokens =>
      Theme.of(this).extension<MediRemThemeTokens>() ??
      MediRemThemeTokens.light;
}
