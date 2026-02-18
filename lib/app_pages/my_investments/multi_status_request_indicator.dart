import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MultiStatusData {
  final double value;
  final Color color;

  const MultiStatusData({required this.value, required this.color});
}

class MultiStatusRequestIndicator extends StatefulWidget {
  final List<MultiStatusData> data;
  final String labelValue;
  final String label;
  final double size;

  const MultiStatusRequestIndicator({
    super.key,
    required this.labelValue,
    required this.label,
    required this.data,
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
              data: widget.data,
              animationValue: _animation.value,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.labelValue,
                    style: AppTextStyleSU.semiBold28(AppColors.primaryText),
                  ),
                  Text(
                    widget.label,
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
  final List<MultiStatusData> data;
  final double animationValue;

  _MultiSegmentPainter({required this.data, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final strokeWidth = 10.0;
    final radius = size.width / 2 - strokeWidth;

    // Outer boundary circle
    final boundaryStrokeWidth = 1.0;
    final boundaryRadius = radius + (strokeWidth);

    // Outer circle with inward shadow
    final outerShadowPaint =
        Paint()
          ..color = Colors.black.withValues(alpha: 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = boundaryStrokeWidth + 2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawCircle(center, boundaryRadius - 1, outerShadowPaint);

    canvas.drawCircle(
      center,
      boundaryRadius,
      Paint()
        ..color = AppColors.subTextColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = boundaryStrokeWidth,
    );

    // Inner circle with inward shadow
    final innerShadowPaint =
        Paint()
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

    if (data.isEmpty) return;

    final total = data.fold<double>(
      0,
      (sum, item) => sum + item.value,
    );

    const double gapPx = 13;
    final double gapAngle = gapPx / radius;

    double startAngle = -pi / 2 - 0.25 ;

    // Total angle available after accounting for gaps
    final double totalGapAngle = gapAngle * data.length;
    final double availableAngle = (2 * pi) - totalGapAngle;

    for (final segment in data) {
      const double minSweepAngle = 0.01; // small arc (~2.3 degrees)

      double sweep;

      // If all values are zero OR this segment is zero,
      // render a minimum arc while still preserving gap.
      if (total == 0 || segment.value == 0) {
        sweep = minSweepAngle * animationValue;
      } else {
        final proportion = segment.value / total;
        sweep = availableAngle * proportion * animationValue - 0.02;
      }

      if (sweep <= 0) {
        startAngle += gapAngle;
        continue;
      }

      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      // Apply half-gap before drawing to ensure visible spacing
      final adjustedStart = startAngle + (gapAngle / 2);
      final adjustedSweep = sweep;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        adjustedStart,
        adjustedSweep,
        false,
        paint,
      );

      // Move forward including full gap
      startAngle += sweep + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _MultiSegmentPainter oldDelegate) {
    if (oldDelegate.animationValue != animationValue) return true;
    if (oldDelegate.data.length != data.length) return true;
    for (int i = 0; i < data.length; i++) {
      if (oldDelegate.data[i].value != data[i].value ||
          oldDelegate.data[i].color != data[i].color) {
        return true;
      }
    }

    return false;
  }
}
