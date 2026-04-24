import 'dart:math';
import 'package:flutter/material.dart';

class ArcStep {
  final Color color;
  final double strokeWidth;
  final double value;
  final StrokeCap strokeCap;

  const ArcStep({
    required this.color,
    required this.strokeWidth,
    required this.value,
    this.strokeCap = StrokeCap.round,
  });
}

class StepArcWidget extends StatelessWidget {
  final List<ArcStep> steps;
  final double width;
  final double height;

  /// Gap in radians between consecutive steps.
  final double gapAngle;

  /// Start angle in radians. Default: π (left side of circle).
  final double startAngle;

  /// Total sweep in radians. Default: π (half circle).
  final double totalSweep;

  const StepArcWidget({
    super.key,
    required this.steps,
    required this.width,
    required this.height,
    this.gapAngle = 0.04,
    this.startAngle = pi,
    this.totalSweep = pi,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _StepArcPainter(
          steps: steps,
          gapAngle: gapAngle,
          startAngle: startAngle,
          totalSweep: totalSweep,
        ),
      ),
    );
  }
}

class _StepArcPainter extends CustomPainter {
  final List<ArcStep> steps;
  final double gapAngle;
  final double startAngle;
  final double totalSweep;

  const _StepArcPainter({
    required this.steps,
    required this.gapAngle,
    required this.startAngle,
    required this.totalSweep,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (steps.isEmpty) return;

    final maxStrokeWidth = steps.map((s) => s.strokeWidth).reduce(max);
    // Center at bottom so the half-circle shows in the upper half of the box.
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - maxStrokeWidth / 2;

    final totalGaps = (steps.length - 1) * gapAngle;
    final availableSweep = totalSweep - totalGaps;

    double currentAngle = startAngle;

    for (int i = 0; i < steps.length; i++) {
      final step = steps[i];
      final allocatedSweep = step.value * availableSweep;

      // StrokeCap.round extends strokeWidth/2 px past the arc endpoints.
      // Shrink the drawn arc by one cap-radius on each side so the rendered
      // cap lands exactly at the boundary — making gapAngle pure white space.
      final capExt = step.strokeWidth / (2 * radius);
      final drawnSweep = allocatedSweep - 2 * capExt;

      if (drawnSweep > 0) {
        final paint =
            Paint()
              ..color = step.color
              ..strokeWidth = step.strokeWidth
              ..style = PaintingStyle.stroke
              ..strokeCap = step.strokeCap;

        final rect = Rect.fromCircle(center: center, radius: radius);
        canvas.drawArc(rect, currentAngle + capExt, drawnSweep, false, paint);
      }

      currentAngle += allocatedSweep + (i < steps.length - 1 ? gapAngle : 0);
    }
  }

  @override
  bool shouldRepaint(covariant _StepArcPainter old) =>
      old.steps != steps ||
      old.gapAngle != gapAngle ||
      old.startAngle != startAngle ||
      old.totalSweep != totalSweep;
}
