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

class GovtIdIntroView extends StatelessWidget {
  const GovtIdIntroView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Identity Verification", fontSize: 16.sp),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          24.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Verify Your ",
                    style: AppTextStyleSU.semiBold24(AppColors.textBlackColor),
                  ),
                  TextSpan(
                    text: "Identity",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
          ),
          24.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              "Identity verification is required for your safety and a trusted experience.",
              style: AppTextStyleSU.semiBold18(
                AppColors.textBlackColor,
                textHeight: 1.33,
              ),
            ),
          ),
          24.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              "Please upload a valid photo ID to confirm your identity. This helps keep our platform secure.",
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
                textHeight: 1.375,
              ),
            ),
          ),
          // 24.verticalSpace,
          Container(
            width: double.infinity,
            height: 369.h,

            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    ImagePath.identityVerificationImage,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 60.h,
                  left: 60.w,
                  child: SvgPicture.asset(
                    ImagePath.poweredByRevunTenant,
                    height: 45.h,
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ],
            ),
          ),

          8.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "All information is handled according to our ",
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                  TextSpan(
                    text: "Privacy Policy.",
                    style: AppTextStyleSU.regular14(AppColors.primaryColor),
                  ),
                ],
              ),
            ),
          ),

          43.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: AppCommonButton(
              text: "Add ID",
              height: 50.h,
              width: double.infinity,
              borderRadius: BorderRadius.circular(16.r),
              backgroundColor: AppColors.newPrimaryColor,
              onPressed: () {
                NavigationService.navigateTo(AppRoutes.govtIdSelectionView);
              },
            ),
          ),

          24.verticalSpace,
        ],
      ),
    );
  }
}
