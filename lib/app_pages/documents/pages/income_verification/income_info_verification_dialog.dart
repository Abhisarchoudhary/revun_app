import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class IncomeInfoVerificationDialog extends StatelessWidget {
  const IncomeInfoVerificationDialog({super.key});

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
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.h),
              child: Material(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(
                          width: 24,
                        ), // placeholder to balance the close icon
                        Expanded(
                          child: Text(
                            "Income Verification Letter",
                            textAlign:
                                TextAlign.center, // ensures text stays centered
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                        Container(
                          height: 24.h,
                          width: 24.w,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            child: SvgIcon(assetPath: ImagePath.closeSVGIcon),
                          ),
                        ),
                      ],
                    ),

                    40.verticalSpace,
                    RichText(
                      text: TextSpan(
                        text:
                            "This letter is issued by your employer to confirm your ",
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                          textHeight: 24 / 16,
                        ),
                        children: [
                          TextSpan(
                            text:
                                "current employment status, income, and any government assistance programs, ",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                            text: "if applicable.",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    24.verticalSpace,
                    Text(
                      "It must include: ",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 24 / 14,
                      ),
                    ),
                    2.verticalSpace,
                    _buildBullet("Your full name"),
                    _buildBullet("Employer's name & company letterhead"),
                    _buildBullet("Your monthly or annual income"),
                    _buildBullet("Employer's signature and contact details"),
                    _buildBullet("Date of issue"),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBullet(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 8),
        Text("• ", style: AppTextStyleSU.regular16(AppColors.primaryText)),
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
              textHeight: 24 / 16,
            ),
          ),
        ),
      ],
    );
  }
}
