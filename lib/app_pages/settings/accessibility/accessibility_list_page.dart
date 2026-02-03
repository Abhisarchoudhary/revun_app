import 'package:flutter/material.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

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
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: AppColors.primaryColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Accessibility',
          style: AppTextStyleSU.bold18(AppColors.primaryColor),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        children: [
          // 1. Accessibility Mode (Switch)
          _buildSwitchRow(
            title: 'Accessibility mode',
            subtitle: 'Improves overall accessibility of HomeSwipe',
            value: _accessibilityMode,
            onChanged: (val) => setState(() => _accessibilityMode = val),
          ),

          // 2. Text Size (Nav)
          _buildNavRow(title: 'Text size', subtitle: 'Default', onTap: () {}),

          // 3. Contrast (Nav)
          _buildNavRow(title: 'Contrast', subtitle: 'Default', onTap: () {}),

          // 4. Magnification (Nav)
          _buildNavRow(title: 'Magnification', subtitle: 'Off', onTap: () {}),

          // 5. In-call live caption (Nav)
          _buildNavRow(
            title: 'In-call live caption',
            subtitle: 'Off',
            onTap: () {},
          ),

          // 6. Haptic feedback (Switch)
          _buildSwitchRow(
            title: 'Haptic feedback',
            subtitle:
                'Haptic feedback uses touch-based vibrations to provide confirmation and information.',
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
              'Advanced',
              style: AppTextStyleSU.bold16(AppColors.subTextColor2),
            ),
          ),

          // 7. Screen reader (Nav)
          _buildNavRow(title: 'Screen reader', subtitle: 'Off', onTap: () {}),

          // 8. Color blindness (Nav)
          _buildNavRow(
            title: 'Color blindness',
            subtitle: 'Normal',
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
      overlayColor: MaterialStateProperty.all(Colors.grey.shade50),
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
                    style: AppTextStyleSU.medium16(AppColors.primaryColor),
                  ),
                  const SizedBox(height: 4),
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
            CrossAxisAlignment.start, // Align top for multi-line text
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.medium16(AppColors.primaryColor),
                ),
                const SizedBox(height: 4),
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
              activeColor: Colors.white, // Thumb color when ON
              activeTrackColor: AppColors.primaryColor, // Track color when ON
              inactiveThumbColor: Colors.white, // Thumb color when OFF
              inactiveTrackColor: Colors.grey.shade300,
              trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
              // Custom thumb icon to show checkmark only when selected
              thumbIcon: MaterialStateProperty.resolveWith<Icon?>((states) {
                if (states.contains(MaterialState.selected)) {
                  return const Icon(
                    Icons.check,
                    color: AppColors.primaryColor,
                    size: 16,
                  );
                }
                return null; // No icon when off
              }),
            ),
          ),
        ],
      ),
    );
  }
}
