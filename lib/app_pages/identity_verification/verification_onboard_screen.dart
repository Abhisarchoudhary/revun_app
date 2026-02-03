import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class VerificationOnboardView extends StatelessWidget {
  const VerificationOnboardView({super.key});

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
            Text(
              "Let’s get you verified",
              style: AppTextStyleSU.semiBold24(AppColors.primaryText),
            ),
            24.verticalSpace,
            Text(
              "For your safety and a trusted experience, identity verification is required.",
              style: AppTextStyleSU.semiBold18(
                AppColors.primaryText,
                textHeight: 24 / 18,
              ),
            ),
            16.verticalSpace,
            Text(
              "Please upload a valid photo ID to confirm your identity. This helps us maintain a secure environment for both you and our agents.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
                textHeight: 1.6,
              ),
            ),
            11.verticalSpace,
            Image.asset(ImagePath.identityVerificationImage, height: 339.h),
            Spacer(),
            // 74.verticalSpace,
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Your info is handled according to our ",
                    style: AppTextStyleSU.regular14(
                      AppColors.primaryColor,
                      textHeight: 20 / 14,
                    ),
                  ),
                  TextSpan(
                    text: "Privacy Policy.",
                    style: AppTextStyleSU.semiBold14(
                      AppColors.primaryColor,
                      isUnderline: true,
                      textHeight: 20 / 14,
                    ),
                  ),
                  TextSpan(
                    text: " learn more about ",
                    style: AppTextStyleSU.regular14(
                      AppColors.primaryColor,
                      textHeight: 20 / 14,
                    ),
                  ),
                  TextSpan(
                    text: "identity verification.",
                    style: AppTextStyleSU.semiBold14(
                      AppColors.primaryColor,
                      isUnderline: true,
                      textHeight: 20 / 14,
                    ),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            AppCommonButton(
              height: 50.h,
              text: "Add an ID",
              fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              onPressed:
                  () => NavigationService.navigateTo(AppRoutes.idSelectionView),
              width: double.infinity,
              borderRadius: BorderRadius.circular(16.r),
            ),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }
}
