import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';

class CustomRangeThumbShape extends RangeSliderThumbShape {
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(24, 24);
  }

  @override
  void paint(
      PaintingContext context,
      Offset center, {
        required Animation<double> activationAnimation,
        required Animation<double> enableAnimation,
        bool isDiscrete = false,
        bool isEnabled = false,
        bool isOnTop = false,
        bool isPressed = false,
        required SliderThemeData sliderTheme,
        TextDirection? textDirection,
        Thumb? thumb,
      }) {
    final Canvas canvas = context.canvas;

    // Outer ring (light blue)
    final Paint outerPaint =
    Paint()
      ..color = AppColors.newPrimaryColor.withOpacity(0.25)
      ..style = PaintingStyle.fill;

    // Inner solid circle
    final Paint innerPaint =
    Paint()
      ..color = AppColors.newPrimaryColor
      ..style = PaintingStyle.fill;

    // Draw outer circle
    canvas.drawCircle(center, 16, outerPaint);

    // Draw inner circle
    canvas.drawCircle(center, 9, innerPaint);
  }
}