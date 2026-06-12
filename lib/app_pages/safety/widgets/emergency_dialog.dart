import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyDialog {
  static void showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: const Color(0x4D001D3D),
      builder: (context) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 24.w),
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).safetyNeedEmergencyAssistance,
                    style: AppTextStyleSU.bold20(AppColors.primaryText),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    AppLocalizations.of(context).safetyEmergencyConnectMessage,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 1.5,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Row(
                    children: [
                      SizedBox(
                        width: 104.w,
                        height: 50.h,
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context).safetyCancel,
                            style: AppTextStyleSU.bold16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: SizedBox(
                          height: 50.h,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              gradient: const LinearGradient(
                                begin: Alignment(-0.5, -0.8),
                                end: Alignment(0.5, 0.8),
                                colors: [
                                  Color(0xFFFB2C36),
                                  Color(0xA3FB2C36),
                                ],
                              ),
                            ),
                            child: TextButton(
                              onPressed: () async {
                                final uri = Uri.parse('tel:911');
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                                if (context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                              style: TextButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                              child: Text(
                                AppLocalizations.of(context).safetyCall911,
                                style: AppTextStyleSU.bold16(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
