import 'dart:math' as math;
import '../../domain/geometry/point.dart';
import '../../domain/geometry/line.dart';
import '../../domain/algorithms/point_selection.dart';
import 'path_geometry.dart';
import 'render_data.dart';
import 'view_flags.dart';
import '../../core/constants/geometry_constants.dart';

/// Pure function: convert geometry to render commands
RenderData createRenderData({
  required PathGeometry geometry,
  required ViewFlags flags,
  required double animationProgress,
}) {
  // Grid lines
  final List<Line> gridLines = [];
  const extent = GeometryConstants.gridExtent;
  const spacing = GeometryConstants.gridSpacing;

  for (var x = 0.0; x < extent; x += spacing) {
    gridLines.add(Line(Point(x, 0.0), Point(x, extent)));
  }
  for (var y = 0.0; y < extent; y += spacing) {
    gridLines.add(Line(Point(0.0, y), Point(extent, y)));
  }

  // Projection visualization
  Line? referenceLine;
  final List<Line> projectionLines = [];
  final List<Point> projectedPoints = [];
  Point? p2Position;

  if (flags.showProjection && geometry.candidatePoints.length >= 2) {
    referenceLine = geometry.referenceLine;
    projectionLines.add(referenceLine!);

    final details = geometry.selectionDetails;
    if (details != null) {
      for (var i = 0; i < geometry.candidatePoints.length; i++) {
        final Point candidate = geometry.candidatePoints[i];
        final Point projected = details.allProjections[i];

        projectionLines.add(Line(candidate, projected));
        projectedPoints.add(projected);
      }
    }

    if (geometry.pathPoints.isNotEmpty) {
      p2Position = geometry.pathPoints[0];
    }
  }

  // Circle packing (with animation)
  final animatedPacking = geometry.circlePacking.withAnimationProgress(animationProgress);
  final List<CircleRenderData> circles = [];

  if (flags.showCircles) {
    for (final info in animatedPacking.circles) {
      if (info.isClipped) {
        circles.add(CircleRenderData(
          center: info.center,
          radius: info.radius,
          isClipped: true,
          clipStartAngle: info.clipStartAngle,
          clipEndAngle: info.clipEndAngle,
        ));
      } else {
        circles.add(CircleRenderData(
          center: info.center,
          radius: info.radius,
          isClipped: false,
        ));
      }
    }
  }

  // Clip boundary indicator (optional line at path end)
  Line? clipBoundary;
  if (flags.showClipBoundary && geometry.spline.totalLength > 0) {
    final Point end = geometry.spline.endPoint;
    final Point normal = geometry.spline.normalAtDistance(geometry.spline.totalLength);
    clipBoundary = Line(
      Point(end.x + normal.x * 50.0, end.y + normal.y * 50.0),
      Point(end.x - normal.x * 50.0, end.y - normal.y * 50.0),
    );
  }

  // Control points (candidates and path points)
  final List<ControlPointRenderData> controlPoints = [];

  final selectionDetails = geometry.selectionDetails;
  for (var i = 0; i < geometry.candidatePoints.length; i++) {
    final bool isSelected = selectionDetails?.selectedIndex == i;
    controlPoints.add(ControlPointRenderData(
      position: geometry.candidatePoints[i],
      label: 'C${i + 1}',
      isReduced: isSelected,
      isCandidate: true,
      radius: isSelected ? 10.0 : 8.0,
    ));
  }

  final labels = ['P1', 'P2', 'P3', 'P4', 'P5'];
  for (var i = 0; i < geometry.completePath.length; i++) {
    controlPoints.add(ControlPointRenderData(
      position: geometry.completePath[i],
      label: labels[i],
      isCandidate: false,
      isReduced: i == 0, // P1 is the reduced point
      radius: 10.0,
    ));
  }

  return RenderData(
    gridLines: gridLines,
    bestFitLine: referenceLine,
    projectionLines: projectionLines,
    projectedPoints: projectedPoints,
    reducedPoint: geometry.p1,
    p2Position: p2Position,
    splinePath: geometry.spline.samples,
    circles: circles,
    clipBoundary: clipBoundary,
    controlPoints: controlPoints,
    flags: flags,
  );
}