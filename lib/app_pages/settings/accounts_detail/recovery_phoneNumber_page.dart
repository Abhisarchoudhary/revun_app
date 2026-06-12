import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/common_otp_page.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:revun/app_pages/settings/accounts_detail/reset_password_page.dart';
import 'package:revun/app_pages/settings/accounts_detail/update_phone_number.dart';
import 'package:revun/app_pages/settings/common_authentication_screen.dart';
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

String maskPhoneForDisplay(String? fullPhone, String? countryCode) {
  print('fullPhone----- $fullPhone');
  if (fullPhone == null || fullPhone.isEmpty) return '—';
  final digits = fullPhone.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 4) return fullPhone;
  final last4 = digits.substring(digits.length - 4);
  final code = digits.length > 4 ? digits.substring(0, digits.length - 4) : '';
  return '$countryCode (***) *** - $last4';
}

class RecoveryPhoneScreen extends StatefulWidget {
  const RecoveryPhoneScreen({super.key});

  @override
  State<RecoveryPhoneScreen> createState() => _RecoveryPhoneScreenState();
}

class _RecoveryPhoneScreenState extends State<RecoveryPhoneScreen> {
  final TextEditingController _recoveryPhoneController =
      TextEditingController();
  final FocusNode _recoveryPhoneFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _recoveryPhoneFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _recoveryPhoneFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _recoveryPhoneFocusNode.removeListener(_onFocusChanged);
    _recoveryPhoneFocusNode.dispose();
    _recoveryPhoneController.dispose();
    super.dispose();
  }

  void _navigateToAuthThenRemoveRecoveryPhone() {
    final hasPassword =
        context.read<AuthCubit>().state.userData?.hasPassword ?? false;
    final navigator = Navigator.of(context);
    final cubit = context.read<AccountDetailCubit>();

    if (!hasPassword) {
      navigator.push(
        MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
      );
      return;
    }

    navigator.push(
      MaterialPageRoute(
        builder:
            (_) => AuthenticationScreen(
              title: AppLocalizations.of(context).recoveryPhoneVerification,
              onPasswordVerified: () async {
                navigator.pop(); // Close AuthenticationScreen
                await cubit.toggleRecoveryPhone(false);
              },
            ),
      ),
    );
  }

  void _onContinue() async {
    final cubit = context.read<AccountDetailCubit>();
    final state = cubit.state;
    if (!state.isRecoveryPhoneButtonEnabled) return;
    final navigator = Navigator.of(context);
    final ok = await cubit.sendChangeRecoveryPhoneOtp(
      state.recoveryPhoneNumber,
      state.recoveryCountryCode,
      state.recoveryCountryISOCode,
    );
    if (ok) {
      navigator
          .push(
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
          )
          .then((_) {
            if (mounted) {
              cubit.fetchRecoveryPhoneStatus();
            }
          });
    } else {
      ShowAppMessage.showToast(
        cubit.state.otpMessage ??
            AppLocalizations.of(context).recoveryPhoneFailedToSendOtp,
        type: ToastType.error,
      );
    }
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => BlocProvider.value(
    //       value: cubit,
    //       child: AuthenticationScreen(
    //         title: 'Verification',
    //         onPasswordVerified: () async {
    //           navigator.pop();
    //           final ok = await cubit.sendChangeRecoveryPhoneOtp();
    //           if (ok) {
    //             navigator.push(
    //               MaterialPageRoute(
    //                 builder: (context) => BlocProvider.value(
    //                   value: cubit,
    //                   child: CommonOtpPage(
    //                     phoneNumber: state.recoveryPhoneNumber,
    //                     email: '',
    //                     countryCode: state.recoveryCountryCode,
    //                     comingFrom: 'changeRecoveryPhone',
    //                   ),
    //                 ),
    //               ),
    //             ).then((_) {
    //               if (mounted) {
    //                 cubit.fetchRecoveryPhoneStatus();
    //               }
    //             });
    //           } else {
    //             ShowAppMessage.showToast(
    //               cubit.state.otpMessage ?? 'Failed to send OTP',
    //               type: ToastType.error,
    //             );
    //           }
    //         },
    //       ),
    //     ),
    //   ),
    // );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).recoveryPhoneTitle,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: BlocBuilder<AccountDetailCubit, AccountDetailState>(
              builder: (context, state) {
            print(
              'state.recoveryPhoneEnabled----- ${state.recoveryPhoneEnabled}',
            );
            final displayRegistered = maskPhoneForDisplay(
              state.recoveryPhoneNumberFromApi,
              state.recoveryCountryCode,
            );
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context).recoveryPhoneTitle,
                              style: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                              ),
                            ),
                            8.verticalSpace,
                            if (state.recoveryPhoneNumberFromApi == null ||
                                !state.recoveryPhoneEnabled)
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).recoveryPhoneHelpText,
                                style: AppTextStyleSU.regular14(
                                  AppColors.subTextColor2,
                                ),
                              )
                            else
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text(
                                        '🇨🇦',
                                        style: TextStyle(fontSize: 24),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        displayRegistered,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.subTextColor2,
                                        ),
                                      ),
                                    ],
                                  ),
                                  8.verticalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).recoveryPhoneHelpText,
                                    style: AppTextStyleSU.regular14(
                                      AppColors.subTextColor2,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      Switch(
                        value: state.recoveryPhoneEnabled,
                        onChanged: (val) async {
                          if (!val) {
                            showRemoveRecoveryPhoneDialog(context, () {
                              Navigator.of(context).pop();
                              _navigateToAuthThenRemoveRecoveryPhone();
                            });
                          } else {
                            await context
                                .read<AccountDetailCubit>()
                                .toggleRecoveryPhone(val)
                                .whenComplete(() {});
                          }
                        },
                        activeThumbColor: AppColors.newPrimaryColor,
                        activeTrackColor: AppColors.primaryBlurColor,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: AppColors.lightGrayBorderColor,
                        trackOutlineColor: WidgetStateProperty.all(
                          Colors.transparent,
                        ),
                        thumbIcon: WidgetStateProperty.resolveWith<Icon?>((
                          states,
                        ) {
                          if (states.contains(WidgetState.selected)) {
                            return const Icon(
                              Icons.check,
                              color: AppColors.textWhiteColor,
                              size: 12,
                            );
                          }
                          return const Icon(
                            Icons.circle,
                            color: Colors.transparent,
                            size: 16,
                          );
                        }),
                      ),
                    ],
                  ),
                  32.verticalSpace,
                  if (state.recoveryPhoneEnabled &&
                      state.recoveryPhoneNumberFromApi == null) ...[
                    Text(
                      AppLocalizations.of(context).recoveryPhoneTitle,
                      style: AppTextStyleSU.regular16(AppColors.secondaryText),
                    ),
                    8.verticalSpace,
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
                                  prefixIconConstraints: const BoxConstraints(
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
                              controller: _recoveryPhoneController,
                              focusNode: _recoveryPhoneFocusNode,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _onContinue(),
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
                                  _recoveryPhoneController.clear();
                                }
                                context
                                    .read<AccountDetailCubit>()
                                    .onRecoveryPhoneChanged(
                                      phoneNumber:
                                          _recoveryPhoneController.text,
                                      countryCode: '+${country.dialCode}',
                                      countryISOCode: country.code,
                                      isButtonEnabled: isTenDigits && isValid,
                                      showError:
                                          isTenDigits && !isValid
                                              ? AppLocalizations.of(
                                                context,
                                              ).recoveryPhoneInvalidMobileNumber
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
                                  _recoveryPhoneController.clear();
                                }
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
                                              ).recoveryPhoneInvalidMobileNumber
                                              : null,
                                    );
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
                              style: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                              ),
                              validator: (value) {
                                if (value?.number.isEmpty == true) {
                                  return AppLocalizations.of(
                                    context,
                                  ).recoveryPhonePleaseEnterPhoneNumber;
                                }
                                return null;
                              },
                            ),
                            if (state.recoveryPhoneErrorText != null)
                              Padding(
                                padding: EdgeInsets.only(top: 8.h),
                                child: Text(
                                  state.recoveryPhoneErrorText!,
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
                  ] else if (state.recoveryPhoneEnabled &&
                      state.recoveryPhoneNumberFromApi != null) ...[
                    GestureDetector(
                      onTap: () {
                        final cubit = context.read<AccountDetailCubit>();
                        Navigator.of(context)
                            .push(
                              MaterialPageRoute(
                                builder:
                                    (context) => BlocProvider.value(
                                      value: cubit,
                                      child: const UpdatePhoneNumber(
                                        isRecoveryPhone: true,
                                      ),
                                    ),
                              ),
                            )
                            .then((_) {
                              if (mounted) {
                                context
                                    .read<AccountDetailCubit>()
                                    .fetchRecoveryPhoneStatus();
                              }
                            });
                      },
                      child: Text(
                        AppLocalizations.of(context).recoveryPhoneChangeNumber,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (state.recoveryPhoneEnabled &&
                      state.recoveryPhoneNumberFromApi == null)
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: AppCommonButton(
                        text: AppLocalizations.of(context).continueButton,
                        elevation: 0,
                        onPressed: _onContinue,
                        isDisabled:
                            !state.isRecoveryPhoneButtonEnabled ||
                            state.isSendOtpLoading,
                        backgroundColor: AppColors.primaryColor,
                        disabledBackgroundColor: AppColors.lightGrayBorderColor,
                        borderRadius: BorderRadius.circular(16),
                        borderColor: AppColors.lightGrayBorderColor,
                        isLoading: state.isSendOtpLoading,
                      ),
                    ),
                  // 24.verticalSpace,
                ],
              ),
            );
          },
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [_recoveryPhoneFocusNode],
                onDone: _onContinue,
              ),
            ),
        ],
      ),
    );
  }
}

void showRemoveRecoveryPhoneDialog(
  BuildContext context,
  VoidCallback onRemove,
) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context).recoveryPhoneRemoveTitle,
                textAlign: TextAlign.center,
                style: AppTextStyleSU.semiBold20(
                  AppColors.primaryColor,
                ).copyWith(height: 1.4),
              ),
              // const SizedBox(height: 16),
              // Text(
              //   'You will be logged out from this device too. You can still access your information by logging in.',
              //   textAlign: TextAlign.center,
              //   style: AppTextStyleSU.regular16(
              //     AppColors.primaryColor,
              //   ).copyWith(height: 1.5),
              // ),
              32.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                      child: Text(
                        AppLocalizations.of(context).recoveryPhoneNoCancel,
                        style: AppTextStyleSU.regular16(AppColors.primaryColor),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: onRemove,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                      child: Text(
                        AppLocalizations.of(context).recoveryPhoneYesRemove,
                        style: AppTextStyleSU.regular16(AppColors.primaryColor),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
