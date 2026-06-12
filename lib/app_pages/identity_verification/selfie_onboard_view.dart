import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/identity_verification/face_verification_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class SelfieOnboardView extends StatelessWidget {
  const SelfieOnboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).identityVerificationTitle,
        fontSize: 16.sp,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).identityVerificationTakeA,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                children: [
                  TextSpan(
                    text:
                        AppLocalizations.of(context).identityVerificationSelfie,
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            32.verticalSpace,
            Text(
              AppLocalizations.of(context).identityVerificationSelfieSecurity,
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
              text: AppLocalizations.of(context).identityVerificationContinue,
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
