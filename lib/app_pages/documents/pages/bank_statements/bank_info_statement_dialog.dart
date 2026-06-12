import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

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
                            AppLocalizations.of(context).bankStatementsTitle,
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
                          TextSpan(text: AppLocalizations.of(context).bankInfoUploadPrefix),
                          TextSpan(
                            text: AppLocalizations.of(context).bankInfoUploadHighlight,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                              text:
                              AppLocalizations.of(context).bankInfoUploadSuffix),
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
                          TextSpan(text: AppLocalizations.of(context).bankInfoAcceptedFormatPrefix),
                          TextSpan(
                            text: AppLocalizations.of(context).bankInfoAcceptedFormatHighlight,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                              text:
                              AppLocalizations.of(context).bankInfoAcceptedFormatSuffix),
                        ],
                      ),
                    ),

                    24.verticalSpace,
                    Text(
                      AppLocalizations.of(context).bankInfoMustShow,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 24 / 16,
                      ),
                    ),
                    2.verticalSpace,
                    _buildBullet("• ${AppLocalizations.of(context).bankInfoBulletFullName}"),
                    _buildBullet("• ${AppLocalizations.of(context).bankInfoBulletBankName}"),
                    _buildBullet("• ${AppLocalizations.of(context).bankInfoBulletAccountNumber}"),
                    _buildBullet("• ${AppLocalizations.of(context).bankInfoBulletTransactionHistory}"),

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
