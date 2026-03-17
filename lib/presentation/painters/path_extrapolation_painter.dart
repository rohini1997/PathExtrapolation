import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/geometry/line.dart';
import '../state/render_data.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/geometry/point.dart';

class PathExtrapolationPainter extends CustomPainter {
  final RenderData data;

  PathExtrapolationPainter({required this.data}) : super();

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas);
    if (data.flags.showProjection) _drawProjection(canvas);
    _drawSpline(canvas);
    if (data.flags.showCircles) _drawCircles(canvas);
    if (data.flags.showClipBoundary) _drawClipBoundary(canvas);
    _drawControlPoints(canvas);
  }

  void _drawGrid(Canvas canvas) {
    final paint = Paint()
      ..color = AppConstants.gridColor.withOpacity(0.3)
      ..strokeWidth = 1.0;
    for (final line in data.gridLines) {
      canvas.drawLine(Offset(line.start.x, line.start.y), Offset(line.end.x, line.end.y), paint);
    }
  }

  void _drawProjection(Canvas canvas) {
    if (data.projectionLines.isEmpty) return;

    final linePaint = Paint()
      ..color = AppConstants.accentColor.withOpacity(0.5)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final projPaint = Paint()
      ..color = AppConstants.accentColor.withOpacity(0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final projPointPaint = Paint()
      ..color = AppConstants.accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    if (data.bestFitLine != null) {
      final Line line = data.bestFitLine!;
      canvas.drawLine(Offset(line.start.x, line.start.y), Offset(line.end.x, line.end.y), linePaint);
    }

    for (var i = 1; i < data.projectionLines.length; i++) {
      final Line line = data.projectionLines[i];
      canvas.drawLine(Offset(line.start.x, line.start.y), Offset(line.end.x, line.end.y), projPaint);
    }

    for (final Point point in data.projectedPoints) {
      canvas.drawCircle(Offset(point.x, point.y), 5.0, projPointPaint);
    }

    if (data.p2Position != null) {
      final Point p2 = data.p2Position!;
      canvas.drawCircle(Offset(p2.x, p2.y), 8.0,
          Paint()..color = AppConstants.goldColor..style = PaintingStyle.stroke..strokeWidth = 2.0);
    }

    final Point p1 = data.reducedPoint;
    canvas.drawCircle(Offset(p1.x, p1.y), 14.0,
        Paint()..color = AppConstants.splineColor..style = PaintingStyle.stroke..strokeWidth = 3.0);
  }

  void _drawSpline(Canvas canvas) {
    if (data.splinePath.length < 2) return;

    final path = Path();
    final Point first = data.splinePath[0];
    path.moveTo(first.x, first.y);

    for (var i = 1; i < data.splinePath.length; i++) {
      final Point p = data.splinePath[i];
      path.lineTo(p.x, p.y);
    }

    canvas.drawPath(path, Paint()
      ..color = AppConstants.splineColor.withOpacity(0.3)
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);

    canvas.drawPath(path, Paint()
      ..color = AppConstants.splineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);
  }

  void _drawCircles(Canvas canvas) {
    final fillPaint = Paint()
      ..color = AppConstants.accentColor.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = AppConstants.goldColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final circle in data.circles) {
      final center = Offset(circle.center.x, circle.center.y);
      final rect = Rect.fromCircle(center: center, radius: circle.radius);

      if (!circle.isClipped) {
        // Full circle
        canvas.drawCircle(center, circle.radius, fillPaint);
        canvas.drawCircle(center, circle.radius, strokePaint);
      } else {
        // Clipped circle: draw the filled segment (arc + chord)
        final startAngle = circle.clipStartAngle;
        final endAngle = circle.clipEndAngle;
        // Ensure sweep positive (should be positive by construction)
        double sweep = endAngle - startAngle;
        if (sweep < 0) sweep += 2 * math.pi;

        // Compute chord endpoints
        final p1 = Offset(
          circle.center.x + circle.radius * math.cos(startAngle),
          circle.center.y + circle.radius * math.sin(startAngle),
        );
        final p2 = Offset(
          circle.center.x + circle.radius * math.cos(endAngle),
          circle.center.y + circle.radius * math.sin(endAngle),
        );

        // Build filled path: arc + chord
        final Path clipPath = Path()
          ..moveTo(p1.dx, p1.dy)
          ..arcTo(rect, startAngle, sweep, false)
          ..lineTo(p1.dx, p1.dy)
          ..close();

        canvas.drawPath(clipPath, fillPaint);

        // Draw the arc outline separately
        canvas.drawArc(rect, startAngle, sweep, false, strokePaint);
      }
    }
  }

  void _drawClipBoundary(Canvas canvas) {
    if (data.clipBoundary == null) return;
    final Line boundary = data.clipBoundary!;
    canvas.drawLine(
      Offset(boundary.start.x, boundary.start.y),
      Offset(boundary.end.x, boundary.end.y),
      Paint()..color = AppConstants.clipBoundaryColor..strokeWidth = 2.0..style = PaintingStyle.stroke,
    );
  }

  void _drawControlPoints(Canvas canvas) {
    for (final ControlPointRenderData cp in data.controlPoints) {
      final Point pos = cp.position;

      if (cp.isCandidate) {
        final bool isSelected = cp.isReduced;
        canvas.drawCircle(Offset(pos.x, pos.y), cp.radius,
            Paint()
              ..color = isSelected ? AppConstants.selectedColor : AppConstants.candidateColor
              ..strokeWidth = isSelected ? 3.0 : 2.0
              ..style = PaintingStyle.stroke);

        if (isSelected) {
          canvas.drawCircle(Offset(pos.x, pos.y), 6.0, Paint()..color = AppConstants.selectedColor);
        }
      } else {
        canvas.drawCircle(Offset(pos.x, pos.y), cp.radius, Paint()..color = AppConstants.panelColor);
        canvas.drawCircle(Offset(pos.x, pos.y), cp.radius,
            Paint()
              ..color = cp.isReduced ? AppConstants.selectedColor : AppConstants.goldColor
              ..strokeWidth = 3.0
              ..style = PaintingStyle.stroke);
      }

      final textSpan = TextSpan(
        text: cp.label,
        style: TextStyle(
          color: cp.isCandidate
              ? (cp.isReduced ? AppConstants.selectedColor : AppConstants.candidateColor)
              : (cp.isReduced ? AppConstants.selectedColor : AppConstants.goldColor),
          fontSize: cp.isReduced ? 14.0 : 12.0,
          fontWeight: FontWeight.bold,
          backgroundColor: AppConstants.backgroundColor,
        ),
      );
      final textPainter = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
      textPainter.layout();
      final labelOffset = cp.isCandidate
          ? Offset(pos.x - textPainter.width / 2.0, pos.y + (cp.isReduced ? 20.0 : 25.0))
          : Offset(pos.x - textPainter.width / 2.0, pos.y - 30.0);
      textPainter.paint(canvas, labelOffset);
    }
  }

  @override
  bool shouldRepaint(covariant PathExtrapolationPainter old) => old.data != data;
}