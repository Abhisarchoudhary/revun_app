import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VerifyIdentityDialogWidget extends StatelessWidget {
  final bool isFromPropertyDetails;

  const VerifyIdentityDialogWidget({
    super.key,
    this.isFromPropertyDetails = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
              child: Column(
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text:
                          "${AppLocalizations.of(context).yourTourVerifyIdentityTitle}\n\n",
                      style: AppTextStyleSU.semiBold20(
                        AppColors.primaryText,
                        textHeight: 1.20,
                      ),
                      children: [
                        TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).yourTourVerifyIdentitySubtitle,
                          style: AppTextStyleSU.regular20(
                            AppColors.primaryText,
                            textHeight: 1.20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  40.verticalSpace,
                  Image.asset(
                    ImagePath.verificationPopupImage,
                    height: 144.h,
                    width: 144.w,
                  ),
                  40.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: AppCommonTextButton(
                          text: AppLocalizations.of(context).yourTourBack,
                          onPressed: () => NavigationService.goBack,
                          fontStyle: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                          ),
                          height: 50.h,
                        ),
                      ),
                      Expanded(
                        child: AppCommonTextButton(
                          borderRadius: BorderRadius.circular(16.r),
                          text: AppLocalizations.of(context).yourTourVerifyNow,
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            if (isFromPropertyDetails) {
                              await prefs.setBool("FromOfferToLease", true);
                            } else {
                              await prefs.setBool("FromOfferToLease", false);
                            }
                            NavigationService.navigateTo(
                              AppRoutes.verificationOnboardView,
                            );
                          },
                          height: 50.h,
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
}
