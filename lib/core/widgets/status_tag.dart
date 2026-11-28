import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../theme/medirem_theme_tokens.dart';

enum StatusTagVariant {
  standard, // neutral ink tint
  ok, // green text
  warn, // mark yellow bg, ink text
  alert, // miss color text
}

/// StatusTag displays pills/status badges (e.g. OK, Low, Paused, Live, Missed)
/// following the demo: font-size 0.74rem, bold, border-radius 99px.
class StatusTag extends StatelessWidget {
  const StatusTag(
    this.text, {
    super.key,
    this.variant = StatusTagVariant.standard,
  });

  const StatusTag.ok(this.text, {super.key}) : variant = StatusTagVariant.ok;

  const StatusTag.warn(this.text, {super.key})
    : variant = StatusTagVariant.warn;

  const StatusTag.alert(this.text, {super.key})
    : variant = StatusTagVariant.alert;

  final String text;
  final StatusTagVariant variant;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    Color bgColor;
    Color textColor;

    switch (variant) {
      case StatusTagVariant.ok:
        bgColor = Color.alphaBlend(
          tokens.ink.withValues(alpha: 0.08),
          tokens.card,
        );
        textColor = tokens.ok;
        break;
      case StatusTagVariant.warn:
        bgColor = tokens.mark;
        textColor = const Color(0xFF1A1A18);
        break;
      case StatusTagVariant.alert:
        bgColor = Color.alphaBlend(
          tokens.miss.withValues(alpha: 0.12),
          tokens.card,
        );
        textColor = tokens.miss;
        break;
      case StatusTagVariant.standard:
        bgColor = Color.alphaBlend(
          tokens.ink.withValues(alpha: 0.09),
          Colors.transparent,
        );
        textColor = tokens.ink;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 3.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(99.0),
      ),
      child: Text(
        text,
        style: AppTypography.small(tokens).copyWith(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: textColor,
          height: 1.1,
        ),
      ),
    );
  }
}
