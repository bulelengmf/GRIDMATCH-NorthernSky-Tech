import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/logic/halftime_insight.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../tagger/application/match_clock_provider.dart';

/// Peta lapangan futsal 2D horizontal untuk menaruh dan membuka pin kejadian.
class ManualCourtMap extends StatelessWidget {
  const ManualCourtMap({
    super.key,
    required this.events,
    required this.onCourtTap,
    required this.onPinTap,
    this.directionLabel,
  });

  final List<MatchEventRecord> events;
  final void Function(double courtX, double courtY) onCourtTap;
  final ValueChanged<MatchEventRecord> onPinTap;
  final String? directionLabel;

  @override
  Widget build(BuildContext context) {
    final pinnedEvents = events
        .where((e) => e.courtX != null && e.courtY != null)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return GestureDetector(
          onTapUp: (details) {
            if (width <= 0 || height <= 0) return;
            final x = (details.localPosition.dx / width).clamp(0.0, 1.0);
            final y = (details.localPosition.dy / height).clamp(0.0, 1.0);
            onCourtTap(x, y);
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.button),
              border: Border.all(color: AppColors.restartPrimary, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.button - 2),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    size: Size(width, height),
                    painter: _FutsalCourtPainter(),
                  ),
                  if (directionLabel != null)
                    Positioned(
                      top: 8,
                      left: 12,
                      child: IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.bgSurface.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                directionLabel!,
                                style: AppTypography.badgeChipLabel.copyWith(
                                  fontSize: 10,
                                  color: AppColors.restartPrimary,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.east,
                                size: 12,
                                color: AppColors.restartPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  for (final event in pinnedEvents)
                    Positioned(
                      left: (event.courtX! * width - 26).clamp(
                        2.0,
                        (width - 54).clamp(2.0, width),
                      ),
                      top: (event.courtY! * height - 13).clamp(
                        2.0,
                        (height - 28).clamp(2.0, height),
                      ),
                      child: _CourtCapsulePin(
                        event: event,
                        onTap: () => onPinTap(event),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CourtCapsulePin extends StatelessWidget {
  const _CourtCapsulePin({
    required this.event,
    required this.onTap,
  });

  final MatchEventRecord event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fillColor = HalftimeInsightEngine.colorForEvent(event);
    final isHome = event.team == 'home';
    final teamRingColor =
        isHome ? AppColors.homeToggle : AppColors.opponentToggle;
    final useDarkText = fillColor == AppColors.goalPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: '${event.label} (${formatClockMs(event.clockMs)})',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: teamRingColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.22),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                event.label.substring(0, 1).toUpperCase(),
                style: AppTypography.badgeChipLabel.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: useDarkText
                      ? AppColors.textPrimary
                      : AppColors.bgSurface,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                formatClockMs(event.clockMs),
                style: AppTypography.badgeChipLabel.copyWith(
                  fontSize: 10,
                  color: useDarkText
                      ? AppColors.textPrimary
                      : AppColors.bgSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FutsalCourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = AppColors.courtSurface;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final linePaint = Paint()
      ..color = AppColors.restartPrimary.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    const margin = 10.0;
    final courtRect = Rect.fromLTWH(
      margin,
      margin,
      size.width - margin * 2,
      size.height - margin * 2,
    );

    // Garis luar lapangan
    canvas.drawRect(courtRect, linePaint);

    // Garis tengah & lingkaran tengah
    final centerX = courtRect.center.dx;
    final centerY = courtRect.center.dy;
    canvas.drawLine(
      Offset(centerX, courtRect.top),
      Offset(centerX, courtRect.bottom),
      linePaint,
    );
    final centerRadius = courtRect.height * 0.16;
    canvas.drawCircle(Offset(centerX, centerY), centerRadius, linePaint);

    // Area penalti kiri & kanan (D-arc) + gawang
    final penaltyRadius = courtRect.height * 0.30;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(courtRect.left, centerY),
        radius: penaltyRadius,
      ),
      -math.pi / 2,
      math.pi,
      false,
      linePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(courtRect.right, centerY),
        radius: penaltyRadius,
      ),
      math.pi / 2,
      math.pi,
      false,
      linePaint,
    );

    // Titik tengah, titik penalti 6m & 10m
    final dotPaint = Paint()
      ..color = AppColors.restartPrimary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, centerY), 3.5, dotPaint);
    canvas.drawCircle(
      Offset(courtRect.left + courtRect.width * 0.15, centerY),
      3,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(courtRect.right - courtRect.width * 0.15, centerY),
      3,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(courtRect.left + courtRect.width * 0.25, centerY),
      2.5,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(courtRect.right - courtRect.width * 0.25, centerY),
      2.5,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
