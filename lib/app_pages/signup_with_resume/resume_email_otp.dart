import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class ResumeEmailOtp extends StatefulWidget {
  final String email;
  final String flow;

  const ResumeEmailOtp({super.key, required this.email, this.flow = 'resume'});

  @override
  State<ResumeEmailOtp> createState() => _ResumeEmailOtpState();
}

class _ResumeEmailOtpState extends State<ResumeEmailOtp> {
  final ValueNotifier<bool> _isOtpComplete = ValueNotifier(false);
  final ValueNotifier<int> _timerSeconds = ValueNotifier(59);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _isOtpComplete.dispose();
    _timerSeconds.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timerSeconds.value = 59;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds.value > 0) {
        _timerSeconds.value--;
      } else {
        timer.cancel();
      }
    });
  }

  void _onOtpChanged(String code) {
    _isOtpComplete.value = code.trim().length == 6;
  }

  void _onOtpSubmit(String code) {
    _isOtpComplete.value = code.trim().length == 6;
  }

  void _onVerify() {
    if (!_isOtpComplete.value) return;
    if (widget.flow == 'manual') {
      Navigator.pushNamed(context, AppRoutes.resumeCreatePassword, arguments: {'flow': 'manual', 'email': widget.email});
    } else {
      Navigator.pushNamed(context, AppRoutes.resumePhoneVerification);
    }
  }

  void _onResendCode() {
    if (_timerSeconds.value > 0) return;
    _startTimer();
    // TODO: Call resend OTP API
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "Enter code"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            32.verticalSpace,
            OtpTextField(
              numberOfFields: 6,
              fieldWidth: 50.w,
              fieldHeight: 50.h,
              filled: true,
              fillColor: Colors.white,
              textStyle: AppTextStyleSU.semiBold16(AppColors.primaryColor),
              borderColor: AppColors.fieldBorderColor,
              enabledBorderColor: AppColors.fieldBorderColor,
              focusedBorderColor: AppColors.newPrimaryColor,
              borderRadius: BorderRadius.circular(8.r),
              showFieldAsBox: true,
              keyboardType: TextInputType.number,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              onCodeChanged: _onOtpChanged,
              onSubmit: _onOtpSubmit,
            ),
            16.verticalSpace,
            Text(
              'We sent 6-digit code to ${widget.email}',
              style: AppTextStyleSU.regular14(
                AppColors.secondaryText,
                textHeight: 1.28,
              ),
            ),
            32.verticalSpace,
            ValueListenableBuilder<bool>(
              valueListenable: _isOtpComplete,
              builder: (_, isComplete, __) {
                return SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: AppCommonButton(
                    text: 'Verify',
                    onPressed: _onVerify,
                    isDisabled: !isComplete,
                    backgroundColor:
                        isComplete
                            ? AppColors.newPrimaryColor
                            : AppColors.disableButtonColor,
                    borderColor:
                        isComplete
                            ? AppColors.newPrimaryColor
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                );
              },
            ),
            22.verticalSpace,
            ValueListenableBuilder<int>(
              valueListenable: _timerSeconds,
              builder: (_, seconds, __) {
                final canResend = seconds == 0;
                return GestureDetector(
                  onTap: canResend ? _onResendCode : null,
                  child: Row(
                    children: [
                      Text(
                        'Resend code',
                        style: AppTextStyleSU.semiBold14(
                          canResend
                              ? AppColors.newPrimaryColor
                              : AppColors.disableButtonTextColor,
                          isUnderline: true,
                        ),
                      ),
                      if (seconds > 0) ...[
                        8.horizontalSpace,
                        Text(
                          '${seconds.toString().padLeft(2, '0')} Sec',
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
