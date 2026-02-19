import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class TransactionsGraph extends StatefulWidget {
  const TransactionsGraph({super.key});

  @override
  State<TransactionsGraph> createState() => _TransactionsGraphState();
}

class _TransactionsGraphState extends State<TransactionsGraph> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SizedBox.expand(
        child: CustomPaint(painter: _TransactionsGraphPainter()),
      ),
    );
  }
}

class _TransactionsGraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const leftPadding = 42.0;
    const bottomPadding = 35.0;
    const topPadding = 0.0;

    final usableWidth = size.width - leftPadding;
    final usableHeight = size.height - topPadding;
    final barBaseY = size.height - bottomPadding;
    final barUsableHeight = barBaseY - topPadding;

    // Grid line paint
    final gridPaint =
        Paint()
          ..color = AppColors.subTextColor.withValues(alpha: 0.4)
          ..strokeWidth = 1.25;

    var axisTextStyle = AppTextStyleSU.regular14(AppColors.primaryText);

    final textPainter = TextPainter(
      textAlign: TextAlign.left,
      textDirection: TextDirection.ltr,
    );

    // Y axis levels
    const maxValue = 4000.0;
    const ySteps = [4000, 3000, 2000, 1000];

    for (final value in ySteps) {
      final y =
          topPadding + (usableHeight - topPadding) * (1 - (value / maxValue));

      // Draw horizontal grid line
      canvas.drawLine(
        Offset(leftPadding, y + 4),
        Offset(size.width, y),
        gridPaint,
      );
      // Draw label
      textPainter.text = TextSpan(
        text: '\$${(value / 1000).toInt()}k',
        style: axisTextStyle,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(0, y - textPainter.height / 2));
    }

    // Data (approximate from image)
    final blueValues = [2500, 3500, 2000, 2100, 1700, 3100];
    final redValues = [1000, 1500, 500, 900, 1200, 1500];
    const months = ['Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug'];

    final groupSpacing = usableWidth / months.length;
    const barWidth = 10.0;
    const barSpacing = 1.0;

    for (int i = 0; i < months.length; i++) {
      final groupCenterX = leftPadding + groupSpacing * i + groupSpacing / 2;
      _handleBlueBar(
        barUsableHeight,
        blueValues,
        maxValue,
        i,
        groupCenterX,
        barSpacing,
        barBaseY,
        months,
        barWidth,
        canvas
      );

      // Red bar
      _handleRedBar(
        barUsableHeight,
        redValues,
        maxValue,
        i,
        groupCenterX,
        barSpacing,
        barBaseY,
        months,
        barWidth,
        canvas
      );

      // Month label
      textPainter.text = TextSpan(text: months[i], style: axisTextStyle);
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          groupCenterX - textPainter.width / 2,
          size.height - bottomPadding + 20,
        ),
      );
    }
  }

  _handleRedBar(
    barUsableHeight,
    redValues,
    maxValue,
    i,
    groupCenterX,
    barSpacing,
    barBaseY,
    months,
    barWidth,
    canvas,
  ) {
    final redPaint = Paint()..color = AppColors.errorColor;
    final redHeight =
        (barUsableHeight * (redValues[i] / maxValue))
            .clamp(0.0, barUsableHeight)
            .roundToDouble();

    final redLeft = groupCenterX + barSpacing;
    final redTop = barBaseY - redHeight;

    // ---- Draw projected bar BEHIND last index ----
    if (i == months.length - 1) {
      const projectedValue = 2200.0; // upcoming/predicted stat
      final projectedHeight =
          (barUsableHeight * (projectedValue / maxValue))
              .clamp(0.0, barUsableHeight)
              .roundToDouble();

      // Fill (light background)
      final projectedPaint = Paint()..color = AppColors.errorColor.withOpacity(0.2);

      RRect projectedRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          redLeft + 0.7,
          barBaseY - projectedHeight,
          barWidth - 1.5,
          projectedHeight - 1,
        ),
        const Radius.circular(2),
      );

      canvas.drawRRect(projectedRect, projectedPaint);

      // Dashed border
      final borderPaint =
          Paint()
            ..color = AppColors.errorColor.withOpacity(0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5;

      const dashWidth = 4.0;
      const dashGap = 3.0;

      Path dashedPath = Path();
      dashedPath.addRRect(projectedRect);

      PathMetrics metrics = dashedPath.computeMetrics();
      for (final metric in metrics) {
        double distance = 0.0;
        while (distance < metric.length) {
          final double next = distance + dashWidth;
          final extractPath = metric.extractPath(distance, next);
          canvas.drawPath(extractPath, borderPaint);
          distance += dashWidth + dashGap;
        }
      }
    }

    // ---- Draw actual current red bar on top ----
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(redLeft, redTop, barWidth, redHeight),
        const Radius.circular(2),
      ),
      redPaint,
    );
  }

  _handleBlueBar(
    barUsableHeight,
      blueValues,
    maxValue,
    i,
    groupCenterX,
    barSpacing,
    barBaseY,
    months,
    barWidth,
    canvas,
  ) {
    final bluePaint = Paint()..color = AppColors.blueSegment;
    // Blue bar
    final blueHeight =
    (barUsableHeight * (blueValues[i] / maxValue)).roundToDouble();
    final blueTop = barBaseY - blueHeight;

    final blueLeft = groupCenterX - barSpacing - barWidth;

    // ---- Draw projected bar BEHIND last index ----
    if (i == months.length - 1) {
      const projectedValue = 3700.0; // upcoming/predicted stat
      final projectedHeight =
      (barUsableHeight * (projectedValue / maxValue))
          .clamp(0.0, barUsableHeight)
          .roundToDouble();

      // Fill (light background)
      final projectedPaint = Paint()..color = AppColors.blueSegment.withValues(alpha: 0.2);

      RRect projectedRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          blueLeft + 0.7,
          barBaseY - projectedHeight,
          barWidth - 1.5,
          projectedHeight - 1,
        ),
        const Radius.circular(2),
      );

      canvas.drawRRect(projectedRect, projectedPaint);

      // Dashed border
      final borderPaint =
      Paint()
        ..color = AppColors.blueSegment.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      const dashWidth = 4.0;
      const dashGap = 3.0;

      Path dashedPath = Path();
      dashedPath.addRRect(projectedRect);

      PathMetrics metrics = dashedPath.computeMetrics();
      for (final metric in metrics) {
        double distance = 0.0;
        while (distance < metric.length) {
          final double next = distance + dashWidth;
          final extractPath = metric.extractPath(distance, next);
          canvas.drawPath(extractPath, borderPaint);
          distance += dashWidth + dashGap;
        }
      }
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          groupCenterX - barSpacing - barWidth,
          blueTop,
          barWidth,
          blueHeight,
        ),
        const Radius.circular(2),
      ),
      bluePaint,
    );

  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
