import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:rypm_app/app_pages/chat/services/incoming_call_service.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.settingsOnboardingSeen,
      pages: _settingsOnboardingPages(),
      child: Scaffold(
        appBar: CommonAppbar(title: "Settings"),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _menuItem(
              "Account Details",
              ImagePath.settingsAccountIcon,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.accountDetailPage);
              },
            ),
            _menuItem(
              "Notifications",
              ImagePath.settingsNotificationIcon,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.notificationPage);
              },
            ),
            _menuItem(
              "Security",
              ImagePath.settingsSecurityIcon,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.privacyPage);
              },
            ),
            _menuItem("Wallet", ImagePath.settingsWalletIcon),
            _menuItem(
              "Media",
              ImagePath.settingsMediaIcon,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.mediaSettingsPage);
              },
            ),
            _menuItem(
              "Help & feedback",
              ImagePath.settingsSupportIcon,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.helpAndFeedbackPage);
              },
            ),
            // _menuItem(
            //   "Accessibility",
            //   ImagePath.settingsSupportIcon,
            //   onTap: () {
            //     NavigationService.navigateTo(AppRoutes.assessibilityPage);
            //   },
            // ),
            _menuItem(
              "About Revun",
              ImagePath.logoIcon,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.aboutPage);
              },
            ),
            _menuItem(
              "Invite a Friend",
              ImagePath.settingsReferIcon,
              onTap: () {
                showDialog(
                  context: context,
                  barrierColor: Colors.black.withValues(alpha: 0.7),
                  builder: (context) => ReferEarnDialog(),
                );
              },
            ),
            14.verticalSpace,
            GestureDetector(
              onTap: () => _showLogoutDialog(context),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Text(
                  "Logout",
                  style: AppTextStyleSU.regular18(AppColors.errorColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<OnboardingPageData> _settingsOnboardingPages() {
    const assetPath = 'assets/tutorial/settings';
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Get Instant ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Help',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'You can get the answers to your questions instantly through FAQs.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'One Step ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'at a Time',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Our guided FAQs will help you solve any problems you have on app.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Your Feedback is ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Important',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'We conduct occasional feedback surveys to understand your needs & problems.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Personalized',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Help',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Get help from our customer care team on any questions you have.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Disputes are ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Resolved',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Resolving disputes is extremely important to us. Feel free to lodge one & we will back you!',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Track',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Your Case',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Everything you need to know about your dispute case, status, case ID, case manager, and more.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: AppTextStyleSU.medium14(AppColors.primaryColor),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _performLogout(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorColor,
              ),
              child: Text(
                'Logout',
                style: AppTextStyleSU.medium14(Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performLogout(BuildContext context) async {
    try {
      // Disconnect Stream Chat & Video clients.
      // ChatCubit is scoped under BottomNavigationBarView, so it may
      // not be accessible from this route's context.
      try {
        await context.read<ChatCubit>().disconnectChat();
      } catch (_) {
        // ChatCubit not in widget tree — clean up directly
        IncomingCallService.instance.dispose();
        await StreamVideo.reset(disconnect: true);
      }

      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();

      // Clear stored preferences (token, etc.)
      await PreferencesManager.clear();

      // Reset global token variable
      token = null;

      // Navigate to splash (which redirects to login)
      NavigationService.navigateToAndRemoveAll(AppRoutes.splash);
    } catch (e) {
      debugPrint('Logout error: $e');
      if (context.mounted) {
        ShowAppMessage.showToast(
          'Failed to logout. Please try again.',
          type: ToastType.error,
        );
      }
    }
  }
}

Widget _menuItem(String title, String iconPath, {VoidCallback? onTap}) {
  return InkWell(
    onTap: () {
      onTap?.call();
      print("Tapped → $title");
    },
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          SizedBox(
            width: 30.sp,
            height: 30.sp,
            child: SvgPicture.asset(
              iconPath,
              width: 30.sp,
              height: 30.sp,
              fit: BoxFit.fitWidth,
              // colorFilter: ColorFilter.mode(Color(0xFF0A2342), BlendMode.srcIn),
            ),
          ),
          SizedBox(width: 16),
          Text(title, style: AppTextStyleSU.regular18(AppColors.primaryColor)),
          Spacer(),
          Icon(
            Icons.arrow_forward_ios,
            size: 18.sp,
            color: AppColors.primaryColor,
          ),
        ],
      ),
    ),
  );
}

class ReferEarnDialog extends StatelessWidget {
  const ReferEarnDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      // Adjust sigmaX and sigmaY to increase/decrease blur
      filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
      child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0), // Large rounded corners
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Shrink wrap height
            children: [
              // Title
              Text(
                "Refer & earn",
                style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
              ),
              16.verticalSpace,

              // Body Text
              Text(
                "Send your unique referral link to your friend and you both earn 10% discount on your first month rent and 100 points.",
                textAlign: TextAlign.center,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ).copyWith(height: 1.4),
              ),
              24.verticalSpace,

              // Copy Link Box
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.fieldBorderColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    // The Link
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          "https://join.homeswipe/re...",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Copy Button
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Clipboard.setData(
                          ClipboardData(text: "https://join.homeswipe/re..."),
                        );
                        ShowAppMessage.showToast(
                          "Link copied",
                          type: ToastType.success,
                        );
                        // Handle Copy Action
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.selectedBGColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Copy",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Social Icons Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SvgPicture.asset(
                    ImagePath.whatsappIcon,
                    width: 28.sp,
                    height: 28.sp,
                  ),
                  // 24.horizontalSpace,
                  SvgPicture.asset(
                    ImagePath.facebookIcon2,
                    width: 28.sp,
                    height: 28.sp,
                  ),
                  // 24.horizontalSpace,
                  SvgPicture.asset(
                    ImagePath.instagramIcon,
                    width: 28.sp,
                    height: 28.sp,
                  ),
                  // 24.horizontalSpace,
                  SvgPicture.asset(
                    ImagePath.xIcon,
                    width: 28.sp,
                    height: 28.sp,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return GestureDetector(
      onTap: () {},
      child: Icon(icon, size: 28, color: AppColors.primaryText),
    );
  }
}
