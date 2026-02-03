import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/common_privacy_selection_screen.dart';
import 'package:rypm_app/app_pages/settings/multiselect_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/settings/notification.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MediaSettingPage extends StatefulWidget {
  const MediaSettingPage({super.key});

  @override
  State<MediaSettingPage> createState() => _MediaSettingPageState();
}

class _MediaSettingPageState extends State<MediaSettingPage> {
  bool _readReceipts = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'Media'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: Personal Info ---
            // _buildSectionHeader('Personal info'),
            _buildNavItem(
              context,
              title: 'Media upload quality',
              currentValue:
                  'Standard', // You can display current selection here
              headingText:
                  'Upload quality settings apply to the image, audio and video files only.',
              options: [
                SelectionOption(
                  id: 'standard',
                  title: 'Standard (default)',
                  subtitle: '',
                ),
                SelectionOption(
                  id: 'verified',
                  title: 'HD quality',
                  subtitle: 'Size would be around 3x larger than the standard.',
                ),
              ],
            ),

            // Example Item: Profile Introduction (Reusing the same logic)
            _buildNavItem(
              context,
              title: 'Media download quality',
              currentValue: 'standard',
              headingText:
                  'Download quality settings apply to the image, audio and video files only.',
              options: [
                SelectionOption(
                  id: 'standard',
                  title: 'Standard (default)',
                  subtitle: '',
                ),
                SelectionOption(
                  id: 'verified',
                  title: 'HD quality',
                  subtitle: 'Size would be around 3x larger than the standard.',
                ),
              ],
            ),

            10.verticalSpace,

            // --- Toggle Item ---
            _buildToggleItem(
              title: 'Auto-download',
              subtitle:
                  'Turning this off will stop the automatic download of the media.',
              value: _readReceipts,
              onChanged: (val) => setState(() => _readReceipts = val),
            ),

            10.verticalSpace,

            // --- SECTION 2: Account Security ---
            _buildSectionHeader('Auto-downloads'),
            10.verticalSpace,

            _buildNavItem2(
              context,
              title: 'Over mobile data',
              currentValue: 'Photos, audio, videos',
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
            _buildNavItem2(
              context,
              title: 'Over wi-fi',
              currentValue: 'Photos, audio, videos',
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

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget for Section Headers (e.g., "Personal info")
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(title, style: AppTextStyleSU.bold14(AppColors.subTextColor2)),
    );
  }

  // Widget for standard navigation items (Arrow on right)
  Widget _buildNavItem(
    BuildContext context, {
    required String title,
    required String currentValue,
    String? headingText,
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
                    headingText: headingText,
                    pageTitle: title,
                    options: options,
                    initialSelectionId:
                        'standard', // Pass current ID from your API/State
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
                  style: AppTextStyleSU.regular16(AppColors.primaryColor),
                ),
                const SizedBox(height: 4),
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

// Widget for standard navigation items (Arrow on right)
Widget _buildNavItem2(
  BuildContext context, {
  required String title,
  required String currentValue,
  String? headingText,
  required List<SelectionOption> options,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 14.0),
    child: InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MobileDataScreen()),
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
                style: AppTextStyleSU.regular16(AppColors.primaryColor),
              ),
              const SizedBox(height: 4),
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

// Widget for items with a Switch/Toggle
Widget _buildToggleItem({
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 14.0),
    child: Row(
      crossAxisAlignment:
          CrossAxisAlignment.start, // Align text to top if multi-line
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular16(AppColors.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor2,
                ).copyWith(height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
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
  );
}
