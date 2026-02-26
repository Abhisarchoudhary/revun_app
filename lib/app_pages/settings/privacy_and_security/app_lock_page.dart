import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/privacy_and_security/app_lock_pin.dart';
import 'package:rypm_app/app_pages/settings/privacy_and_security/cubit/login_activity_cubit.dart';
import 'package:rypm_app/app_pages/settings/privacy_and_security/cubit/login_activity_state.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class AppLockSetupPage extends StatefulWidget {
  const AppLockSetupPage({super.key});

  @override
  State<AppLockSetupPage> createState() => _AppLockSetupPageState();
}

class _AppLockSetupPageState extends State<AppLockSetupPage> {
  final bool _faceUnlock = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<LoginActivityCubit>();
      if (cubit.state.privacySettings == null) {
        cubit.fetchPrivacySecuritySettings();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "App lock"),
      body: BlocBuilder<LoginActivityCubit, LoginActivityState>(
        buildWhen:
            (a, b) =>
                a.privacySettings?.accountSecurity?.appLock !=
                b.privacySettings?.accountSecurity?.appLock,
        builder: (context, state) {
          final appLock =
              state.privacySettings?.accountSecurity?.appLock ?? false;

          return Padding(
            padding: EdgeInsets.all(16.sp),
            child: Column(
              children: [
                16.verticalSpace,

                // --- Toggle Item ---
                _buildToggleItem(
                  title: 'App lock',
                  subtitle: 'It will add a layer of security to the app.',
                  value: appLock,
                  onChanged: (val) async {
                    await context
                        .read<LoginActivityCubit>()
                        .updatePrivacySecuritySettings({
                          'account_security': {'app_lock': val},
                        });
                  },
                ),
                16.verticalSpace,
                _buildNavItem2(
                  title: 'Change PIN',
                  
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreatePinScreen(),
                      ),
                    );
                  },
                ),
                // 16.verticalSpace,

                // _buildToggleItem(
                //   title: 'Unlock with face/finger',
                //   subtitle:
                //       'Your phone’s face or/and finger ID would be used to unlock HomeSwipe.',
                //   value: _faceUnlock,
                //   onChanged: (val) => setState(() => _faceUnlock = val),
                // ),
              ],
            ),
          );
        },
      ),
    );
  }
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
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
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
              return const Icon(Icons.circle, color: Colors.transparent, size: 16);
            }),
          ),
        ),
      ],
    ),
  );
}
