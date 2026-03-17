import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../geometry/point.dart';

/// Immutable circle data with precise clipping information
@immutable
class CircleInfo {
  final Point center;
  final double radius;
  final bool isClipped;
  final double clipAngle; // Angle from perpendicular to edge of visible arc
  final double distanceAlongPath;

  const CircleInfo({
    required this.center,
    required this.radius,
    this.isClipped = false,
    this.clipAngle = 0.0,
    this.distanceAlongPath = 0.0,
  });

  /// True if visibly clipped (not just barely)
  bool get isVisiblyClipped => isClipped && clipAngle > 0.001 && clipAngle < math.pi - 0.001;

  @override
  bool operator ==(Object other) =>
      other is CircleInfo &&
          center == other.center &&
          radius == other.radius &&
          isClipped == other.isClipped &&
          (clipAngle - other.clipAngle).abs() < 0.001;

  @override
  int get hashCode => Object.hash(center.hashCode, radius.hashCode, isClipped);
}