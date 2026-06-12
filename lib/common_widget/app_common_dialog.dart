import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

import 'app_common_button.dart';

class AppCommonDialog extends StatelessWidget {
  final String title;
  final TextStyle titleStyle;
  final TextStyle bottomTextStyle;
  final String description;
  final String bottomText;
  final bool isDivider;
  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onClose;

  const AppCommonDialog({
    super.key,
    required this.title,
    required this.titleStyle,
    required this.bottomTextStyle,
    required this.description,
    required this.bottomText,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
    required this.onClose,
    required this.isDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Container(
              color: AppColors.primaryColor.withOpacity(
                0.3,
              ), // optional dark layer
            ),
          ),
        ),

        Center(
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.textWhiteColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 8.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        8.verticalSpace,
                        Text(
                          title,
                          style: titleStyle,
                          textAlign: TextAlign.center,
                        ),
                        24.verticalSpace,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Text(
                            description,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ).copyWith(height: 1.25),
                          ),
                        ),
                        isDivider ? 24.verticalSpace : 32.verticalSpace,
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: AppCommonButton(
                              text: primaryButtonText,
                              fontStyle: AppTextStyleSU.semiBold18(
                                AppColors.textWhiteColor,
                              ),
                              onPressed: onPrimaryPressed,
                              backgroundColor: AppColors.newPrimaryColor,
                              disabledBackgroundColor:
                                  AppColors.lightGrayBorderColor,
                              borderRadius: BorderRadius.circular(16.h),
                              borderColor: AppColors.lightGrayBorderColor,
                            ),
                          ),
                        ),
                        8.verticalSpace,
                        Visibility(visible: isDivider, child: 12.verticalSpace),
                        isDivider
                            ? Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: AppColors.backButtonBorderColor,
                                    thickness: 1,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    AppLocalizations.of(context).commonOr,
                                    style: AppTextStyleSU.regular12(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: AppColors.backButtonBorderColor,
                                    thickness: 1,
                                  ),
                                ),
                              ],
                            )
                            : SizedBox(),
                        8.verticalSpace,
                        Visibility(
                          visible: bottomText.isNotEmpty,
                          child: GestureDetector(
                            onTap: onClose,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                bottomText,
                                textAlign: TextAlign.center,
                                style: bottomTextStyle,
                              ),
                            ),
                          ),
                        ),
                        8.verticalSpace,
                        Visibility(visible: isDivider, child: 10.verticalSpace),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
