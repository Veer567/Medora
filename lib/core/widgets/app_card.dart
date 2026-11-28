import 'package:flutter/material.dart';
import '../theme/medirem_theme_tokens.dart';

enum AppCardBorderType {
  standard, // 1.5 dp line
  warn, // soon color border
  alert, // miss color border
  selected, // 2 dp ink border
}

/// AppCard implements the card container from docs/MEDIREM_SPEC.md:
/// - Flat surface: no gradients, no drop shadows
/// - Radius: 18 dp
/// - Border: 1.5 dp line (or ink for selected)
/// - Optional tint: e.g. medicine color 20% tint for dose cards
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.borderType = AppCardBorderType.standard,
    this.tintColor,
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
  });

  final Widget child;
  final AppCardBorderType borderType;
  final Color? tintColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    // Background color: card, or tinted with medicine color (20% over card)
    Color bgColor = tokens.card;
    if (tintColor != null) {
      bgColor = Color.alphaBlend(
        tintColor!.withValues(alpha: 0.20),
        tokens.card,
      );
    }

    // Border color and width
    Color borderColor = tokens.line;
    double borderWidth = tokens.borderWidth;

    if (tintColor != null) {
      borderColor = Color.alphaBlend(
        tintColor!.withValues(alpha: 0.40),
        tokens.line,
      );
    }

    switch (borderType) {
      case AppCardBorderType.warn:
        borderColor = tokens.soon;
        break;
      case AppCardBorderType.alert:
        borderColor = tokens.miss;
        break;
      case AppCardBorderType.selected:
        borderColor = tokens.ink;
        borderWidth = tokens.selectedBorderWidth;
        break;
      case AppCardBorderType.standard:
        break;
    }

    final Widget card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }

    return card;
  }
}
