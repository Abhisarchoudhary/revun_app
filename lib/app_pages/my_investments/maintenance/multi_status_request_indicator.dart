import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MultiStatusRequestIndicator extends StatefulWidget {
  final double completed;
  final double pending;
  final double cancelled;
  final double size;

  const MultiStatusRequestIndicator({
    super.key,
    required this.completed,
    required this.pending,
    required this.cancelled,
    this.size = 200,
  });

  @override
  State<MultiStatusRequestIndicator> createState() =>
      _MultiStatusRequestIndicatorState();
}

class _MultiStatusRequestIndicatorState
    extends State<MultiStatusRequestIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  double get totalSum => widget.completed + widget.pending + widget.cancelled;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) {
          return CustomPaint(
            painter: _MultiSegmentPainter(
              completed: widget.completed / 100,
              pending: widget.pending / 100,
              cancelled: widget.cancelled / 100,
              animationValue: _animation.value,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    totalSum.toInt().toString(),
                    style: AppTextStyleSU.semiBold28(AppColors.primaryText),
                  ),
                  Text(
                    "Requests",
                    style: AppTextStyleSU.regular18(AppColors.subTextColor),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MultiSegmentPainter extends CustomPainter {
  final double completed;
  final double pending;
  final double cancelled;
  final double animationValue;

  _MultiSegmentPainter({
    required this.completed,
    required this.pending,
    required this.cancelled,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final strokeWidth = 10.0;
    final radius = size.width / 2 - strokeWidth;

    // Outer boundary circle
    final boundaryStrokeWidth = 1.0;
    final boundaryRadius = radius + (strokeWidth);

    // Outer circle with inward shadow
    final outerShadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = boundaryStrokeWidth + 2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawCircle(center, boundaryRadius - 1, outerShadowPaint);

    canvas.drawCircle(
      center,
      boundaryRadius,
      Paint()
        ..color = AppColors.subTextColor.withOpacity(0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = boundaryStrokeWidth,
    );

    // Inner circle with inward shadow
    final innerShadowPaint = Paint()
      ..color = AppColors.subTextColor.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = boundaryStrokeWidth + 2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawCircle(center, boundaryRadius - 23, innerShadowPaint);

    canvas.drawCircle(
      center,
      boundaryRadius - 22,
      Paint()
        ..color = AppColors.subTextColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = boundaryStrokeWidth,
    );

    const double gapPx = 13;
    final double gapAngle = gapPx / radius;
    double startAngle = -pi / 2;

    final segments = [
      _SegmentData(completed == 0.0 ? 0.03 : completed, const Color(0xFF0D2A47)), // Completed
      _SegmentData(pending == 0.0 ? 0.03 : pending, const Color(0xFF9AA5B1)), // Pending
      _SegmentData(cancelled == 0.0 ? 0.03 : cancelled, const Color(0xFFE53935)), // Cancelled
    ];

    for (int i = 0; i < segments.length; i++) {
      final segment = segments[i];

      final rawSweep = 2 * pi * segment.value * animationValue;
      if (rawSweep <= 0) continue;

      // subtract gap from sweep to visually separate arcs
      final sweep = rawSweep - gapAngle;
      if (sweep <= 0) continue;

      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );

      // move start angle forward including gap
      startAngle += sweep + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _MultiSegmentPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.completed != completed ||
        oldDelegate.pending != pending ||
        oldDelegate.cancelled != cancelled;
  }
}

class _SegmentData {
  final double value;
  final Color color;

  _SegmentData(this.value, this.color);
}
