import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ManualPersonalDetails extends StatefulWidget {
  final String email;

  const ManualPersonalDetails({super.key, this.email = ''});

  @override
  State<ManualPersonalDetails> createState() => _ManualPersonalDetailsState();
}

class _ManualPersonalDetailsState extends State<ManualPersonalDetails> {
  final ValueNotifier<String> _firstName = ValueNotifier('');
  final ValueNotifier<String> _lastName = ValueNotifier('');
  final ValueNotifier<bool> _phoneVerified = ValueNotifier(false);

  // Phone stages: 'idle' | 'sent' | 'resend'
  final ValueNotifier<String> _phoneStage = ValueNotifier('idle');
  final ValueNotifier<bool> _phoneFilled = ValueNotifier(false);
  final ValueNotifier<bool> _otpFilled = ValueNotifier(false);
  final ValueNotifier<bool> _agreementChecked = ValueNotifier(false);

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  final FocusNode _firstNameFocusNode = FocusNode();
  final FocusNode _lastNameFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _otpFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _firstNameFocusNode.addListener(_updateKeyboardVisibility);
    _lastNameFocusNode.addListener(_updateKeyboardVisibility);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);
    _otpFocusNode.addListener(_updateKeyboardVisibility);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.email.isNotEmpty) {
        context.read<AuthCubit>().onEmailChanged(widget.email);
      }
      context.read<AuthCubit>().onPhoneChanged(
        '',
        countryCode: '+1',
        countryISOCode: 'CA',
        isButtonEnabled: false,
        showError: null,
      );
    });
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _firstNameFocusNode.hasFocus ||
        _lastNameFocusNode.hasFocus ||
        _phoneFocusNode.hasFocus ||
        _otpFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phoneVerified.dispose();
    _phoneStage.dispose();
    _phoneFilled.dispose();
    _otpFilled.dispose();
    _agreementChecked.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    _lastNameFocusNode.removeListener(_updateKeyboardVisibility);
    _phoneFocusNode.removeListener(_updateKeyboardVisibility);
    _otpFocusNode.removeListener(_updateKeyboardVisibility);
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  bool _isFormValid() {
    return _firstName.value.isNotEmpty &&
        _lastName.value.isNotEmpty &&
        _phoneVerified.value &&
        _agreementChecked.value;
  }

  Future<void> _onAgreeAndContinue() async {
    if (!_isFormValid()) return;
    final cubit = context.read<AuthCubit>();
    cubit.onFirstNameChanged(_firstName.value.trim());
    cubit.onLastNameChanged(_lastName.value.trim());
    final result = await cubit.signUpApiCall();
    if (!mounted) return;
    if (result.success) {
      Navigator.pushNamed(context, AppRoutes.resumePersonalInfo);
    } else {
      ShowAppMessage.showToast(result.message, type: ToastType.error);
    }
  }

  Future<void> _onSendOtp() async {
    final rawNumber = phoneMaskFormatter.getUnmaskedText();
    if (rawNumber.length < 10) return;
    final result =
        await context.read<AuthCubit>().sendOtpApiCall(type: 'phone');
    if (!mounted) return;
    if (result.success) {
      _phoneStage.value = 'sent';
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _phoneStage.value == 'sent') {
          _phoneStage.value = 'resend';
        }
      });
    } else {
      ShowAppMessage.showToast(result.message, type: ToastType.error);
    }
  }

  Future<void> _onResendOtp() async {
    _otpController.clear();
    _otpFilled.value = false;
    context.read<AuthCubit>().setOtp('');
    final result =
        await context.read<AuthCubit>().sendOtpApiCall(type: 'phone');
    if (!mounted) return;
    if (result.success) {
      _phoneStage.value = 'sent';
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _phoneStage.value == 'sent') {
          _phoneStage.value = 'resend';
        }
      });
    } else {
      ShowAppMessage.showToast(result.message, type: ToastType.error);
    }
  }

  Future<void> _onVerifyOtp() async {
    if (_otpController.text.trim().length < 5) return;
    final response =
        await context.read<AuthCubit>().verifyOtpApiCall('phone');
    if (!mounted) return;
    if (response != null) {
      _phoneVerified.value = true;
      _phoneStage.value = 'verified';
    } else {
      ShowAppMessage.showToast(
        'Invalid OTP. Please try again.',
        type: ToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: ""),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  20.verticalSpace,
                  _buildTitle(),
                  32.verticalSpace,
                  _buildTextField(
                    label: 'First name (as per ID)',
                    hint: '',
                    controller: _firstNameController,
                    notifier: _firstName,
                    focusNode: _firstNameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) {
                      FocusScope.of(context).requestFocus(_lastNameFocusNode);
                    },
                  ),
                  24.verticalSpace,
                  _buildTextField(
                    label: 'Last name (as per ID)',
                    hint: '',
                    controller: _lastNameController,
                    notifier: _lastName,
                    focusNode: _lastNameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) {
                      FocusScope.of(context).requestFocus(_phoneFocusNode);
                    },
                  ),
                  4.verticalSpace,
                  Text(
                    'Make sure it matches with your government ID name',
                    style: AppTextStyleSU.regular14(AppColors.secondaryText),
                  ),
                  24.verticalSpace,
                  _buildPhoneField(),
                  24.verticalSpace,
                  _buildOtpField(),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [
                _firstNameFocusNode,
                _lastNameFocusNode,
                _phoneFocusNode,
                _otpFocusNode,
              ],
              onDone: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              doneLabel: 'Done',
            )
          else
            _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Help Us Get To ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
          ),
          TextSpan(
            text: 'Know',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
          ),
          TextSpan(
            text: ' You.',
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
      child: Text(
        text,
        style: AppTextStyleSU.regular16(
          AppColors.secondaryText,
        ).copyWith(letterSpacing: 0.32),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required ValueNotifier<String> notifier,
    TextInputType? keyboardType,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            onSubmitted: onSubmitted,
            onChanged: (val) => notifier.value = val,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return ValueListenableBuilder<bool>(
      valueListenable: _phoneVerified,
      builder: (_, verified, __) {
        return ValueListenableBuilder<String>(
          valueListenable: _phoneStage,
          builder: (_, stage, __) {
            return ValueListenableBuilder<bool>(
              valueListenable: _phoneFilled,
              builder: (_, phoneFilled, __) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Mobile number'),
                    IntlPhoneField(
                      readOnly: verified,
                      controller: _phoneController,
                      focusNode: _phoneFocusNode,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                      inputFormatters: [phoneMaskFormatter],
                      pickerDialogStyle: PickerDialogStyle(
                        backgroundColor: AppColors.textWhiteColor,
                        countryCodeStyle: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ),
                        countryNameStyle: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ),
                        listTileDivider: Container(),
                        listTilePadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        searchFieldCursorColor: AppColors.primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        searchFieldInputDecoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                          hintText: 'Search',
                          hintStyle: AppTextStyleSU.regular18(
                            AppColors.primaryText.withValues(alpha: 0.3),
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              bottom: 2,
                            ),
                            child: SvgIcon(
                              assetPath: ImagePath.searchGreyIcon,
                              height: 16.h,
                              width: 16.w,
                            ),
                          ),
                          prefixIconConstraints: BoxConstraints(
                            maxWidth: 42,
                            minWidth: 38,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                        ),
                      ),
                      disableLengthCheck: true,
                      showDropdownIcon: false,
                      flagsButtonPadding: EdgeInsets.only(left: 8.w),
                      dropdownTextStyle: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                      ),
                      dropdownDecoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      initialCountryCode: 'CA',
                      onCountryChanged: (country) {
                        final raw = phoneMaskFormatter.getUnmaskedText();
                        context.read<AuthCubit>().onPhoneChanged(
                          raw,
                          countryCode: '+${country.dialCode}',
                          countryISOCode: country.code,
                          isButtonEnabled: raw.length >= 10,
                          showError: null,
                        );
                      },
                      onChanged: (phone) {
                        final raw = phoneMaskFormatter.getUnmaskedText();
                        _phoneFilled.value = raw.length >= 10;
                        context.read<AuthCubit>().onPhoneChanged(
                          raw,
                          countryCode: phone.countryCode,
                          countryISOCode: phone.countryISOCode,
                          isButtonEnabled: raw.length >= 10,
                          showError: null,
                        );
                      },
                      decoration: InputDecoration(
                        hintText: '(XXX) XXX-XXXX',
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 0,
                          vertical: 0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.fieldBorderColor,
                            width: 1.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.fieldBorderColor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.fieldBorderColor,
                            width: 1.5,
                          ),
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.only(top: 3.0),
                          child: _buildPhoneSuffix(
                            stage,
                            verified,
                            phoneFilled,
                          ),
                        ),
                        suffixIconConstraints: BoxConstraints(minHeight: 20.h),
                      ),
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                      validator: (value) => null,
                    ),
                    if (!verified && stage == 'idle')
                      Padding(
                        padding: EdgeInsets.only(left: 4.w, top: 4.h),
                        child: Text(
                          'Get your phone number verified',
                          style: AppTextStyleSU.regular14(
                            AppColors.secondaryText,
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildPhoneSuffix(String stage, bool verified, bool phoneFilled) {
    if (verified) {
      return Padding(
        padding: EdgeInsets.only(right: 12.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Verified',
              style: AppTextStyleSU.semiBold16(const Color(0xFF5EA500)),
            ),
            4.horizontalSpace,
            SvgPicture.string(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.0013 18.3346C14.6037 18.3346 18.3346 14.6037 18.3346 10.0013C18.3346 5.39893 14.6037 1.66797 10.0013 1.66797C5.39893 1.66797 1.66797 5.39893 1.66797 10.0013C1.66797 14.6037 5.39893 18.3346 10.0013 18.3346Z" fill="#5EA500"/>
<path d="M6.2513 10.0013L8.7513 12.5013L13.7513 7.5013M18.3346 10.0013C18.3346 14.6037 14.6037 18.3346 10.0013 18.3346C5.39893 18.3346 1.66797 14.6037 1.66797 10.0013C1.66797 5.39893 5.39893 1.66797 10.0013 1.66797C14.6037 1.66797 18.3346 5.39893 18.3346 10.0013Z" stroke="white" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            ),
          ],
        ),
      );
    }
    if (stage == 'sent') {
      return Padding(
        padding: EdgeInsets.only(right: 12.w),
        child: Text(
          'Sent!',
          style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
        ),
      );
    }
    if (stage == 'resend') {
      return GestureDetector(
        onTap: _onResendOtp,
        child: Padding(
          padding: EdgeInsets.only(right: 12.w),
          child: Text(
            'Re-send',
            style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
          ),
        ),
      );
    }
    // idle stage
    return GestureDetector(
      onTap: phoneFilled ? _onSendOtp : null,
      child: Padding(
        padding: EdgeInsets.only(right: 12.w),
        child: Text(
          'Send OTP',
          style: AppTextStyleSU.semiBold16(
            phoneFilled
                ? AppColors.newPrimaryColor
                : AppColors.disableButtonTextColor,
          ),
        ),
      ),
    );
  }

  Widget _buildOtpField() {
    return ValueListenableBuilder<String>(
      valueListenable: _phoneStage,
      builder: (_, stage, __) {
        return ValueListenableBuilder<bool>(
          valueListenable: _phoneVerified,
          builder: (_, verified, __) {
            // Show OTP field only when OTP has been sent and not yet verified
            if (verified || stage == 'idle') return const SizedBox.shrink();
            return ValueListenableBuilder<bool>(
              valueListenable: _otpFilled,
              builder: (_, otpHasText, __) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Enter OTP'),
                    Container(
                      height: 50.h,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.fieldBorderColor,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: TextField(
                        controller: _otpController,
                        focusNode: _otpFocusNode,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                        onChanged: (val) {
                          final trimmed = val.trim();
                          _otpFilled.value = trimmed.isNotEmpty;
                          context.read<AuthCubit>().setOtp(trimmed);
                        },
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                        decoration: InputDecoration(
                          hintText: '-  -  -  -  -  -',
                          hintStyle: AppTextStyleSU.regular16(
                            AppColors.lightText,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                          ),
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          suffixIcon:
                              otpHasText
                                  ? GestureDetector(
                                    onTap: _onVerifyOtp,
                                    child: Padding(
                                      padding: EdgeInsets.only(right: 12.w),
                                      child: Text(
                                        'Verify',
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.newPrimaryColor,
                                        ),
                                      ),
                                    ),
                                  )
                                  : null,
                          suffixIconConstraints: BoxConstraints(
                            minHeight: 20.h,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildBottomSection() {
    return ValueListenableBuilder<String>(
      valueListenable: _firstName,
      builder: (_, firstName, __) {
        return ValueListenableBuilder<String>(
          valueListenable: _lastName,
          builder: (_, lastName, __) {
            return ValueListenableBuilder<bool>(
              valueListenable: _phoneVerified,
              builder: (_, verified, __) {
                return ValueListenableBuilder<bool>(
                  valueListenable: _agreementChecked,
                  builder: (_, checked, __) {
                    final isEnabled =
                        firstName.isNotEmpty &&
                        lastName.isNotEmpty &&
                        verified &&
                        checked;
                    return Container(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                      color: Colors.white,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildAgreementRow(),
                          16.verticalSpace,
                          GestureDetector(
                            onTap: isEnabled ? _onAgreeAndContinue : null,
                            child: Container(
                              width: double.infinity,
                              height: 50.h,
                              decoration: BoxDecoration(
                                color:
                                    isEnabled
                                        ? AppColors.newPrimaryColor
                                        : AppColors.disableButtonColor,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Agree And Continue',
                                style: AppTextStyleSU.semiBold18(
                                  isEnabled
                                      ? Colors.white
                                      : AppColors.disableButtonTextColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildAgreementRow() {
    return ValueListenableBuilder<bool>(
      valueListenable: _agreementChecked,
      builder: (_, checked, __) {
        return GestureDetector(
          onTap: () => _agreementChecked.value = !_agreementChecked.value,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24.w,
                height: 24.h,
                child: Checkbox(
                  value: checked,
                  onChanged: (val) => _agreementChecked.value = val ?? false,
                  checkColor: AppColors.textWhiteColor,
                  activeColor: AppColors.newPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  side: BorderSide(color: AppColors.newPrimaryColor, width: 2),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.regular14(
                      AppColors.secondaryText,
                    ).copyWith(height: 1.3, letterSpacing: 0.38),
                    children: [
                      const TextSpan(text: 'By selecting '),
                      TextSpan(
                        text: 'Agree and continue',
                        style: AppTextStyleSU.semiBold14(
                          AppColors.newPrimaryColor,
                        ).copyWith(height: 1.3, letterSpacing: 0.38),
                      ),
                      const TextSpan(text: ', I agree to Revun\'s '),
                      TextSpan(
                        text: 'terms of services',
                        style: AppTextStyleSU.semiBold14(
                          AppColors.newPrimaryColor,
                        ).copyWith(height: 1.3, letterSpacing: 0.38),
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'privacy policy',
                        style: AppTextStyleSU.semiBold14(
                          AppColors.newPrimaryColor,
                        ).copyWith(height: 1.3, letterSpacing: 0.38),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
