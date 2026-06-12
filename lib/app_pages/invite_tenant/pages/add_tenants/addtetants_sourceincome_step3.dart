import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetant_sourceIcome_cubit.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetants_sourceincome_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../common_widget/app_common_button_container.dart';
import '../../../../common_widget/keyboard_toolbar.dart';
import '../../../../common_widget/step_indicator.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_textstyle_su.dart';
import '../../../../utils/navigation.dart';
import '../../../personal_information/personal_information_view.dart';

class AddTetantsStep3SourceOfIncomeView extends StatefulWidget {
  final bool showStepIndicator;
  final VoidCallback? onPrevious;
  final String? passedArgument;
  final VoidCallback? onComplete;
  const AddTetantsStep3SourceOfIncomeView({
    super.key,
    this.showStepIndicator = true,
    this.onPrevious,
    this.onComplete,
    this.passedArgument,
  });

  @override
  State<AddTetantsStep3SourceOfIncomeView> createState() =>
      _AddTetantsStep3SourceOfIncomeViewState();
}

class _AddTetantsStep3SourceOfIncomeViewState
    extends State<AddTetantsStep3SourceOfIncomeView> {
  final TextEditingController employerController = TextEditingController();
  final TextEditingController managerNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  // FocusNode controllers for keyboard navigation
  late FocusNode _employerFocusNode;
  late FocusNode _managerNameFocusNode;
  late FocusNode _phoneFocusNode;
  late FocusNode _emailFocusNode;

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _employerFocusNode.hasFocus ||
        _managerNameFocusNode.hasFocus ||
        _phoneFocusNode.hasFocus ||
        _emailFocusNode.hasFocus;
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
    _employerFocusNode = FocusNode();
    _managerNameFocusNode = FocusNode();
    _phoneFocusNode = FocusNode();
    _emailFocusNode = FocusNode();

    _employerFocusNode.addListener(_updateKeyboardVisibility);
    _managerNameFocusNode.addListener(_updateKeyboardVisibility);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);
    _emailFocusNode.addListener(_updateKeyboardVisibility);

    // Initialize controllers with existing values if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AddTetantSourceOfIncomeCubit>().state;
      if (state.employer != null) {
        employerController.text = state.employer!;
      }
      if (state.manager != null) {
        managerNameController.text = state.manager!;
      }
      if (state.email != null) {
        emailController.text = state.email!;
      }
    });
  }

  @override
  void dispose() {
    employerController.dispose();
    managerNameController.dispose();
    emailController.dispose();
    phoneController.dispose();

    // Dispose FocusNode controllers
    _employerFocusNode.removeListener(_updateKeyboardVisibility);
    _managerNameFocusNode.removeListener(_updateKeyboardVisibility);
    _phoneFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _employerFocusNode.dispose();
    _managerNameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _emailFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AddTetantSourceOfIncomeCubit,
      AddTetantSourceOfIncomeState
    >(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  24.verticalSpace,
                  Builder(
                    builder: (context) {
                      switch (state.sourceOfIncomeType) {
                        case AddTetantSourceOfIncomeType.employed:
                          return employedAdditionalWidget(state);
                        case AddTetantSourceOfIncomeType.selfEmployed:
                          return selfEmployedAdditionalWidget(state);
                        case AddTetantSourceOfIncomeType.governmentAssistance:
                          return governmentAssistanceAdditionalWidget(state);
                        case AddTetantSourceOfIncomeType.studentNoIncome:
                          return studentAdditionalWidget(state);
                        case AddTetantSourceOfIncomeType.studentSupported:
                          return studentAdditionalWidget(state);
                        default:
                          return Container();
                      }
                    },
                  ),
                  16.verticalSpace,
                ],
              ),
            ),
            16.verticalSpace,
            if (_isKeyboardVisible)
              KeyboardToolbar(
                focusNodes: [
                  _employerFocusNode,
                  _managerNameFocusNode,
                  _phoneFocusNode,
                  _emailFocusNode,
                ],
              )
            else
            // Navigation buttons
            Row(
              children: [
                if (widget.onPrevious != null) 16.horizontalSpace,
                Expanded(
                  child: AppCommonButtonContainer(
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (isAdditionalFormDisabled(state)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.of(
                                context,
                              ).inviteTenantFillAllRequiredFields,
                            ),
                          ),
                        );
                        return;
                      }
                      if (widget.onComplete != null) {
                        // Use the provided onComplete callback
                        widget.onComplete!();
                      } else if (widget.showStepIndicator) {
                        if (widget.passedArgument == "Add details") {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool("isAddedDetails", true);
                          NavigationService.navigatePopUntil(
                            AppRoutes.inviteTenantView,
                          );
                        } else {
                          context
                              .read<AddTetantSourceOfIncomeCubit>()
                              .onNextButton3Pressed();
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool("isAddedDetails", false);
                          NavigationService.navigateTo(
                            AppRoutes.inviteTenantView,
                          );
                        }
                        // Fallback to existing logic
                      } else {
                        // Fallback to existing logic
                        context
                            .read<AddTetantSourceOfIncomeCubit>()
                            .onNextButton3Pressed();
                        NavigationService.navigateTo(
                          AppRoutes.inviteTenantView,
                          arguments: true,
                        );
                      }
                    },
                    isDisabled: isAdditionalFormDisabled(state),
                    text: AppLocalizations.of(context).inviteTenantSaveAndNext,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ],
            ),

            24.verticalSpace,
          ],
        );
      },
    );
  }

  Widget employedAdditionalWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteTenantEmployer,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        MyAccountTextField(
          controller: employerController,
          focusNode: _employerFocusNode,
          textInputAction: TextInputAction.next,
          onSubmitted: (value) {
            _managerNameFocusNode.requestFocus();
          },
          labelTextSize: 14.sp,
          labelWidget: RichText(
            text: TextSpan(
              text: AppLocalizations.of(context).inviteTenantWhoYouWorkFor,
              style: AppTextStyleSU.regular14(AppColors.lightText),
              children: [
                TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).inviteTenantEmployerExample,
                  style: AppTextStyleSU.regular14(AppColors.lightText)
                      .copyWith(fontStyle: FontStyle.italic)
                      .copyWith(height: 16 / 14),
                ),
              ],
            ),
          ),
          onChanged: (value) {
            context.read<AddTetantSourceOfIncomeCubit>().onEmployerChanged(
              value,
            );
          },
        ),
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantManagersName,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        MyAccountTextField(
          controller: managerNameController,
          focusNode: _managerNameFocusNode,
          textInputAction: TextInputAction.next,
          onSubmitted: (value) {
            _phoneFocusNode.requestFocus();
          },
          labelText: AppLocalizations.of(context).inviteTenantManagerFullName,
          labelTextSize: 14.sp,
          onChanged: (value) {
            context.read<AddTetantSourceOfIncomeCubit>().onNameChanged(value);
          },
        ),
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantManagersPhoneNumber,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular14(AppColors.lightText),
            children: [
              TextSpan(
                text: AppLocalizations.of(context).inviteTenantRegisteredMobile,
                style: AppTextStyleSU.regular14(AppColors.lightText),
              ),
              TextSpan(
                text: AppLocalizations.of(context).inviteTenantPhoneExample,
                style: AppTextStyleSU.regular14(
                  AppColors.lightText,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        4.verticalSpace,

        BlocBuilder<AddTetantSourceOfIncomeCubit, AddTetantSourceOfIncomeState>(
          builder: (context, state) {
            return IntlPhoneField(
              controller: phoneController,
              focusNode: _phoneFocusNode,
              textInputAction: TextInputAction.next,
              onSubmitted: (value) {
                _emailFocusNode.requestFocus();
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
              onChanged: (phone) {
                final digitsOnly = phone.number.replaceAll(RegExp(r'\D'), '');
                final isTenDigits = digitsOnly.length == 10;

                context.read<AddTetantSourceOfIncomeCubit>().onPhoneChanged(
                  phone.number,
                  isButtonEnabled: isTenDigits,
                  showError:
                      isTenDigits
                          ? null
                          : AppLocalizations.of(
                            context,
                          ).inviteTenantPhoneExactlyTenDigits,
                  countryCode: phone.countryCode,
                );
              },
              decoration: InputDecoration(
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.red.shade400,
                    width: 1.5,
                  ),
                ),
                hintText: '(416) 123 - 4567 ',
                hintStyle: AppTextStyleSU.regular14(AppColors.lightText),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: _getPhoneBorderColor(state),
                    width: 1.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: _getPhoneBorderColor(state),
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: _getPhoneBorderColor(state),
                    width: 1.5,
                  ),
                ),
              ),
              style: AppTextStyleSU.regular14(AppColors.primaryText),
            );
          },
        ),
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantManagersEmailId,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        MyAccountTextField(
          controller: emailController,
          focusNode: _emailFocusNode,
          textInputAction: TextInputAction.done,
          onSubmitted: (value) {
            // Close keyboard on last field
            FocusScope.of(context).unfocus();
          },
          keyboardType: TextInputType.emailAddress,
          hasError: _getEmailHasError(state),
          labelWidget: RichText(
            text: TextSpan(
              text: AppLocalizations.of(context).inviteTenantValidEmailId,
              style: AppTextStyleSU.regular14(AppColors.lightText),
              children: [
                TextSpan(
                  text: AppLocalizations.of(context).inviteTenantEmailExample,
                  style: AppTextStyleSU.regular14(
                    AppColors.lightText,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          onChanged: (value) {
            context.read<AddTetantSourceOfIncomeCubit>().onEmailChanged(value);
          },
        ),
      ],
    );
  }

  Widget selfEmployedAdditionalWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteTenantBusinessInformation,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantBusinessDetails,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        16.verticalSpace,
        // Add business-specific fields here
        Text(
          AppLocalizations.of(context).inviteTenantBusinessRegNumberLabel,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          labelText: AppLocalizations.of(context).inviteTenantBusinessRegNumber,
          onChanged: (value) {
            // Handle business registration number
          },
        ),
      ],
    );
  }

  Widget governmentAssistanceAdditionalWidget(
    AddTetantSourceOfIncomeState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteTenantProgramDetails,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantProgramInfo,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantProgramRefNumberLabel,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          labelText: AppLocalizations.of(context).inviteTenantProgramRefNumber,
          onChanged: (value) {
            // Handle program reference number
          },
        ),
      ],
    );
  }

  Widget studentAdditionalWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteTenantStudentInformation,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantStudentDetails,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantStudentIdNumberLabel,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          labelText: AppLocalizations.of(context).inviteTenantStudentIdNumber,
          onChanged: (value) {
            // Handle student ID number
          },
        ),
      ],
    );
  }

  bool isAdditionalFormDisabled(AddTetantSourceOfIncomeState state) {
    switch (state.sourceOfIncomeType) {
      case AddTetantSourceOfIncomeType.employed:
        return state.employer == null ||
            state.employer!.isEmpty ||
            state.manager == null ||
            state.manager!.isEmpty ||
            state.phoneNumber == null ||
            state.phoneNumber!.isEmpty ||
            !_isValidPhoneNumber(state.phoneNumber!) ||
            state.email == null ||
            state.email!.isEmpty ||
            !_isValidEmail(state.email!);

      case AddTetantSourceOfIncomeType.selfEmployed:
        // Add validation for self-employed additional fields
        return false;

      case AddTetantSourceOfIncomeType.governmentAssistance:
        // Add validation for government assistance additional fields
        return false;

      case AddTetantSourceOfIncomeType.studentNoIncome:
      case AddTetantSourceOfIncomeType.studentSupported:
        // Add validation for student additional fields
        return false;

      default:
        return true;
    }
  }

  Color _getPhoneBorderColor(AddTetantSourceOfIncomeState state) {
    // Get the current phone number from the controller
    final currentPhone = phoneController.text;
    final digitsOnly = currentPhone.replaceAll(RegExp(r'\D'), '');

    // If phone has content, check if it's valid
    if (digitsOnly.isNotEmpty) {
      // Simple validation: just check if it has exactly 10 digits
      final isValid = digitsOnly.length == 10;

      // If valid, show light text color, if invalid show red
      return isValid ? AppColors.lightText : Colors.red.shade400;
    }

    // If empty, show default border
    return AppColors.backButtonBorderColor;
  }

  bool _getEmailHasError(AddTetantSourceOfIncomeState state) {
    // If email has content, check if it's valid
    if (emailController.text.isNotEmpty) {
      // If there's a validation state, use it
      if (state.isEmailValid != null) {
        return !state.isEmailValid!;
      }

      // Otherwise, do basic email validation
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      return !emailRegex.hasMatch(emailController.text);
    }

    // If empty, no error
    return false;
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  bool _isValidPhoneNumber(String phone) {
    // Remove all non-digit characters
    String digitsOnly = phone.replaceAll(RegExp(r'\D'), '');

    // Simple validation: just check if it has exactly 10 digits
    return digitsOnly.length == 10;
  }
}
