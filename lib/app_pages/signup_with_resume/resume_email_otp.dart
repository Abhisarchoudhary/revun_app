import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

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
  final ValueNotifier<String> _otpCode = ValueNotifier('');
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthCubit>().onEmailChanged(widget.email);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _isOtpComplete.dispose();
    _timerSeconds.dispose();
    _otpCode.dispose();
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
    _otpCode.value = code;
    _isOtpComplete.value = code.trim().length == 6;
  }

  void _onOtpSubmit(String code) {
    _otpCode.value = code;
    _isOtpComplete.value = code.trim().length == 6;
  }

  Future<void> _onVerify() async {
    if (!_isOtpComplete.value) return;

    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isLoadingVerify) return;

    authCubit.setOtp(_otpCode.value.trim());

    final response = await authCubit.verifyOtpApiCall('email');

    if (!mounted) return;
    if (response == null) return;

    if (widget.flow == 'manual') {
      Navigator.pushNamed(
        context,
        AppRoutes.resumeCreatePassword,
        arguments: {'flow': 'manual', 'email': widget.email},
      );
    } else {
      Navigator.pushNamed(context, AppRoutes.resumePhoneVerification);
    }
  }

  Future<void> _onResendCode() async {
    if (_timerSeconds.value > 0) return;

    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isLoading) return;

    authCubit.onEmailChanged(widget.email);
    final result = await authCubit.sendOtpApiCall(type: 'email');

    if (!mounted) return;
    if (result.success) {
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).signupResumeEnterCode),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            32.verticalSpace,
            BlocBuilder<AuthCubit, AuthState>(
              buildWhen: (p, c) =>
                  p.otpTextColor != c.otpTextColor ||
                  p.otpMessage != c.otpMessage,
              builder: (context, state) {
                final errorColor = state.otpMessage.isNotEmpty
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
                  enabledBorderColor: errorColor,
                  focusedBorderColor: state.otpMessage.isNotEmpty
                      ? AppColors.errorTextColor
                      : AppColors.newPrimaryColor,
                  borderRadius: BorderRadius.circular(8.r),
                  showFieldAsBox: true,
                  keyboardType: TextInputType.number,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  onCodeChanged: _onOtpChanged,
                  onSubmit: _onOtpSubmit,
                );
              },
            ),
            16.verticalSpace,
            BlocBuilder<AuthCubit, AuthState>(
              buildWhen: (p, c) => p.otpMessage != c.otpMessage,
              builder: (context, state) {
                if (state.otpMessage.isNotEmpty) {
                  return Text(
                    state.otpMessage,
                    style: AppTextStyleSU.regular14(
                      AppColors.errorTextColor,
                      textHeight: 1.28,
                    ),
                  );
                }
                return Text(
                  'We sent 6-digit code to ${widget.email}',
                  style: AppTextStyleSU.regular14(
                    AppColors.secondaryText,
                    textHeight: 1.28,
                  ),
                );
              },
            ),
            32.verticalSpace,
            ValueListenableBuilder<bool>(
              valueListenable: _isOtpComplete,
              builder: (_, isComplete, __) {
                return BlocBuilder<AuthCubit, AuthState>(
                  buildWhen: (p, c) => p.isLoadingVerify != c.isLoadingVerify,
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: AppCommonButton(
                        text: AppLocalizations.of(context).signupResumeVerify,
                        onPressed: _onVerify,
                        isDisabled: !isComplete,
                        isLoading: state.isLoadingVerify,
                        backgroundColor: isComplete
                            ? AppColors.newPrimaryColor
                            : AppColors.disableButtonColor,
                        borderColor: isComplete
                            ? AppColors.newPrimaryColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    );
                  },
                );
              },
            ),
            22.verticalSpace,
            ValueListenableBuilder<int>(
              valueListenable: _timerSeconds,
              builder: (_, seconds, __) {
                final canResend = seconds == 0;
                return BlocBuilder<AuthCubit, AuthState>(
                  buildWhen: (p, c) => p.isLoading != c.isLoading,
                  builder: (context, state) {
                    final tappable = canResend && !state.isLoading;
                    return GestureDetector(
                      onTap: tappable ? _onResendCode : null,
                      child: Row(
                        children: [
                          Text(
                            AppLocalizations.of(context).signupResumeResendCode,
                            style: AppTextStyleSU.semiBold14(
                              tappable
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
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
