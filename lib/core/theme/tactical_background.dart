import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Latar belakang grid taktis & garis lapangan futsal tipis (opacity ~0.04)
/// yang dibungkus RepaintBoundary agar ringan di 60-120fps.
class TacticalGridBackground extends StatelessWidget {
  const TacticalGridBackground({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.bgCanvas,
  });

  final Widget child;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _TacticalGridPainter(),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _TacticalGridPainter extends CustomPainter {
  const _TacticalGridPainter();

  static const double _gridSpacing = 40.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // Garis grid taktis tipis dengan opacity ~4%.
    final gridPaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (double x = 0; x <= size.width; x += _gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += _gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Garis lapangan futsal 2D tipis sebagai aksen latar belakang.
    final courtPaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final marginX = size.width * 0.05;
    final marginY = size.height * 0.12;
    final courtRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        marginX,
        marginY,
        size.width - marginX,
        size.height - marginY,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(courtRect, courtPaint);

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    canvas.drawLine(
      Offset(centerX, marginY),
      Offset(centerX, size.height - marginY),
      courtPaint,
    );

    final centerRadius = (size.height * 0.12).clamp(48.0, 96.0);
    canvas.drawCircle(Offset(centerX, centerY), centerRadius, courtPaint);

    final dotPaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, centerY), 5.0, dotPaint);

    final penaltyRadius = (size.height * 0.2).clamp(80.0, 160.0);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(marginX, centerY), radius: penaltyRadius),
      -1.5707963,
      3.1415926,
      false,
      courtPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width - marginX, centerY),
        radius: penaltyRadius,
      ),
      1.5707963,
      3.1415926,
      false,
      courtPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TacticalGridPainter oldDelegate) => false;
}
