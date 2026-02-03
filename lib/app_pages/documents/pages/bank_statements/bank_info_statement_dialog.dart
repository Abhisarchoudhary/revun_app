import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class BankInfoStatementDialog extends StatelessWidget {
  const BankInfoStatementDialog({super.key});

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
                        const SizedBox(width: 24), // placeholder to balance the close icon
                        Expanded(
                          child: Text(
                            "Bank Statements",
                            textAlign: TextAlign.center, // ensures text stays centered
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: SvgIcon(assetPath: ImagePath.closeSVGIcon),
                        ),
                      ],
                    ),

                    40.verticalSpace,
                    RichText(
                      textAlign: TextAlign.start, // optional, if you want centered text
                      text: TextSpan(
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                          textHeight: 24 / 16,
                        ),
                        children: [
                          const TextSpan(text: "Upload your bank statements for the last "),
                          TextSpan(
                            text: "last 30, 60 and 90 days",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          const TextSpan(
                              text:
                              " to verify your financial details."),
                        ],
                      ),
                    ),

                    24.verticalSpace,
                    RichText(
                      textAlign: TextAlign.start, // optional, if you want centered text
                      text: TextSpan(
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                          textHeight: 24 / 16,
                        ),
                        children: [
                          const TextSpan(text: "Accepted format: "),
                          TextSpan(
                            text: "PDF bank statements or official transaction documents ",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          const TextSpan(
                              text:
                              " (no screenshots)."),
                        ],
                      ),
                    ),

                    24.verticalSpace,
                    Text(
                      "Your statements must clearly show:",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 24 / 16,
                      ),
                    ),
                    2.verticalSpace,
                    _buildBullet("• Your full name"),
                    _buildBullet("• Bank name and logo"),
                    _buildBullet("• Account number (partially visible)"),
                    _buildBullet("• Complete transaction history for the\n  selected period"),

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
        SizedBox(width: 8,),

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
