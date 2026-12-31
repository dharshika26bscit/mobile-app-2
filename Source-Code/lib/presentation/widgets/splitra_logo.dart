import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Custom geometric Splitra logo mark representing shared splits converging.
class SplitraLogo extends StatelessWidget {
  const SplitraLogo({
    super.key,
    this.size = 88,
    this.onDark = true,
    this.showShadow = true,
  });

  final double size;
  final bool onDark;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: onDark
              ? const [Color(0xFFFFFFFF), Color(0xFFE6F6F3)]
              : const [AppColors.secondary, AppColors.primaryDeep],
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: onDark
                      ? Colors.black.withValues(alpha: 0.22)
                      : AppColors.primaryDeep.withValues(alpha: 0.28),
                  blurRadius: size * 0.34,
                  offset: Offset(0, size * 0.14),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _SplitraMarkPainter(onDark: onDark),
      ),
    );
  }
}

class _SplitraMarkPainter extends CustomPainter {
  const _SplitraMarkPainter({required this.onDark});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.5);
    final stroke = w * 0.11;

    final primaryPaint = Paint()
      ..color = onDark ? AppColors.primarySeed : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final secondaryPaint = Paint()
      ..color = onDark ? AppColors.secondary : Colors.white.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: w * 0.27);

    // Top-left & bottom-right split arcs forming a modern stylized "S".
    canvas.drawArc(
      rect.shift(Offset(-w * 0.04, -h * 0.05)),
      math.pi * 0.75,
      math.pi * 1.15,
      false,
      primaryPaint,
    );
    canvas.drawArc(
      rect.shift(Offset(w * 0.04, h * 0.05)),
      -math.pi * 0.25,
      math.pi * 1.15,
      false,
      secondaryPaint,
    );

    // Warm amber accent node symbolizing connection.
    final dotPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.085, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _SplitraMarkPainter oldDelegate) =>
      oldDelegate.onDark != onDark;
}
