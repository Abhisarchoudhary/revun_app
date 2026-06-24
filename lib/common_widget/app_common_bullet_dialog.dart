import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class AppCommonBulletDialog extends StatelessWidget {
  final String title;
  final String description;
  final List<String> bulletPoints;
  final String primaryButtonText;
  final String secondaryButtonText;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onSecondaryPressed;
  final bool? addition;

  const AppCommonBulletDialog({
    super.key,
    required this.title,
    required this.description,
    required this.bulletPoints,
    required this.primaryButtonText,
    required this.secondaryButtonText,
    required this.onPrimaryPressed,
    required this.onSecondaryPressed,
    this.addition,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Container(
              color: AppColors.primaryColor.withValues(alpha: 0.3),
            ),
          ),
        ),
        Center(
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(24.r),
              ),
              padding: EdgeInsets.all(20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.semiBold20(
                      AppColors.primaryText,
                      textHeight: 20 / 16,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  16.verticalSpace,
                  Text(
                    "$description\n",
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 1.5,
                      // textHeight: 24 / 14,
                    ),
                    textAlign: TextAlign.left,
                  ),
                  ..._buildBulletList(bulletPoints),
                  24.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AppCommonTextButton(
                        height: 53.h,

                        onPressed: onSecondaryPressed,
                        text: secondaryButtonText,
                        fontStyle: AppTextStyleSU.regular18(
                          AppColors.primaryText,
                        ),
                      ),

                      7.horizontalSpace,
                      AppCommonTextButton(
                        onPressed: onPrimaryPressed,
                        text: '',
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 2.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              if (addition == true)
                                SvgPicture.asset(
                                  ImagePath.addIcon,
                                  height: 20.h,
                                  width: 20.w,
                                  fit: BoxFit.cover,
                                  color: AppColors.newPrimaryColor,
                                ),
                              if (addition == true) 8.horizontalSpace,
                              Text(
                                primaryButtonText,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.newPrimaryColor,
                                ),
                              ),
                              2.verticalSpace,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildBulletList(List<String> items) {
    return items
        .map(
          (e) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                "•  ",
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 24 / 14,
                ),
              ),
              Expanded(
                child: Text(
                  e,
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 24 / 14,
                  ).copyWith(height: 1.4),
                ),
              ),
            ],
          ),
        )
        .toList();
  }
}
