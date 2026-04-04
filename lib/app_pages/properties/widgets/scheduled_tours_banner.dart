import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';

class SimilarListingsNearbyBanner extends StatelessWidget {
  final List<Tour> tours;

  const SimilarListingsNearbyBanner({super.key, required this.tours});

  @override
  Widget build(BuildContext context) {
    final upcomingTours =
        tours.where((t) {
          final status = t.propertyScheduleStatus;
          return status == PropertyScheduleStatus.pending ||
              status == PropertyScheduleStatus.confirmed;
        }).toList();

    if (upcomingTours.isEmpty) return const SizedBox.shrink();

    // Use "2-Bedroom" as default label for similar listings

    return SizedBox(
      width: getScreenWidth() - 32,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: "Schedule More",
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              children: [
                TextSpan(
                  text: " Tours",
                  style: AppTextStyleSU.semiBold20(AppColors.newPrimaryColor),
                ),
              ],
            ),
          ),
          4.verticalSpace,
          Text(
            "Similar 2-bedroom listings nearby",
            style: AppTextStyleSU.regular16(AppColors.subTextColor),
          ),
        ],
      ),
    );
  }
}
