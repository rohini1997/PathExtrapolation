import 'dart:math' as math;
import 'point.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/geometry_constants.dart';

/// Immutable line segment with geometric properties
@immutable
class Line {
  final Point start;
  final Point end;

  const Line(this.start, this.end);

  Point get direction => (end - start).normalized;
  double get length => start.distanceTo(end);
  double get lengthSquared => start.distanceToSquared(end);
  Point get midpoint => (start + end) / 2.0;
  bool get isDegenerate => lengthSquared < GeometryConstants.epsilon;

  /// Total least squares best fit line through points
  /// Handles all orientations: horizontal, vertical, inclined
  static Line bestFit(List<Point> points) {
    if (points.isEmpty) {
      return const Line(Point.zero(), Point.unitX());
    }
    if (points.length == 1) {
      return Line(points[0], points[0] + const Point.unitX());
    }

    // Compute centroid
    var cx = 0.0, cy = 0.0;
    for (final p in points) {
      cx += p.x;
      cy += p.y;
    }
    cx /= points.length;
    cy /= points.length;
    final centroid = Point(cx, cy);

    // Compute covariance matrix
    var sxx = 0.0, sxy = 0.0, syy = 0.0;
    for (final p in points) {
      final dx = p.x - cx;
      final dy = p.y - cy;
      sxx += dx * dx;
      sxy += dx * dy;
      syy += dy * dy;
    }

    // Principal component analysis for dominant direction
    final trace = sxx + syy;
    final det = sxx * syy - sxy * sxy;
    final discriminant = trace * trace / 4.0 - det;

    Point direction;
    if (discriminant < 0 || discriminant < GeometryConstants.epsilon) {
      // Isotropic or numerical edge case
      direction = const Point.unitX();
    } else {
      final eigenvalue1 = trace / 2.0 + math.sqrt(discriminant);

      if (sxy.abs() > GeometryConstants.epsilon) {
        direction = Point(eigenvalue1 - syy, sxy).normalized;
      } else if (sxx > syy) {
        direction = const Point.unitX();
      } else {
        direction = const Point.unitY();
      }
    }

    // Handle vertical/horizontal edge cases
    if (direction.magnitudeSquared < GeometryConstants.epsilon) {
      direction = const Point.unitX();
    }

    // Project all points onto direction to find extents
    var minProj = double.infinity;
    var maxProj = double.negativeInfinity;

    for (final p in points) {
      final vec = p - centroid;
      final proj = vec.x * direction.x + vec.y * direction.y;
      minProj = math.min(minProj, proj);
      maxProj = math.max(maxProj, proj);
    }

    // Ensure minimum extent for degenerate distributions
    if (maxProj - minProj < GeometryConstants.epsilon) {
      maxProj = minProj + 1.0;
    }

    return Line(
      centroid + direction * minProj,
      centroid + direction * maxProj,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Line && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start.hashCode, end.hashCode);
}