import 'package:flutter/material.dart';
import 'toggle_button.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/geometry_constants.dart';
import '../state/view_flags.dart';

class ControlPanel extends StatelessWidget {
  final ViewFlags flags;
  final ValueChanged<ViewFlags> onFlagsChanged;
  final double diameter;
  final ValueChanged<double> onDiameterChanged;
  final bool isAnimating;
  final VoidCallback onToggleAnimation;
  final VoidCallback onReset;

  const ControlPanel({
    super.key,
    required this.flags,
    required this.onFlagsChanged,
    required this.diameter,
    required this.onDiameterChanged,
    required this.isAnimating,
    required this.onToggleAnimation,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppConstants.panelColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Path Extrapolation',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: onReset,
                  icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
                  tooltip: 'Reset',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ToggleButton(
                  label: 'Projection',
                  isActive: flags.showProjection,
                  onTap: () => onFlagsChanged(
                    flags.copyWith(showProjection: !flags.showProjection),
                  ),
                ),
                ToggleButton(
                  label: 'Circles',
                  isActive: flags.showCircles,
                  onTap: () => onFlagsChanged(
                    flags.copyWith(showCircles: !flags.showCircles),
                  ),
                ),
                ToggleButton(
                  label: 'Clipping',
                  isActive: flags.showClipBoundary,
                  onTap: () => onFlagsChanged(
                    flags.copyWith(showClipBoundary: !flags.showClipBoundary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  'Size:',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Expanded(
                  child: Slider(
                    value: diameter,
                    min: GeometryConstants.minCircleDiameter,
                    max: GeometryConstants.maxCircleDiameter,
                    divisions: 10,
                    label: diameter.round().toString(),
                    onChanged: onDiameterChanged,
                  ),
                ),
                Text(
                  '${diameter.round()}px',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: onToggleAnimation,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0f3460),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 6),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Icon(
                isAnimating ? Icons.pause : Icons.play_arrow,
                size: 16,
              ),
              label: Text(
                isAnimating ? 'Pause' : 'Animate Packing',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}