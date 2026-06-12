import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/identity_verification/cubit/identity_cubit.dart';
import 'package:revun/app_pages/identity_verification/widgets/tour_confirm_dialog_widget.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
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
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).identityVerificationYourePrefix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).identityVerificationVerified,
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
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
                      File(
                        context
                                .read<IdentityCubit>()
                                .state
                                .userFaceVerificationImage
                                ?.path ??
                            ImagePath.youAreVerifiedImage,
                      ),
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
              AppLocalizations.of(context).identityVerificationVerifiedMessage,
              style: AppTextStyleSU.regular16(
                AppColors.textBlackColor,
                textHeight: 1.55,
              ),
              textAlign: TextAlign.center,
            ),
            Spacer(),
            AppCommonButton(
              fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              text: AppLocalizations.of(context).identityVerificationDone,
              backgroundColor: AppColors.newPrimaryColor,
              borderColor: Colors.transparent,
              onPressed: () async {
                if (isFromInviteTenantFlow) {
                  isFromInviteTenantFlow = false;
                  PreferencesManager.setBool(
                    PreferencesKeys.isUserFaceVerified,
                    true,
                  );
                  isUserFaceVerified = true;
                  NavigationService.navigatePopUntil(
                    AppRoutes.inviteTenantView,
                  );
                } else if (isGovernmentIdTileTapped) {
                  isGovernmentIdTileTapped = false;
                  NavigationService.navigateToReplacementAndRemove(
                    AppRoutes.documentsView,
                    untilRouteName: AppRoutes.documentsView,
                  );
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
                      builder:
                          (context) => TourConfirmDialogWidget(
                            tour: context.read<YourTourCubit>().state.tour,
                          ),
                    );
                  }
                }
              },
              height: 50.h,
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
