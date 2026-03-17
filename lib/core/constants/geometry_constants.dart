/// Tolerance values and defaults for geometric calculations
class GeometryConstants {
  const GeometryConstants._();

  /// Epsilon for zero comparisons
  static const double epsilon = 1e-10;

  /// Epsilon for distance comparisons (larger)
  static const double distanceEpsilon = 1e-6;

  /// Default spline samples for arc length parameterization
  static const int defaultSampleCount = 200;

  /// Grid spacing for background
  static const double gridSpacing = 50.0;

  /// Maximum grid extent
  static const double gridExtent = 2000.0;

  /// Hit radius for point selection (pixels)
  static const double hitRadius = 28.0;

  /// Default circle diameter
  static const double defaultCircleDiameter = 30.0;

  /// Minimum circle diameter
  static const double minCircleDiameter = 10.0;

  /// Maximum circle diameter
  static const double maxCircleDiameter = 60.0;
}