import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfirmTourDialogWidget extends StatelessWidget {
  final bool isFromPropertyDetails;
  const ConfirmTourDialogWidget({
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "verify",
                            style: AppTextStyleSU.semiBold20(
                              AppColors.primaryText,
                              textHeight: 1.20,
                            ),
                          ),
                          TextSpan(
                            text: " your profile",
                            style: AppTextStyleSU.regular20(
                              AppColors.primaryText,
                              textHeight: 1.20,
                            ),
                          ),
                        ],
                        text: "To confirm the tour we will need you to ",
                        style: AppTextStyleSU.regular20(
                          AppColors.primaryText,
                          textHeight: 1.20,
                        ),
                      ),
                    ),
                  ),
                  40.verticalSpace,
                  Image.asset(
                    ImagePath.verificationPopupImage,
                    height: 144.h,
                    width: 144.w,
                  ),
                  24.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: AppCommonTextButton(
                          text: "Back",
                          onPressed: () => NavigationService.goBack,
                          fontStyle: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                          ),
                          height: 50.h,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: AppCommonTextButton(
                          borderRadius: BorderRadius.circular(16.r),
                          text: "Verify Now",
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
