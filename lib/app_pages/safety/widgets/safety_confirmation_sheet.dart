import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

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
                          "Thanks for letting us know",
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
                                text: "Your safety matters to us.",
                                style: AppTextStyleSU.regular16(
                                  AppColors.verifyColor,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "\n\nOur team is reviewing the report and will take appropriate action if needed.",
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "\n\nWe appreciate you speaking up and helping make tours safer for everyone.",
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
                    "Done",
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
