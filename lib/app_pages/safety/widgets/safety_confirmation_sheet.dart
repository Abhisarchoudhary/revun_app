import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class SafetyConfirmationSheet {
  static void showSafetyConfirmationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.r),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).safetyThanksForLettingUsKnow,
                          style: AppTextStyleSU.bold24(
                            AppColors.primaryText,
                            textHeight: 1.2,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(context)
                                    .safetyYourSafetyMattersToUs,
                                style: AppTextStyleSU.regular16(
                                  AppColors.verifyColor,
                                ),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context)
                                    .safetyTeamReviewingReport,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context)
                                    .safetyAppreciateSpeakingUp,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 72.w,
                    color: AppColors.verifyColor,
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                height: 42.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.newPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    AppLocalizations.of(context).safetyDone,
                    style: AppTextStyleSU.bold16(AppColors.textWhiteColor),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
  }
}
