import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class AccessibilityScreen extends StatefulWidget {
  const AccessibilityScreen({super.key});

  @override
  State<AccessibilityScreen> createState() => _AccessibilityScreenState();
}

class _AccessibilityScreenState extends State<AccessibilityScreen> {
  // State variables matching the image
  bool _accessibilityMode = false; // Initially OFF (Grey)
  bool _hapticFeedback = true; // Initially ON (Navy with checkmark)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).accessibilityTitle),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        children: [
          // 1. Accessibility Mode (Switch)
          _buildSwitchRow(
            title: AppLocalizations.of(context).accessibilityModeTitle,
            subtitle: AppLocalizations.of(context).accessibilityModeSubtitle,
            value: _accessibilityMode,
            onChanged: (val) => setState(() => _accessibilityMode = val),
          ),

          // 2. Text Size (Nav)
          _buildNavRow(
            title: AppLocalizations.of(context).accessibilityTextSize,
            subtitle: AppLocalizations.of(context).accessibilityDefault,
            onTap: () => NavigationService.navigateTo(AppRoutes.textSizePage),
          ),

          // 3. Contrast (Nav)
          _buildNavRow(
            title: AppLocalizations.of(context).accessibilityContrast,
            subtitle: AppLocalizations.of(context).accessibilityDefault,
            onTap: () {},
          ),

          // 4. Magnification (Nav)
          _buildNavRow(
            title: AppLocalizations.of(context).accessibilityMagnification,
            subtitle: AppLocalizations.of(context).accessibilityOff,
            onTap: () {},
          ),

          // 5. In-call live caption (Nav)
          _buildNavRow(
            title: AppLocalizations.of(context).accessibilityInCallLiveCaption,
            subtitle: AppLocalizations.of(context).accessibilityOff,
            onTap: () {},
          ),

          // 6. Haptic feedback (Switch)
          _buildSwitchRow(
            title: AppLocalizations.of(context).accessibilityHapticFeedback,
            subtitle:
                AppLocalizations.of(context).accessibilityHapticFeedbackSubtitle,
            value: _hapticFeedback,
            onChanged: (val) => setState(() => _hapticFeedback = val),
          ),

          const SizedBox(height: 20),

          // --- Advanced Section Header ---
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 8.0,
            ),
            child: Text(
              AppLocalizations.of(context).accessibilityAdvanced,
              style: AppTextStyleSU.bold16(AppColors.subTextColor2),
            ),
          ),

          // 7. Screen reader (Nav)
          _buildNavRow(
            title: AppLocalizations.of(context).accessibilityScreenReader,
            subtitle: AppLocalizations.of(context).accessibilityOff,
            onTap: () {},
          ),

          // 8. Color blindness (Nav)
          _buildNavRow(
            title: AppLocalizations.of(context).accessibilityColorBlindness,
            subtitle: AppLocalizations.of(context).accessibilityNormal,
            onTap: () {},
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // --- HELPER 1: Navigation Row (Text + Arrow) ---
  Widget _buildNavRow({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      overlayColor: WidgetStateProperty.all(Colors.grey.shade50),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.regular18(AppColors.primaryColor),
                  ),
                  8.verticalSpace,
                  Text(
                    subtitle,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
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

  // --- HELPER 2: Switch Row (Text + Toggle) ---
  Widget _buildSwitchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center, // Align top for multi-line text
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                8.verticalSpace,
                Text(
                  subtitle,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Custom Switch
          SizedBox(
            width: 50,
            height: 30,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: Colors.white, // Thumb color when ON
              activeTrackColor: AppColors.primaryColor, // Track color when ON
              inactiveThumbColor: Colors.white, // Thumb color when OFF
              inactiveTrackColor: Colors.grey.shade300,
              trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              // Custom thumb icon to show checkmark only when selected
              thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Icon(
                    Icons.check,
                    color: AppColors.primaryColor,
                    size: 16,
                  );
                }
                return const Icon(Icons.circle, color: Colors.transparent, size: 16);
              }),
            ),
          ),
        ],
      ),
    );
  }
}
