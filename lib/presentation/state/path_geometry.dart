import '../../domain/geometry/point.dart';
import '../../domain/geometry/line.dart';
import '../../domain/algorithms/point_selection.dart';
import '../../domain/curves/catmull_rom_spline.dart';
import '../../domain/packing/circle_packing.dart';
import '../../core/constants/geometry_constants.dart';

/// Immutable application state using the selection algorithm
class PathGeometry {
  // Raw inputs
  final List<Point> candidatePoints;
  final List<Point> pathPoints; // P2, P3, P4, P5...
  final double circleDiameter;

  // Derived using algorithm
  final Point p1; // Selected from candidates using algorithm
  final Line referenceLine; // Best fit through candidates
  final List<Point> completePath; // [P1, P2, P3, P4, P5]
  final CatmullRomSpline spline;
  final CirclePacking circlePacking;

  PathGeometry({
    required this.candidatePoints,
    required this.pathPoints,
    this.circleDiameter = GeometryConstants.defaultCircleDiameter,
  }) :
  // Apply selection algorithm to derive P1
        p1 = PointSelectionAlgorithm.selectP1(
          candidates: candidatePoints,
          p2: pathPoints.isNotEmpty ? pathPoints[0] : const Point(100.0, 200.0),
        ),
  // Store reference line for visualization
        referenceLine = Line.bestFit(candidatePoints),
  // Build complete path
        completePath = _buildCompletePath(candidatePoints, pathPoints),
  // Create spline
        spline = CatmullRomSpline(
          controlPoints: _buildCompletePath(candidatePoints, pathPoints),
        ),
  // Compute packing
        circlePacking = CirclePacking.compute(
          spline: CatmullRomSpline(
            controlPoints: _buildCompletePath(candidatePoints, pathPoints),
          ),
          circleDiameter: circleDiameter,
        );

  static List<Point> _buildCompletePath(List<Point> candidates, List<Point> path) {
    final p1 = PointSelectionAlgorithm.selectP1(
      candidates: candidates,
      p2: path.isNotEmpty ? path[0] : const Point(100.0, 200.0),
    );
    return [p1, ...path];
  }

  /// Get detailed selection result for debugging
  SelectionResult? get selectionDetails {
    if (candidatePoints.length < 2 || pathPoints.isEmpty) return null;

    return PointSelectionAlgorithm.selectP1WithDetails(
      candidates: candidatePoints,
      p2: pathPoints[0],
    );
  }

  // Factory methods for updates
  PathGeometry withCandidates(List<Point> newCandidates) {
    return PathGeometry(
      candidatePoints: newCandidates,
      pathPoints: pathPoints,
      circleDiameter: circleDiameter,
    );
  }

  PathGeometry withPath(List<Point> newPath) {
    return PathGeometry(
      candidatePoints: candidatePoints,
      pathPoints: newPath,
      circleDiameter: circleDiameter,
    );
  }

  PathGeometry withDiameter(double newDiameter) {
    return PathGeometry(
      candidatePoints: candidatePoints,
      pathPoints: pathPoints,
      circleDiameter: newDiameter,
    );
  }
}