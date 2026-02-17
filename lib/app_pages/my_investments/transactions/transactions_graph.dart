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
      child: CustomPaint(
        size: Size.infinite,
        painter: _TransactionsGraphPainter(),
      ),
    );
  }
}

class _TransactionsGraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const leftPadding = 42.0;
    const bottomPadding = 40.0;
    const topPadding = 10.0;

    final usableWidth = size.width - leftPadding;
    final usableHeight = size.height - bottomPadding - topPadding;

    // Background already black from parent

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
      final y = topPadding + usableHeight * (1 - (value / maxValue));

      // Draw horizontal grid line
      canvas.drawLine(Offset(leftPadding, y), Offset(size.width, y), gridPaint);
      // Draw label
      textPainter.text = TextSpan(
        text: '\$${(value / 1000).toInt()}k',
        style: axisTextStyle,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(0, y - textPainter.height / 2));
    }

    // Data (approximate from image)
    final blueValues = [0, 0, 0, 0, 0, 0];
    final redValues = [0, 0, 0, 0, 0, 0];
    const months = ['Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug'];

    final groupSpacing = usableWidth / months.length;
    const barWidth = 10.0;
    const barSpacing = 3.0;

    final bluePaint = Paint()..color = const Color(0xFF1565FF);
    final redPaint = Paint()..color = Colors.red;

    for (int i = 0; i < months.length; i++) {
      final groupCenterX = leftPadding + groupSpacing * i + groupSpacing / 2;

      // Blue bar
      final blueHeight = usableHeight * (blueValues[i] / maxValue);
      final blueTop = topPadding + usableHeight - blueHeight;

      final blueRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          groupCenterX - barSpacing - barWidth,
          blueTop,
          barWidth,
          blueHeight,
        ),
        const Radius.circular(4),
      );

      canvas.drawRRect(blueRect, bluePaint);

      // Red bar
      final redHeight = usableHeight * (redValues[i] / maxValue);
      final redTop = topPadding + usableHeight - redHeight;

      final redRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(groupCenterX + barSpacing, redTop, barWidth, redHeight),
        const Radius.circular(4),
      );

      canvas.drawRRect(redRect, redPaint);

      // Month label
      textPainter.text = TextSpan(text: months[i], style: axisTextStyle);
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          groupCenterX - textPainter.width / 2,
          size.height - bottomPadding + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
