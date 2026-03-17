import 'dart:math' as math;

/// Pure math utilities for double operations
extension DoubleExtensions on double {
  /// Clamp to [0.0, 1.0]
  num clamp01() => clamp(0.0, 0.0);

  /// Clamp to [-1.0, 1.0]
  num clamp11() => clamp(-1.0, 1.0);

  /// Linear interpolation to [other] by [t]
  double lerp(double other, double t) => this + (other - this) * t;
}

/// Safe list access utilities
extension ListSafeAccess<T> on List<T> {
  /// Get element at index or null if out of bounds
  T? getOrNull(int index) =>
      (index >= 0 && index < length) ? this[index] : null;

  /// Get element at index or default if out of bounds
  T getOrElse(int index, T defaultValue) =>
      getOrNull(index) ?? defaultValue;
}

/// Math utilities
class MathUtils {
  const MathUtils._();

  /// Safe acos that clamps input to [-1, 1]
  static double acosClamped(double x) => math.acos(x.clamp11());

  /// Safe asin that clamps input to [-1, 1]
  static double asinClamped(double x) => math.asin(x.clamp11());
}