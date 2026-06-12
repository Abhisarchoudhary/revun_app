import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/common_authentication_screen.dart';
import 'package:revun/app_pages/settings/cubit/validate_password_cubit.dart';
import 'package:revun/app_pages/settings/privacy_and_security/app_lock_pin.dart';
import 'package:revun/app_pages/settings/privacy_and_security/app_lock_verify_screen.dart';
import 'package:revun/app_pages/settings/privacy_and_security/cubit/login_activity_cubit.dart';
import 'package:revun/app_pages/settings/privacy_and_security/cubit/login_activity_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/services/secure_storage_service.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AppLockSetupPage extends StatefulWidget {
  const AppLockSetupPage({super.key});

  @override
  State<AppLockSetupPage> createState() => _AppLockSetupPageState();
}

class _AppLockSetupPageState extends State<AppLockSetupPage> {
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

  /// Enable app lock: common auth (password) → set-new-PIN flow → save PIN and update API.
  void _enableAppLock(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider(
              create: (_) => ValidatePasswordCubit(),
              child: AuthenticationScreen(
                title: AppLocalizations.of(context).appLockVerification,
                // titleText: 'Enter your password to enable app lock',
                onPasswordVerified: () {
                  Navigator.of(context).pop();
                  if (!context.mounted) return;
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder:
                          (_) => CreatePinScreen(
                            mode: AppLockPinMode.setNewPin,
                            title: AppLocalizations.of(context).appLockCreatePin,
                            onPinCreated: (String pin) async {
                              await SecureStorageService.savePin(pin);
                              if (!context.mounted) return;
                              final updated = await context
                                  .read<LoginActivityCubit>()
                                  .updatePrivacySecuritySettings({
                                    'account_security': {'app_lock': true},
                                  });
                              if (!context.mounted) return;
                              if (updated) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppLocalizations.of(context).appLockEnabled,
                                    ),
                                    backgroundColor: const Color(0xFF27AE60),
                                  ),
                                );
                              }
                              Navigator.of(context).pop();
                            },
                          ),
                    ),
                  );
                },
              ),
            ),
      ),
    );
  }

  /// Disable app lock: verify PIN first, then delete PIN and update API.
  void _disableAppLock(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder:
            (_) => AppLockVerifyScreen(
              canCancel: true,
              title: AppLocalizations.of(context).appLockTurnOff,
              // subtitle: 'Enter your PIN to disable app lock',
              onSuccess: () async {
                await SecureStorageService.deletePin();
                if (!context.mounted) return;
                await context
                    .read<LoginActivityCubit>()
                    .updatePrivacySecuritySettings({
                      'account_security': {'app_lock': false},
                    });
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context).appLockDisabled,
                    ),
                    backgroundColor: const Color(0xFF27AE60),
                  ),
                );
              },
            ),
      ),
    );
  }

  /// Change PIN: common auth (password) → verify current PIN → set new PIN (same as set-new-PIN flow).
  void _changePin(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider(
              create: (_) => ValidatePasswordCubit(),
              child: AuthenticationScreen(
                title: AppLocalizations.of(context).appLockVerification,
                // titleText: 'Enter your password to change PIN',
                onPasswordVerified: () {
                  Navigator.of(context).pop();
                  if (!context.mounted) return;
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder:
                          (_) => AppLockVerifyScreen(
                            canCancel: true,
                            title: AppLocalizations.of(context).appLockChangePin,
                            subtitle: AppLocalizations.of(context).appLockEnterCurrentPin,
                            onSuccess: () {
                              Navigator.of(context).pop();
                              if (!context.mounted) return;
                              Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder:
                                      (_) => CreatePinScreen(
                                        mode: AppLockPinMode.changePin,
                                        title: AppLocalizations.of(context).appLockSetNewPin,
                                        onPinCreated: (String pin) async {
                                          await SecureStorageService.savePin(
                                            pin,
                                          );
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                AppLocalizations.of(context).appLockPinChanged,
                                              ),
                                              backgroundColor: const Color(
                                                0xFF27AE60,
                                              ),
                                            ),
                                          );
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                ),
                              );
                            },
                          ),
                    ),
                  );
                },
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).appLockTitle),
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
                _buildToggleItem(
                  title: AppLocalizations.of(context).appLockTitle,
                  subtitle: AppLocalizations.of(context).appLockToggleSubtitle,
                  value: appLock,
                  onChanged: (val) async {
                    if (val) {
                      _enableAppLock(context);
                    } else {
                      _disableAppLock(context);
                    }
                  },
                ),
                16.verticalSpace,
                appLock
                    ? _buildNavItem2(
                      title: AppLocalizations.of(context).appLockChangePin,
                      onTap: () => _changePin(context),
                    )
                    : const SizedBox.shrink(),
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
  final enabled = onTap != null;

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 14.0),
    child: InkWell(
      onTap: onTap,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular18(
                  AppColors.primaryColor,
                ).copyWith(
                  color:
                      enabled
                          ? AppColors.primaryColor
                          : AppColors.subTextColor2.withValues(alpha: 0.6),
                ),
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
          Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color:
                enabled
                    ? AppColors.primaryColor
                    : AppColors.subTextColor2.withValues(alpha: 0.5),
          ),
        ],
      ),
    ),
  );
}

Widget _buildToggleItem({
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 14.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
