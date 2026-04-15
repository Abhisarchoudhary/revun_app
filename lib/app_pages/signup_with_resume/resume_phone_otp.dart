import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_underline_text.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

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
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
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
    _isLoading.dispose();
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

  void _onVerify() {
    if (!_isOtpComplete.value || _isLoading.value) return;
    _isLoading.value = true;

    // TODO: Call verify OTP API with _currentOtp
    debugPrint('Verifying OTP: $_currentOtp');
    // On success, navigate to create password
    Navigator.pushNamed(context, AppRoutes.resumeCreatePassword);
    _isLoading.value = false;
  }

  void _onResendCode() {
    if (!_isResendEnabled.value) return;
    // TODO: Call resend OTP API
    _startResendTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: 'Enter code',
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
    return OtpTextField(
      numberOfFields: 6,
      fieldWidth: 50.w,
      fieldHeight: 50.h,
      filled: true,
      fillColor: Colors.white,
      textStyle: AppTextStyleSU.semiBold16(AppColors.primaryColor),
      borderColor: AppColors.fieldBorderColor,
      disabledBorderColor: AppColors.fieldBorderColor,
      enabledBorderColor: AppColors.fieldBorderColor,
      focusedBorderColor: AppColors.newPrimaryColor,
      borderRadius: BorderRadius.circular(8.r),
      showFieldAsBox: true,
      keyboardType: TextInputType.number,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      onCodeChanged: _onOtpChanged,
      onSubmit: _onOtpSubmit,
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'We sent 6-digit code to ${widget.countryCode} ${widget.phone}',
      textAlign: TextAlign.left,
      style: AppTextStyleSU.regular16(
        AppColors.secondaryText,
        textHeight: 1.28,
      ).copyWith(letterSpacing: 0.32),
    );
  }

  Widget _buildVerifyButton() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isOtpComplete,
      builder: (_, isComplete, __) {
        return ValueListenableBuilder<bool>(
          valueListenable: _isLoading,
          builder: (_, isLoading, __) {
            final enabled = isComplete && !isLoading;
            return GestureDetector(
              onTap: enabled ? _onVerify : null,
              child: Container(
                width: double.infinity,
                height: 50.h,
                decoration: BoxDecoration(
                  color:
                      enabled
                          ? AppColors.newPrimaryColor
                          : AppColors.disableButtonColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.center,
                child:
                    isLoading
                        ? SizedBox(
                          width: 24.w,
                          height: 24.h,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : Text(
                          'Verify',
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
            return GestureDetector(
              onTap: isEnabled ? _onResendCode : null,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.r),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppUnderlinedText(
                      text: 'Resend code',
                      style: AppTextStyleSU.semiBold14(
                        isEnabled ? AppColors.primaryText : AppColors.lightText,
                        isUnderline: true,
                      ),
                      underlineColor:
                          isEnabled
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
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
