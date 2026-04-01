import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/identity_verification/face_verification_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class SelfieOnboardView extends StatelessWidget {
  const SelfieOnboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Identity Verification", fontSize: 16.sp),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            RichText(
              text: TextSpan(
                text: "Take a ",
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                children: [
                  TextSpan(
                    text: "selfie",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            32.verticalSpace,
            Text(
              "For your security, we’ll confirm your identity by matching your selfie with the government-issued ID you submitted.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
                textHeight: 1.6,
              ),
            ),
            24.verticalSpace,
            Image.asset(
              ImagePath.takeSelfieImage,
              height: 393.h,
              fit: BoxFit.fitHeight,
            ),
            Spacer(),
            AppCommonButton(
              fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              text: "Continue",
              backgroundColor: AppColors.newPrimaryColor,
              borderColor: Colors.transparent,
              onPressed: () {
                // NavigationService.navigateTo(AppRoutes.youAreVerifiedView);
                // NavigationService.navigateTo(AppRoutes.youAreVerifiedView);
                showDialog<File?>(
                  context: context,
                  useSafeArea: false,
                  builder: (context) => FaceVerificationView(),
                );
              },
              height: 50.h,
              width: double.infinity,
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}
