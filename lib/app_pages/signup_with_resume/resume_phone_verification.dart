import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_cubit.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_state.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/keyboard_toolbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart' as constants;
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class ResumePhoneVerification extends StatefulWidget {
  final String phone;
  final String countryCode;

  const ResumePhoneVerification({
    super.key,
    required this.phone,
    required this.countryCode,
  });

  @override
  State<ResumePhoneVerification> createState() =>
      _ResumePhoneVerificationState();
}

class _ResumePhoneVerificationState extends State<ResumePhoneVerification> {
  late final TextEditingController _phoneController;

  final FocusNode _phoneFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _phoneFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.phone);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);
    context.read<AuthCubit>().onPhoneChanged(
      widget.phone,
      countryCode: widget.countryCode,
      countryISOCode: 'CA',
      isButtonEnabled: false,
      showError: null,
    );
  }

  void _submitPhone() {
    final state = context.read<AuthCubit>().state;
    if (state.isButtonEnabled && !state.isLoading) {
      FocusScope.of(context).unfocus();
      Navigator.pushNamed(
        context,
        AppRoutes.resumePhoneOtp,
        arguments: {
          'phone': state.phoneNumber,
          'countryCode': state.countryCode,
        },
      );
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.removeListener(_updateKeyboardVisibility);
    _phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: ""),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      20.verticalSpace,
                      Text(
                        'Phone number verification',
                        style: AppTextStyleSU.semiBold24(
                          AppColors.primaryColor,
                        ),
                      ),
                      32.verticalSpace,
                      Text(
                        'Phone number',
                        style: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                      ),
                      8.verticalSpace,
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          return IntlPhoneField(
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
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            controller: _phoneController,
                            focusNode: _phoneFocusNode,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submitPhone(),
                            inputFormatters: [phoneMaskFormatter],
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
                            onCountryChanged: (country) {
                              final rawNumber =
                                  phoneMaskFormatter.getUnmaskedText();
                              final isValid = constants.isValidPhoneNumber(
                                rawNumber,
                              );
                              final isTenDigits = rawNumber.length == 10;
                              if (rawNumber.isEmpty) {
                                _phoneController.clear();
                              }
                              context.read<AuthCubit>().onPhoneChanged(
                                _phoneController.text,
                                countryCode: '+${country.dialCode}',
                                countryISOCode: country.code,
                                isButtonEnabled: isTenDigits && isValid,
                                showError:
                                    isTenDigits && !isValid
                                        ? 'Invalid mobile number. Try Again!'
                                        : null,
                              );
                            },
                            initialCountryCode: 'CA',
                            onChanged: (phone) {
                              final rawNumber =
                                  phoneMaskFormatter.getUnmaskedText();
                              final isValid = constants.isValidPhoneNumber(
                                rawNumber,
                              );
                              final isTenDigits = rawNumber.length == 10;
                              if (rawNumber.isEmpty) {
                                _phoneController.clear();
                              }
                              context.read<AuthCubit>().onPhoneChanged(
                                phone.number,
                                countryCode: phone.countryCode,
                                countryISOCode: phone.countryISOCode,
                                isButtonEnabled: isTenDigits && isValid,
                                showError:
                                    isTenDigits && !isValid
                                        ? 'Invalid mobile number. Try Again!'
                                        : null,
                              );
                            },
                            decoration: InputDecoration(
                              filled: true,
                              fillColor:
                                  state.phoneErrorText != null
                                      ? AppColors.errorTextColor.withValues(
                                        alpha: 0.05,
                                      )
                                      : AppColors.textWhiteColor,
                              errorText: state.phoneErrorText,
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppColors.errorTextColor,
                                  width: 1.5,
                                ),
                              ),
                              hintText: '(XXX) XXX-XXXX',
                              hintStyle: AppTextStyleSU.regular16(
                                AppColors.lightText,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 0,
                                vertical: 0,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppColors.fieldBorderColor,
                                  width: 1.5,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppColors.backButtonBorderColor,
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppColors.lightText,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            style: AppTextStyleSU.regular18(
                              AppColors.primaryText,
                            ),
                            validator: (value) {
                              return null;
                            },
                          );
                        },
                      ),
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          return Column(
                            children: [
                              4.verticalSpace,
                              if (state.phoneErrorText == null)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "You'll need to confirm this phone number later",
                                    style: AppTextStyleSU.regular14(
                                      AppColors.secondaryText,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_isKeyboardVisible)
              KeyboardToolbar(
                focusNodes: [_phoneFocusNode],
                onDone: _submitPhone,
                doneLabel: 'Done',
              )
            else
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                child: BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final isActive = state.isButtonEnabled;
                    return AppCommonButton(
                      width: double.infinity,
                      height: 50.h,
                      text: 'Verify',
                      onPressed: () {
                        if (isActive && !state.isLoading) {
                          FocusScope.of(context).unfocus();
                          Navigator.pushNamed(
                            context,
                            AppRoutes.resumePhoneOtp,
                            arguments: {
                              'phone': state.phoneNumber,
                              'countryCode': state.countryCode,
                            },
                          );
                        }
                      },
                      backgroundColor:
                          isActive
                              ? AppColors.newPrimaryColor
                              : AppColors.disableButtonColor,
                      borderColor:
                          isActive
                              ? AppColors.newPrimaryColor
                              : AppColors.disableButtonColor,
                      borderRadius: BorderRadius.circular(16.r),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
