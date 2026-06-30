import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_state.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';

class CurrentResidenceView2 extends StatefulWidget {
  const CurrentResidenceView2({super.key});

  @override
  State<CurrentResidenceView2> createState() => _CurrentResidenceView2State();
}

class _CurrentResidenceView2State extends State<CurrentResidenceView2> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();

  // Focus nodes for keyboard navigation
  final FocusNode firstNameFocusNode = FocusNode();
  final FocusNode lastNameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        firstNameFocusNode.hasFocus ||
        lastNameFocusNode.hasFocus ||
        phoneFocusNode.hasFocus ||
        emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    // Apply formatter to any existing text in the phone controller
    _applyPhoneFormatting();

    firstNameFocusNode.addListener(_updateKeyboardVisibility);
    lastNameFocusNode.addListener(_updateKeyboardVisibility);
    phoneFocusNode.addListener(_updateKeyboardVisibility);
    emailFocusNode.addListener(_updateKeyboardVisibility);

    // Add simple controller listeners for real-time validation
    phoneController.addListener(() {
      // Trigger a rebuild to update button state
      setState(() {});
    });
    emailController.addListener(() {
      // Trigger a rebuild to update button state
      setState(() {});
    });
    firstNameController.addListener(() {
      // Trigger a rebuild to update button state
      setState(() {});
    });
    lastNameController.addListener(() {
      // Trigger a rebuild to update button state
      setState(() {});
    });

    // Single delayed check for auto-fill (reduced from multiple checks)
    Future.delayed(Duration(milliseconds: 500), () {
      if (!mounted) return;

      // Blank "Add Residence" flow → don't pull the existing saved residence,
      // otherwise the new entry pre-fills with the previous one's details.
      if (context.read<CurrentResidenceCubit>().startFreshAdd) return;

      final accountDetailsCubit = context.read<AccountDetailsCubit>();
      final currentResidence = accountDetailsCubit.getCurrentResidence();
      if (currentResidence != null) {
        // Call cubit auto-fill method
        context.read<CurrentResidenceCubit>().autoFillCurrentResidence(
          currentResidence,
        );

        // Auto-fill only if controllers are empty and state has data
        if (currentResidence.landlordFirstName?.isNotEmpty == true &&
            firstNameController.text.isEmpty) {
          firstNameController.text = currentResidence.landlordFirstName!;
          setState(() {});
        }
        if (currentResidence.landlordLastName?.isNotEmpty == true &&
            lastNameController.text.isEmpty) {
          lastNameController.text = currentResidence.landlordLastName!;
          setState(() {});
        }
        if (currentResidence.landlordPhoneNumber?.isNotEmpty == true &&
            phoneController.text.isEmpty) {
          phoneController.text = currentResidence.landlordPhoneNumber!;
          _applyPhoneFormatting();
          setState(() {});
        }
        if (currentResidence.landlordEmail?.isNotEmpty == true &&
            emailController.text.isEmpty) {
          emailController.text = currentResidence.landlordEmail!;
          setState(() {});
        }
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
    final cubit = context.read<CurrentResidenceCubit>();

    // Sync all text field values
    cubit.onFirstNameChanged(firstNameController.text);
    cubit.onLastNameChanged(lastNameController.text);
    cubit.onEmailChanged(emailController.text);

    // Sync phone field data
    final phoneNumber = phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (phoneNumber.isNotEmpty) {
      cubit.onPhoneChanged(
        countryCode: '+1', // Default country code
        phone: phoneNumber,
      );
    } else {
      cubit.onPhoneChanged(
        countryCode: '', // Empty country code
        phone: phoneNumber,
      );
    }
  }

  bool _isFormValid(CurrentResidenceState state) {
    // If loading, form is not valid (button should be disabled)
    if (state.isLoading) {
      return false;
    }

    // First name is mandatory; at least one of email/phone is mandatory (not
    // both). Last name is optional. Any provided contact must be valid.
    final hasFirstName = firstNameController.text.trim().isNotEmpty;
    final hasEmail = emailController.text.trim().isNotEmpty;
    final hasPhone = phoneController.text.trim().isNotEmpty;

    final isValid =
        hasFirstName &&
        (hasEmail || hasPhone) &&
        (!hasEmail || !state.showEmailError) &&
        (!hasPhone || !state.showPhoneError);

    return isValid;
  }

  @override
  void dispose() {
    phoneController.dispose();
    emailController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();

    // Dispose focus nodes
    firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    lastNameFocusNode.removeListener(_updateKeyboardVisibility);
    phoneFocusNode.removeListener(_updateKeyboardVisibility);
    emailFocusNode.removeListener(_updateKeyboardVisibility);
    firstNameFocusNode.dispose();
    lastNameFocusNode.dispose();
    phoneFocusNode.dispose();
    emailFocusNode.dispose();

    super.dispose();
  }

  void _handleFormSubmit() {
    final state = context.read<CurrentResidenceCubit>().state;
    final cubit = context.read<CurrentResidenceCubit>();
    _syncFormDataWithCubit(context);
    if (state.email != null &&
        state.email!.isNotEmpty &&
        state.showEmailError) {
      cubit.showEmailError();
    }
    if (state.phoneNumber != null &&
        state.phoneNumber!.isNotEmpty &&
        state.showPhoneError) {
      cubit.showPhoneError();
    }
    if (_isFormValid(state) && !state.isLoading) {
      cubit.onNextButton4Pressed(context);
    } else if (!state.isLoading) {
      cubit.validateForm2();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
      builder: (context, state) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).currentResidenceTitle,
            leading: InkWell(
              onTap: () {
                NavigationService.goBack();
              },
              borderRadius: BorderRadius.circular(50),
              child: SizedBox(
                height: 40.h,
                width: 40.w,
                child: Center(
                  child: SvgIcon(
                    assetPath: ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                ),
              ),
            ),
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
                    builder: (context, state) {
                      return Expanded(
                        child: ListView(
                          // resizeToAvoidBottomInset is false so the list isn't
                          // shrunk by the keyboard. Add the keyboard inset (minus
                          // a little) to the bottom so a focused field can scroll
                          // clear of the keyboard and the toolbar.
                          padding: EdgeInsets.only(
                            left: 16.w,
                            right: 16.w,
                            top: 8.h,
                            bottom:
                                8.h +
                                (MediaQuery.of(context).viewInsets.bottom - 40.h)
                                    .clamp(0.0, double.infinity),
                          ),
                          children: [
                            // Text(
                            //   "Landlord name",
                            //   style: AppTextStyleSU.semiBold18(
                            //     AppColors.primaryText,
                            //   ),
                            // ),
                            16.verticalSpace,
                            MyAccountTextField(
                              hasError:
                                  state.firstNameError != null &&
                                  state.firstNameError!.isError,
                              controller: firstNameController,
                              focusNode: firstNameFocusNode,
                              // Figma label spec: Helvetica 400, 16px,
                              // text-secondary (#6E7787). Use labelWidget so the
                              // color matches the phone/email labels.
                              labelWidget: Text(
                                AppLocalizations.of(context).currentResidenceLandlordFirstName,
                                style: AppTextStyleSU.regular16(
                                  AppColors.textSecondary,
                                ),
                              ),
                              textInputAction: TextInputAction.next,
                              onChanged: (value) {
                                context
                                    .read<CurrentResidenceCubit>()
                                    .onFirstNameChanged(value);
                              },
                              onSubmitted: (value) {
                                // Move to last name field
                                lastNameFocusNode.requestFocus();
                              },
                            ),
                            16.verticalSpace,
                            MyAccountTextField(
                              hasError:
                                  state.lastNameError != null &&
                                  state.lastNameError!.isError,
                              controller: lastNameController,
                              focusNode: lastNameFocusNode,
                              // Figma label spec: Helvetica 400, 16px,
                              // text-secondary (#6E7787).
                              labelWidget: Text(
                                AppLocalizations.of(context).currentResidenceLandlordLastName,
                                style: AppTextStyleSU.regular16(
                                  AppColors.textSecondary,
                                ),
                              ),
                              textInputAction: TextInputAction.next,
                              onChanged: (value) {
                                context
                                    .read<CurrentResidenceCubit>()
                                    .onLastNameChanged(value);
                              },
                              onSubmitted: (value) {
                                // Move to phone field
                                phoneFocusNode.requestFocus();
                              },
                            ),
                            24.verticalSpace,
                            // Text(
                            //   "Landlord's phone number",
                            //   style: AppTextStyleSU.regular16(
                            //     AppColors.subTextColor2,
                            //   ),
                            // ),
                            // 16.verticalSpace,
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: AppLocalizations.of(context).currentResidenceLandlordPhoneNumber,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.textSecondary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: "",
                                    style: AppTextStyleSU.regular14(
                                      AppColors.lightText,
                                    ).copyWith(fontStyle: FontStyle.italic),
                                  ),
                                ],
                              ),
                            ),
                            8.verticalSpace,
                            Builder(
                              builder: (context) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color:
                                        state.showPhoneError
                                            ? AppColors
                                                .errorColor // ✅ Error state - red border
                                            // : state.phoneNumber != null &&
                                            //     state.phoneNumber!.isNotEmpty
                                            // ? AppColors
                                            //     .lightText // ✅ Filled state color
                                            : AppColors
                                                .backButtonBorderColor, // ✅ Empty state color
                                    width: 1.5,
                                  ),
                                );

                                return IntlPhoneField(
                                  controller: phoneController,
                                  focusNode: phoneFocusNode,
                                  inputFormatters: [phoneMaskFormatter],
                                  disableLengthCheck: true,
                                  showDropdownIcon: false,
                                  flagsButtonPadding: EdgeInsets.only(
                                    left: 8.w,
                                  ),
                                  dropdownTextStyle: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                  dropdownDecoration: BoxDecoration(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  initialCountryCode: 'CA',
                                  textInputAction: TextInputAction.next,
                                  onChanged: (phone) {
                                    // Always sync phone data to state
                                    final phoneNumber = phone.number;
                                    final cubit =
                                        context.read<CurrentResidenceCubit>();

                                    cubit.onPhoneChanged(
                                      countryCode:
                                          phoneNumber.isNotEmpty
                                              ? phone.countryCode
                                              : '',
                                      phone: phoneNumber,
                                    );
                                  },
                                  onSubmitted: (phone) {
                                    // Move to email field
                                    emailFocusNode.requestFocus();
                                  },
                                  decoration: InputDecoration(
                                    hintText: AppLocalizations.of(context).currentResidencePhoneHint,
                                    hintStyle: AppTextStyleSU.regular16(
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
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                );
                              },
                            ),
                            24.verticalSpace,
                            // Text(
                            //   "Email address",
                            //   style: AppTextStyleSU.semiBold18(
                            //     AppColors.primaryText,
                            //   ),
                            // ),
                            // 12.verticalSpace,
                            MyAccountTextField(
                              hasError: state.showEmailError,
                              controller: emailController,
                              focusNode: emailFocusNode,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              labelWidget: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: AppLocalizations.of(context).currentResidenceLandlordEmail,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.textSecondary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: "",
                                      style: AppTextStyleSU.regular14(
                                        AppColors.lightText,
                                      ).copyWith(fontStyle: FontStyle.italic),
                                    ),
                                  ],
                                ),
                              ),
                              onChanged: (value) {
                                context
                                    .read<CurrentResidenceCubit>()
                                    .onEmailChanged(value);
                              },
                              onSubmitted: (value) {
                                // Hide keyboard when done
                                emailFocusNode.unfocus();

                                // If form is valid, trigger the save action
                                if (_isFormValid(state) && !state.isLoading) {
                                  _syncFormDataWithCubit(context);
                                  context
                                      .read<CurrentResidenceCubit>()
                                      .onNextButton4Pressed(context);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BlocBuilder<
                          CurrentResidenceCubit,
                          CurrentResidenceState
                        >(
                          builder: (context, state) {
                            return AppCommonButtonContainer(
                              height: 50.h,
                              onPressed: () async {
                                // Sync all form data with cubit state first
                                _syncFormDataWithCubit(context);

                                // Check and show errors for invalid fields like References page
                                final cubit =
                                    context.read<CurrentResidenceCubit>();
                                if (state.firstName == null ||
                                    state.firstName!.isEmpty) {
                                  // Show first name error
                                }
                                if (state.lastName == null ||
                                    state.lastName!.isEmpty) {
                                  // Show last name error
                                }
                                if (state.email != null &&
                                    state.email!.isNotEmpty &&
                                    state.showEmailError) {
                                  cubit.showEmailError();
                                }
                                if (state.phoneNumber != null &&
                                    state.phoneNumber!.isNotEmpty &&
                                    state.showPhoneError) {
                                  cubit.showPhoneError();
                                }

                                if (_isFormValid(state) && !state.isLoading) {
                                  // Call the cubit method which will handle API call and navigation
                                  cubit.onNextButton4Pressed(context);
                                } else if (!state.isLoading) {
                                  cubit.validateForm2();
                                }
                              },
                              backgroundColor:
                                  state.isLoading
                                      ? AppColors.newPrimaryColor
                                      : _isFormValid(state)
                                      ? AppColors.newPrimaryColor
                                      : AppColors.lightWhiteTextColor,
                              text: '',
                              borderRadius: BorderRadius.circular(16.r),
                              child:
                                  state.isLoading
                                      ? LoadingIndicator()
                                      : Text(
                                        AppLocalizations.of(context).currentResidenceSave,
                                        style: AppTextStyleSU.semiBold18(
                                          _isFormValid(state)
                                              ? AppColors.textWhiteColor
                                              : AppColors.buttonDisabledColor,
                                        ),
                                      ),
                            );
                          },
                        ),
                        16.verticalSpace,
                        // HalfStepIndicator(index: 3, totalSteps: 10),
                        24.verticalSpace,
                      ],
                    ),
                  ),
                ],
              ),
              if (_isKeyboardVisible)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: KeyboardToolbar(
                    inBottomNavigationBar: true,
                    focusNodes: [
                      firstNameFocusNode,
                      lastNameFocusNode,
                      phoneFocusNode,
                      emailFocusNode,
                    ],
                    onDone: _handleFormSubmit,
                    doneLabel:
                        AppLocalizations.of(context).currentResidenceSave,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
