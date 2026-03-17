import '../geometry/point.dart';
import '../geometry/line.dart';

/// Pure function implementing the selection algorithm:
/// 1. Collect candidate points
/// 2. Fit reference line (best fit)
/// 3. Project candidates onto line
/// 4. Select projection with max distance from P2
/// 5. Return that point as P1
class PointSelectionAlgorithm {
  const PointSelectionAlgorithm._();

  /// Execute the selection algorithm
  ///
  /// [candidates]: Collection of candidate points (typically 3)
  /// [p2]: The first path control point (reference for distance)
  ///
  /// Returns: The selected point to use as P1
  static Point selectP1({
    required List<Point> candidates,
    required Point p2,
  }) {
    // Step 1: Validate candidates
    if (candidates.isEmpty) {
      return p2 - const Point(50.0, 0.0); // Default fallback
    }

    if (candidates.length == 1) {
      return candidates[0];
    }

    // Step 2: Derive reference line (best fit through candidates)
    final referenceLine = Line.bestFit(candidates);

    // Step 3: Project each candidate onto reference line
    final projections = <Point>[];
    for (final candidate in candidates) {
      final projected = candidate.projectOntoLine(
        referenceLine.start,
        referenceLine.end,
      );
      projections.add(projected);
    }

    // Step 4: Select projection with maximum distance from P2
    Point? selected;
    double maxDistance = -1.0;

    for (var i = 0; i < projections.length; i++) {
      final distance = projections[i].distanceToSquared(p2);
      if (distance > maxDistance) {
        maxDistance = distance;
        // Use the ORIGINAL candidate point, not the projection
        selected = candidates[i];
      }
    }

    // Step 5: Return selected point
    return selected ?? candidates[0];
  }

  /// Get full result with debug info
  static SelectionResult selectP1WithDetails({
    required List<Point> candidates,
    required Point p2,
  }) {
    final referenceLine = Line.bestFit(candidates);

    final projections = <Point>[];
    final distances = <double>[];

    for (final candidate in candidates) {
      final projected = candidate.projectOntoLine(
        referenceLine.start,
        referenceLine.end,
      );
      projections.add(projected);
      distances.add(projected.distanceToSquared(p2));
    }

    // Find index of max distance
    var maxIndex = 0;
    var maxDist = distances[0];
    for (var i = 1; i < distances.length; i++) {
      if (distances[i] > maxDist) {
        maxDist = distances[i];
        maxIndex = i;
      }
    }

    return SelectionResult(
      selectedPoint: candidates[maxIndex],
      selectedProjection: projections[maxIndex],
      referenceLine: referenceLine,
      allProjections: projections,
      allDistances: distances,
      selectedIndex: maxIndex,
    );
  }
}

/// Debug information for visualization
class SelectionResult {
  final Point selectedPoint;
  final Point selectedProjection;
  final Line referenceLine;
  final List<Point> allProjections;
  final List<double> allDistances;
  final int selectedIndex;

  const SelectionResult({
    required this.selectedPoint,
    required this.selectedProjection,
    required this.referenceLine,
    required this.allProjections,
    required this.allDistances,
    required this.selectedIndex,
  });
}