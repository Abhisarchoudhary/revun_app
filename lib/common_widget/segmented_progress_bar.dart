import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';

class SegmentedProgressBar extends StatelessWidget {
  final List<SegmentData> segments = [
    SegmentData(color: AppColors.greenText, percentage: 35, label: "Houses"),
    SegmentData(color: AppColors.lightGreen, percentage: 30, label: "Condos"),
    SegmentData(
      color: AppColors.blueSegment,
      percentage: 20,
      label: "Basements",
    ),
    SegmentData(
      color: AppColors.primaryColor,
      percentage: 15,
      label: "Apartments",
    ),
  ];

  SegmentedProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.greenText, AppColors.primaryButtonColor],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.all(6),
          child: Row(
            children:
                segments.map((segment) {
                  return Expanded(
                    flex: segment.percentage,
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: segment.color,
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(12),
                          right: Radius.circular(12),
                          // left: segment == segments.first
                          //         ? Radius.circular(12)
                          //         : Radius.zero,
                          // right:
                          //     segment == segments.last
                          //         ? Radius.circular(12)
                          //         : Radius.zero,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              '${segment.percentage}%',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
          ),
        ),
        SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          childAspectRatio: 4, // Adjust to control height
          padding: EdgeInsets.symmetric(horizontal: 16),
          children:
              segments.map((segment) {
                return Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: segment.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(segment.label, style: TextStyle(fontSize: 14)),
                  ],
                );
              }).toList(),
        ),
      ],
    );
  }
}

class SegmentData {
  final Color color;
  final int percentage;
  final String label;

  SegmentData({
    required this.color,
    required this.percentage,
    required this.label,
  });
}
