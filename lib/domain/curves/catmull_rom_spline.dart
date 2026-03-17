import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../geometry/point.dart';
import 'spline_interface.dart';
import '../../core/constants/geometry_constants.dart';

/// Immutable Catmull-Rom spline with phantom point extension for smooth ends
@immutable
class CatmullRomSpline implements Spline {
  final List<Point> controlPoints;
  final double alpha;
  final int sampleCount;

  final List<Point> _samples;
  final List<double> _arcLengths;
  double _totalLength;

  CatmullRomSpline({
    required this.controlPoints,
    this.alpha = 0.5,
    this.sampleCount = GeometryConstants.defaultSampleCount,
  })  : _samples = _computeSamples(controlPoints, alpha, sampleCount),
        _arcLengths = [],
        _totalLength = 0.0 {
    var length = 0.0;
    final arcLengths = <double>[0.0];

    for (var i = 1; i < _samples.length; i++) {
      length += _samples[i - 1].distanceTo(_samples[i]);
      arcLengths.add(length);
    }

    _arcLengths.addAll(arcLengths);
    _totalLength = length;
  }

  /// Compute samples with phantom point extension for smooth curve ends
  static List<Point> _computeSamples(List<Point> controlPoints, double alpha, int count) {
    if (controlPoints.isEmpty) return [];
    if (controlPoints.length == 1) return List.filled(count + 1, controlPoints[0]);

    // Extend with phantom points for proper end tangents
    final extended = _extendControlPoints(controlPoints);

    final samples = <Point>[];
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      samples.add(_interpolate(extended, t, alpha, controlPoints.length));
    }
    return samples;
  }

  /// Add phantom points before first and after last control point
  /// This ensures the spline curves through all original points smoothly
  static List<Point> _extendControlPoints(List<Point> points) {
    if (points.length < 2) return points;

    final extended = <Point>[];

    // Phantom before start: P0 = P1 + (P1 - P2) = 2*P1 - P2
    // This creates smooth entry tangent at P1
    final startPhantom = points[0] * 2.0 - points[1];
    extended.add(startPhantom);

    // Original control points P1, P2, ..., Pn
    extended.addAll(points);

    // Phantom after end: P(n+1) = Pn + (Pn - P(n-1)) = 2*Pn - P(n-1)
    // This creates smooth exit tangent at Pn (FIXES P4-P5 straight line)
    final endPhantom = points.last * 2.0 - points[points.length - 2];
    extended.add(endPhantom);

    return extended;
  }

  /// Interpolate on extended points, mapping t to valid curve segments
  static Point _interpolate(List<Point> extended, double t, double alpha, int originalCount) {
    // With n original points, we have n-1 segments between them
    // Extended array has n+2 points (phantom + original + phantom)
    // Valid Catmull-Rom segments are indices 1 to n (the original points)

    final segments = originalCount - 1;
    if (segments <= 0) return extended[1];

    final segmentT = t * segments;
    final segment = segmentT.floor().clamp(0, segments - 1);
    final localT = (segmentT - segment).clamp(0.0, 1.0);

    // Map to extended array indices
    // segment 0 -> indices 0,1,2,3 (phantom,P1,P2,P3)
    // segment 1 -> indices 1,2,3,4 (P1,P2,P3,P4)
    // etc.
    final i = 1 + segment;

    final p0 = extended[i - 1];
    final p1 = extended[i];
    final p2 = extended[i + 1];
    final p3 = extended[i + 2];

    return _catmullRom(p0, p1, p2, p3, localT, alpha);
  }

  static double _getT(double t, double alpha, Point p0, Point p1) {
    final dist = p0.distanceTo(p1);
    return t + math.pow(dist, alpha).toDouble();
  }

  static Point _catmullRom(Point p0, Point p1, Point p2, Point p3, double t, double alpha) {
    // Centripetal parameterization for better curve quality
    final t0 = 0.0;
    final t1 = _getT(t0, alpha, p0, p1);
    final t2 = _getT(t1, alpha, p1, p2);
    final t3 = _getT(t2, alpha, p2, p3);

    // Avoid division by zero
    if ((t1 - t0).abs() < GeometryConstants.epsilon ||
        (t2 - t1).abs() < GeometryConstants.epsilon ||
        (t3 - t2).abs() < GeometryConstants.epsilon) {
      return p1 + (p2 - p1) * t;
    }

    final tt = t1 + (t2 - t1) * t;

    // First level interpolation
    final a1 = p0 * ((t1 - tt) / (t1 - t0)) + p1 * ((tt - t0) / (t1 - t0));
    final a2 = p1 * ((t2 - tt) / (t2 - t1)) + p2 * ((tt - t1) / (t2 - t1));
    final a3 = p2 * ((t3 - tt) / (t3 - t2)) + p3 * ((tt - t2) / (t3 - t2));

    // Second level interpolation
    final b1 = a1 * ((t2 - tt) / (t2 - t0)) + a2 * ((tt - t0) / (t2 - t0));
    final b2 = a2 * ((t3 - tt) / (t3 - t1)) + a3 * ((tt - t1) / (t3 - t1));

    // Final interpolation
    return b1 * ((t2 - tt) / (t2 - t1)) + b2 * ((tt - t1) / (t2 - t1));
  }

  @override
  List<Point> get samples => List.unmodifiable(_samples);

  @override
  double get totalLength => _totalLength;

  @override
  bool get isEmpty => _samples.isEmpty;

  @override
  bool get isSinglePoint => _samples.isNotEmpty && controlPoints.length == 1;

  @override
  Point get startPoint => _samples.isNotEmpty ? _samples.first : const Point.zero();

  @override
  Point get endPoint => _samples.isNotEmpty ? _samples.last : const Point.zero();

  @override
  Point pointAtDistance(double distance) {
    if (_samples.isEmpty) return const Point.zero();
    if (_samples.length == 1) return _samples[0];
    if (distance <= 0) return _samples.first;
    if (distance >= _totalLength) return _samples.last;

    // Binary search for correct segment
    var low = 0;
    var high = _arcLengths.length - 1;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (_arcLengths[mid] < distance) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }

    final index = math.max(1, low);
    final segmentStart = _arcLengths[index - 1];
    final segmentEnd = _arcLengths[index];
    final segmentLength = segmentEnd - segmentStart;

    if (segmentLength < GeometryConstants.epsilon) return _samples[index];

    final t = (distance - segmentStart) / segmentLength;
    return Point(
      _samples[index - 1].x + (_samples[index].x - _samples[index - 1].x) * t,
      _samples[index - 1].y + (_samples[index].y - _samples[index - 1].y) * t,
    );
  }

  @override
  Point tangentAtDistance(double distance, {double delta = 1.0}) {
    if (_totalLength < 2 * delta) {
      if (_samples.length < 2) return const Point(1.0, 0.0);
      return (_samples.last - _samples.first).normalized;
    }

    final d1 = (distance - delta).clamp(0.0, _totalLength);
    final d2 = (distance + delta).clamp(0.0, _totalLength);
    final p1 = pointAtDistance(d1);
    final p2 = pointAtDistance(d2);

    final tangent = p2 - p1;
    if (tangent.magnitudeSquared < GeometryConstants.epsilon) {
      return const Point(1.0, 0.0);
    }
    return tangent.normalized;
  }

  @override
  Point normalAtDistance(double distance, {double delta = 1.0}) {
    return tangentAtDistance(distance, delta: delta).perpendicular;
  }
}