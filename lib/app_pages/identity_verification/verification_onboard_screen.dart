import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class VerificationOnboardView extends StatelessWidget {
  const VerificationOnboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).identityVerificationTitle,
        fontSize: 16.sp,
      ),
      bottomNavigationBar: Container(
        height: 104,
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
        child: AppCommonButton(
          height: 50.h,
          text: AppLocalizations.of(context).identityVerificationAddId,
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
                  text: AppLocalizations.of(
                    context,
                  ).identityVerificationVerifyYour,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(
                        context,
                      ).identityVerificationIdentity,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).identityVerificationRequiredSafety,
                style: AppTextStyleSU.semiBold18(
                  AppColors.primaryText,
                  textHeight: 24 / 18,
                ),
              ),
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).identityVerificationUploadPhotoId,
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
                  text: AppLocalizations.of(
                    context,
                  ).identityVerificationHandledPerPolicy,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(
                        context,
                      ).identityVerificationPrivacyPolicy,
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
