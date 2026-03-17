import '../../domain/geometry/point.dart';
import '../../domain/geometry/line.dart';
import 'view_flags.dart';

/// Immutable draw commands for painter
class RenderData {
  final List<Line> gridLines;
  final Line? bestFitLine;
  final List<Line> projectionLines;
  final List<Point> projectedPoints;
  final Point reducedPoint;
  final Point? p2Position;
  final List<Point> splinePath;
  final List<CircleRenderData> circles;
  final Line? clipBoundary;
  final List<ControlPointRenderData> controlPoints;
  final ViewFlags flags;

  const RenderData({
    required this.gridLines,
    this.bestFitLine,
    required this.projectionLines,
    required this.projectedPoints,
    required this.reducedPoint,
    this.p2Position,
    required this.splinePath,
    required this.circles,
    this.clipBoundary,
    required this.controlPoints,
    required this.flags,
  });
}

class CircleRenderData {
  final Point center;
  final double radius;
  final bool isClipped;
  final double clipStartAngle; // radians, 0 = +x axis
  final double clipEndAngle;   // radians, may be > 2π for wrap‑around

  const CircleRenderData({
    required this.center,
    required this.radius,
    this.isClipped = false,
    this.clipStartAngle = 0.0,
    this.clipEndAngle = 2 * 3.141592653589793,
  });
}

class ControlPointRenderData {
  final Point position;
  final String label;
  final bool isReduced;
  final bool isCandidate;
  final double radius;

  const ControlPointRenderData({
    required this.position,
    required this.label,
    this.isReduced = false,
    this.isCandidate = true,
    this.radius = 8.0,
  });
}