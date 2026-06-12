import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class TourStatusLabel extends StatelessWidget {
  final PropertyScheduleStatus status;
  final String? expiresIn;

  const TourStatusLabel({super.key, required this.status, this.expiresIn});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case PropertyScheduleStatus.confirmed:
        return _tourStatusLabel(
          backgroundColor: AppColors.verifyColor.withValues(alpha: 0.64),
          text: AppLocalizations.of(context).tourStatusConfirmed,
        );
      case PropertyScheduleStatus.pending:
        return _tourStatusLabel(
          backgroundColor: AppColors.newSurfaceColor.withValues(alpha: 0.3),
          text: AppLocalizations.of(context).tourStatusScheduled,
        );
      case PropertyScheduleStatus.cancelled:
        return _tourStatusLabel(
          backgroundColor: AppColors.errorColor.withValues(alpha: 0.64),
          text: AppLocalizations.of(context).tourStatusCancelled,
        );
      case PropertyScheduleStatus.completed:
        return _tourStatusLabel(
          backgroundColor: AppColors.newSurfaceColor.withValues(alpha: 0.3),
          text: AppLocalizations.of(context).tourStatusCompleted,
        );
      case PropertyScheduleStatus.started:
        return _tourStatusLabel(
          backgroundColor: AppColors.newSurfaceColor.withValues(alpha: 0.3),
          text: AppLocalizations.of(context).tourStatusStarted,
        );
    }
  }

  Widget _tourStatusLabel({
    required Color backgroundColor,
    required String text,
  }) => ClipRRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: RichText(
          text: TextSpan(
            text: text,
            style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
            children:
                expiresIn == null
                    ? null
                    : [
                      TextSpan(
                        text: "  •  ",
                        style: AppTextStyleSU.regular16(
                          AppColors.textWhiteColor,
                        ),
                      ),
                      TextSpan(
                        text: expiresIn,
                        style: AppTextStyleSU.regular16(
                          AppColors.textWhiteColor,
                        ),
                      ),
                    ],
          ),
        ),
      ),
    ),
  );
}
