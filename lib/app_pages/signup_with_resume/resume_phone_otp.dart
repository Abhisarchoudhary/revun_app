import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_underline_text.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class ResumePhoneOtp extends StatefulWidget {
  final String phone;
  final String countryCode;

  const ResumePhoneOtp({
    super.key,
    required this.phone,
    required this.countryCode,
  });

  @override
  State<ResumePhoneOtp> createState() => _ResumePhoneOtpState();
}

class _ResumePhoneOtpState extends State<ResumePhoneOtp> {
  final ValueNotifier<bool> _isOtpComplete = ValueNotifier(false);
  final ValueNotifier<int> _resendTimer = ValueNotifier(30);
  final ValueNotifier<bool> _isResendEnabled = ValueNotifier(false);

  String _currentOtp = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _isOtpComplete.dispose();
    _resendTimer.dispose();
    _isResendEnabled.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer.value = 30;
    _isResendEnabled.value = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer.value > 0) {
        _resendTimer.value--;
      } else {
        _isResendEnabled.value = true;
        timer.cancel();
      }
    });
  }

  void _onOtpChanged(String code) {
    _currentOtp = code;
    _isOtpComplete.value = code.trim().length == 6;
  }

  void _onOtpSubmit(String code) {
    _currentOtp = code;
    _isOtpComplete.value = code.trim().length == 6;
  }

  Future<void> _onVerify() async {
    if (!_isOtpComplete.value) return;

    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isLoadingVerify) return;

    authCubit.setOtp(_currentOtp.trim());

    final response = await authCubit.verifyOtpApiCall('phone');
    if (!mounted) return;
    if (response == null) return;

    Navigator.pushNamed(context, AppRoutes.resumeCreatePassword);
  }

  Future<void> _onResendCode() async {
    if (!_isResendEnabled.value) return;

    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isLoading) return;

    authCubit.setOtp('');
    final result = await authCubit.sendOtpApiCall(type: 'phone');
    if (!mounted) return;
    if (result.success) {
      _startResendTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: AppLocalizations.of(context).signupResumeEnterCode,
      ),
      resizeToAvoidBottomInset: true,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            32.verticalSpace,
            _buildOtpField(),
            16.verticalSpace,
            _buildSubtitle(),
            32.verticalSpace,
            _buildVerifyButton(),
            22.verticalSpace,
            _buildResendRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpField() {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (p, c) =>
          p.otpTextColor != c.otpTextColor || p.otpMessage != c.otpMessage,
      builder: (context, state) {
        final hasError = state.otpMessage.isNotEmpty;
        final errorColor = hasError
            ? AppColors.errorTextColor
            : AppColors.fieldBorderColor;
        return OtpTextField(
          numberOfFields: 6,
          fieldWidth: 50.w,
          fieldHeight: 50.h,
          filled: true,
          fillColor: Colors.white,
          textStyle: AppTextStyleSU.semiBold16(
            state.otpTextColor ?? AppColors.primaryColor,
          ),
          borderColor: errorColor,
          disabledBorderColor: errorColor,
          enabledBorderColor: errorColor,
          focusedBorderColor:
              hasError ? AppColors.errorTextColor : AppColors.newPrimaryColor,
          borderRadius: BorderRadius.circular(8.r),
          showFieldAsBox: true,
          keyboardType: TextInputType.number,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          onCodeChanged: _onOtpChanged,
          onSubmit: _onOtpSubmit,
        );
      },
    );
  }

  Widget _buildSubtitle() {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (p, c) => p.otpMessage != c.otpMessage,
      builder: (context, state) {
        if (state.otpMessage.isNotEmpty) {
          return Text(
            state.otpMessage,
            textAlign: TextAlign.left,
            style: AppTextStyleSU.regular16(
              AppColors.errorTextColor,
              textHeight: 1.28,
            ).copyWith(letterSpacing: 0.32),
          );
        }
        return Text(
          'We sent 6-digit code to ${widget.countryCode} ${widget.phone}',
          textAlign: TextAlign.left,
          style: AppTextStyleSU.regular16(
            AppColors.secondaryText,
            textHeight: 1.28,
          ).copyWith(letterSpacing: 0.32),
        );
      },
    );
  }

  Widget _buildVerifyButton() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isOtpComplete,
      builder: (_, isComplete, __) {
        return BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (p, c) => p.isLoadingVerify != c.isLoadingVerify,
          builder: (context, state) {
            final enabled = isComplete && !state.isLoadingVerify;
            return GestureDetector(
              onTap: enabled ? _onVerify : null,
              child: Container(
                width: double.infinity,
                height: 50.h,
                decoration: BoxDecoration(
                  color: enabled
                      ? AppColors.newPrimaryColor
                      : AppColors.disableButtonColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.center,
                child: state.isLoadingVerify
                    ? SizedBox(
                        width: 24.w,
                        height: 24.h,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        AppLocalizations.of(context).signupResumeVerify,
                        style: AppTextStyleSU.semiBold18(
                          enabled
                              ? Colors.white
                              : AppColors.disableButtonTextColor,
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildResendRow() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isResendEnabled,
      builder: (_, isEnabled, __) {
        return ValueListenableBuilder<int>(
          valueListenable: _resendTimer,
          builder: (_, seconds, __) {
            return BlocBuilder<AuthCubit, AuthState>(
              buildWhen: (p, c) => p.isLoading != c.isLoading,
              builder: (context, state) {
                final tappable = isEnabled && !state.isLoading;
                return GestureDetector(
                  onTap: tappable ? _onResendCode : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.r),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AppUnderlinedText(
                          text: AppLocalizations.of(context).signupResumeResendCode,
                          style: AppTextStyleSU.semiBold14(
                            tappable
                                ? AppColors.primaryText
                                : AppColors.lightText,
                            isUnderline: true,
                          ),
                          underlineColor: tappable
                              ? AppColors.primaryText
                              : AppColors.lightText,
                        ),
                        8.horizontalSpace,
                        if (!isEnabled && seconds > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2.0),
                            child: Text(
                              '${seconds.toString().padLeft(2, '0')} Sec',
                              style: AppTextStyleSU.regular14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        if (state.isLoading) ...[
                          8.horizontalSpace,
                          SizedBox(
                            width: 14.w,
                            height: 14.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
