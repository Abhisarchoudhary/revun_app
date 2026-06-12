import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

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
            children: [_buildHeader(), 16.verticalSpace, _buildContent(context)],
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

  Widget _buildContent(BuildContext context) {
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
              _buildTourType(context),
              18.verticalSpace,
              _buildRunningLateButton(context),
              16.verticalSpace,
              _buildOnTheWayButton(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTourType(BuildContext context) {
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
          isInPerson
              ? AppLocalizations.of(context).commonInPersonEvent
              : AppLocalizations.of(context).commonVideoCall,
          style: AppTextStyleSU.regular18(Colors.white),
        ),
      ],
    );
  }

  Widget _buildRunningLateButton(BuildContext context) {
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
          AppLocalizations.of(context).commonRunningLate,
          style: AppTextStyleSU.bold16(Colors.white),
        ),
      ),
    );
  }

  Widget _buildOnTheWayButton(BuildContext context) {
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
        child: Text(
          AppLocalizations.of(context).commonOnTheWay,
          style: AppTextStyleSU.bold16(Colors.white),
        ),
      ),
    );
  }
}
