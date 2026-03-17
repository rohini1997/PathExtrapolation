/// Immutable view configuration flags
class ViewFlags {
  final bool showProjection;
  final bool showCircles;
  final bool showClipBoundary;

  const ViewFlags({
    required this.showProjection,
    required this.showCircles,
    required this.showClipBoundary,
  });

  const ViewFlags.all()
      : showProjection = true,
        showCircles = true,
        showClipBoundary = true;

  ViewFlags copyWith({
    bool? showProjection,
    bool? showCircles,
    bool? showClipBoundary,
  }) {
    return ViewFlags(
      showProjection: showProjection ?? this.showProjection,
      showCircles: showCircles ?? this.showCircles,
      showClipBoundary: showClipBoundary ?? this.showClipBoundary,
    );
  }
}