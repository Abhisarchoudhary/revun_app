import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/settings/accounts_detail/common_otp_page.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' as constants;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class UpdatePhoneNumber extends StatefulWidget {
  const UpdatePhoneNumber({
    super.key,
    this.verifiedPassword,
    this.isRecoveryPhone = false,
  });

  final String? verifiedPassword;

  /// When true, this page is used to change recovery phone (uses recovery API and OTP flow).
  final bool isRecoveryPhone;

  @override
  State<UpdatePhoneNumber> createState() => _UpdatePhoneNumberState();
}

class _UpdatePhoneNumberState extends State<UpdatePhoneNumber> {
  final TextEditingController phoneController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    phoneFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = phoneFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    phoneFocusNode.removeListener(_onFocusChanged);
    phoneFocusNode.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _onContinuePressed() async {
    final isRecovery = widget.isRecoveryPhone;
    final cubit = context.read<AccountDetailCubit>();
    final state = cubit.state;
    final isActive =
        isRecovery
            ? state.isRecoveryPhoneButtonEnabled
            : state.isPhoneButtonEnabled;
    final verifiedPassword = widget.verifiedPassword;
    final canContinue =
        isRecovery ? isActive : (isActive && verifiedPassword != null);
    if (!canContinue) return;
    FocusScope.of(context).unfocus();
    if (isRecovery) {
      final success = await cubit.sendChangeRecoveryPhoneOtp(
        state.recoveryPhoneNumber,
        state.recoveryCountryCode,
        state.recoveryCountryISOCode,
      );
      if (success && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (context) => BlocProvider.value(
                  value: cubit,
                  child: CommonOtpPage(
                    phoneNumber: state.recoveryPhoneNumber,
                    email: '',
                    countryCode: state.recoveryCountryCode,
                    comingFrom: 'changeRecoveryPhone',
                    countryISOCode: state.recoveryCountryISOCode,
                  ),
                ),
          ),
        );
      } else if (mounted) {
        ShowAppMessage.showToast(
          cubit.state.otpMessage ??
              AppLocalizations.of(context).updatePhoneFailedToSendOtp,
          type: ToastType.error,
        );
      }
    } else {
      final success = await cubit.sendChangePhoneOtp(
        password: verifiedPassword!,
        newPhoneNumber: state.phoneNumber,
        countryCode: state.countryCode,
        countryIsoCode: state.countryISOCode,
      );
      if (success && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (context) => BlocProvider.value(
                  value: cubit,
                  child: CommonOtpPage(
                    phoneNumber: state.phoneNumber,
                    email: '',
                    countryCode: state.countryCode,
                    comingFrom: 'changePhone',
                    countryISOCode: state.countryISOCode,
                  ),
                ),
          ),
        );
      } else if (mounted) {
        ShowAppMessage.showToast(
          cubit.state.otpMessage ??
              AppLocalizations.of(context).updatePhoneFailedToSendOtp,
          type: ToastType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRecovery = widget.isRecoveryPhone;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title:
            isRecovery
                ? AppLocalizations.of(context).updatePhoneChangeRecoveryNumber
                : AppLocalizations.of(context).updatePhoneChangeNumber,
      ),
      body: Stack(
        children: [
          Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isRecovery
                  ? AppLocalizations.of(context).updatePhoneNewRecoveryPhone
                  : AppLocalizations.of(context).updatePhoneNewPhone,
              style: AppTextStyleSU.regular16(AppColors.subTextColor2),
            ),
            16.verticalSpace,
            BlocBuilder<AccountDetailCubit, AccountDetailState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IntlPhoneField(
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
                          hintText: AppLocalizations.of(context).search,
                          hintStyle: AppTextStyleSU.regular18(
                            AppColors.primaryText.withOpacity(.3),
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
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      controller: phoneController,
                      focusNode: phoneFocusNode,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _onContinuePressed(),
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
                        final rawNumber = phoneMaskFormatter.getUnmaskedText();
                        final isValid = constants.isValidPhoneNumber(rawNumber);
                        final isTenDigits = rawNumber.length == 10;
                        if (rawNumber.isEmpty) {
                          phoneController.clear();
                        }
                        if (isRecovery) {
                          context
                              .read<AccountDetailCubit>()
                              .onRecoveryPhoneChanged(
                                phoneNumber: phoneController.text,
                                countryCode: '+${country.dialCode}',
                                countryISOCode: country.code,
                                isButtonEnabled: isTenDigits && isValid,
                                showError:
                                    isTenDigits && !isValid
                                        ? AppLocalizations.of(
                                          context,
                                        ).updatePhoneInvalidNumber
                                        : null,
                              );
                        } else {
                          context.read<AccountDetailCubit>().onPhoneChanged(
                            phoneNumber: phoneController.text,
                            countryCode: '+${country.dialCode}',
                            countryISOCode: country.code,
                            isButtonEnabled: isTenDigits && isValid,
                            showError:
                                isTenDigits && !isValid
                                    ? AppLocalizations.of(
                                      context,
                                    ).updatePhoneInvalidNumber
                                    : null,
                          );
                        }
                      },
                      initialCountryCode: 'CA',
                      onChanged: (phone) {
                        final rawNumber = phoneMaskFormatter.getUnmaskedText();
                        final isValid = constants.isValidPhoneNumber(rawNumber);
                        final isTenDigits = rawNumber.length == 10;
                        if (rawNumber.isEmpty) {
                          phoneController.clear();
                        }
                        if (isRecovery) {
                          context
                              .read<AccountDetailCubit>()
                              .onRecoveryPhoneChanged(
                                phoneNumber: phone.number,
                                countryCode: phone.countryCode,
                                countryISOCode: phone.countryISOCode,
                                isButtonEnabled: isTenDigits && isValid,
                                showError:
                                    isTenDigits && !isValid
                                        ? AppLocalizations.of(
                                          context,
                                        ).updatePhoneInvalidNumber
                                        : null,
                              );
                        } else {
                          context.read<AccountDetailCubit>().onPhoneChanged(
                            phoneNumber: phone.number,
                            countryCode: phone.countryCode,
                            countryISOCode: phone.countryISOCode,
                            isButtonEnabled: isTenDigits && isValid,
                            showError:
                                isTenDigits && !isValid
                                    ? AppLocalizations.of(
                                      context,
                                    ).updatePhoneInvalidNumber
                                    : null,
                          );
                        }
                      },
                      decoration: InputDecoration(
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: Colors.red.shade400,
                            width: 1,
                          ),
                        ),
                        hintText: '(XXX) XXX-XXXX',
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 16.h,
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
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                      validator: (value) {
                        if (value?.number.isEmpty == true) {
                          return AppLocalizations.of(
                            context,
                          ).updatePhoneEnterPhoneNumber;
                        }
                        return null;
                      },
                    ),
                    if ((isRecovery
                            ? state.recoveryPhoneErrorText
                            : state.phoneErrorText) !=
                        null)
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Text(
                          (isRecovery
                              ? state.recoveryPhoneErrorText
                              : state.phoneErrorText)!,
                          style: AppTextStyleSU.semiBold14(
                            AppColors.errorTextColor,
                            textHeight: 1.4,
                          ).copyWith(letterSpacing: .38),
                        ),
                      ),
                  ],
                );
              },
            ),
            Spacer(),
            if (_isKeyboardVisible)
              KeyboardToolbar(
                focusNodes: [phoneFocusNode],
                onDone: _onContinuePressed,
              )
            else
              BlocBuilder<AccountDetailCubit, AccountDetailState>(
                builder: (context, state) {
                  final isActive =
                      isRecovery
                          ? state.isRecoveryPhoneButtonEnabled
                          : state.isPhoneButtonEnabled;
                  final verifiedPassword = widget.verifiedPassword;
                  final canContinue =
                      isRecovery
                          ? isActive
                          : (isActive && verifiedPassword != null);
                  return SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: AppCommonButton(
                      text: AppLocalizations.of(context).continueButton,
                      elevation: 0,
                      onPressed: _onContinuePressed,
                      isDisabled: !canContinue,
                      backgroundColor: AppColors.newPrimaryColor,
                      disabledBackgroundColor: AppColors.disableButtonColor,
                      borderRadius: BorderRadius.circular(16),
                      borderColor: AppColors.lightGrayBorderColor,
                      isLoading: state.isSendOtpLoading,
                    ),
                  );
                },
              ),
          ],
        ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [phoneFocusNode],
                onDone: _onContinuePressed,
              ),
            ),
        ],
      ),
    );
  }
}
