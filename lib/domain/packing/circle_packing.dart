import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../geometry/point.dart';
import '../curves/spline_interface.dart';
import '../../core/constants/geometry_constants.dart';

/// Holds information about a single circle in the packing.
@immutable
class CircleInfo {
  final Point center;
  final double radius;
  final bool isClipped;         // Whether this circle is the last (clipped) one
  final double clipStartAngle;  // Start angle of the visible arc (radians, 0 = +x)
  final double clipEndAngle;    // End angle of the visible arc (radians)
  final double distanceAlongPath; // Arc length distance from path start to center

  const CircleInfo({
    required this.center,
    required this.radius,
    required this.isClipped,
    required this.clipStartAngle,
    required this.clipEndAngle,
    required this.distanceAlongPath,
  });

  // Helper for creating a full (unclipped) circle
  factory CircleInfo.full({
    required Point center,
    required double radius,
    required double distanceAlongPath,
  }) {
    return CircleInfo(
      center: center,
      radius: radius,
      isClipped: false,
      clipStartAngle: 0,
      clipEndAngle: 2 * math.pi,
      distanceAlongPath: distanceAlongPath,
    );
  }

  /// Compatibility getter for the renderer – indicates whether the circle
  /// is the final clipped one.
  bool get isVisiblyClipped => isClipped;
}

@immutable
class CirclePacking {
  final List<CircleInfo> circles;
  final double totalLength;
  final double circleDiameter;

  const CirclePacking({
    required this.circles,
    required this.totalLength,
    required this.circleDiameter,
  });

  static const CirclePacking empty = CirclePacking(
    circles: [],
    totalLength: 0,
    circleDiameter: 0,
  );

  /// Computes the circle packing along the given spline.
  /// Circles are placed edge‑to‑edge (centers distance = diameter).
  /// The first circle is positioned so that its boundary passes through the path start.
  /// The last circle is clipped exactly at the path end by a line perpendicular to the path.
  static CirclePacking compute({
    required Spline spline,
    required double circleDiameter,
  }) {
    if (spline.isEmpty || circleDiameter <= GeometryConstants.epsilon) {
      return empty;
    }

    final radius = circleDiameter / 2;
    final totalLength = spline.totalLength;
    final startPoint = spline.pointAtDistance(0);
    final endPoint = spline.pointAtDistance(totalLength);

    // ----- 1. First circle: center such that distance to startPoint == radius -----
    final double firstS = _findPointAtDistanceFromFixed(
      spline: spline,
      fixedPoint: startPoint,
      targetDistance: radius,
      low: 0,
      high: totalLength,
      fromStart: true, // we want a point after the start
    );
    if (firstS.isNaN) return empty; // No valid start circle (radius too large)

    final firstCenter = spline.pointAtDistance(firstS);
    final circles = <CircleInfo>[
      CircleInfo.full(
        center: firstCenter,
        radius: radius,
        distanceAlongPath: firstS,
      ),
    ];

    // ----- 2. Pack full circles edge‑to‑edge -----
    double currentS = firstS;
    while (true) {
      final nextS = _findNextCenter(
        spline: spline,
        fromPoint: circles.last.center,
        fromS: currentS,
        targetDistance: circleDiameter,
        high: totalLength,
      );
      if (nextS.isNaN || nextS >= totalLength) break;

      // Check if the next circle would start after the end? Not needed, we clip later.
      circles.add(CircleInfo.full(
        center: spline.pointAtDistance(nextS),
        radius: radius,
        distanceAlongPath: nextS,
      ));
      currentS = nextS;
    }

    // ----- 3. Clip the last circle at the path end -----
    if (circles.isNotEmpty) {
      final last = circles.last;
      final Point center = last.center;
      final Point end = endPoint;
      final Vector2 tangent = _getTangentAtEnd(spline); // unit vector at end
      final Vector2 normal = Vector2(-tangent.dy, tangent.dx as double); // perpendicular

      // Solve for the two intersection angles of the circle with the clipping line:
      // (center + r*(cosθ, sinθ) - end) · tangent = 0
      // We'll compute the angular range that lies in the half‑plane (p - end)·tangent <= 0
      final double dx = center.x - end.x;
      final double dy = center.y - end.y;
      final double b = dx * tangent.dx + dy * tangent.dy; // (C - E)·T
      final double c = radius; // actually r * (cosθ, sinθ)·T = r * cos(θ - φ) where φ is angle of T
      // Let φ = atan2(tangent.dy, tangent.dx)
      final double phi = math.atan2(tangent.dy as num, tangent.dx as num);
      // Equation becomes: b + r * cos(θ - φ) = 0  =>  cos(θ - φ) = -b/r
      final double arg = -b / radius;
      if (arg.abs() <= 1.0) {
        final double delta = math.acos(arg.clamp(-1.0, 1.0));
        final double theta1 = phi + delta;
        final double theta2 = phi - delta;

        // Determine which angular interval satisfies (p - E)·T <= 0
        // We test a point in the middle of each arc.
        List<double> angles = [theta1, theta2]..sort();
        double mid1 = (angles[0] + angles[1]) / 2;
        double mid2 = (angles[1] + angles[0] + 2 * math.pi) / 2;

        bool keepFirst = _isPointOnKeepSide(center, radius, mid1, end, tangent);
        bool keepSecond = _isPointOnKeepSide(center, radius, mid2, end, tangent);

        double startAngle, endAngle;
        if (keepFirst && !keepSecond) {
          // Keep the arc from angles[0] to angles[1]
          startAngle = angles[0];
          endAngle = angles[1];
        } else if (!keepFirst && keepSecond) {
          // Keep the complementary arc
          startAngle = angles[1];
          endAngle = angles[0] + 2 * math.pi;
        } else {
          // Should not happen – either full circle or none
          startAngle = 0;
          endAngle = 2 * math.pi;
        }

        // Replace the last circle with a clipped version
        circles[circles.length - 1] = CircleInfo(
          center: center,
          radius: radius,
          isClipped: true,
          clipStartAngle: startAngle,
          clipEndAngle: endAngle,
          distanceAlongPath: last.distanceAlongPath,
        );
      } else {
        // No intersection – entire circle is on one side. If b <= 0, it's entirely before end, so no clip.
        // If b > 0, it's entirely after – but that shouldn't happen because center is before end along path.
        // We leave it unclipped (or could clip entirely).
        if (b > 0) {
          // Entire circle is beyond end – draw nothing? But we keep it for debugging.
          circles[circles.length - 1] = CircleInfo(
            center: center,
            radius: radius,
            isClipped: true,
            clipStartAngle: 0,
            clipEndAngle: 0,
            distanceAlongPath: last.distanceAlongPath,
          );
        }
      }
    }

    return CirclePacking(
      circles: circles,
      totalLength: totalLength,
      circleDiameter: circleDiameter,
    );
  }

  /// Binary search for a point on the spline (between low and high) such that
  /// the Euclidean distance to [fixedPoint] equals [targetDistance].
  /// If [fromStart] is true, we search in [low, high] assuming distance increases from low.
  /// Otherwise we assume distance decreases (not used here).
  static double _findPointAtDistanceFromFixed({
    required Spline spline,
    required Point fixedPoint,
    required double targetDistance,
    required double low,
    required double high,
    bool fromStart = true,
  }) {
    double bestS = double.nan;
    double bestError = double.infinity;
    for (int i = 0; i < 20; i++) {
      final mid = (low + high) / 2;
      final p = spline.pointAtDistance(mid);
      final dx = p.x - fixedPoint.x;
      final dy = p.y - fixedPoint.y;
      final dist = math.sqrt(dx * dx + dy * dy);
      final error = (dist - targetDistance).abs();
      if (error < bestError) {
        bestError = error;
        bestS = mid;
      }
      if (error < 1e-6) break;

      if (fromStart) {
        if (dist < targetDistance) {
          low = mid;
        } else {
          high = mid;
        }
      } else {
        // For decreasing distance case (not used)
        if (dist > targetDistance) {
          low = mid;
        } else {
          high = mid;
        }
      }
    }
    return bestError < 1e-3 ? bestS : double.nan;
  }

  /// Binary search for the next center on the spline (starting from [fromS])
  /// such that the distance to [fromPoint] equals [targetDistance].
  static double _findNextCenter({
    required Spline spline,
    required Point fromPoint,
    required double fromS,
    required double targetDistance,
    required double high,
  }) {
    double low = fromS;
    double bestS = double.nan;
    double bestError = double.infinity;
    for (int i = 0; i < 20; i++) {
      final mid = (low + high) / 2;
      final p = spline.pointAtDistance(mid);
      final dx = p.x - fromPoint.x;
      final dy = p.y - fromPoint.y;
      final dist = math.sqrt(dx * dx + dy * dy);
      final error = (dist - targetDistance).abs();
      if (error < bestError) {
        bestError = error;
        bestS = mid;
      }
      if (error < 1e-6) break;

      if (dist < targetDistance) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return bestError < 1e-3 ? bestS : double.nan;
  }

  /// Approximate unit tangent vector at the end of the spline.
  static Vector2 _getTangentAtEnd(Spline spline) {
    const double eps = 1e-4;
    final double total = spline.totalLength;
    final Point p1 = spline.pointAtDistance(total - eps);
    final Point p2 = spline.pointAtDistance(total);
    final double dx = p2.x - p1.x;
    final double dy = p2.y - p1.y;
    final double len = math.sqrt(dx * dx + dy * dy);
    if (len < 1e-6) return Vector2(1, 0); // fallback
    return Vector2(dx / len, dy / len);
  }

  /// Test whether a point on the circle at given angle lies in the keep half‑plane.
  static bool _isPointOnKeepSide(Point center, double r, double angle, Point end, Vector2 tangent) {
    final double x = center.x + r * math.cos(angle);
    final double y = center.y + r * math.sin(angle);
    final double dot = (x - end.x) * tangent.dx + (y - end.y) * tangent.dy;
    return dot <= 0; // keep side is where (p - end)·tangent <= 0
  }

  /// Smooth animation for circle progression (shows first n circles).
  CirclePacking withAnimationProgress(double progress) {
    if (progress <= 0) {
      return CirclePacking(
        circles: [],
        totalLength: totalLength,
        circleDiameter: circleDiameter,
      );
    }
    if (progress >= 1) return this;

    final exactCount = circles.length * progress;
    final full = exactCount.floor();
    final partial = exactCount - full;
    final visible = partial > 0.01 ? full + 1 : full;

    return CirclePacking(
      circles: circles.sublist(0, visible.clamp(0, circles.length)),
      totalLength: totalLength,
      circleDiameter: circleDiameter,
    );
  }
}

/// Simple 2D vector helper (used internally).
class Vector2 {
  final double x, y;
  const Vector2(this.x, this.y);
  double get dx => x;
  double get dy => y;

}