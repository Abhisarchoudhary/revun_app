import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';

class TourStatusLabel extends StatelessWidget {
  final PropertyScheduleStatus status;
  const TourStatusLabel({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case PropertyScheduleStatus.confirmed:
        return _TourStatusLabel(
          backgroundColor: AppColors.confirmedStatusColor,
          text: "Confirmed",
        );
      case PropertyScheduleStatus.pending:
        return _TourStatusLabel(
          backgroundColor: AppColors.scheduledStatusColor,
          text: "Scheduled",
        );
      case PropertyScheduleStatus.cancelled:
        return _TourStatusLabel(
          backgroundColor: AppColors.cancelledStatusColor,
          text: "Cancelled",
        );
      case PropertyScheduleStatus.completed:
        return _TourStatusLabel(
          backgroundColor: AppColors.textWhiteColor,
          text: "Completed",
        );
    }
  }
}

class _TourStatusLabel extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  const _TourStatusLabel({
    this.text = 'Confirmed',
    this.backgroundColor = Colors.green,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24.h,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Text(
        text,
        style: AppTextStyleSU.semiBold16(
          text == "Completed"
              ? AppColors.primaryColor
              : AppColors.textWhiteColor,
        ),
      ),
    );
  }
}
