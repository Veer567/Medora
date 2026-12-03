import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../theme/medirem_theme_tokens.dart';

enum AppButtonVariant {
  primary, // filled ink
  soft, // subtle ink tint over card
  danger, // berry/miss
}

/// AppButton implements the pill-shaped button from the demo:
/// - border-radius: 99px
/// - min-height: 46px (44dp+ touch target)
/// - font: DM Sans 700
/// - interactive active scale: 0.985
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isFullWidth = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final Widget? icon;
  final bool isFullWidth;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    final Color bgColor;
    final Color textColor;
    switch (widget.variant) {
      case AppButtonVariant.primary:
        bgColor = tokens.ink;
        textColor = tokens.on;
        break;
      case AppButtonVariant.soft:
        // color-mix(in srgb, var(--ink) 9%, var(--card))
        bgColor = Color.alphaBlend(
          tokens.ink.withValues(alpha: 0.09),
          tokens.card,
        );
        textColor = tokens.ink;
        break;
      case AppButtonVariant.danger:
        bgColor = tokens.miss;
        textColor = tokens.on;
        break;
    }

    final Widget content = Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (widget.icon != null) ...<Widget>[
          widget.icon!,
          const SizedBox(width: 8.0),
        ],
        Flexible(
          child: Text(
            widget.text,
            textAlign: TextAlign.center,
            style: AppTypography.bodyBold(tokens).copyWith(color: textColor),
          ),
        ),
      ],
    );

    return GestureDetector(
      onTapDown: widget.onPressed != null
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onPressed != null
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          constraints: BoxConstraints(
            minHeight: 46.0,
            minWidth: widget.isFullWidth ? double.infinity : 44.0,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 11.0),
          decoration: BoxDecoration(
            color: widget.onPressed != null ? bgColor : tokens.line,
            borderRadius: BorderRadius.circular(tokens.radiusButton),
          ),
          child: Center(
            widthFactor: widget.isFullWidth ? null : 1.0,
            child: content,
          ),
        ),
      ),
    );
  }
}
