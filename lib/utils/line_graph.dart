import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_textstyle_su.dart';

class LineChartWidget extends StatefulWidget {
  const LineChartWidget({super.key});

  @override
  State<LineChartWidget> createState() => _LineChartWidgetState();
}

class _LineChartWidgetState extends State<LineChartWidget> {
  int? _selectedLineIndex;

  @override
  Widget build(BuildContext context) {
    return LineChart(mainData());
  }

  LineChartData mainData() {
    final List<List<FlSpot>> dataSpots = [
      [
        FlSpot(0, 950),
        FlSpot(1, 1100),
        FlSpot(2, 1200),
        FlSpot(3, 960),
        FlSpot(4, 1020),
        FlSpot(5, 1300),
        FlSpot(6, 970),
        FlSpot(7, 800),
        FlSpot(8, 850),
        FlSpot(9, 1050),
        FlSpot(10, 1010),
        FlSpot(11, 1280),
      ],
      [
        FlSpot(0, 1050),
        FlSpot(1, 1250),
        FlSpot(2, 1300),
        FlSpot(3, 1080),
        FlSpot(4, 1030),
        FlSpot(5, 1100),
        FlSpot(6, 920),
        FlSpot(7, 980),
        FlSpot(8, 940),
        FlSpot(9, 1220),
        FlSpot(10, 1200),
        FlSpot(11, 1350),
      ],
    ];

    final List<Color> lineColors = [AppColors.greenText, AppColors.primaryText];

    return LineChartData(
      lineTouchData: LineTouchData(
        enabled: true,
        handleBuiltInTouches: true,

        touchTooltipData: LineTouchTooltipData(

          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (List<LineBarSpot> touchedSpots) {
            touchedSpots.sort((a, b) => a.barIndex.compareTo(b.barIndex));

            return [
              LineTooltipItem(
                '● Day’s On Market   ${touchedSpots[0].y.toInt()}',
                TextStyle(
                  color: AppColors.greenText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              LineTooltipItem(
                '● Median Price     \$${(touchedSpots[1].y ~/ 1)}k',
                TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ];
          },
        ),
        touchCallback: (event, response) {
          if (event is FlTapUpEvent && response?.lineBarSpots != null) {
            setState(() {
              _selectedLineIndex = response!.lineBarSpots!.first.barIndex;
            });
          }
        },
      ),
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              const months = [
                'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
              ];
              return value >= 0 && value <= 11
                  ? Text(months[value.toInt()],
                  style: AppTextStyleSU.semiBold9(AppColors.primaryText))
                  : const SizedBox.shrink();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 50,
            interval: 200,
            getTitlesWidget: (value, meta) {
              if (value == 200) {
                return Text('\$200k', style: AppTextStyleSU.semiBold9(AppColors.primaryText));
              } else if (value == 400) {
                return Text('\$400K', style: AppTextStyleSU.semiBold9(AppColors.primaryText));
              } else if (value == 600) {
                return Text('\$600k', style: AppTextStyleSU.semiBold9(AppColors.primaryText));
              } else if (value == 800) {
                return Text('\$800k', style: AppTextStyleSU.semiBold9(AppColors.primaryText));
              } else if (value == 1000) {
                return Text('\$1M', style: AppTextStyleSU.semiBold9(AppColors.primaryText));
              } else if (value == 1200) {
                return Text('\$1.2M', style: AppTextStyleSU.semiBold9(AppColors.primaryText));
              } else if (value == 1400) {
                return Text('\$1.4M', style: AppTextStyleSU.semiBold9(AppColors.primaryText));
              }

              return const SizedBox.shrink();
            },
          ),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: true,
        border: const Border(
          bottom: BorderSide(color: AppColors.graphLine, width: 1),
          left: BorderSide(color: AppColors.graphLine, width: 1),
          right: BorderSide(color: Colors.transparent, width: 0), // remove right
          top: BorderSide(color: Colors.transparent, width: 0),   // remove top
        ),      ),
      minX: 0,
      maxX: 11,
      minY: 500,
      maxY: 1500,
      lineBarsData: List.generate(2, (index) {
        final isSelected = index == _selectedLineIndex;
        final color = lineColors[index];

        return LineChartBarData(
          spots: dataSpots[index],
          isCurved: true,
          color: color,
          barWidth: isSelected ? 5 : 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, i) => FlDotCirclePainter(
              radius: isSelected ? 5 : 4,
              color: Colors.white,
              strokeWidth: 2,
              strokeColor: color,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.3),
                color.withOpacity(0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        );
      }),
    );
  }
}
