import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_cubit.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/cubit/account_detail_cubit.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/recovery_phoneNumber_page.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/reset_password_page.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/update_phone_number.dart';
import 'package:rypm_app/app_pages/settings/common_authentication_screen.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/ios_date_formatter.dart';

/// Masks a full phone (e.g. +19876543210) to +1 (***) *** - XXXX
String maskPhoneForDisplay(String? fullPhone, String? countryCode) {
  print('fullPhone----- $fullPhone');
  if (fullPhone == null || fullPhone.isEmpty) return '—';
  final digits = fullPhone.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 4) return fullPhone;
  final last4 = digits.substring(digits.length - 4);
  return '$countryCode (***) *** - $last4';
}

String maskPhoneForHistoryDisplay(String? fullPhone, String? countryCode) {
  print('fullPhone----- $fullPhone');
  if (fullPhone == null || fullPhone.isEmpty) return '—';
  final digits = fullPhone.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 4) return fullPhone;
  final last4 = digits.substring(digits.length - 4);
  return '$countryCode (***) *** - $last4';
}

class PhoneNumberScreen extends StatefulWidget {
  const PhoneNumberScreen({super.key});

  @override
  State<PhoneNumberScreen> createState() => _PhoneNumberScreenState();
}

class _PhoneNumberScreenState extends State<PhoneNumberScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AccountDetailCubit>().fetchAccountData();
    context.read<AccountDetailCubit>().fetchPhoneHistory();
    context.read<AccountDetailCubit>().fetchRecoveryPhoneStatus();
  }

  void _navigateToChangePhone(String verifiedPassword) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => BlocProvider.value(
              value: context.read<AccountDetailCubit>(),
              child: UpdatePhoneNumber(verifiedPassword: verifiedPassword),
            ),
      ),
    );
  }

  void _navigateToAuthThenChangePhone() {
    print(
      'hasPassword----- ${context.read<AuthCubit>().state.userData?.hasPassword}',
    );
    final hasPassword =
        context.read<AuthCubit>().state.userData?.hasPassword ?? false;
    if (!hasPassword) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
      );
      return;
    }

    final cubit = context.read<AccountDetailCubit>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => BlocProvider.value(
              value: cubit,
              child: AuthenticationScreen(
                title: 'Verification',
                onPasswordVerifiedWithPassword: (password) {
                  Navigator.pop(context);
                  if (mounted) _navigateToChangePhone(password);
                },
              ),
            ),
      ),
    );
  }

  void _navigateToRecoveryPhone() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => BlocProvider.value(
              value: context.read<AccountDetailCubit>(),
              child: const RecoveryPhoneScreen(),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Phone Number"),
      body: BlocBuilder<AccountDetailCubit, AccountDetailState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final registeredPhone =
              state.userData?.phoneNumber != null
                  ? '${state.userData?.countryCode ?? ''}${state.userData?.phoneNumber ?? ''}'
                  : null;
          final displayRegistered = maskPhoneForDisplay(
            registeredPhone,
            state.userData?.countryCode,
          );
          final recoveryDisplay = maskPhoneForDisplay(
            state.recoveryPhoneNumberFromApi,
            state.recoveryCountryCode,
          );
          final history = state.phoneHistory;
          final historyItems = history?.history ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 10.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Registered number',
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    const Text('🇨🇦', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Text(
                      displayRegistered,
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _navigateToAuthThenChangePhone,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Change',
                        style: AppTextStyleSU.semiBold14(
                          AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                20.verticalSpace,
                InkWell(
                  onTap: _navigateToRecoveryPhone,
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Recovery number',
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              // SizedBox(height: 8.h),
                              state.recoveryPhoneEnabled &&
                                      state.recoveryPhoneNumberFromApi != null
                                  ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 8.h),
                                      Row(
                                        children: [
                                          const Text(
                                            '🇨🇦',
                                            style: TextStyle(fontSize: 24),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            state.recoveryPhoneEnabled &&
                                                    state.recoveryPhoneNumberFromApi !=
                                                        null
                                                ? recoveryDisplay
                                                : 'Not set',
                                            style: AppTextStyleSU.regular16(
                                              AppColors.subTextColor2,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                  : SizedBox(height: 0.h),
                              //  Text(
                              //   'It will help you recover your account',
                              //   style: AppTextStyleSU.regular16(
                              //     AppColors.subTextColor2,
                              //   ),
                              // ),
                            ],
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16.sp,
                            color: Color(0xFF0B2545),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(
                  color: AppColors.backButtonBorderColor,
                  thickness: 1,
                ),
                const SizedBox(height: 30),
                Text(
                  'History',
                  style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
                ),
                // : SizedBox.shrink(),
                20.verticalSpace,
                if (historyItems.isEmpty &&
                    (history?.currentPhone ?? registeredPhone) == null)
                  Padding(
                    padding: EdgeInsets.only(bottom: 30.h),
                    child: Text(
                      'No history yet',
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                  )
                else ...[
                  if (history?.currentPhone != null)
                    // _buildHistoryItem(
                    //   phone: maskPhoneForDisplay(history!.currentPhone, ""),
                    //   date: 'Now',
                    // ),
                    ...historyItems.map(
                      (e) => _buildHistoryItem(
                        phone: maskPhoneForHistoryDisplay(
                          e.phone,
                          e.countryCode,
                        ),
                        date: e.date ?? '',
                        label: e.label ?? 'Updated to',
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryItem({
    required String phone,
    required String date,
    String label = 'Updated to',
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 30.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular18(AppColors.primaryColor),
              children: [TextSpan(text: '$label '), TextSpan(text: phone)],
            ),
          ),
          8.verticalSpace,
          Text(
            formatIsoDate(date),
            style: AppTextStyleSU.regular16(AppColors.subTextColor2),
          ),
        ],
      ),
    );
  }
}
