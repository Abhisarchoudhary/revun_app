import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
      bottomNavigationBar: Container(
        height: 104,
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
        child: AppCommonButton(
          height: 50.h,
          text: "Add ID",
          borderColor: Colors.transparent,
          backgroundColor: AppColors.newPrimaryColor,
          fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
          onPressed:
              () => NavigationService.navigateTo(AppRoutes.idSelectionView),
          width: double.infinity,
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              24.verticalSpace,
              RichText(
                text: TextSpan(
                  text: "Verify Your ",
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: "Identity",
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              Text(
                "Identity verification is required for your safety and a trusted experience.",
                style: AppTextStyleSU.semiBold18(
                  AppColors.primaryText,
                  textHeight: 24 / 18,
                ),
              ),
              24.verticalSpace,
              Text(
                "Please upload a valid photo ID to confirm your identity. This helps keep our platform secure.",
                style: AppTextStyleSU.regular16(
                  AppColors.subTextColor,
                  textHeight: 1.6,
                ),
              ),
              24.verticalSpace,
              Stack(
                children: [
                  Image.asset(
                    ImagePath.identityVerificationImage,
                    height: 369.h,
                    fit: BoxFit.fitHeight,
                  ),
                  Positioned(
                    top: 60.h,
                    left: 50.w,
                    child: SvgPicture.asset(
                      ImagePath.poweredByRevunTenant,
                      height: 45.h,
                      fit: BoxFit.fitHeight,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              8.verticalSpace,
              RichText(
                text: TextSpan(
                  text: "All information is handled according to our ",
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  children: [
                    TextSpan(
                      text: "Privacy Policy",
                      style: AppTextStyleSU.regular14(AppColors.primaryColor),
                    ),
                    TextSpan(
                      text: ".",
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ],
                ),
              ),
              104.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
