import '../geometry/point.dart';

/// Contract for all curve types
abstract class Spline {
  List<Point> get samples;
  double get totalLength;
  bool get isEmpty;
  bool get isSinglePoint;
  Point get startPoint;
  Point get endPoint;

  Point pointAtDistance(double distance);
  Point tangentAtDistance(double distance, {double delta});
  Point normalAtDistance(double distance, {double delta});
}