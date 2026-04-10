import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class TourStartingSoonPopup extends StatelessWidget {
  final Tour tour;
  final int minutesUntilStart;
  final VoidCallback onDismiss;
  final VoidCallback onRunningLate;
  final VoidCallback onOnTheWay;

  const TourStartingSoonPopup({
    super.key,
    required this.tour,
    required this.minutesUntilStart,
    required this.onDismiss,
    required this.onRunningLate,
    required this.onOnTheWay,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          width: double.infinity,
          height: 200,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: const Color(0xFF3D6195).withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [_buildHeader(), 16.verticalSpace, _buildContent()],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Event starts in $minutesUntilStart mins',
            style: AppTextStyleSU.bold20(Colors.white),
          ),
        ),
        GestureDetector(
          onTap: onDismiss,
          child: Container(
            width: 48.r,
            height: 48.r,
            alignment: Alignment.center,
            child: Icon(Icons.close, color: Colors.white, size: 28.sp),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Property image
        ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: SizedBox(
            width: 144.w,
            height: 126.h,
            child: Image.asset(ImagePath.townHouse, fit: BoxFit.cover),
          ),
        ),
        16.horizontalSpace,
        // Right side: tour type + buttons
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTourType(),
              18.verticalSpace,
              _buildRunningLateButton(),
              16.verticalSpace,
              _buildOnTheWayButton(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTourType() {
    final isInPerson = tour.typeOfTour == 'in_person';
    return Row(
      children: [
        Icon(
          isInPerson ? Icons.person_outline : Icons.videocam_outlined,
          color: Colors.white,
          size: 20.sp,
        ),
        8.horizontalSpace,
        Text(
          isInPerson ? 'In Person Event' : 'Video Call',
          style: AppTextStyleSU.regular18(Colors.white),
        ),
      ],
    );
  }

  Widget _buildRunningLateButton() {
    return SizedBox(
      height: 36.h,
      child: OutlinedButton(
        onPressed: onRunningLate,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Text(
          'Running Late?',
          style: AppTextStyleSU.bold16(Colors.white),
        ),
      ),
    );
  }

  Widget _buildOnTheWayButton() {
    return SizedBox(
      height: 36.h,
      child: ElevatedButton(
        onPressed: onOnTheWay,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.newPrimaryColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Text('On The Way', style: AppTextStyleSU.bold16(Colors.white)),
      ),
    );
  }
}
