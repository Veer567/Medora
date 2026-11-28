import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Pill shapes per MEDIREM_SPEC.md: capsule (two-tone, 2:1), tablet (circle), oval.
enum PillShape {
  capsule,
  tablet,
  oval;

  static PillShape fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'tab':
      case 'tablet':
        return PillShape.tablet;
      case 'oval':
        return PillShape.oval;
      case 'cap':
      case 'capsule':
      default:
        return PillShape.capsule;
    }
  }
}

/// PillView renders medicine pills using CustomPainter per MEDIREM_SPEC.md Section 2:
/// - Shapes: capsule (two-tone 2:1), tablet (circle), oval.
/// - Rotated -35 degrees (except mini variants in stock rows).
/// - Thin dark outline (rgba(0,0,0,0.3)) so pale pills stay visible on light surfaces.
class PillView extends StatelessWidget {
  const PillView({
    super.key,
    required this.color,
    this.shape = PillShape.capsule,
    this.scale = 1.0,
    this.isMini = false,
    this.rotate = true,
  });

  /// Factory for stock row mini pills (14x8 horizontal dots)
  const PillView.mini({
    super.key,
    required this.color,
    this.shape = PillShape.capsule,
  }) : scale = 0.55,
       isMini = true,
       rotate = false;

  /// Factory for dose card swatch (scaled 1.5x)
  const PillView.swatch({
    super.key,
    required this.color,
    this.shape = PillShape.capsule,
  }) : scale = 1.5,
       isMini = false,
       rotate = true;

  final Color color;
  final PillShape shape;
  final double scale;
  final bool isMini;
  final bool rotate;

  @override
  Widget build(BuildContext context) {
    // Base dimensions from demo CSS:
    // cap: 34 x 15
    // tab: 21 x 21
    // oval: 29 x 16
    // mini: 14 x 8
    final Size baseSize;
    if (isMini) {
      baseSize = const Size(14, 8);
    } else {
      switch (shape) {
        case PillShape.capsule:
          baseSize = const Size(34, 15);
          break;
        case PillShape.tablet:
          baseSize = const Size(21, 21);
          break;
        case PillShape.oval:
          baseSize = const Size(29, 16);
          break;
      }
    }

    final double width = baseSize.width * scale;
    final double height = baseSize.height * scale;

    // Allocated bounding box for rotated pill so it doesn't clip
    final double maxDim = math.max(width, height) * 1.35;

    final Widget pillWidget = CustomPaint(
      size: Size(width, height),
      painter: _PillPainter(color: color, shape: shape, isMini: isMini),
    );

    if (!rotate) {
      return SizedBox(
        width: width,
        height: height,
        child: Center(child: pillWidget),
      );
    }

    return SizedBox(
      width: maxDim,
      height: maxDim,
      child: Center(
        child: Transform.rotate(
          angle: -35.0 * (math.pi / 180.0), // -35 degrees rotation
          child: pillWidget,
        ),
      ),
    );
  }
}

class _PillPainter extends CustomPainter {
  const _PillPainter({
    required this.color,
    required this.shape,
    required this.isMini,
  });

  final Color color;
  final PillShape shape;
  final bool isMini;

  // Outline per demo spec: thin dark stroke
  static const Color outlineColor = Color(0x4D000000); // rgba(0, 0, 0, 0.3)
  static const Color capsuleCapColor = Color(0xFFF5F2EA); // demo secondary half

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double borderWidth = isMini ? 1.0 : 1.5;

    final Paint borderPaint = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    if (isMini) {
      // Mini dot: horizontal capsule
      final RRect miniRRect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(size.height / 2),
      );
      final Paint fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawRRect(miniRRect, fillPaint);
      canvas.drawRRect(miniRRect, borderPaint);
      return;
    }

    switch (shape) {
      case PillShape.tablet:
        final Paint fillPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        final Offset center = Offset(size.width / 2, size.height / 2);
        final double radius =
            (math.min(size.width, size.height) - borderWidth) / 2;
        canvas.drawCircle(center, radius, fillPaint);
        canvas.drawCircle(center, radius, borderPaint);
        break;

      case PillShape.oval:
        final Paint fillPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        final Rect insetRect = rect.deflate(borderWidth / 2);
        canvas.drawOval(insetRect, fillPaint);
        canvas.drawOval(insetRect, borderPaint);
        break;

      case PillShape.capsule:
        final double radius = size.height / 2;
        final RRect capsuleRRect = RRect.fromRectAndRadius(
          rect.deflate(borderWidth / 2),
          Radius.circular(radius),
        );

        // Clip to capsule boundary for two-tone fill
        canvas.save();
        canvas.clipRRect(capsuleRRect);

        // Left half: Medicine color
        final Rect leftRect = Rect.fromLTWH(0, 0, size.width / 2, size.height);
        final Paint leftPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        canvas.drawRect(leftRect, leftPaint);

        // Right half: Pale cream cap (#F5F2EA)
        final Rect rightRect = Rect.fromLTWH(
          size.width / 2,
          0,
          size.width / 2,
          size.height,
        );
        final Paint rightPaint = Paint()
          ..color = capsuleCapColor
          ..style = PaintingStyle.fill;
        canvas.drawRect(rightRect, rightPaint);

        canvas.restore();

        // Outline around the capsule
        canvas.drawRRect(capsuleRRect, borderPaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _PillPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.shape != shape ||
        oldDelegate.isMini != isMini;
  }
}
