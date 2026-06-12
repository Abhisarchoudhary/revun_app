import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class CreditReportGeneratingDialog extends StatelessWidget {
  final VoidCallback? onContinue;

  const CreditReportGeneratingDialog({super.key, this.onContinue});

  static void show(BuildContext context, {VoidCallback? onContinue}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2), // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return CreditReportGeneratingDialog(onContinue: onContinue);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
      child: Center(
        child: Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with close button
              Padding(
                padding: EdgeInsets.only(top: 24.h, right: 16.w, left: 16.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 24.w, height: 24.h),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          AppLocalizations.of(context).creditReportGeneratingTitle,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        width: 24.w,
                        height: 24.h,
                        decoration: BoxDecoration(
                          color: Color(0xFF001D3D4D).withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: 16.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
                child: Column(
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: AppTextStyleSU.regular16(
                          const Color(0xFF001D3D),
                          textHeight: 1.25,
                        ),
                        children: [
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).creditReportGeneratingIntro,
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).creditReportGeneratingCreditReport,
                            style: AppTextStyleSU.semiBold16(
                              const Color(0xFF001D3D),
                            ),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).creditReportGeneratingMiddle,
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).creditReportGeneratingMyDetails,
                            style: AppTextStyleSU.semiBold16(
                              const Color(0xFF001D3D),
                            ),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).creditReportGeneratingPageSuffix,
                          ),
                        ],
                      ),
                    ),
                    24.verticalSpace,
                    // Property image in dialog
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.asset(
                        "assets/my_stays/creadit_report.png",
                        height: 239.h,
                        width: double.infinity,
                        fit: BoxFit.fill,
                      ),
                    ),
                    24.verticalSpace,
                    AppCommonButton(
                      height: 50,
                      width: double.infinity,
                      text: AppLocalizations.of(context).continueButton,
                      onPressed: () {
                        Navigator.of(context).pop();
                        onContinue?.call();
                      },
                      fontStyle: AppTextStyleSU.semiBold16(
                        AppColors.textWhiteColor,
                      ),
                      backgroundColor: AppColors.primaryColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
