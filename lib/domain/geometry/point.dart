import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/constants/geometry_constants.dart';
import '../../../core/utils/math_extensions.dart';

/// Immutable 2D point with pure geometric operations
@immutable
class Point {
  final double x;
  final double y;

  const Point(this.x, this.y);
  const Point.zero() : x = 0.0, y = 0.0;
  const Point.unitX() : x = 1.0, y = 0.0;
  const Point.unitY() : x = 0.0, y = 1.0;

  Offset toOffset() => Offset(x, y);

  Point operator +(Point other) => Point(x + other.x, y + other.y);
  Point operator -(Point other) => Point(x - other.x, y - other.y);
  Point operator *(double scalar) => Point(x * scalar, y * scalar);
  Point operator /(double scalar) => Point(x / scalar, y / scalar);

  double get magnitude => math.sqrt(x * x + y * y);
  double get magnitudeSquared => x * x + y * y;

  Point get normalized {
    final m = magnitude;
    if (m < GeometryConstants.epsilon) return const Point.zero();
    return Point(x / m, y / m);
  }

  /// Perpendicular vector (rotated 90° counter-clockwise)
  Point get perpendicular => Point(-y, x);

  double distanceTo(Point other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  double distanceToSquared(Point other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return dx * dx + dy * dy;
  }

  /// Project point onto infinite line through [lineStart] and [lineEnd]
  Point projectOntoLine(Point lineStart, Point lineEnd) {
    final lineVec = lineEnd - lineStart;
    final pointVec = this - lineStart;
    final lineLenSq = lineVec.magnitudeSquared;

    if (lineLenSq < GeometryConstants.epsilon) return lineStart;

    final t = (pointVec.x * lineVec.x + pointVec.y * lineVec.y) / lineLenSq;
    return lineStart + lineVec * t;
  }

  /// Project point onto line segment, clamped to endpoints
  Point projectOntoSegment(Point lineStart, Point lineEnd) {
    final lineVec = lineEnd - lineStart;
    final pointVec = this - lineStart;
    final lineLenSq = lineVec.magnitudeSquared;

    if (lineLenSq < GeometryConstants.epsilon) return lineStart;

    final t = (pointVec.x * lineVec.x + pointVec.y * lineVec.y) / lineLenSq;
    final clampedT = t.clamp01();
    return lineStart + lineVec * clampedT.toDouble();
  }

  @override
  String toString() => 'Point(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)})';

  @override
  bool operator ==(Object other) =>
      other is Point &&
          (x - other.x).abs() < GeometryConstants.distanceEpsilon &&
          (y - other.y).abs() < GeometryConstants.distanceEpsilon;

  @override
  int get hashCode => Object.hash(x.hashCode, y.hashCode);
}