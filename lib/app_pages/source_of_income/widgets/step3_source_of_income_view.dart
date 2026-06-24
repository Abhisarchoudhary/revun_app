part of '../source_of_income_view.dart';

class Step3SourceOfIncomeView extends StatefulWidget {
  final bool showStepIndicator;
  final VoidCallback? onPrevious;
  final VoidCallback? onComplete;
  final ValueChanged<List<FocusNode>>? onFocusNodesReady;

  /// Registers this step's submit handler with the parent so the keyboard
  /// toolbar's "Done" can trigger the same action as the bottom button.
  final ValueChanged<VoidCallback>? onSubmitReady;

  const Step3SourceOfIncomeView({
    super.key,
    this.showStepIndicator = true,
    this.onPrevious,
    this.onComplete,
    this.onFocusNodesReady,
    this.onSubmitReady,
  });

  @override
  State<Step3SourceOfIncomeView> createState() =>
      _Step3SourceOfIncomeViewState();
}

class _Step3SourceOfIncomeViewState extends State<Step3SourceOfIncomeView> {
  final TextEditingController employerController = TextEditingController();
  final TextEditingController managerNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  // Add FocusNodes for text fields
  final FocusNode employerFocusNode = FocusNode();
  final FocusNode managerNameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();

  // FocusNodes for other income types
  final FocusNode businessRegFocusNode = FocusNode();
  final FocusNode programRefFocusNode = FocusNode();
  final FocusNode studentIdFocusNode = FocusNode();

  // Controls the form ListView so a focused field can be scrolled above the
  // keyboard (the Scaffold uses resizeToAvoidBottomInset: false).
  final ScrollController _scrollController = ScrollController();

  // Add flag to track if submit was attempted
  bool hasAttemptedSubmit = false;

  /// On focus, wait for the keyboard to animate in, then lift the field above it.
  void _autoScrollOnFocus(FocusNode node) {
    if (!node.hasFocus) return;
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted || !node.hasFocus) return;
      scrollFocusedAboveKeyboard(node, _scrollController);
    });
  }

  // Tracks which income type's focus nodes are currently registered with the
  // parent's keyboard toolbar, so we only re-register when it actually changes.
  SourceOfIncomeType? _registeredType;

  /// The text-field focus nodes that are actually visible for [type], in tab
  /// order. The toolbar uses the LAST of these to decide when to show "Done"
  /// (and fire onDone) — so registering only the visible ones is what makes the
  /// toolbar's "Done" submit correctly instead of getting stuck on "Next".
  List<FocusNode> _visibleFocusNodes(SourceOfIncomeType? type) {
    switch (type) {
      case SourceOfIncomeType.employed:
        return [
          employerFocusNode,
          managerNameFocusNode,
          phoneFocusNode,
          emailFocusNode,
        ];
      case SourceOfIncomeType.selfEmployed:
        return [businessRegFocusNode];
      case SourceOfIncomeType.governmentAssistance:
        return [programRefFocusNode];
      case SourceOfIncomeType.studentNoIncome:
      case SourceOfIncomeType.studentSupported:
        return [studentIdFocusNode];
      default:
        return const [];
    }
  }

  void _registerVisibleFocusNodes(SourceOfIncomeType? type) {
    if (_registeredType == type) return;
    _registeredType = type;
    widget.onFocusNodesReady?.call(_visibleFocusNodes(type));
  }

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _registerVisibleFocusNodes(
        context.read<SourceOfIncomeCubit>().state.sourceOfIncomeType,
      );
    });
    // Auto-scroll a tapped field above the keyboard.
    for (final node in [
      employerFocusNode,
      managerNameFocusNode,
      phoneFocusNode,
      emailFocusNode,
      businessRegFocusNode,
      programRefFocusNode,
      studentIdFocusNode,
    ]) {
      node.addListener(() => _autoScrollOnFocus(node));
    }
    // Let the keyboard toolbar's "Done" run the same submit as the bottom button.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onSubmitReady?.call(_handleFormSubmit);
    });
    // Initialize controllers with existing values if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateControllersWithData();
    });
  }

  void _updateControllersWithData() {
    final state = context.read<SourceOfIncomeCubit>().state;
    if (state.employer != null) {
      employerController.text = state.employer!;
    }
    if (state.manager != null) {
      managerNameController.text = state.manager!;
    }
    if (state.email != null) {
      emailController.text = state.email!;
    }

    if (state.phoneNumber?.isNotEmpty == true) {
      phoneController.text = state.phoneNumber!;
      _applyPhoneFormatting();
      context.read<SourceOfIncomeCubit>().onPhoneChanged(
        phoneController.text,
        isButtonEnabled: true,
        showError:
            false
                ? AppLocalizations.of(context).sourceInvalidMobileNumber
                : null,
        countryCode: state.countryCode,
      );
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

  // Helper method to handle form submission
  void _handleFormSubmit() async {
    final state = context.read<SourceOfIncomeCubit>().state;

    // Prevent action if loading
    if (state.isLoading == true) return;

    FocusScope.of(context).unfocus();

    // Set flag that submit was attempted
    setState(() {
      hasAttemptedSubmit = true;
    });

    // Validate step 3 fields
    if (!context.read<SourceOfIncomeCubit>().validateStep3()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).sourcePleaseFillAllRequiredFields,
          ),
        ),
      );
      return;
    }

    // Save data to API
    final success = await context.read<SourceOfIncomeCubit>().updateIncomeData(
      context,
    );

    if (success) {
      // Clear form data for next income entry
      context.read<SourceOfIncomeCubit>().clearFormData();

      if (widget.onComplete != null) {
        await context.read<SourceOfIncomeCubit>().loadAllIncomeData();
        widget.onComplete!();
      } else if (widget.showStepIndicator) {
        // Show additional income dialog

        context.read<SourceOfIncomeCubit>().showAdditionalIncomeDialog(
          context,
          isGotoInvite: widget.showStepIndicator,
          navigate: 1,
        );
      } else {
        // Show additional income dialog
        context.read<SourceOfIncomeCubit>().showAdditionalIncomeDialog(
          context,
          navigate: 1,
          isGotoInvite: widget.showStepIndicator,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).sourceFailedToSaveDataTryAgain,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    employerController.dispose();
    managerNameController.dispose();
    emailController.dispose();
    phoneController.dispose();

    // Dispose FocusNodes
    employerFocusNode.dispose();
    managerNameFocusNode.dispose();
    phoneFocusNode.dispose();
    emailFocusNode.dispose();

    // Dispose other income type FocusNodes
    businessRegFocusNode.dispose();
    programRefFocusNode.dispose();
    studentIdFocusNode.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SourceOfIncomeCubit, SourceOfIncomeState>(
      listener: (context, state) {
        // Keep the keyboard toolbar wired to the fields actually shown for the
        // current income type, so its "Done" submits on the last visible field.
        _registerVisibleFocusNodes(state.sourceOfIncomeType);

        // Update controllers when state changes (for prefilled data)
        if (state.employer != null &&
            employerController.text != state.employer) {
          employerController.text = state.employer!;
        }
        if (state.manager != null &&
            managerNameController.text != state.manager) {
          managerNameController.text = state.manager!;
        }
        if (state.email != null && emailController.text != state.email) {
          emailController.text = state.email!;
        }
        if (state.phoneNumber != null &&
            phoneController.text != state.phoneNumber) {
          // Set phone number and apply formatting
          phoneController.text = state.phoneNumber!;
          _applyPhoneFormatting();
        }
      },
      child: BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
        buildWhen: (previous, current) {
          // Only rebuild when these specific properties change
          return previous.employer != current.employer ||
              previous.manager != current.manager ||
              previous.phoneNumber != current.phoneNumber ||
              previous.email != current.email ||
              previous.isLoading != current.isLoading ||
              previous.isEmailValid != current.isEmailValid ||
              previous.isPhoneButtonEnabled != current.isPhoneButtonEnabled ||
              previous.sourceOfIncomeType != current.sourceOfIncomeType ||
              hasAttemptedSubmit; // Also rebuild when submit is attempted
        },
        builder: (context, state) {
          var phoneBorder = OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color:
                  (state.phoneNumber != null &&
                              state.phoneNumber!.isNotEmpty &&
                              state.isPhoneButtonEnabled == false) ||
                          (hasAttemptedSubmit &&
                              (state.phoneNumber == null ||
                                  state.isPhoneButtonEnabled == false))
                      ? AppColors
                          .errorColor // Error state - red border
                      // : state.phoneNumber != null &&
                      //     state.phoneNumber!.isNotEmpty
                      // ? AppColors
                      //     .lightText // Filled state color
                      : AppColors.backButtonBorderColor, // Empty state color
              width: 1.5,
            ),
          );
          return Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  // resizeToAvoidBottomInset is false so the list isn't shrunk by
                  // the keyboard. Add the keyboard inset plus extra room so the
                  // auto-scroll can lift even the lowest field clear of the
                  // keyboard and the floating toolbar.
                  padding: EdgeInsets.only(
                    bottom: (MediaQuery.of(context).viewInsets.bottom - 60.h)
                        .clamp(0.0, double.infinity),
                  ),
                  children: [
                    24.verticalSpace,
                    Builder(
                      builder: (context) {
                        switch (state.sourceOfIncomeType) {
                          case SourceOfIncomeType.employed:
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Text(
                                //   "Employer",
                                //   style: AppTextStyleSU.semiBold18(
                                //     AppColors.primaryText,
                                //   ),
                                // ),
                                // 12.verticalSpace,
                                MyAccountTextField(
                                  hasError:
                                      hasAttemptedSubmit &&
                                      (state.employer == null ||
                                          state.employer!.isEmpty),
                                  controller: employerController,
                                  focusNode: employerFocusNode,
                                  labelTextSize: 14.sp,
                                  textInputAction: TextInputAction.next,
                                  onSubmitted: (_) {
                                    // Move focus to manager name field
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(managerNameFocusNode);
                                  },
                                  hintText:
                                      AppLocalizations.of(
                                        context,
                                      ).sourceEmployerCompanyName,
                                  hintStyle: AppTextStyleSU.regular18(
                                    AppColors.buttonDisabledColor,
                                  ),
                                  labelWidget: RichText(
                                    text: TextSpan(
                                      text:
                                          AppLocalizations.of(
                                            context,
                                          ).sourceEmployerWhoYouWorkFor,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.subTextColor2,
                                      ),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    context
                                        .read<SourceOfIncomeCubit>()
                                        .onEmployerChanged(value);
                                  },
                                ),
                                24.verticalSpace,
                                // Text(
                                //   "Manager's name",
                                //   style: AppTextStyleSU.semiBold18(
                                //     AppColors.primaryText,
                                //   ),
                                // ),
                                // 12.verticalSpace,
                                MyAccountTextField(
                                  hasError:
                                      hasAttemptedSubmit &&
                                      (state.manager == null ||
                                          state.manager!.isEmpty),
                                  controller: managerNameController,
                                  focusNode: managerNameFocusNode,
                                  labelText:
                                      AppLocalizations.of(
                                        context,
                                      ).sourceManagersName,
                                  labelTextSize: 16.sp,
                                  textInputAction: TextInputAction.next,
                                  onSubmitted: (_) {
                                    // Move focus to phone field
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(phoneFocusNode);
                                  },
                                  onChanged: (value) {
                                    context
                                        .read<SourceOfIncomeCubit>()
                                        .onNameChanged(value);
                                  },
                                ),
                                24.verticalSpace,
                                // Text(
                                //   "Manager's phone number",
                                //   style: AppTextStyleSU.semiBold18(
                                //     AppColors.primaryText,
                                //   ),
                                // ),
                                // 12.verticalSpace,
                                RichText(
                                  text: TextSpan(
                                    style: AppTextStyleSU.regular14(
                                      AppColors.lightText,
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                            AppLocalizations.of(
                                              context,
                                            ).sourceManagersPhoneNumber,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.subTextColor2,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '',
                                        style: AppTextStyleSU.regular14(
                                          AppColors.lightText,
                                        ).copyWith(fontStyle: FontStyle.italic),
                                      ),
                                    ],
                                  ),
                                ),
                                4.verticalSpace,
                                IntlPhoneField(
                                  controller: phoneController,
                                  focusNode: phoneFocusNode,
                                  inputFormatters: [phoneMaskFormatter],
                                  disableLengthCheck: true,
                                  showDropdownIcon: false,
                                  textInputAction: TextInputAction.next,
                                  onSubmitted: (_) {
                                    // Move focus to email field
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(emailFocusNode);
                                  },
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

                                  onChanged: (phone) {
                                    final rawNumber =
                                        phoneMaskFormatter
                                            .getUnmaskedText(); // removes mask
                                    final isValid = constants
                                        .isValidPhoneNumber(rawNumber);
                                    final isTenDigits = rawNumber.length == 10;

                                    context
                                        .read<SourceOfIncomeCubit>()
                                        .onPhoneChanged(
                                          rawNumber,
                                          isButtonEnabled:
                                              isTenDigits && isValid,
                                          showError:
                                              isTenDigits && !isValid
                                                  ? AppLocalizations.of(
                                                    context,
                                                  ).sourceInvalidMobileNumber
                                                  : null,
                                          countryCode: phone.countryCode,
                                        );
                                  },
                                  decoration: InputDecoration(
                                    hintText: '(XXX) XXX-XXXX',
                                    hintStyle: AppTextStyleSU.regular16(
                                      AppColors.buttonDisabledColor,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 16,
                                    ),
                                    errorBorder: phoneBorder,
                                    border: phoneBorder,
                                    enabledBorder: phoneBorder,
                                    focusedBorder: phoneBorder,
                                  ),
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ),
                                ),
                                24.verticalSpace,
                                // Text(
                                //   "Managers email ID",
                                //   style: AppTextStyleSU.semiBold18(
                                //     AppColors.primaryText,
                                //   ),
                                // ),
                                // 12.verticalSpace,
                                MyAccountTextField(
                                  hasError:
                                      (state.email != null &&
                                          state.email!.isNotEmpty &&
                                          state.isEmailValid == false) ||
                                      (hasAttemptedSubmit &&
                                          (state.email == null ||
                                              state.email!.isEmpty ||
                                              state.isEmailValid == false)),
                                  controller: emailController,
                                  focusNode: emailFocusNode,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) {
                                    // Submit form when done is pressed on last field
                                    _handleFormSubmit();
                                  },
                                  labelWidget: RichText(
                                    text: TextSpan(
                                      text:
                                          AppLocalizations.of(
                                            context,
                                          ).sourceManagersEmail,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.subTextColor2,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "",
                                          style: AppTextStyleSU.regular16(
                                            AppColors.lightText,
                                          ).copyWith(
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  onChanged: (value) {
                                    context
                                        .read<SourceOfIncomeCubit>()
                                        .onEmailChanged(value);
                                  },
                                ),
                              ],
                            );
                          case SourceOfIncomeType.selfEmployed:
                            return selfEmployedAdditionalWidget(state);
                          case SourceOfIncomeType.governmentAssistance:
                            return governmentAssistanceAdditionalWidget(state);
                          case SourceOfIncomeType.studentNoIncome:
                            return studentAdditionalWidget(state);
                          case SourceOfIncomeType.studentSupported:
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
              36.verticalSpace,

              AppCommonButtonContainer(
                onPressed: () async {
                  if (!context.read<SourceOfIncomeCubit>().validateStep3()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(
                            context,
                          ).sourcePleaseFillAllRequiredFields,
                        ),
                      ),
                    );
                    return;
                  }

                  // Save data to API
                  final success = await context
                      .read<SourceOfIncomeCubit>()
                      .updateIncomeData(context);
                  if (success) {
                    Navigator.pop(context);
                    Navigator.pop(context);

                    context.read<SourceOfIncomeCubit>().clearSelectedSource();
                    context.read<SourceOfIncomeCubit>().selectSourceOfIncome(
                      SourceOfIncomeType.governmentAssistance,
                    );
                    // Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                SourceOfIncomeView2(showStepIndicator: true),
                      ),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(16.r),
                text: AppLocalizations.of(context).sourceAdditionalIncome,
                height: 40.h,
                width: 188.w,
                borderWidth: 1.5,

                fontStyle: AppTextStyleSU.semiBold14(AppColors.newPrimaryColor),
                borderColor: AppColors.newPrimaryColor,
                textColor: AppColors.newPrimaryColor,
                backgroundColor: AppColors.textWhiteColor,
                prefixIcon: SvgPicture.asset(
                  ImagePath.additionalIcon,
                  height: 16.h,
                  width: 16.h,
                  color: AppColors.newPrimaryColor,
                ),
                // textColor: AppColors.primaryColor,
                // backgroundColor: AppColors.textWhiteColor,
                // prefixIcon: SvgPicture.asset(
                //   ImagePath.additionalIcon,
                //   height: 16.h,
                //   width: 16.w,
                // ),
              ),
              30.verticalSpace,

              // Navigation buttons
              AppCommonButtonContainer(
                backgroundColor:
                    context.read<SourceOfIncomeCubit>().validateStep3()
                        ? AppColors.newPrimaryColor
                        : AppColors.lightWhiteTextColor,
                onPressed: () {
                  if (context.read<SourceOfIncomeCubit>().validateStep3()) {
                    _handleFormSubmit();
                  }
                },
                text: '',
                borderRadius: BorderRadius.circular(16.r),
                child:
                    (state.isLoading == true)
                        ? LoadingIndicator()
                        : Text(
                          AppLocalizations.of(context).sourceSave,
                          style: AppTextStyleSU.semiBold18(
                            context.read<SourceOfIncomeCubit>().validateStep3()
                                ? AppColors.textWhiteColor
                                : AppColors.buttonDisabledColor,
                          ),
                        ),
              ),
              16.verticalSpace,
              // Visibility(
              //   visible: widget.showStepIndicator,
              //   child: HalfStepIndicator(index: 5, totalSteps: 10),
              // ),
              // Add Additional Income Button
              24.verticalSpace,
            ],
          );
        },
      ),
    );
  }

  Widget selfEmployedAdditionalWidget(SourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).sourceBusinessInformation,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).sourceAdditionalDetailsAboutBusiness,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(
            context,
          ).sourceBusinessRegistrationNumberIfApplicable,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          focusNode: businessRegFocusNode,
          labelText:
              AppLocalizations.of(context).sourceBusinessRegistrationNumber,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            // Submit form when done is pressed
            _handleFormSubmit();
          },
          onChanged: (value) {
            // Handle business registration number
          },
        ),
      ],
    );
  }

  Widget governmentAssistanceAdditionalWidget(SourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).sourceProgramDetails,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(
            context,
          ).sourceAdditionalInfoAboutAssistanceProgram,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).sourceProgramReferenceNumber,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          focusNode: programRefFocusNode,
          labelText:
              AppLocalizations.of(
                context,
              ).sourceEnterYourProgramReferenceNumber,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            // Submit form when done is pressed
            _handleFormSubmit();
          },
          onChanged: (value) {
            // Handle program reference number
          },
        ),
      ],
    );
  }

  Widget studentAdditionalWidget(SourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).sourceStudentInformation,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(
            context,
          ).sourceAdditionalDetailsAboutStudentStatus,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).sourceStudentIdNumber,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          focusNode: studentIdFocusNode,
          labelText:
              AppLocalizations.of(context).sourceEnterYourStudentIdNumber,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            // Submit form when done is pressed
            _handleFormSubmit();
          },
          onChanged: (value) {
            // Handle student ID number
          },
        ),
      ],
    );
  }

  bool isAdditionalFormDisabled(SourceOfIncomeState state) {
    switch (state.sourceOfIncomeType) {
      case SourceOfIncomeType.employed:
        return state.employer == null ||
            state.employer!.isEmpty ||
            state.manager == null ||
            state.manager!.isEmpty ||
            state.phoneNumber == null ||
            state.phoneNumber!.isEmpty ||
            state.email == null ||
            state.email!.isEmpty ||
            state.isEmailValid == false;

      case SourceOfIncomeType.selfEmployed:
        // Add validation for self-employed additional fields
        return false;

      case SourceOfIncomeType.governmentAssistance:
        // Add validation for government assistance additional fields
        return false;

      case SourceOfIncomeType.studentNoIncome:
      case SourceOfIncomeType.studentSupported:
        // Add validation for student additional fields
        return false;

      default:
        return true;
    }
  }
}
