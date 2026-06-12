import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/common_privacy_selection_screen.dart';
import 'package:revun/app_pages/settings/privacy_and_security/cubit/login_activity_cubit.dart';
import 'package:revun/app_pages/settings/privacy_and_security/cubit/login_activity_state.dart';
import 'package:revun/app_pages/settings/privacy_and_security/how_people_find_you_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/settings/notification.dart';
import 'package:revun/models/settings/privacy_security_settings.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  static final _profilePictureOptions = [
    SelectionOption(
      id: 'everyone',
      title: 'Everyone',
      subtitle: 'All HomeSwipe users can see your picture.',
    ),
    SelectionOption(
      id: 'verified',
      title: 'Verified users (default)',
      subtitle: 'Only verified users can see your picture.',
    ),
    SelectionOption(
      id: 'associated',
      title: 'Associated',
      subtitle:
          'Only those who are associated to you including your chat recipients, roommates, tenants, owners, and agents can see your picture.',
    ),
    SelectionOption(
      id: 'nobody',
      title: 'Nobody',
      subtitle: 'Your profile picture will be hidden from everyone.',
    ),
  ];

  static final _profileIntroductionOptions = [
    SelectionOption(
      id: 'everyone',
      title: 'Everyone',
      subtitle: 'Everyone can see your introduction.',
    ),
    SelectionOption(
      id: 'verified',
      title: 'Verified users (default)',
      subtitle: 'Only verified users can see your introduction.',
    ),
    SelectionOption(
      id: 'associated',
      title: 'Associated',
      subtitle:
          'Only those who are associated to you including your chat recipients, roommates, tenants, owners, and agents can see your picture.',
    ),
    SelectionOption(
      id: 'nobody',
      title: 'Nobody',
      subtitle: 'Your introduction will be hidden from everyone.',
    ),
  ];

  static final _addToGroupOptions = [
    SelectionOption(
      id: 'everyone',
      title: 'Everyone',
      subtitle: 'All HomeSwipe users can see your picture.',
    ),
    SelectionOption(
      id: 'verified',
      title: 'Verified users (default)',
      subtitle: 'Only verified users can see your picture.',
    ),
    SelectionOption(
      id: 'associated',
      title: 'Associated',
      subtitle:
          'Only those who are associated to you including your chat recipients, roommates, tenants, owners, and agents can see your picture.',
    ),
    SelectionOption(
      id: 'nobody',
      title: 'Nobody',
      subtitle: 'You cannot be added to group without your permission.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LoginActivityCubit>().fetchPrivacySecuritySettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).privacySecurityTitle,
      ),
      body: BlocConsumer<LoginActivityCubit, LoginActivityState>(
        listenWhen:
            (a, b) =>
                a.errorMessage != b.errorMessage || a.isLoading != b.isLoading,
        listener: (context, state) {
          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            context.read<LoginActivityCubit>().clearErrorAndLogoutFlags();
          }
        },
        buildWhen:
            (a, b) =>
                a.privacySettings != b.privacySettings ||
                a.isLoading != b.isLoading,
        builder: (context, state) {
          if (state.isLoading && state.privacySettings == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final privacy = state.privacySettings?.privacy;
          final accountSecurity = state.privacySettings?.accountSecurity;
          final hpfu = privacy?.howPeopleFindYou;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                  AppLocalizations.of(context).privacySecurityPersonalInfo,
                ),
                _buildPrivacyNavItem(
                  context,
                  title: AppLocalizations.of(context).privacySecurityProfilePicture,
                  currentValue: privacyVisibilityDisplayLabel(
                    privacy?.profilePictureVisibility,
                  ),
                  apiKey: 'profile_picture_visibility',
                  options: _profilePictureOptions,
                ),
                _buildPrivacyNavItem(
                  context,
                  title: AppLocalizations.of(context).privacySecurityProfileIntroduction,
                  currentValue: privacyVisibilityDisplayLabel(
                    privacy?.profileIntroductionVisibility,
                  ),
                  apiKey: 'profile_introduction_visibility',
                  options: _profileIntroductionOptions,
                ),
                _buildPrivacyNavItem(
                  context,
                  title: AppLocalizations.of(context).privacySecurityAddToGroup,
                  currentValue: privacyVisibilityDisplayLabel(
                    privacy?.addToGroup,
                  ),
                  apiKey: 'add_to_group',
                  options: _addToGroupOptions,
                ),
                _buildHowPeopleFindYouNavItem(
                  context,
                  title: AppLocalizations.of(context).privacySecurityHowPeopleFindYou,
                  hpfu: hpfu,
                ),
                16.verticalSpace,
                _buildToggleItem(
                  title: AppLocalizations.of(context).privacySecurityReadReceipts,
                  subtitle:
                      AppLocalizations.of(context).privacySecurityReadReceiptsSubtitle,
                  value: privacy?.readReceipts ?? true,
                  onChanged: (val) async {
                    await context
                        .read<LoginActivityCubit>()
                        .updatePrivacySecuritySettings({
                          'privacy': {'read_receipts': val},
                        });
                  },
                ),
                16.verticalSpace,
                _buildSectionHeader(
                  AppLocalizations.of(context).privacySecurityAccountSecurity,
                ),
                _buildNavItem2(
                  title: AppLocalizations.of(context).privacySecurityAppLock,
                  // subtitle: (accountSecurity?.appLock == true) ? 'On' : 'Off',
                  onTap: () {
                    NavigationService.navigateTo(AppRoutes.appLockDetailPage);
                  },
                ),
                _buildNavItem2(
                  title: AppLocalizations.of(context).privacySecurityTwoFactorAuth,
                  onTap: () {
                    NavigationService.navigateTo(AppRoutes.twoFAPage);
                  },
                ),
                _buildNavItem2(
                  title: AppLocalizations.of(context).privacySecurityLoginActivity,
                  onTap: () {
                    NavigationService.navigateTo(AppRoutes.loginActivityPage);
                  },
                ),
                _buildNavItem2(
                  title: AppLocalizations.of(context).privacySecurityBlockedContacts,
                ),
                _buildNavItem2(
                  title: AppLocalizations.of(context).privacySecurityExportData,
                  onTap: () {
                    NavigationService.navigateTo(AppRoutes.exportDataPage);
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHowPeopleFindYouNavItem(
    BuildContext context, {
    required String title,
    HowPeopleFindYou? hpfu,
  }) {
    final parts = <String>[];
    if (hpfu?.phoneNumber == true) {
      parts.add(AppLocalizations.of(context).privacySecurityPhoneNumber);
    }
    if (hpfu?.emailAddress == true) {
      parts.add(AppLocalizations.of(context).privacySecurityEmailAddress);
    }
    if (hpfu?.peopleYouMayKnow == true) {
      parts.add(AppLocalizations.of(context).privacySecurityPeopleYouMayKnow);
    }
    final currentValue =
        parts.isEmpty
            ? AppLocalizations.of(context).privacySecurityOff
            : parts.join(', ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const HowPeopleFindYouPage(),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                SizedBox(height: 8.sp),
                SizedBox(
                  width: 280.w,
                  child: Text(
                    currentValue,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                  ),
                ),
              ],
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyNavItem(
    BuildContext context, {
    required String title,
    required String currentValue,
    required String apiKey,
    required List<SelectionOption> options,
  }) {
    final currentId =
        apiKey == 'profile_picture_visibility'
            ? privacyVisibilityApiValueToOptionId(
              context
                  .read<LoginActivityCubit>()
                  .state
                  .privacySettings
                  ?.privacy
                  ?.profilePictureVisibility,
            )
            : apiKey == 'profile_introduction_visibility'
            ? privacyVisibilityApiValueToOptionId(
              context
                  .read<LoginActivityCubit>()
                  .state
                  .privacySettings
                  ?.privacy
                  ?.profileIntroductionVisibility,
            )
            : privacyVisibilityApiValueToOptionId(
              context
                  .read<LoginActivityCubit>()
                  .state
                  .privacySettings
                  ?.privacy
                  ?.addToGroup,
            );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => GenericSelectionScreen(
                    pageTitle: title,
                    options: options,
                    initialSelectionId: currentId,
                    onSelectionChanged: (selectedId) async {
                      final apiValue = privacyVisibilityOptionIdToApiValue(
                        selectedId,
                      );
                      await context
                          .read<LoginActivityCubit>()
                          .updatePrivacySecuritySettings({
                            'privacy': {apiKey: apiValue},
                          });
                    },
                  ),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                SizedBox(height: 8.sp),
                Text(
                  currentValue,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                ),
              ],
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  // Widget for Section Headers (e.g., "Personal info")
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 16.h, bottom: 10.h),
      child: Text(
        title,
        style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
      ),
    );
  }

  Widget _buildNavItem2({
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: InkWell(
        onTap: () {
          onTap?.call();
          // Navigate
        },
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                  ),
                ],
              ],
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}

// Widget for items with a Switch/Toggle
Widget _buildToggleItem({
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 16.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyleSU.regular18(AppColors.primaryColor),
            ),
            8.verticalSpace,
            SizedBox(
              width: 280.w,
              child: Text(
                subtitle,
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor2,
                ).copyWith(height: 1.4),
              ),
            ),
          ],
        ),
        // Spacer(),
        SizedBox(
          width: 50,
          child: Switch(
            value: value,
            onChanged: onChanged,
            // Exact styling to match the image (Checkmark inside thumb)
            activeThumbColor: AppColors.newPrimaryColor,
            activeTrackColor: AppColors.primaryBlurColor,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey.shade300,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
            thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
              if (states.contains(WidgetState.selected)) {
                return const Icon(
                  Icons.check,
                  color: AppColors.textWhiteColor,
                  size: 16,
                );
              }
              return const Icon(
                Icons.circle,
                color: Colors.transparent,
                size: 16,
              );
            }),
          ),
        ),
      ],
    ),
  );
}
