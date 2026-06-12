import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/signup_with_resume/resume_parsed_data_store.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' as constants;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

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
  late final String _initialCountryISOCode;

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
    final cubitState = context.read<AuthCubit>().state;
    final parsed = ResumeParsedDataStore.data;
    final cubitPhoneDigits = cubitState.phoneNumber.replaceAll(
      RegExp(r'\D'),
      '',
    );
    final rawPhone = cubitPhoneDigits.isNotEmpty
        ? cubitPhoneDigits
        : (widget.phone.isNotEmpty ? widget.phone : (parsed?.phone ?? ''));
    final dialCode = cubitState.countryCode.isNotEmpty
        ? cubitState.countryCode
        : (widget.countryCode.isNotEmpty
            ? widget.countryCode
            : (parsed?.countryCode.isNotEmpty == true
                ? parsed!.countryCode
                : '+1'));
    _initialCountryISOCode = cubitState.countryISOCode.isNotEmpty
        ? cubitState.countryISOCode
        : 'CA';
    final maskedPhone = rawPhone.isNotEmpty
        ? phoneMaskFormatter.maskText(rawPhone)
        : '';
    _phoneController = TextEditingController(text: maskedPhone);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);

    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    final isTenDigits = digits.length == 10;
    context.read<AuthCubit>().onPhoneChanged(
      rawPhone,
      countryCode: dialCode,
      countryISOCode: _initialCountryISOCode,
      isButtonEnabled: isTenDigits,
      showError: null,
    );
  }

  Future<void> _submitPhone() async {
    final authCubit = context.read<AuthCubit>();
    final state = authCubit.state;
    if (!state.isButtonEnabled || state.isLoading) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }

    FocusScope.of(context).unfocus();

    final result = await authCubit.sendOtpApiCall(type: 'phone');
    if (!mounted) return;

    if (result.success) {
      Navigator.pushNamed(
        context,
        AppRoutes.resumePhoneOtp,
        arguments: {
          'phone': authCubit.state.phoneNumber,
          'countryCode': authCubit.state.countryCode,
        },
      );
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
                        AppLocalizations.of(context)
                            .signupResumePhoneNumberVerification,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.primaryColor,
                        ),
                      ),
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(context).signupResumePhoneNumber,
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
                                hintText:
                                    AppLocalizations.of(context).signupResumeSearch,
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
                                        ? AppLocalizations.of(context)
                                            .signupResumeInvalidMobileNumber
                                        : null,
                              );
                            },
                            initialCountryCode: _initialCountryISOCode,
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
                                        ? AppLocalizations.of(context)
                                            .signupResumeInvalidMobileNumber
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
                                    AppLocalizations.of(context)
                                        .signupResumeConfirmPhoneLater,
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
                doneLabel: AppLocalizations.of(context).signupResumeDone,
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
                      text: AppLocalizations.of(context).signupResumeVerify,
                      isLoading: state.isLoading,
                      onPressed: () {
                        if (isActive && !state.isLoading) {
                          _submitPhone();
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
