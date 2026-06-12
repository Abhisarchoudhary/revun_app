import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/tenant_account_service.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_underline_text.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class ForgotPasswordOtpView extends StatefulWidget {
  final String email;

  const ForgotPasswordOtpView({super.key, required this.email});

  @override
  State<ForgotPasswordOtpView> createState() => _ForgotPasswordOtpViewState();
}

class _ForgotPasswordOtpViewState extends State<ForgotPasswordOtpView> {
  String _currentOtp = '';
  bool _isOtpButtonEnabled = false;
  bool _isVerifying = false;
  bool _isResending = false;
  String _otpMessage = '';
  Color _otpTextColor = AppColors.primaryText;

  Timer? _resendTimer;
  int _resendSeconds = 30;
  bool _isResendEnabled = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() {
      _resendSeconds = 30;
      _isResendEnabled = false;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _resendSeconds--;
      });
      if (_resendSeconds <= 0) {
        timer.cancel();
        if (mounted) {
          setState(() => _isResendEnabled = true);
        }
      }
    });
  }

  void _handleOtpChange(String code) {
    setState(() {
      _currentOtp = code;
      _isOtpButtonEnabled = code.trim().length == 6;
      _otpMessage = '';
      _otpTextColor = AppColors.primaryText;
    });
  }

  void _handleOtpSubmit(String code) => _handleOtpChange(code);

  Future<void> _verifyOtp() async {
    if (!_isOtpButtonEnabled || _isVerifying) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isVerifying = true;
    });

    try {
      final response = await TenantAccountService.forgotPasswordVerifyOtp(
        email: widget.email,
        otp: _currentOtp,
      );
      final success = response != null &&
          (response['success'] == true || response['status'] == true);
      if (success) {
        final data = response['data'];
        String? resetToken;
        if (data is Map<String, dynamic>) {
          resetToken = data['reset_token'] as String? ??
              data['resetToken'] as String?;
        }
        resetToken ??= response['reset_token'] as String?;
        if (resetToken == null || resetToken.isEmpty) {
          setState(() {
            _otpMessage =
                AppLocalizations.of(context).forgotPasswordVerifyOtpFailed;
            _otpTextColor = AppColors.errorTextColor;
          });
          return;
        }
        if (!mounted) return;
        NavigationService.navigateTo(
          AppRoutes.forgotPasswordNewPasswordView,
          arguments: {'resetToken': resetToken, 'email': widget.email},
        );
      } else {
        setState(() {
          _otpMessage = (response?['message'] as String?) ??
              AppLocalizations.of(context).otpInvalidCode;
          _otpTextColor = AppColors.errorTextColor;
        });
      }
    } catch (_) {
      setState(() {
        _otpMessage = AppLocalizations.of(context).somethingWentWrongTryAgain;
        _otpTextColor = AppColors.errorTextColor;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  Future<void> _resendOtp() async {
    if (_isResending || !_isResendEnabled) return;
    setState(() {
      _isResending = true;
      _otpMessage = '';
      _otpTextColor = AppColors.primaryText;
    });
    try {
      final response = await TenantAccountService.forgotPasswordSendOtp(
        email: widget.email,
      );
      final success = response != null &&
          (response['success'] == true || response['status'] == true);
      if (success) {
        _startResendTimer();
      } else {
        setState(() {
          _otpMessage = (response?['message'] as String?) ??
              AppLocalizations.of(context).forgotPasswordResendOtpFailed;
          _otpTextColor = AppColors.errorTextColor;
        });
      }
    } catch (_) {
      setState(() {
        _otpMessage = AppLocalizations.of(context).somethingWentWrongTryAgain;
        _otpTextColor = AppColors.errorTextColor;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: AppLocalizations.of(context).otpEnterCodeTitle,
      ),
      resizeToAvoidBottomInset: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top,
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                32.verticalSpace,
                OtpTextField(
                  numberOfFields: 6,
                  fieldWidth: 50.w,
                  fieldHeight: 50.h,
                  filled: true,
                  fillColor: _otpMessage.isEmpty
                      ? Colors.white
                      : AppColors.errorTextColor.withValues(alpha: 0.05),
                  textStyle: AppTextStyleSU.semiBold16(_otpTextColor),
                  borderColor: _otpMessage.isEmpty
                      ? AppColors.fieldBorderColor
                      : AppColors.newPrimaryColor,
                  disabledBorderColor: _otpMessage.isNotEmpty
                      ? AppColors.lightText
                      : AppColors.fieldBorderColor,
                  enabledBorderColor: _otpMessage.isEmpty
                      ? (_isOtpButtonEnabled
                          ? AppColors.newPrimaryColor
                          : AppColors.fieldBorderColor)
                      : AppColors.errorColor,
                  focusedBorderColor: _otpMessage.isEmpty
                      ? AppColors.newPrimaryColor
                      : AppColors.fieldBorderColor,
                  borderRadius: BorderRadius.circular(8.w),
                  showFieldAsBox: true,
                  keyboardType: TextInputType.number,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  onCodeChanged: _handleOtpChange,
                  onSubmit: _handleOtpSubmit,
                ),
                16.verticalSpace,
                Text(
                  _otpMessage.isNotEmpty
                      ? _otpMessage
                      : 'We sent 6-digit code to ${widget.email}',
                  textAlign: TextAlign.left,
                  style: _otpMessage.isEmpty
                      ? AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                          textHeight: 1.28,
                        ).copyWith(letterSpacing: .32)
                      : AppTextStyleSU.regular14(
                          AppColors.errorColor,
                          textHeight: 1.28,
                        ).copyWith(letterSpacing: .32),
                ),
                32.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: AppCommonButton(
                    text: AppLocalizations.of(context).otpVerifyButton,
                    isLoading: _isVerifying,
                    onPressed: _verifyOtp,
                    isDisabled: !_isOtpButtonEnabled,
                    backgroundColor: _isOtpButtonEnabled
                        ? AppColors.newPrimaryColor
                        : AppColors.lightGrayBorderColor,
                    borderRadius: BorderRadius.circular(16),
                    borderColor: AppColors.lightGrayBorderColor,
                  ),
                ),
                22.verticalSpace,
                _isResending
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : (!_isResendEnabled
                        ? Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0.r),
                            child: Row(
                              children: [
                                AppUnderlinedText(
                                  text: AppLocalizations.of(context)
                                      .otpResendCode,
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.lightText,
                                    isUnderline: true,
                                  ),
                                  underlineColor: AppColors.lightText,
                                ),
                                8.horizontalSpace,
                                Visibility(
                                  visible: _resendSeconds > 0,
                                  child: Text(
                                    '${_resendSeconds.toString().padLeft(2, '0')} Sec ',
                                    style: AppTextStyleSU.regular14(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : GestureDetector(
                            onTap: _resendOtp,
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0.r),
                              child: AppUnderlinedText(
                                text: AppLocalizations.of(context)
                                    .otpResendCode,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                  isUnderline: true,
                                ),
                                underlineColor: AppColors.primaryText,
                              ),
                            ),
                          )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
