import 'package:flutter/material.dart';

/// Slider track that paints a vertical stop marker between the track
/// and the thumb. Extends [RoundedRectSliderTrackShape] so we keep stock
/// track painting, then draws the marker on top — Flutter's Slider paints
/// the thumb afterwards, so z-order is: track → marker → thumb.
class StopMarkerTrackShape extends RoundedRectSliderTrackShape {
  final double stopFraction;
  final Color stopColor;
  final double stopHeight;
  final double stopWidth;

  const StopMarkerTrackShape({
    required this.stopFraction,
    required this.stopColor,
    required this.stopHeight,
    required this.stopWidth,
  });

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    super.paint(
      context,
      offset,
      parentBox: parentBox,
      sliderTheme: sliderTheme,
      enableAnimation: enableAnimation,
      textDirection: textDirection,
      thumbCenter: thumbCenter,
      secondaryOffset: secondaryOffset,
      isDiscrete: isDiscrete,
      isEnabled: isEnabled,
      additionalActiveTrackHeight: additionalActiveTrackHeight,
    );

    final trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );

    final markerX = trackRect.left + trackRect.width * stopFraction;
    final markerCenterY = trackRect.center.dy;
    final markerRect = Rect.fromCenter(
      center: Offset(markerX, markerCenterY),
      width: stopWidth,
      height: stopHeight,
    );

    context.canvas.drawRect(markerRect, Paint()..color = stopColor);
  }
}
