import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_dashboard_page.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'roommate_profile_page.dart';

class FindARoomate extends StatelessWidget {
  const FindARoomate({super.key});

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.roommatesOnboardingSeen,
      pages: _roommatesOnboardingPages(),
      child: Scaffold(
        appBar: CommonAppbar(title: AppLocalizations.of(context).roommateFindARoommate),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).roommateFindYourPerfect,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              ),
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).roommateAnswerQuickQuestions,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              ),
              50.verticalSpace,
              // Center(child: OverlappingProfileImages()),
              Image.asset(
                ImagePath.roommate,
                height: 242.h,
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
              // SvgIcon(height: 400.h, width: 400.w, assetPath: ImagePath.roommate),
              50.verticalSpace,
              Row(
                children: [
                  SvgIcon(assetPath: ImagePath.findAroomate),
                  8.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).roommateMatchTenantsLifestyle,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ],
              ),
              16.verticalSpace,
              Row(
                children: [
                  SvgIcon(assetPath: ImagePath.message),
                  8.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).roommateSendReceiveInvites,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ],
              ),
              16.verticalSpace,
              Row(
                children: [
                  SvgIcon(assetPath: ImagePath.bookmark),
                  8.horizontalSpace,
                  Text(
                    "Save potential matches",
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ],
              ),

              110.verticalSpace,
              AppCommonButton(
                width: double.infinity,
                height: 50.h,
                text: "Get started",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => BlocProvider(
                            create: (context) => RoommateProfileCubit(),
                            child: const RoommateProfilePage(),
                          ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<OnboardingPageData> _roommatesOnboardingPages() {
    const assetPath = 'assets/tutorial/roommates';
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Find',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' the Right Roommate',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Browse verified profiles to find someone who fits your lifestyle and living needs.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Match, Manage & Connect',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
          ),
        ),
        description:
            'Match with compatible roommates and manage invites, chats, and connections in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Set Your ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Preferences',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Choose what matters to you. Work schedule, lifestyle, and sleep habits.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Swipe',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' to Find Your Match',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Swipe through verified profiles to discover potential roommates.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Get to ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Know',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Your Roommate',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'View profiles, habits, and preferences before deciding to connect.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Manage',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Roommate Invites',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Review invites and accept or decline matches with one tap.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}
