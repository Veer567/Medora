import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/medirem_theme_tokens.dart';

double _luminance(Color c) {
  return c.computeLuminance();
}

double _contrastRatio(Color c1, Color c2) {
  final double l1 = _luminance(c1);
  final double l2 = _luminance(c2);
  final double lighter = math.max(l1, l2);
  final double darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('MediRemThemeTokens Specification Values', () {
    test('Light theme tokens match exact hex codes from MEDIREM_SPEC.md', () {
      const tokens = MediRemThemeTokens.light;
      expect(tokens.bg, const Color(0xFFF2EFE7));
      expect(tokens.card, const Color(0xFFFBF9F3));
      expect(tokens.ink, const Color(0xFF1A1A18));
      expect(tokens.mute, const Color(0xFF6B685E));
      expect(tokens.line, const Color(0xFFDDD8CB));
      expect(tokens.tray, const Color(0xFFE6E1D4));
      expect(tokens.lid, const Color(0xFFCBC4B1));
      expect(tokens.on, const Color(0xFFF2EFE7));
      expect(tokens.ok, const Color(0xFF2F7D4F));
      expect(tokens.soon, const Color(0xFF8F5700));
      expect(tokens.miss, const Color(0xFFB4233F));
      expect(tokens.mark, const Color(0xFFFFE066));
    });

    test('Dark theme tokens match exact hex codes from MEDIREM_SPEC.md', () {
      const tokens = MediRemThemeTokens.dark;
      expect(tokens.bg, const Color(0xFF161512));
      expect(tokens.card, const Color(0xFF201F1B));
      expect(tokens.ink, const Color(0xFFF1EEE6));
      expect(tokens.mute, const Color(0xFF9C988B));
      expect(tokens.line, const Color(0xFF34322C));
      expect(tokens.tray, const Color(0xFF2A2823));
      expect(tokens.lid, const Color(0xFF46423A));
      expect(tokens.on, const Color(0xFF161512));
      expect(tokens.ok, const Color(0xFF6FCF97));
      expect(tokens.soon, const Color(0xFFF0B04A));
      expect(tokens.miss, const Color(0xFFFF7A93));
      expect(tokens.mark, const Color(0xFFFFE066));
    });

    test('Shape radii and borders match spec', () {
      const tokens = MediRemThemeTokens.light;
      expect(tokens.radiusTray, 22.0);
      expect(tokens.radiusCompartment, 15.0);
      expect(tokens.radiusCard, 18.0);
      expect(tokens.radiusButton, 99.0);
      expect(tokens.borderWidth, 1.5);
      expect(tokens.selectedBorderWidth, 2.0);
    });
  });

  group('WCAG AA Contrast Verification', () {
    test('Light theme text contrast meets WCAG AA (>= 4.5:1 for body)', () {
      const tokens = MediRemThemeTokens.light;

      // Ink on bg (body on background)
      final double inkOnBg = _contrastRatio(tokens.ink, tokens.bg);
      expect(
        inkOnBg,
        greaterThanOrEqualTo(4.5),
        reason: 'Ink on bg should meet WCAG AA',
      );

      // Ink on card (body on card)
      final double inkOnCard = _contrastRatio(tokens.ink, tokens.card);
      expect(
        inkOnCard,
        greaterThanOrEqualTo(4.5),
        reason: 'Ink on card should meet WCAG AA',
      );

      // On on ink (text on button)
      final double onOnInk = _contrastRatio(tokens.on, tokens.ink);
      expect(
        onOnInk,
        greaterThanOrEqualTo(4.5),
        reason: 'On text on ink button should meet WCAG AA',
      );

      // Mute on card (secondary text)
      final double muteOnCard = _contrastRatio(tokens.mute, tokens.card);
      expect(
        muteOnCard,
        greaterThanOrEqualTo(4.5),
        reason: 'Mute on card should meet WCAG AA',
      );
    });

    test('Dark theme text contrast meets WCAG AA (>= 4.5:1 for body)', () {
      const tokens = MediRemThemeTokens.dark;

      final double inkOnBg = _contrastRatio(tokens.ink, tokens.bg);
      expect(
        inkOnBg,
        greaterThanOrEqualTo(4.5),
        reason: 'Dark ink on bg should meet WCAG AA',
      );

      final double inkOnCard = _contrastRatio(tokens.ink, tokens.card);
      expect(
        inkOnCard,
        greaterThanOrEqualTo(4.5),
        reason: 'Dark ink on card should meet WCAG AA',
      );

      final double onOnInk = _contrastRatio(tokens.on, tokens.ink);
      expect(
        onOnInk,
        greaterThanOrEqualTo(4.5),
        reason: 'Dark on text on ink should meet WCAG AA',
      );

      final double muteOnCard = _contrastRatio(tokens.mute, tokens.card);
      expect(
        muteOnCard,
        greaterThanOrEqualTo(4.5),
        reason: 'Dark mute on card should meet WCAG AA',
      );
    });
  });
}
