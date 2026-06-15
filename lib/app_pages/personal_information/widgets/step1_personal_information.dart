part of '../personal_information_view.dart';

class Step1PersonalInformation extends StatefulWidget {
  final bool showStepIndicator;
  final VoidCallback? onPressed;
  const Step1PersonalInformation({
    super.key,
    this.showStepIndicator = true,
    this.onPressed,
  });

  @override
  State<Step1PersonalInformation> createState() =>
      _Step1PersonalInformationState();
}

class _Step1PersonalInformationState extends State<Step1PersonalInformation> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController middleNameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  // Add FocusNodes for all text fields
  final FocusNode firstNameFocusNode = FocusNode();
  final FocusNode middleNameFocusNode = FocusNode();
  final FocusNode surnameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        firstNameFocusNode.hasFocus ||
        middleNameFocusNode.hasFocus ||
        surnameFocusNode.hasFocus ||
        emailFocusNode.hasFocus ||
        phoneFocusNode.hasFocus;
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

    // Track keyboard visibility via focus nodes
    firstNameFocusNode.addListener(_updateKeyboardVisibility);
    middleNameFocusNode.addListener(_updateKeyboardVisibility);
    surnameFocusNode.addListener(_updateKeyboardVisibility);
    emailFocusNode.addListener(_updateKeyboardVisibility);
    phoneFocusNode.addListener(_updateKeyboardVisibility);

    // Apply formatter to any existing text in the phone controller
    _applyPhoneFormatting();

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

    surnameController.addListener(() {
      // Trigger a rebuild to update button state
      setState(() {});
    });

    middleNameController.addListener(() {
      // Trigger a rebuild to update button state
      setState(() {});
    });

    // Initial sync from whatever data the cubit already holds (e.g. when the
    // API auto-fill emitted before this widget was built). Subsequent emits are
    // handled by the BlocListener in build().
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncControllersFromState(context.read<PersonalInformationCubit>().state);
    });
  }

  /// Reliably mirror the cubit state into the text controllers. Skips a field
  /// while it is focused so we never disrupt the user mid-typing, and only
  /// writes when the value actually differs to avoid cursor jumps.
  void _syncControllersFromState(PersonalInformationState state) {
    if (state.firstName != null &&
        state.firstName != firstNameController.text &&
        !firstNameFocusNode.hasFocus) {
      firstNameController.text = state.firstName!;
    }
    if (state.middleName != null &&
        state.middleName != middleNameController.text &&
        !middleNameFocusNode.hasFocus) {
      middleNameController.text = state.middleName!;
    }
    if (state.surname != null &&
        state.surname != surnameController.text &&
        !surnameFocusNode.hasFocus) {
      surnameController.text = state.surname!;
    }
    if (state.email != null &&
        state.email != emailController.text &&
        !emailFocusNode.hasFocus) {
      emailController.text = state.email!;
    }
    if (state.phone != null &&
        state.phone!.isNotEmpty &&
        !phoneFocusNode.hasFocus) {
      final formatted = phoneMaskFormatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(text: state.phone!),
      );
      if (phoneController.text != formatted.text) {
        phoneController.value = formatted;
      }
    }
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
    final cubit = context.read<PersonalInformationCubit>();

    // Sync all text field values
    cubit.onFirstNameChanged(firstNameController.text);
    cubit.onMiddleNameChanged(middleNameController.text);
    cubit.onSurnameChanged(surnameController.text);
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

  bool _isFormValid(PersonalInformationState state) {
    // If loading, form is not valid (button should be disabled)
    if (state.isLoading) {
      return false;
    }

    // Check if all required fields are filled and valid
    bool firstNameValid = firstNameController.text.trim().isNotEmpty;
    bool surnameValid = surnameController.text.trim().isNotEmpty;
    bool emailValid =
        emailController.text.trim().isNotEmpty && !state.showEmailError;
    bool phoneValid =
        phoneController.text.trim().isNotEmpty && !state.showPhoneError;

    final isValid = firstNameValid && surnameValid && emailValid && phoneValid;

    return isValid;
  }

  // Helper method to handle form submission.
  //
  // [runNameVerification] controls whether changing the name kicks off the
  // SingleKey identity-verification flow. Submitting from this page only saves
  // and advances to step 2, so the SingleKey flow is never triggered here.
  void _handleFormSubmit({bool runNameVerification = false}) {
    // Sync all form data with cubit state first
    _syncFormDataWithCubit(context);

    final state = context.read<PersonalInformationCubit>().state;
    final cubit = context.read<PersonalInformationCubit>();

    // Check and show errors for invalid fields
    if (state.firstName == null || state.firstName!.isEmpty) {
      // Show first name error
    }
    if (state.surname == null || state.surname!.isEmpty) {
      // Show surname error
    }
    if (state.email != null &&
        state.email!.isNotEmpty &&
        state.showEmailError) {
      cubit.showEmailError();
    }
    if (state.phone != null &&
        state.phone!.isNotEmpty &&
        state.showPhoneError) {
      cubit.showPhoneError();
    }

    if (_isFormValid(state) && !state.isLoading) {
      // Call the cubit method which will handle API call and navigation
      cubit.onNextButton1Pressed(
        context,
        widget.showStepIndicator,
        runNameVerification: runNameVerification,
      );
    } else if (!state.isLoading) {
      cubit.checkFirstFormValidation();
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    firstNameController.dispose();
    middleNameController.dispose();
    surnameController.dispose();
    emailController.dispose();

    // Remove focus listeners and dispose all FocusNodes
    firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    middleNameFocusNode.removeListener(_updateKeyboardVisibility);
    surnameFocusNode.removeListener(_updateKeyboardVisibility);
    emailFocusNode.removeListener(_updateKeyboardVisibility);
    phoneFocusNode.removeListener(_updateKeyboardVisibility);
    firstNameFocusNode.dispose();
    middleNameFocusNode.dispose();
    surnameFocusNode.dispose();
    phoneFocusNode.dispose();
    emailFocusNode.dispose();
    super.dispose();
  }

  /// Check if a field has API value (should be disabled)
  bool _hasApiValue(String? apiValue) {
    return apiValue != null && apiValue.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PersonalInformationCubit, PersonalInformationState>(
      listener: (context, state) {
        // Keep the text controllers in sync with API auto-fill data so the
        // pre-population is reliable regardless of when the emit lands.
        _syncControllersFromState(state);
      },
      builder: (context, state) {
        // Get API data to check which fields should be disabled
        final accountDetailsCubit = context.read<AccountDetailsCubit>();
        final apiPersonalInfo = accountDetailsCubit.getPersonalInformation();

        // Determine which fields have API values (if API has value, disable the field)
        // final firstNameHasApi = _hasApiValue(apiPersonalInfo?.firstName);
        // final middleNameHasApi = _hasApiValue(apiPersonalInfo?.middleName);
        // final surnameHasApi = _hasApiValue(apiPersonalInfo?.surName);
        final emailHasApi = _hasApiValue(apiPersonalInfo?.email);
        final phoneHasApi = _hasApiValue(apiPersonalInfo?.mobileNumber);

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 14.0),
                children: [
                  24.verticalSpace,

                  MyAccountTextField(
                    controller: firstNameController,
                    focusNode: firstNameFocusNode,
                    labelText: AppLocalizations.of(
                      context,
                    ).personalInformationFirstNameLabel,

                    labelTextSize: 16.sp,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    // isEnabled: !firstNameHasApi,
                    onSubmitted: (_) {
                      // Move focus to middle name field
                      FocusScope.of(context).requestFocus(middleNameFocusNode);
                    },
                    hasError:
                        (state.firstNameError != null &&
                            state.firstNameError?.isError == true),
                    onChanged: (value) {
                      context
                          .read<PersonalInformationCubit>()
                          .onFirstNameChanged(value);
                    },
                  ),
                  16.verticalSpace,
                  MyAccountTextField(
                    hasError:
                        (state.middleNameError != null &&
                            state.middleNameError?.isError == true),
                    controller: middleNameController,
                    focusNode: middleNameFocusNode,
                    textCapitalization: TextCapitalization.words,
                    labelText: AppLocalizations.of(
                      context,
                    ).personalInformationMiddleNameLabel,
                    labelTextSize: 16.sp,
                    textInputAction: TextInputAction.next,
                    // isEnabled: !middleNameHasApi,
                    onSubmitted: (_) {
                      // Move focus to surname field
                      FocusScope.of(context).requestFocus(surnameFocusNode);
                    },
                    onChanged: (value) {
                      context
                          .read<PersonalInformationCubit>()
                          .onMiddleNameChanged(value);
                    },
                  ),
                  16.verticalSpace,
                  MyAccountTextField(
                    hasError:
                        (state.surnameError != null &&
                            state.surnameError?.isError == true),
                    controller: surnameController,
                    focusNode: surnameFocusNode,
                    labelText: AppLocalizations.of(
                      context,
                    ).personalInformationLastNameLabel,
                    textCapitalization: TextCapitalization.words,
                    labelTextSize: 16.sp,
                    textInputAction: TextInputAction.next,
                    // isEnabled: !surnameHasApi,
                    onSubmitted: (_) {
                      // Move focus to email field
                      FocusScope.of(context).requestFocus(emailFocusNode);
                    },
                    onChanged: (value) {
                      context.read<PersonalInformationCubit>().onSurnameChanged(
                        value,
                      );
                    },
                  ),
                  8.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).personalInformationNameMatchIdHint,
                    style: AppTextStyleSU.regular15(
                      AppColors.subTextColor2,
                    ).copyWith(height: 14 / 14, letterSpacing: 0.0),
                  ),
                  24.verticalSpace,

                  MyAccountTextField(
                    hasError: state.showEmailError,
                    keyboardType: TextInputType.emailAddress,
                    controller: emailController,
                    focusNode: emailFocusNode,
                    textInputAction: TextInputAction.next,
                    isEnabled: !emailHasApi,
                    onSubmitted: (_) {
                      // Move focus to phone field
                      FocusScope.of(context).requestFocus(phoneFocusNode);
                    },
                    labelWidget: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: AppLocalizations.of(
                              context,
                            ).personalInformationEmailLabel,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    onChanged: (value) {
                      context.read<PersonalInformationCubit>().onEmailChanged(
                        value,
                      );
                    },
                  ),
                  24.verticalSpace,

                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).personalInformationMobileNumberLabel,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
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
                  4.verticalSpace,
                  Builder(
                    builder: (context) {
                      var border = OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color:
                              state.showPhoneError
                                  ? AppColors
                                      .errorColor // ✅ Error state - red border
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
                        enabled: !phoneHasApi,
                        flagsButtonPadding: EdgeInsets.only(left: 8.w),
                        dropdownTextStyle: AppTextStyleSU.regular18(
                          phoneHasApi
                              ? AppColors.lightText
                              : AppColors.primaryText,
                        ),
                        dropdownDecoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        initialCountryCode: 'CA',
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          // When phone field is submitted (last field), save and
                          // advance to step 2 without the SingleKey flow.
                          _handleFormSubmit(runNameVerification: false);
                        },
                        onTap:
                            phoneHasApi
                                ? null
                                : () {
                                  // Ensure focus is maintained when tapping
                                  Future.microtask(() {
                                    if (!phoneFocusNode.hasFocus) {
                                      phoneFocusNode.requestFocus();
                                    }
                                  });
                                },
                        onChanged:
                            phoneHasApi
                                ? null
                                : (phone) {
                                  // Always sync phone data to state
                                  final phoneNumber = phone.number;
                                  final cubit =
                                      context.read<PersonalInformationCubit>();

                                  cubit.onPhoneChanged(
                                    countryCode:
                                        phoneNumber.isNotEmpty
                                            ? phone.countryCode
                                            : '',
                                    phone: phoneNumber,
                                  );
                                },
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(
                            context,
                          ).personalInformationPhoneNumberHint,
                          hintStyle: AppTextStyleSU.regular14(
                            AppColors.lightText,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          filled: phoneHasApi,
                          fillColor:
                              phoneHasApi ? AppColors.fieldBorderColor : null,
                          errorBorder: border,
                          border: border,
                          enabledBorder: border,
                          disabledBorder: border,
                          focusedBorder: border,
                        ),
                        style: AppTextStyleSU.regular18(
                          phoneHasApi
                              ? AppColors.lightText
                              : AppColors.primaryText,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            if (_isKeyboardVisible)
              KeyboardToolbar(
                focusNodes: [
                  firstNameFocusNode,
                  middleNameFocusNode,
                  surnameFocusNode,
                  emailFocusNode,
                  phoneFocusNode,
                ],
                onDone: () => _handleFormSubmit(runNameVerification: false),
                doneLabel:
                    AppLocalizations.of(context).personalInformationNextButton,
              )
            else ...[
              16.verticalSpace,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: RichText(
                  text: TextSpan(
                    text: AppLocalizations.of(
                      context,
                    ).personalInformationSecurityUpdateNotice,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor,
                    ).copyWith(height: 1.4, letterSpacing: -0.48),

                    children: [
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).personalInformationAccountSettingsLink,
                        style: AppTextStyleSU.regular16(
                          AppColors.newPrimaryColor,
                          textHeight: 1.2,
                        ).copyWith(
                          decoration: TextDecoration.underline,
                          decorationStyle: TextDecorationStyle.solid,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              32.verticalSpace,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: AppCommonButtonContainer(
                  height: 50.h,
                  onPressed:
                      widget.onPressed ??
                      () async {
                        _handleFormSubmit();
                      },
                  backgroundColor:
                      context.read<PersonalInformationCubit>().isFirstFormValid
                          ? AppColors.newPrimaryColor
                          : AppColors.lightWhiteTextColor,
                  text: '',
                  borderRadius: BorderRadius.circular(16.r),
                  child:
                      state.isLoading
                          ? LoadingIndicator()
                          : Text(
                            AppLocalizations.of(context).personalInformationNextButton,
                            style: AppTextStyleSU.semiBold18(
                              context
                                      .read<PersonalInformationCubit>()
                                      .isFirstFormValid
                                  ? AppColors.textWhiteColor
                                  : AppColors.buttonDisabledColor,
                            ),
                          ),
                ),
              ),
              16.verticalSpace,
              // Visibility(
              //   visible: widget.showStepIndicator,
              //   child: HalfStepIndicator(index: 1, totalSteps: 10),
              // ),
              24.verticalSpace,
            ],
          ],
        );
      },
    );
  }
}
