import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';

class FixedCirclePainter extends CustomPainter {
  final double radius;
  final double progress;
  final double circleStrokeWidth;
  final Color strokeColor;

  FixedCirclePainter(this.radius, {this.progress = 0.0, this.circleStrokeWidth = 10, this.strokeColor = AppColors.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2.5);
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final circlePath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final rectPath = Path()..addRect(rect);

    final overlayPath = Path.combine(
      PathOperation.difference,
      rectPath,
      circlePath,
    );

    canvas.drawPath(
      overlayPath,
      Paint()
        ..color = Colors.black.withOpacity(0.65)
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Color(0xFFE5E7EB)//Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = circleStrokeWidth,
    );

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = circleStrokeWidth;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant FixedCirclePainter oldDelegate) =>
      oldDelegate.progress != progress;
}