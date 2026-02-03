import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/identity_verification/cubit/identity_cubit.dart';
import 'package:rypm_app/app_pages/identity_verification/widgets/tour_confirm_dialog_widget.dart';
import 'package:rypm_app/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_common_outline_button.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../routes/app_pages.dart';
import '../../utils/navigation.dart';

class YouAreVerifiedView extends StatelessWidget {
  const YouAreVerifiedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            MediaQuery.of(context).padding.top.verticalSpace,
            48.verticalSpace,
            Text(
              "You’re Verified!",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            32.verticalSpace,
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(200),
                border: Border.all(color: AppColors.blueSegment, width: 4.w),
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(200),
                    child: Image.file(
                      // ImagePath.youAreVerifiedImage,
                      File(context.read<IdentityCubit>().state.userFaceVerificationImage?.path??''),
                      fit: BoxFit.cover,
                      width: 245.w,
                      height: 245.h,
                    ),
                  ),
                  Positioned(
                    right: 16.w,
                    bottom: 16.h,
                    child: SvgIcon(
                      assetPath: ImagePath.verifiedBlueIcon,
                      height: 40,
                      width: 40,
                    ),
                  ),
                ],
              ),
            ),
            32.verticalSpace,
            Text(
              "Thank you for uploading your ID. Your verification is now complete, and everything is set for your upcoming tour. We’re excited to assist you in finding your next home!",
              style: AppTextStyleSU.regular16(
                AppColors.textBlackColor,
                textHeight: 1.55,
              ),
              textAlign: TextAlign.center,
            ),
            Spacer(),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text:
                    "   You can update your profile picture anytime by going to ",
                style: AppTextStyleSU.regular16(
                  AppColors.textBlackColor,
                  textHeight: 1.6,
                ),
                children: [
                  TextSpan(
                    text: "Edit Profile.",
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryColor,
                      textHeight: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            28.verticalSpace,
            Row(
              children: [
                Expanded(
                  child: AppCommonOutlineButton(
                    text: "Edit Profile",
                    onPressed: () {
                      if (isGovernmentIdTileTapped) {
                        isGovernmentIdTileTapped = false;
                        NavigationService.navigateToReplacementAndRemove(
                          AppRoutes.documentsView,
                          untilRouteName: AppRoutes.documentsView,
                        );
                        NavigationService.goBack;
                      } else if (isGetPreApprovedTileTapped) {
                        isGetPreApprovedTileTapped = false;
                        NavigationService.navigateToReplacementAndRemove(
                          AppRoutes.profileView,
                          untilRouteName: AppRoutes.profileView,
                        );
                      } else {
                        NavigationService.navigateToReplacementAndRemove(
                          AppRoutes.verificationOnboardView,
                          untilRouteName: AppRoutes.verificationOnboardView,
                        );
                        NavigationService.goBack;
                      }
                    },
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                16.horizontalSpace,
                Expanded(
                  child: AppCommonButton(
                    fontStyle: AppTextStyleSU.semiBold18(
                      AppColors.textWhiteColor,
                    ),
                    text: "Done",
                    onPressed: () async {
                      if (isGovernmentIdTileTapped) {
                        isGovernmentIdTileTapped = false;
                        NavigationService.navigateToReplacementAndRemove(
                          AppRoutes.documentsView,
                          untilRouteName: AppRoutes.documentsView,
                        );
                        // NavigationService.goBack;
                      } else if (isGetPreApprovedTileTapped) {
                        isGetPreApprovedTileTapped = false;
                        NavigationService.navigateToReplacementAndRemove(
                          AppRoutes.profileView,
                          untilRouteName: AppRoutes.profileView,
                        );
                      } else {
                        final prefs = await SharedPreferences.getInstance();

                        // Check if we should navigate to terms (from offer flow)
                        final shouldGoToTerms =
                            prefs.getBool("FromOfferToLease") ?? false;
                        print("shouldGoToTerms: $shouldGoToTerms");
                        PreferencesManager.setBool(
                          PreferencesKeys.isUserFaceVerified,
                          true,
                        );
                        isUserFaceVerified = true;
                        if (shouldGoToTerms) {
                          // Clear the flag only when navigating to terms page
                          await prefs.setBool("FromOfferToLease", false);
                          NavigationService.navigateTo(
                            AppRoutes.termsAndConditionView,
                          );
                        } else {
                          showDialog(
                            context: context,
                            builder: (context) => TourConfirmDialogWidget(tour: context.read<YourTourCubit>().state.tour,),
                          );
                        }
                      }
                    },
                    height: 50.h,
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ],
            ),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }
}
