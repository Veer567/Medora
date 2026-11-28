import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/medirem_theme_tokens.dart';

/// MediRemLogo renders the signature capsule icon and Fraunces wordmark:
/// - Two-tone capsule: amber #E8A33D left half, ink right half, 30x16, radius 8.
/// - Fraunces 700 "MediRem" text.
class MediRemLogo extends StatelessWidget {
  const MediRemLogo({
    super.key,
    this.iconOnly = false,
    this.iconWidth = 30.0,
    this.iconHeight = 16.0,
  });

  final bool iconOnly;
  final double iconWidth;
  final double iconHeight;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    final Widget capsuleIcon = SizedBox(
      width: iconWidth,
      height: iconHeight,
      child: CustomPaint(
        painter: _LogoCapsulePainter(
          amberColor: AppColors.pillAmber,
          inkColor: tokens.ink,
        ),
      ),
    );

    if (iconOnly) {
      return capsuleIcon;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        capsuleIcon,
        const SizedBox(width: 8.0),
        Text(
          'MediRem',
          style: TextStyle(
            fontFamily: AppTypography.fontFraunces,
            fontWeight: FontWeight.w700,
            fontSize: 20.0,
            letterSpacing: -0.4,
            color: tokens.ink,
          ),
        ),
      ],
    );
  }
}

class _LogoCapsulePainter extends CustomPainter {
  const _LogoCapsulePainter({required this.amberColor, required this.inkColor});

  final Color amberColor;
  final Color inkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double radius = size.height / 2;
    final RRect rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    canvas.save();
    canvas.clipRRect(rrect);

    // Left half: Amber
    final Paint amberPaint = Paint()
      ..color = amberColor
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width / 2, size.height),
      amberPaint,
    );

    // Right half: Ink
    final Paint inkPaint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height),
      inkPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoCapsulePainter oldDelegate) {
    return oldDelegate.amberColor != amberColor ||
        oldDelegate.inkColor != inkColor;
  }
}
