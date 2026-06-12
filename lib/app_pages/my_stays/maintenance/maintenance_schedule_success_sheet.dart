import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/app_pages/your_tour/your_tour_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

Future<void> showMaintenanceScheduleSuccessSheet(
  BuildContext context, {
  required String taskId,
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: AppColors.primaryColor.withValues(alpha: 0.2),
    builder:
        (_) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Dialog(
            insetPadding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.r),
            ),
            backgroundColor: Colors.white,
            child: _MaintenanceScheduleSuccessSheet(taskId: taskId),
          ),
        ),
  );
}

class _MaintenanceScheduleSuccessSheet extends StatelessWidget {
  final String taskId;

  const _MaintenanceScheduleSuccessSheet({required this.taskId});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          24.verticalSpace,
          Text(
            AppLocalizations.of(context).maintenanceSuccessWoohoo,
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
            textAlign: TextAlign.center,
          ),
          12.verticalSpace,
          Text(
            AppLocalizations.of(context).maintenanceSuccessWorkOrderScheduled,
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            textAlign: TextAlign.center,
          ),
          20.verticalSpace,
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.asset(
              'assets/images/maintenance2.png',
              width: 120.w,
              height: 100.h,
              fit: BoxFit.cover,
            ),
          ),
          20.verticalSpace,
          Text(
            AppLocalizations.of(context).maintenanceSuccessConfirmWithin24Hours,
            style: AppTextStyleSU.semiBold16(
              AppColors.primaryText,
            ).copyWith(height: 1.1),
            textAlign: TextAlign.center,
          ),
          16.verticalSpace,
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: AppLocalizations.of(context).maintenanceSuccessStartingPrefix,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.1),
              children: [
                TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).maintenanceSuccessStartDatePlaceholder,
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryText,
                  ).copyWith(height: 1.1),
                ),
                TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).maintenanceSuccessReminderSuffix,
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                  ).copyWith(height: 1.1),
                ),
              ],
            ),
          ),
          24.verticalSpace,
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const YourTourView()),
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TaskDetailsView(taskId: taskId),
                ),
              );
            },
            child: Text(
              AppLocalizations.of(context).done,
              style: AppTextStyleSU.semiBold16(const Color(0xFF176FEB)),
            ),
          ),
          24.verticalSpace,
        ],
      ),
    );
  }
}
