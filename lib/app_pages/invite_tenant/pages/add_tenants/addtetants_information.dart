import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/invite_tenant/cubit/add_tentants_cubit.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetant_information1_cubit.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetant_information1_state.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_tenants/personal_information_tetants.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../../../common_widget/app_common_button_container.dart';
// import '../../../../common_widget/common_appbar.dart';
import '../../../../common_widget/keyboard_toolbar.dart';
import '../../../../common_widget/loading_indicator.dart';
// import '../../../../common_widget/my_account_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_textstyle_su.dart';
import '../../../../utils/constants.dart' as constants;
import '../../../personal_information/personal_information_view.dart';
// import '../../../personal_information/personal_information_view.dart';
// import '../../cubit/add_tentants_cubit.dart';

class AddTenantPersonalInformation1 extends StatefulWidget {
  final bool showStepIndicator;
  final VoidCallback? onPressed;

  const AddTenantPersonalInformation1({
    super.key,
    this.showStepIndicator = true,
    this.onPressed,
  });

  @override
  State<AddTenantPersonalInformation1> createState() =>
      _AddTenantPersonalInformation1State();
}

class _AddTenantPersonalInformation1State
    extends State<AddTenantPersonalInformation1> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController middleNameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  // FocusNode controllers for keyboard navigation
  late FocusNode _firstNameFocusNode;
  late FocusNode _middleNameFocusNode;
  late FocusNode _surnameFocusNode;
  late FocusNode _emailFocusNode;
  late FocusNode _phoneFocusNode;

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _firstNameFocusNode.hasFocus ||
        _middleNameFocusNode.hasFocus ||
        _surnameFocusNode.hasFocus ||
        _emailFocusNode.hasFocus ||
        _phoneFocusNode.hasFocus;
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

    // Initialize FocusNode controllers
    _firstNameFocusNode = FocusNode();
    _middleNameFocusNode = FocusNode();
    _surnameFocusNode = FocusNode();
    _emailFocusNode = FocusNode();
    _phoneFocusNode = FocusNode();

    _firstNameFocusNode.addListener(_updateKeyboardVisibility);
    _middleNameFocusNode.addListener(_updateKeyboardVisibility);
    _surnameFocusNode.addListener(_updateKeyboardVisibility);
    _emailFocusNode.addListener(_updateKeyboardVisibility);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);

    // Apply formatter to any existing text in the phone controller
    _applyPhoneFormatting();

    // Single delayed check for auto-fill (reduced from multiple checks)
    Future.delayed(Duration(milliseconds: 500), () {
      if (!mounted) return;

      final cubit = context.read<AddTenantPersonalInformation1Cubit>();
      final state = cubit.state;

      // Auto-fill only if controllers are empty and state has data
      if (state.firstName != null &&
          state.firstName!.isNotEmpty &&
          firstNameController.text.isEmpty) {
        firstNameController.text = state.firstName!;
      }
      if (state.middleName != null &&
          state.middleName!.isNotEmpty &&
          middleNameController.text.isEmpty) {
        middleNameController.text = state.middleName!;
      }
      if (state.surname != null &&
          state.surname!.isNotEmpty &&
          surnameController.text.isEmpty) {
        surnameController.text = state.surname!;
      }
      if (state.email != null &&
          state.email!.isNotEmpty &&
          emailController.text.isEmpty) {
        emailController.text = state.email!;
      }
      if (state.phone != null &&
          state.phone!.isNotEmpty &&
          phoneController.text.isEmpty) {
        phoneController.text = state.phone!;
        _applyPhoneFormatting();
      }
    });
  }

  void _applyPhoneFormatting() {
    if (phoneController.text.isNotEmpty) {
      final formattedValue = phoneMaskFormatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(text: phoneController.text),
      );
      phoneController.value = formattedValue;
    }
  }

  /// Sync all form data with cubit state before API call
  void _syncFormDataWithCubit(BuildContext context) {
    final cubit = context.read<AddTenantPersonalInformation1Cubit>();

    // Sync all text field values
    cubit.onFirstNameChanged(firstNameController.text);
    cubit.onMiddleNameChanged(middleNameController.text);
    cubit.onSurnameChanged(surnameController.text);
    cubit.onEmailChanged(emailController.text);

    // Phone data is already synced via onChanged callback
    print('Form data synced with cubit state');
  }

  bool _isFormValid(AddTenantPersonalInformation1State state) {
    return state.firstName != null &&
        state.firstName!.isNotEmpty &&
        state.surname != null &&
        state.surname!.isNotEmpty &&
        state.email != null &&
        state.email!.isNotEmpty &&
        _isValidEmail(state.email!) &&
        state.countryCode != null &&
        state.countryCode!.isNotEmpty &&
        state.phone != null &&
        state.phone!.isNotEmpty &&
        _isValidPhoneNumber(state.phone!);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool _isValidPhoneNumber(String phone) {
    // Remove all non-digit characters
    String digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
    // Check if it has exactly 10 digits and passes validation
    return digitsOnly.length == 10 && constants.isValidPhoneNumber(digitsOnly);
  }

  Color _getPhoneBorderColor(AddTenantPersonalInformation1State state) {
    // If there's an error, show red
    if (state.phoneError != null && state.phoneError?.isError == true) {
      return AppColors.errorColor;
    }

    // If phone has content, check if it's valid
    if (state.phone != null && state.phone!.isNotEmpty) {
      final digitsOnly = state.phone!.replaceAll(RegExp(r'\D'), '');
      final isValid = constants.isValidPhoneNumber(digitsOnly);
      final isTenDigits = digitsOnly.length == 10;

      // If valid, show light text color, if invalid show red
      return (isTenDigits && isValid)
          ? AppColors.lightText
          : AppColors.errorColor;
    }

    // If empty, show default border
    return AppColors.backButtonBorderColor;
  }

  bool _getEmailHasError(AddTenantPersonalInformation1State state) {
    // If there's an existing error state, use it
    if (state.emailError != null && state.emailError?.isError == true) {
      return true;
    }

    // If email has content, check if it's valid
    if (emailController.text.isNotEmpty) {
      return !_isValidEmail(emailController.text);
    }

    // If empty, no error
    return false;
  }

  @override
  void dispose() {
    phoneController.dispose();
    firstNameController.dispose();
    middleNameController.dispose();
    surnameController.dispose();
    emailController.dispose();

    // Dispose FocusNode controllers
    _firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    _middleNameFocusNode.removeListener(_updateKeyboardVisibility);
    _surnameFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _phoneFocusNode.removeListener(_updateKeyboardVisibility);
    _firstNameFocusNode.dispose();
    _middleNameFocusNode.dispose();
    _surnameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AddTenantPersonalInformation1Cubit,
      AddTenantPersonalInformation1State
    >(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  20.verticalSpace,
                  Text(
                    AppLocalizations.of(context).inviteTenantLegalName,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  MyAccountTextField(
                    controller: firstNameController,
                    focusNode: _firstNameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (value) {
                      _middleNameFocusNode.requestFocus();
                    },
                    labelText:
                        AppLocalizations.of(
                          context,
                        ).inviteTenantFirstNameAsPerId,
                    labelTextSize: 14.sp,
                    hasError:
                        (state.firstNameError != null &&
                            state.firstNameError?.isError == true),
                    onChanged: (value) {
                      context
                          .read<AddTenantPersonalInformation1Cubit>()
                          .onFirstNameChanged(value);
                    },
                  ),
                  16.verticalSpace,
                  MyAccountTextField(
                    hasError:
                        (state.middleNameError != null &&
                            state.middleNameError?.isError == true),
                    controller: middleNameController,
                    focusNode: _middleNameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (value) {
                      _surnameFocusNode.requestFocus();
                    },
                    labelText:
                        AppLocalizations.of(
                          context,
                        ).inviteTenantMiddleNameOnId,
                    labelTextSize: 14.sp,
                    onChanged: (value) {
                      context
                          .read<AddTenantPersonalInformation1Cubit>()
                          .onMiddleNameChanged(value);
                    },
                  ),
                  16.verticalSpace,
                  MyAccountTextField(
                    hasError:
                        (state.surnameError != null &&
                            state.surnameError?.isError == true),
                    controller: surnameController,
                    focusNode: _surnameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (value) {
                      _emailFocusNode.requestFocus();
                    },
                    labelText:
                        AppLocalizations.of(context).inviteTenantSurnameAsPerId,
                    labelTextSize: 14.sp,
                    onChanged: (value) {
                      context
                          .read<AddTenantPersonalInformation1Cubit>()
                          .onSurnameChanged(value);
                    },
                  ),
                  4.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).inviteTenantMatchGovernmentIssuedId,

                    style: AppTextStyleSU.regular14(
                      AppColors.lightText,
                    ).copyWith(fontStyle: FontStyle.italic, height: 16 / 14),
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).email,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  MyAccountTextField(
                    hasError: _getEmailHasError(state),
                    focusNode: _emailFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (value) {
                      _phoneFocusNode.requestFocus();
                    },
                    keyboardType: TextInputType.emailAddress,
                    controller: emailController,
                    labelWidget: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).inviteTenantValidEmailId,
                            style: AppTextStyleSU.regular14(
                              AppColors.lightText,
                            ),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).inviteTenantEmailExample,
                            style: AppTextStyleSU.regular14(
                              AppColors.lightText,
                            ).copyWith(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ),
                    onChanged: (value) {
                      context
                          .read<AddTenantPersonalInformation1Cubit>()
                          .onEmailChanged(value);
                    },
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).inviteTenantMobileNumber,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).inviteTenantRegisteredMobileNumber,
                          style: AppTextStyleSU.regular14(AppColors.lightText),
                        ),
                        TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).inviteTenantMobileExample,
                          style: AppTextStyleSU.regular14(
                            AppColors.lightText,
                          ).copyWith(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                  4.verticalSpace,
                  Builder(
                    builder: (context) {
                      var border = OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: _getPhoneBorderColor(state),
                          width: 1.5,
                        ),
                      );

                      return IntlPhoneField(
                        controller: phoneController,
                        focusNode: _phoneFocusNode,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (value) {
                          // Close keyboard on last field
                          FocusScope.of(context).unfocus();
                        },
                        inputFormatters: [phoneMaskFormatter],
                        disableLengthCheck: true,
                        showDropdownIcon: false,
                        flagsButtonPadding: EdgeInsets.only(left: 8.w),
                        dropdownTextStyle: AppTextStyleSU.regular14(
                          AppColors.primaryText,
                        ),
                        dropdownDecoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        initialCountryCode: 'CA',
                        onTap: () {
                          // Ensure focus is maintained when tapping
                          Future.microtask(() {
                            if (!_phoneFocusNode.hasFocus) {
                              _phoneFocusNode.requestFocus();
                            }
                          });
                        },
                        onChanged: (phone) {
                          // Validate the phone number
                          final phoneNumber = phone.number;
                          final isValid = constants.isValidPhoneNumber(
                            phoneNumber,
                          );
                          final isTenDigits = phoneNumber.length == 10;
                          context
                              .read<AddTenantPersonalInformation1Cubit>()
                              .onPhoneChanged(
                                countryCode: phone.countryCode,
                                phone: phoneNumber,
                                showError:
                                    isTenDigits && !isValid
                                        ? AppLocalizations.of(
                                          context,
                                        ).inviteTenantInvalidMobileNumber
                                        : null,
                              );
                        },
                        decoration: InputDecoration(
                          hintText:
                              AppLocalizations.of(
                                context,
                              ).inviteTenantPhoneNumber,
                          hintStyle: AppTextStyleSU.regular14(
                            AppColors.lightText,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          errorBorder: border,
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                        ),
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      );
                    },
                  ),
                ],
              ),
            ),
            16.verticalSpace,
            if (_isKeyboardVisible)
              KeyboardToolbar(
                focusNodes: [
                  _firstNameFocusNode,
                  _middleNameFocusNode,
                  _surnameFocusNode,
                  _emailFocusNode,
                  _phoneFocusNode,
                ],
              )
            else
              AppCommonButtonContainer(
              height: 50.h,
              onPressed:
                  widget.onPressed ??
                  () async {
                    // Sync all form data with cubit state first
                    _syncFormDataWithCubit(context);

                    // Check validation after syncing
                    final cubit =
                        context.read<AddTenantPersonalInformation1Cubit>();
                    if (_isFormValid(state) && !state.isLoading) {
                      context.read<TenantInformationCubit>().init();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => AddTenantInformation(
                                showStepIndicator: false,
                              ),
                        ),
                      );

                      // Call the cubit method which will handle API call and navigation
                      // cubit.onNextButton1Pressed(widget.showStepIndicator);
                    } else if (!state.isLoading) {
                      cubit.checkFirstFormValidation();
                    }
                  },
              backgroundColor:
                  _isFormValid(state)
                      ? AppColors.primaryColor
                      : Colors.grey[300],
              text: '',
              borderRadius: BorderRadius.circular(16.r),
              child:
                  state.isLoading
                      ? LoadingIndicator()
                      : Text(
                        AppLocalizations.of(context).inviteTenantSaveAndNext,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.textWhiteColor,
                        ),
                      ),
            ),

            24.verticalSpace,
          ],
        );
      },
    );
  }
}
