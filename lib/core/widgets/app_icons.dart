import 'dart:math' as math;
import 'package:flutter/material.dart';

enum AppIconType {
  home,
  pill,
  chart,
  users,
  scan,
  bell,
  check,
  alert,
  phone,
  nav,
  doc,
  flame,
  gear,
  plus,
  back,
  chevron,
}

/// AppIcon renders the exact 14 line icons from medirem-demo.html (lines 88-89 & 208)
/// with 2 dp stroke, round caps and joins, viewBox 0 0 24 24.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.type, {
    super.key,
    this.size = 20.0,
    this.color,
    this.strokeWidth = 2.0,
  });

  final AppIconType type;
  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final Color iconColor =
        color ?? IconTheme.of(context).color ?? Colors.black;

    return CustomPaint(
      size: Size(size, size),
      painter: _AppIconPainter(
        type: type,
        color: iconColor,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _AppIconPainter extends CustomPainter {
  const _AppIconPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
  });

  final AppIconType type;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, scale);

    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (type) {
      case AppIconType.home:
        // M3 11l9-8 9 8v9a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z
        final Path path = Path()
          ..moveTo(3, 11)
          ..lineTo(12, 3)
          ..lineTo(21, 11)
          ..lineTo(21, 20)
          ..arcToPoint(const Offset(20, 21), radius: const Radius.circular(1))
          ..lineTo(15, 21)
          ..lineTo(15, 15)
          ..lineTo(9, 15)
          ..lineTo(9, 21)
          ..lineTo(4, 21)
          ..arcToPoint(const Offset(3, 20), radius: const Radius.circular(1))
          ..close();
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.pill:
        // rect x=2.5 y=8.5 w=19 h=7 rx=3.5 rotate(-45 12 12) + path M9.5 9.5l5 5
        canvas.save();
        canvas.translate(12, 12);
        canvas.rotate(-45 * math.pi / 180);
        canvas.translate(-12, -12);
        final RRect pillRRect = RRect.fromRectAndRadius(
          const Rect.fromLTWH(2.5, 8.5, 19, 7),
          const Radius.circular(3.5),
        );
        canvas.drawRRect(pillRRect, strokePaint);
        final Path divider = Path()
          ..moveTo(12, 8.5)
          ..lineTo(12, 15.5);
        canvas.drawPath(divider, strokePaint);
        canvas.restore();
        break;

      case AppIconType.chart:
        // M4 20V10M10 20V4M16 20v-7M22 20H2
        final Path path = Path()
          ..moveTo(4, 20)
          ..lineTo(4, 10)
          ..moveTo(10, 20)
          ..lineTo(10, 4)
          ..moveTo(16, 20)
          ..lineTo(16, 13)
          ..moveTo(22, 20)
          ..lineTo(2, 20);
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.users:
        // circle cx="9" cy="8" r="3.5"
        // path M2.5 20c0-3.5 3-6 6.5-6s6.5 2.5 6.5 6
        // circle cx="17.5" cy="9" r="2.5"
        // path M17 14c2.5 0 4.5 1.8 4.5 4.5
        canvas.drawCircle(const Offset(9, 8), 3.5, strokePaint);
        final Path body1 = Path()
          ..moveTo(2.5, 20)
          ..cubicTo(2.5, 16.5, 5.5, 14, 9, 14)
          ..cubicTo(12.5, 14, 15.5, 16.5, 15.5, 20);
        canvas.drawPath(body1, strokePaint);

        canvas.drawCircle(const Offset(17.5, 9), 2.5, strokePaint);
        final Path body2 = Path()
          ..moveTo(17, 14)
          ..cubicTo(19.5, 14, 21.5, 15.8, 21.5, 18.5);
        canvas.drawPath(body2, strokePaint);
        break;

      case AppIconType.scan:
        // M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M4 12h16
        final Path path = Path()
          // Top-left
          ..moveTo(4, 8)
          ..lineTo(4, 5)
          ..arcToPoint(const Offset(5, 4), radius: const Radius.circular(1))
          ..lineTo(8, 4)
          // Top-right
          ..moveTo(16, 4)
          ..lineTo(19, 4)
          ..arcToPoint(const Offset(20, 5), radius: const Radius.circular(1))
          ..lineTo(20, 8)
          // Bottom-right
          ..moveTo(20, 16)
          ..lineTo(20, 19)
          ..arcToPoint(const Offset(19, 20), radius: const Radius.circular(1))
          ..lineTo(16, 20)
          // Bottom-left
          ..moveTo(8, 20)
          ..lineTo(5, 20)
          ..arcToPoint(const Offset(4, 19), radius: const Radius.circular(1))
          ..lineTo(4, 16)
          // Center scan beam
          ..moveTo(4, 12)
          ..lineTo(20, 12);
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.bell:
        // M6 9a6 6 0 0 1 12 0c0 6 2 7 2 7H4s2-1 2-7M10 20a2 2 0 0 0 4 0
        final Path bellPath = Path()
          ..moveTo(6, 9)
          ..arcToPoint(const Offset(18, 9), radius: const Radius.circular(6))
          ..cubicTo(18, 15, 20, 16, 20, 16)
          ..lineTo(4, 16)
          ..cubicTo(4, 16, 6, 15, 6, 9);
        canvas.drawPath(bellPath, strokePaint);
        final Path clapper = Path()
          ..moveTo(10, 20)
          ..arcToPoint(
            const Offset(14, 20),
            radius: const Radius.circular(2),
            clockwise: false,
          );
        canvas.drawPath(clapper, strokePaint);
        break;

      case AppIconType.check:
        // M4 12l5 5L20 6
        final Path path = Path()
          ..moveTo(4, 12)
          ..lineTo(9, 17)
          ..lineTo(20, 6);
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.alert:
        // M12 3l10 18H2zM12 10v5M12 18v.5
        final Path triangle = Path()
          ..moveTo(12, 3)
          ..lineTo(22, 21)
          ..lineTo(2, 21)
          ..close();
        canvas.drawPath(triangle, strokePaint);
        final Path exclamation = Path()
          ..moveTo(12, 10)
          ..lineTo(12, 15)
          ..moveTo(12, 18)
          ..lineTo(12, 18.5);
        canvas.drawPath(exclamation, strokePaint);
        break;

      case AppIconType.phone:
        // M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a1 1 0 0 1-1 1A16 16 0 0 1 4 5a1 1 0 0 1 1-1z
        final Path path = Path()
          ..moveTo(5, 4)
          ..lineTo(9, 4)
          ..lineTo(11, 9)
          ..lineTo(8.5, 10.5)
          ..cubicTo(9.5, 12.5, 11.5, 14.5, 13.5, 15.5)
          ..lineTo(15, 13)
          ..lineTo(20, 15)
          ..lineTo(20, 19)
          ..arcToPoint(const Offset(19, 20), radius: const Radius.circular(1))
          ..cubicTo(10.7, 20, 4, 13.3, 4, 5)
          ..arcToPoint(const Offset(5, 4), radius: const Radius.circular(1))
          ..close();
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.nav:
        // M3 11l18-8-8 18-2-8z
        final Path path = Path()
          ..moveTo(3, 11)
          ..lineTo(21, 3)
          ..lineTo(13, 21)
          ..lineTo(11, 13)
          ..close();
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.doc:
        // M6 3h8l5 5v13H6zM14 3v5h5M9 13h7M9 17h7
        final Path path = Path()
          ..moveTo(6, 3)
          ..lineTo(14, 3)
          ..lineTo(19, 8)
          ..lineTo(19, 21)
          ..lineTo(6, 21)
          ..close()
          ..moveTo(14, 3)
          ..lineTo(14, 8)
          ..lineTo(19, 8)
          ..moveTo(9, 13)
          ..lineTo(16, 13)
          ..moveTo(9, 17)
          ..lineTo(16, 17);
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.flame:
        // M12 3c1 4 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-6 1-9z
        final Path path = Path()
          ..moveTo(12, 3)
          ..cubicTo(13, 7, 17, 8, 17, 13)
          ..cubicTo(17, 17, 14.8, 18, 12, 18)
          ..cubicTo(9.2, 18, 7, 17, 7, 13)
          ..cubicTo(7, 11, 8, 10, 9, 9)
          ..cubicTo(9, 11, 10, 12, 11, 12)
          ..cubicTo(11, 9, 10, 6, 12, 3)
          ..close();
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.gear:
        // Sliders icon per Spec 3.11 & demo:
        // M4 7h9M17 7h3M4 17h3M11 17h9 + circles (15,7 r=2) & (9,17 r=2)
        final Path sliders = Path()
          ..moveTo(4, 7)
          ..lineTo(13, 7)
          ..moveTo(17, 7)
          ..lineTo(20, 7)
          ..moveTo(4, 17)
          ..lineTo(7, 17)
          ..moveTo(11, 17)
          ..lineTo(20, 17);
        canvas.drawPath(sliders, strokePaint);
        canvas.drawCircle(const Offset(15, 7), 2, strokePaint);
        canvas.drawCircle(const Offset(9, 17), 2, strokePaint);
        break;

      case AppIconType.plus:
        // M12 5v14M5 12h14
        final Path path = Path()
          ..moveTo(12, 5)
          ..lineTo(12, 19)
          ..moveTo(5, 12)
          ..lineTo(19, 12);
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.back:
        // M15 6l-6 6 6 6
        final Path path = Path()
          ..moveTo(15, 6)
          ..lineTo(9, 12)
          ..lineTo(15, 18);
        canvas.drawPath(path, strokePaint);
        break;

      case AppIconType.chevron:
        // M9 6l6 6-6 6
        final Path path = Path()
          ..moveTo(9, 6)
          ..lineTo(15, 12)
          ..lineTo(9, 18);
        canvas.drawPath(path, strokePaint);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AppIconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
