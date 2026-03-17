import 'package:flutter/material.dart';
import '../../domain/geometry/point.dart';
import '../../core/constants/geometry_constants.dart';
import '../state/path_geometry.dart';
import '../state/view_flags.dart';
import '../state/render_data_factory.dart';
import '../painters/path_extrapolation_painter.dart';
import '../widgets/control_panel.dart';

class PathExtrapolationScreen extends StatefulWidget {
  const PathExtrapolationScreen({super.key});

  @override
  State<PathExtrapolationScreen> createState() => _PathExtrapolationScreenState();
}

class _PathExtrapolationScreenState extends State<PathExtrapolationScreen>
    with TickerProviderStateMixin {
  late PathGeometry _geometry;
  late AnimationController _animationController;
  double _animationValue = 0.0;
  var _flags = const ViewFlags.all();
  int? _draggingIndex;
  bool _isDraggingCandidate = false;

  @override
  void initState() {
    super.initState();

    _geometry = PathGeometry(
      candidatePoints: const [
        Point(40.0, 150.0),
        Point(60.0, 200.0),
        Point(20.0, 250.0),
      ],
      pathPoints: const [
        Point(120.0, 200.0),
        Point(200.0, 180.0),
        Point(280.0, 220.0),
        Point(350.0, 200.0),
      ],
    );

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // Use curved animation for smoother visual
    _animationController.addListener(() {
      // Direct value with linear curve for smooth packing animation
      if (mounted) {
        setState(() {
          _animationValue = _animationController.value;
        });
      }
    });
  }


  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _geometry = PathGeometry(
        candidatePoints: const [
          Point(40.0, 150.0),
          Point(60.0, 200.0),
          Point(20.0, 250.0),
        ],
        pathPoints: const [
          Point(120.0, 200.0),
          Point(200.0, 180.0),
          Point(280.0, 220.0),
          Point(350.0, 200.0),
        ],
        circleDiameter: _geometry.circleDiameter,
      );
    });
    _animationController.reset();
    _animationValue = 0.0;
  }

  void _handlePanStart(DragStartDetails details) {
    final pos = Point(details.localPosition.dx, details.localPosition.dy);
    const hitRadius = GeometryConstants.hitRadius;

    for (var i = 0; i < _geometry.candidatePoints.length; i++) {
      if (_geometry.candidatePoints[i].distanceTo(pos) < hitRadius) {
        setState(() {
          _draggingIndex = i;
          _isDraggingCandidate = true;
        });
        return;
      }
    }

    for (var i = 0; i < _geometry.pathPoints.length; i++) {
      if (_geometry.pathPoints[i].distanceTo(pos) < hitRadius) {
        setState(() {
          _draggingIndex = i;
          _isDraggingCandidate = false;
        });
        return;
      }
    }
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (_draggingIndex == null) return;
    final newPos = Point(details.localPosition.dx, details.localPosition.dy);

    if (_isDraggingCandidate) {
      final newCandidates = List<Point>.from(_geometry.candidatePoints);
      newCandidates[_draggingIndex!] = newPos;
      setState(() => _geometry = _geometry.withCandidates(newCandidates));
    } else {
      final newPath = List<Point>.from(_geometry.pathPoints);
      newPath[_draggingIndex!] = newPos;
      setState(() => _geometry = _geometry.withPath(newPath));
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    setState(() => _draggingIndex = null);
  }

  void _toggleAnimation() {
    if (_animationController.isAnimating) {
      _animationController.stop();
    } else {
      // Reset if at end, otherwise continue
      if (_animationController.value >= 1.0) {
        _animationController.reset();
      }
      _animationController.repeat();
    }
    setState(() {});
  }


  @override
  Widget build(BuildContext context) {
    final renderData = createRenderData(
      geometry: _geometry,
      flags: _flags,
      animationProgress: _animationValue,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      body: Column(
        children: [
          ControlPanel(
            flags: _flags,
            onFlagsChanged: (f) => setState(() => _flags = f),
            diameter: _geometry.circleDiameter,
            onDiameterChanged: (d) => setState(() => _geometry = _geometry.withDiameter(d)),
            isAnimating: _animationController.isAnimating,
            onToggleAnimation: _toggleAnimation,
            onReset: _reset,
          ),
          Expanded(
            child: InteractiveViewer(
              boundaryMargin: const EdgeInsets.all(1000.0),
              minScale: 0.2,
              maxScale: 4.0,
              constrained: false,
              child: GestureDetector(
                onPanStart: _handlePanStart,
                onPanUpdate: _handlePanUpdate,
                onPanEnd: _handlePanEnd,
                child: CustomPaint(
                  size: const Size(2000, 1500),
                  painter: PathExtrapolationPainter(data: renderData),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}