import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class CancelShowingDialog extends StatelessWidget {
  final VoidCallback cancelAnywayTap;
  final VoidCallback rescheduleTap;

  const CancelShowingDialog({
    super.key,
    required this.cancelAnywayTap,
    required this.rescheduleTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(),
          child: Center(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      20.horizontalSpace,
                      Text(
                        "Change of plans?",
                        textAlign: TextAlign.center,
                        style: AppTextStyleSU.semiBold20(
                          AppColors.primaryText,
                          textHeight: 24 / 20,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgIcon(
                            assetPath: ImagePath.closeIcon,
                            color: AppColors.primaryColor,
                            height: 14.h,
                            width: 14.w,
                          ),
                        ),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      "We get it! Would you like to reschedule instead of canceling?",
                      textAlign: TextAlign.center,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                  ),
                  24.verticalSpace,
                  Row(
                    children: [
                      // GestureDetector(
                      //   onTap: cancelAnywayTap,
                      //   child: Container(
                      //     height: 44.h,
                      //     padding: EdgeInsets.symmetric(horizontal: 14.w),
                      //     decoration: BoxDecoration(
                      //       color: AppColors.textWhiteColor,
                      //       borderRadius: BorderRadius.circular(16.r),
                      //       border: Border.all(
                      //         color: AppColors.primaryText,
                      //         width: 1.5,
                      //       ),
                      //     ),
                      //     child: Center(
                      //       child: Text(
                      //         "Cancel Anyway",
                      //         style: AppTextStyleSU.semiBold16(
                      //           AppColors.primaryText,
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      Expanded(
                        child: AppCommonTextButton(text: "Cancel Anyway", onPressed: cancelAnywayTap,
                          fontStyle: AppTextStyleSU.regular16(AppColors.errorTextColor),
                        ),
                      ),
                      Expanded(
                        child: AppCommonTextButton(
                          padding: EdgeInsets.symmetric(horizontal: 15.w,vertical: 13.h),
                          text: "Reschedule Tour", onPressed: rescheduleTap,
                          fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
