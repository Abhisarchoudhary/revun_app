import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/common_privacy_selection_screen.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/settings/notification.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _readReceipts = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'Privacy & security'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: Personal Info ---
            _buildSectionHeader('Personal info'),

            _buildNavItem(
              context,
              title: 'Profile picture',
              currentValue:
                  'Verified users', // You can display current selection here
              options: [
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
                  subtitle:
                      'Your profile picture will be hidden from everyone.',
                ),
              ],
            ),

            // Example Item: Profile Introduction (Reusing the same logic)
            _buildNavItem(
              context,
              title: 'Profile introduction',
              currentValue: 'Verified users',
              options: [
                SelectionOption(
                  id: 'verified',
                  title: 'Verified users',
                  subtitle: 'Only verified users can see your introduction.',
                ),
                SelectionOption(
                  id: 'everyone',
                  title: 'Everyone',
                  subtitle: 'Everyone can see your introduction.',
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
                  subtitle:
                      'Your profile picture will be hidden from everyone.',
                ),
              ],
            ),
            _buildNavItem(
              context,
              title: 'Add to group',
              currentValue:
                  'Verified users', // You can display current selection here
              options: [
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
                  subtitle:
                      'Your profile picture will be hidden from everyone.',
                ),
              ],
            ),

            // Example Item: Profile Introduction (Reusing the same logic)
            _buildNavItem(
              context,
              title: 'How people find you',
              currentValue: 'Verified users',
              options: [
                SelectionOption(
                  id: 'verified',
                  title: 'Verified users',
                  subtitle: 'Only verified users can see your introduction.',
                ),
                SelectionOption(
                  id: 'everyone',
                  title: 'Everyone',
                  subtitle: 'Everyone can see your introduction.',
                ),
              ],
            ),

            16.verticalSpace,

            // --- Toggle Item ---
            _buildToggleItem(
              title: 'Read receipts',
              subtitle:
                  'Turning it off will stop displaying you read receipts. You will always have read receipts in group chats.',
              value: _readReceipts,
              onChanged: (val) => setState(() => _readReceipts = val),
            ),
            16.verticalSpace,

            // --- SECTION 2: Account Security ---
            _buildSectionHeader('Account security'),

            _buildNavItem2(
              title: 'App lock',
              onTap: () {
                NavigationService.navigateTo(AppRoutes.appLockDetailPage);
              },
            ),
            _buildNavItem2(
              title: '2-Factor Authentication',
              onTap: () {
                NavigationService.navigateTo(AppRoutes.twoFAPage);
              },
            ),
            _buildNavItem2(
              title: 'Login activity',
              onTap: () {
                NavigationService.navigateTo(AppRoutes.loginActivityPage);
              },
            ),
            _buildNavItem2(title: 'Blocked contacts'),
            _buildNavItem2(
              title: 'Export my data',
              onTap: () {
                NavigationService.navigateTo(AppRoutes.exportDataPage);
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget for Section Headers (e.g., "Personal info")
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding:  EdgeInsets.only(top: 16.h, bottom: 10.h),
      child: Text(title, style: AppTextStyleSU.bold16(AppColors.subTextColor2)),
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

  // Widget for standard navigation items (Arrow on right)
  Widget _buildNavItem(
    BuildContext context, {
    required String title,
    required String currentValue,
    required List<SelectionOption> options,
  }) {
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
                    initialSelectionId:
                        'verified', // Pass current ID from your API/State
                    onSelectionChanged: (selectedId) {
                      // TODO: Call API to update setting here
                      print("User selected: $selectedId for $title");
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyleSU.regular18(AppColors.primaryColor)),
        8.verticalSpace,
        Row(
          children: [
            SizedBox(
              width: 280.w,
              child: Text(
                subtitle,
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor2,
                ).copyWith(height: 1.4),
              ),
            ),
            Spacer(),
            SizedBox(
              width: 50,
              child: Switch(
                value: value,
                onChanged: onChanged,
                // Exact styling to match the image (Checkmark inside thumb)
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primaryColor,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Colors.grey.shade300,
                trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Icon(
                      Icons.check,
                      color: AppColors.primaryColor,
                      size: 16,
                    );
                  }
                  return null;
                }),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
