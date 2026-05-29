import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class OrbitLogo extends StatelessWidget {
  const OrbitLogo({super.key, this.size = 92, this.showGlow = true});

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _JihcLogoPainter(
          color: AppColors.logoBlue,
          showGlow: showGlow,
        ),
      ),
    );
  }
}

class _JihcLogoPainter extends CustomPainter {
  const _JihcLogoPainter({required this.color, required this.showGlow});

  final Color color;
  final bool showGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final stroke = side * 0.075;
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;

    if (showGlow) {
      canvas.drawCircle(
        center,
        side * 0.43,
        Paint()
          ..color = color.withValues(alpha: 0.18)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.12),
      );
    }

    final outer = Rect.fromCircle(center: center, radius: side * 0.38);
    final inner = Rect.fromCircle(center: center, radius: side * 0.27);

    canvas.drawArc(outer, -1.74, -3.55, false, arcPaint);
    canvas.drawArc(outer, -0.22, 1.56, false, arcPaint);
    canvas.drawArc(inner, -2.36, 3.86, false, arcPaint);
    canvas.drawArc(inner, -0.24, 1.63, false, arcPaint);

    canvas.drawCircle(center, side * 0.075, dotPaint);
    canvas.drawCircle(
      center + Offset(side * 0.11, -side * 0.33),
      side * 0.045,
      dotPaint,
    );
    canvas.drawCircle(
      center + Offset(-side * 0.24, -side * 0.08),
      side * 0.045,
      dotPaint,
    );
    canvas.drawCircle(
      center + Offset(-side * 0.07, side * 0.31),
      side * 0.045,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _JihcLogoPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.showGlow != showGlow;
  }
}
