import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../application/telestration_provider.dart';

/// Kanvas coret video (Telestration) dengan Listener untuk membedakan stylus vs jari.
class TelestrationOverlay extends StatelessWidget {
  const TelestrationOverlay({
    super.key,
    required this.state,
    required this.currentVideoMs,
    required this.onStrokeStart,
    required this.onStrokeUpdate,
    required this.onStrokeEnd,
  });

  final TelestrationState state;
  final int currentVideoMs;
  final void Function(Offset normalizedPoint, int videoMs) onStrokeStart;
  final void Function(Offset normalizedPoint) onStrokeUpdate;
  final VoidCallback onStrokeEnd;

  bool _shouldAcceptPointer(PointerDeviceKind kind) {
    if (state.stylusOnly) {
      return kind == PointerDeviceKind.stylus ||
          kind == PointerDeviceKind.invertedStylus;
    }
    return kind == PointerDeviceKind.stylus ||
        kind == PointerDeviceKind.invertedStylus ||
        kind == PointerDeviceKind.touch ||
        kind == PointerDeviceKind.mouse;
  }

  Offset _normalize(Offset localPosition, Size size) {
    if (size.width <= 0 || size.height <= 0) return Offset.zero;
    return Offset(
      (localPosition.dx / size.width).clamp(0.0, 1.0),
      (localPosition.dy / size.height).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);

        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            if (!_shouldAcceptPointer(event.kind)) return;
            onStrokeStart(_normalize(event.localPosition, size), currentVideoMs);
          },
          onPointerMove: (event) {
            if (!_shouldAcceptPointer(event.kind)) return;
            onStrokeUpdate(_normalize(event.localPosition, size));
          },
          onPointerUp: (event) {
            if (!_shouldAcceptPointer(event.kind)) return;
            onStrokeEnd();
          },
          onPointerCancel: (event) {
            if (!_shouldAcceptPointer(event.kind)) return;
            onStrokeEnd();
          },
          child: CustomPaint(
            size: size,
            painter: _TelestrationPainter(
              strokes: state.strokes,
              activeStroke: state.activeStroke,
            ),
          ),
        );
      },
    );
  }
}

class _TelestrationPainter extends CustomPainter {
  const _TelestrationPainter({
    required this.strokes,
    required this.activeStroke,
  });

  final List<TelestrationStroke> strokes;
  final TelestrationStroke? activeStroke;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _drawStroke(canvas, size, stroke);
    }
    if (activeStroke != null) {
      _drawStroke(canvas, size, activeStroke!);
    }
  }

  void _drawStroke(Canvas canvas, Size size, TelestrationStroke stroke) {
    if (stroke.points.isEmpty) return;

    final paint = Paint()
      ..color = stroke.color
      ..strokeWidth = stroke.strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Offset toCanvas(Offset normalized) => Offset(
          normalized.dx * size.width,
          normalized.dy * size.height,
        );

    switch (stroke.tool) {
      case TelestrationTool.freehand:
        if (stroke.points.length == 1) {
          canvas.drawCircle(
            toCanvas(stroke.points.first),
            stroke.strokeWidth / 2,
            Paint()
              ..color = stroke.color
              ..style = PaintingStyle.fill,
          );
          return;
        }
        final path = Path()
          ..moveTo(
            toCanvas(stroke.points.first).dx,
            toCanvas(stroke.points.first).dy,
          );
        for (var i = 1; i < stroke.points.length; i++) {
          final p = toCanvas(stroke.points[i]);
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, paint);

      case TelestrationTool.box:
        if (stroke.points.length < 2) return;
        final rect = Rect.fromPoints(
          toCanvas(stroke.points.first),
          toCanvas(stroke.points.last),
        );
        canvas.drawRect(rect, paint);

      case TelestrationTool.circle:
        if (stroke.points.length < 2) return;
        final rect = Rect.fromPoints(
          toCanvas(stroke.points.first),
          toCanvas(stroke.points.last),
        );
        canvas.drawOval(rect, paint);

      case TelestrationTool.arrow:
        if (stroke.points.length < 2) return;
        final start = toCanvas(stroke.points.first);
        final end = toCanvas(stroke.points.last);
        canvas.drawLine(start, end, paint);

        // Gambar mata panah di titik ujung.
        final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
        const headLength = 18.0;
        const headAngle = math.pi / 6;

        final p1 = Offset(
          end.dx - headLength * math.cos(angle - headAngle),
          end.dy - headLength * math.sin(angle - headAngle),
        );
        final p2 = Offset(
          end.dx - headLength * math.cos(angle + headAngle),
          end.dy - headLength * math.sin(angle + headAngle),
        );

        final headPath = Path()
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(end.dx, end.dy)
          ..lineTo(p2.dx, p2.dy);
        canvas.drawPath(headPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TelestrationPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.activeStroke != activeStroke;
  }
}
