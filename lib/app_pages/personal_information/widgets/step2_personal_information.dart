part of '../personal_information_view.dart';

class Step2PersonalInformation extends StatefulWidget {
  final bool showStepIndicator;
  const Step2PersonalInformation({super.key, this.showStepIndicator = true});

  @override
  State<Step2PersonalInformation> createState() =>
      _Step2PersonalInformationState();
}

class _Step2PersonalInformationState extends State<Step2PersonalInformation> {
  final TextEditingController governmentIDNameController =
      TextEditingController();
  final TextEditingController governmentIDController = TextEditingController();
  final TextEditingController socialInsuranceNumberController =
      TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();

  // Add FocusNodes for text fields
  final FocusNode governmentIDFocusNode = FocusNode();
  final FocusNode socialInsuranceNumberFocusNode = FocusNode();

  final governmentIDFormatter = MaskTextInputFormatter(
    mask: '##### #### ####',
    filter: {"#": RegExp(r'[0-9a-zA-Z]')},
  );
  final socialInsuranceNumberFormatter = MaskTextInputFormatter(
    mask: '### ### ###',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    // Apply formatter to any existing text in the government ID controller
    _applyGovernmentIDFormatting();
    // Apply formatter to any existing text in the social insurance number controller
    _applySocialInsuranceNumberFormatting();

    // Check for auto-fill data after a delay
    Future.delayed(Duration(milliseconds: 500), () {
      final cubit = context.read<PersonalInformationCubit>();
      final state = cubit.state;

      print('=== STEP 2 AUTO-FILL DEBUG ===');
      print('State selectedCreditScore: ${state.selectedCreditScore}');
      print('State governmentIdName: ${state.governmentIdName}');

      // Check if we have API data
      final accountDetailsCubit = context.read<AccountDetailsCubit>();
      final personalInfo = accountDetailsCubit.getPersonalInformation();
      print('API personalInfo: $personalInfo');
      if (personalInfo != null) {
        print('API creditScore: ${personalInfo.creditScore}');
        print('API governmentIdName: ${personalInfo.governmentIdName}');
      }

      // Auto-fill text fields
      if (state.governmentId != null &&
          state.governmentId!.isNotEmpty &&
          governmentIDController.text.isEmpty) {
        governmentIDController.text = state.governmentId!;
        _applyGovernmentIDFormatting();
        setState(() {});
      }

      if (state.socialInsuranceNumber != null &&
          state.socialInsuranceNumber!.isNotEmpty &&
          socialInsuranceNumberController.text.isEmpty) {
        socialInsuranceNumberController.text = state.socialInsuranceNumber!;
        _applySocialInsuranceNumberFormatting();
        setState(() {});
      }

      // Auto-fill dropdown fields by calling the cubit's auto-fill method
      if (personalInfo != null) {
        cubit.autoFillPersonalInformation(personalInfo);
      }
    });
  }

  void _applyGovernmentIDFormatting() {
    if (governmentIDController.text.isNotEmpty) {
      final formattedValue = governmentIDFormatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(text: governmentIDController.text),
      );
      governmentIDController.value = formattedValue;
    }
  }

  void _applySocialInsuranceNumberFormatting() {
    if (socialInsuranceNumberController.text.isNotEmpty) {
      final formattedValue = socialInsuranceNumberFormatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(text: socialInsuranceNumberController.text),
      );
      socialInsuranceNumberController.value = formattedValue;
    }
  }

  // Helper method to handle form submission
  void _handleFormSubmit() {
    final state = context.read<PersonalInformationCubit>().state;

    // Check if required fields are filled: gender, marital status, and date of birth
    final bool isFormValid =
        state.selectedGender != null &&
        state.selectedGender!.isNotEmpty &&
        state.selectedMaritalStatus != null &&
        state.selectedMaritalStatus!.isNotEmpty &&
        state.dateOfBirth != null;

    if (isFormValid && !state.isLoading) {
      // prevent double clicks during loading
      if (widget.showStepIndicator) {
        context.read<PersonalInformationCubit>().onNextButton2Pressed(context);
      } else {
        NavigationService.navigateTo(
          AppRoutes.sourceOfIncomeView,
          arguments: false,
        );
      }
    } else if (!state.isLoading) {
      // Show validation errors for missing fields
      final cubit = context.read<PersonalInformationCubit>();
      if (state.selectedGender == null || state.selectedGender!.isEmpty) {
        cubit.selectGender(null); // This will trigger validation
      }
      if (state.selectedMaritalStatus == null ||
          state.selectedMaritalStatus!.isEmpty) {
        cubit.selectMaritalStatus(null); // This will trigger validation
      }
      if (state.dateOfBirth == null) {
        // You might want to add a method to show date of birth error
        // For now, we'll just call the validation check
        cubit.checkSecondFormValidation();
      }
    }
  }

  @override
  void dispose() {
    governmentIDNameController.dispose();
    governmentIDController.dispose();
    socialInsuranceNumberController.dispose();
    dateOfBirthController.dispose();
    // Dispose FocusNodes
    governmentIDFocusNode.dispose();
    socialInsuranceNumberFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PersonalInformationCubit, PersonalInformationState>(
      listener: (context, state) {
        // Update controllers when state changes from auto-fill
        if (state.governmentIdName != null &&
            state.governmentIdName != governmentIDNameController.text) {
          governmentIDNameController.text = state.governmentIdName!;
        }
        if (state.governmentId != null &&
            state.governmentId != governmentIDController.text) {
          governmentIDController.text = state.governmentId!;
          _applyGovernmentIDFormatting();
        }
        if (state.socialInsuranceNumber != null &&
            state.socialInsuranceNumber !=
                socialInsuranceNumberController.text) {
          socialInsuranceNumberController.text = state.socialInsuranceNumber!;
          _applySocialInsuranceNumberFormatting();
        }
      },
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  20.verticalSpace,
                  Text(
                    AppLocalizations.of(context).personalInformationGenderLabel,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                  ),
                  8.verticalSpace,
                  Builder(
                    builder: (context) {
                      var border = OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(
                          color:
                              state.genderError != null &&
                                      state.genderError!.isError == true
                                  ? AppColors.errorColor
                                  : AppColors.backButtonBorderColor,
                          width: 1.5,
                        ),
                      );
                      return DropdownButtonFormField2<String>(
                        isExpanded: true,
                        style: AppTextStyleSU.regular16(AppColors.primaryText),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          errorBorder: border,
                          focusedErrorBorder: border,
                        ),
                        hint: Text(
                          AppLocalizations.of(
                            context,
                          ).personalInformationSelectHint,
                          style: AppTextStyleSU.regular18(AppColors.lightText),
                        ),
                        value: state.selectedGender,

                        items:
                            (context
                                        .read<PersonalInformationCubit>()
                                        .state
                                        .genderList ??
                                    [])
                                .toSet() // Remove duplicates
                                .toList()
                                .map(
                                  (item) => DropdownMenuItem<String>(
                                    value: item,
                                    child: Text(
                                      item,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                        validator: (value) {
                          if (value == null) {
                            return AppLocalizations.of(
                              context,
                            ).personalInformationGenderValidator;
                          }
                          return null;
                        },
                        onChanged: (value) {
                          context.read<PersonalInformationCubit>().selectGender(
                            value,
                          );
                        },
                        buttonStyleData: const ButtonStyleData(
                          padding: EdgeInsets.only(right: 8),
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.primaryColor,
                          ),
                          iconSize: 24,
                        ),
                        selectedItemBuilder: (context) {
                          final items =
                              (context
                                          .read<PersonalInformationCubit>()
                                          .state
                                          .genderList ??
                                      [])
                                  .toSet()
                                  .toList();
                          return items
                              .map(
                                (item) => Text(
                                  item,
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                ),
                              )
                              .toList();
                        },
                        dropdownStyleData: DropdownStyleData(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                        ),
                      );
                    },
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).personalInformationMaritalStatusLabel,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                  ),
                  8.verticalSpace,
                  Builder(
                    builder: (context) {
                      var border = OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(
                          color:
                              state.maritalStatusError != null &&
                                      state.maritalStatusError!.isError == true
                                  ? AppColors.errorColor
                                  : AppColors.backButtonBorderColor,
                          width: 1.5,
                        ),
                      );

                      return DropdownButtonFormField2<String>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          errorBorder: border,
                          focusedErrorBorder: border,
                        ),
                        hint: Text(
                          AppLocalizations.of(
                            context,
                          ).personalInformationSelectHint,
                          style: AppTextStyleSU.regular16(AppColors.lightText),
                        ),
                        value: state.selectedMaritalStatus,
                        items:
                            (context
                                        .read<PersonalInformationCubit>()
                                        .state
                                        .maritalStatusList ??
                                    [])
                                .toSet() // Remove duplicates
                                .toList()
                                .map(
                                  (item) => DropdownMenuItem<String>(
                                    value: item,
                                    child: Text(
                                      item,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                        validator: (value) {
                          if (value == null) {
                            return AppLocalizations.of(
                              context,
                            ).personalInformationGenderValidator;
                          }
                          return null;
                        },
                        selectedItemBuilder: (context) {
                          final items =
                              (context
                                          .read<PersonalInformationCubit>()
                                          .state
                                          .maritalStatusList ??
                                      [])
                                  .toSet()
                                  .toList();
                          return items
                              .map(
                                (item) => Text(
                                  item,
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                ),
                              )
                              .toList();
                        },
                        onChanged: (value) {
                          context
                              .read<PersonalInformationCubit>()
                              .selectMaritalStatus(value);
                        },
                        buttonStyleData: const ButtonStyleData(
                          padding: EdgeInsets.only(right: 8),
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.primaryColor,
                          ),
                          iconSize: 24,
                        ),
                        dropdownStyleData: DropdownStyleData(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                        ),
                      );
                    },
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).personalInformationDateOfBirthLabel,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                  ),
                  8.verticalSpace,
                  _buildDateOfBirthField(state),

                  // Row(
                  //   children: [
                  //     Expanded(
                  //       child: Column(
                  //         mainAxisSize: MainAxisSize.min,
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           // Text(
                  //           //   "Gender",
                  //           //   style: AppTextStyleSU.semiBold18(
                  //           //     AppColors.primaryText,
                  //           //   ),
                  //           // ),
                  //           // 12.verticalSpace,
                  //           // Text(
                  //           //   "Select your gender",
                  //           //   style: AppTextStyleSU.regular14(
                  //           //     AppColors.lightText,
                  //           //   ),
                  //           // ),
                  //           // 4.verticalSpace,
                  //           // Builder(
                  //           //   builder: (context) {
                  //           //     var border = OutlineInputBorder(
                  //           //       borderRadius: BorderRadius.circular(8.r),
                  //           //       borderSide: BorderSide(
                  //           //         color:
                  //           //             state.genderError != null &&
                  //           //                     state.genderError!.isError ==
                  //           //                         true
                  //           //                 ? AppColors.errorColor
                  //           //                 : state.selectedGender != null
                  //           //                 ? AppColors.lightText
                  //           //                 : AppColors.backButtonBorderColor,
                  //           //         width: 1.5,
                  //           //       ),
                  //           //     );
                  //           //     return DropdownButtonFormField2<String>(
                  //           //       isExpanded: true,
                  //           //       style: AppTextStyleSU.regular16(
                  //           //         AppColors.primaryText,
                  //           //       ),
                  //           //       decoration: InputDecoration(
                  //           //         contentPadding: const EdgeInsets.symmetric(
                  //           //           vertical: 16,
                  //           //         ),
                  //           //         border: border,
                  //           //         enabledBorder: border,
                  //           //         focusedBorder: border,
                  //           //         errorBorder: border,
                  //           //         focusedErrorBorder: border,
                  //           //       ),
                  //           //       hint: Text(
                  //           //         'Select',
                  //           //         style: AppTextStyleSU.regular16(
                  //           //           AppColors.lightText,
                  //           //         ),
                  //           //       ),
                  //           //       value: state.selectedGender,

                  //           //       items:
                  //           //           (context
                  //           //                       .read<
                  //           //                         PersonalInformationCubit
                  //           //                       >()
                  //           //                       .state
                  //           //                       .genderList ??
                  //           //                   [])
                  //           //               .toSet() // Remove duplicates
                  //           //               .toList()
                  //           //               .map(
                  //           //                 (item) => DropdownMenuItem<String>(
                  //           //                   value: item,
                  //           //                   child: Text(
                  //           //                     item,
                  //           //                     maxLines: 1,
                  //           //                     overflow: TextOverflow.ellipsis,
                  //           //                     style: AppTextStyleSU.regular14(
                  //           //                       AppColors.primaryText,
                  //           //                     ),
                  //           //                   ),
                  //           //                 ),
                  //           //               )
                  //           //               .toList(),
                  //           //       validator: (value) {
                  //           //         if (value == null) {
                  //           //           return 'Please select gender.';
                  //           //         }
                  //           //         return null;
                  //           //       },
                  //           //       onChanged: (value) {
                  //           //         context
                  //           //             .read<PersonalInformationCubit>()
                  //           //             .selectGender(value);
                  //           //       },
                  //           //       buttonStyleData: const ButtonStyleData(
                  //           //         padding: EdgeInsets.only(right: 8),
                  //           //       ),
                  //           //       iconStyleData: const IconStyleData(
                  //           //         icon: Icon(
                  //           //           Icons.keyboard_arrow_down,
                  //           //           color: AppColors.primaryColor,
                  //           //         ),
                  //           //         iconSize: 24,
                  //           //       ),
                  //           //       dropdownStyleData: DropdownStyleData(
                  //           //         decoration: BoxDecoration(
                  //           //           borderRadius: BorderRadius.circular(15),
                  //           //         ),
                  //           //       ),
                  //           //       menuItemStyleData: const MenuItemStyleData(
                  //           //         padding: EdgeInsets.symmetric(
                  //           //           horizontal: 16,
                  //           //         ),
                  //           //       ),
                  //           //     );
                  //           //   },
                  //           // ),
                  //         ],
                  //       ),
                  //     ),
                  //     16.horizontalSpace,
                  //     Expanded(
                  //       child: Column(
                  //         mainAxisSize: MainAxisSize.min,
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           Text(
                  //             "Marital status",
                  //             style: AppTextStyleSU.semiBold18(
                  //               AppColors.primaryText,
                  //             ),
                  //           ),
                  //           12.verticalSpace,
                  //           Text(
                  //             "Select marital status",
                  //             style: AppTextStyleSU.regular14(
                  //               AppColors.lightText,
                  //             ),
                  //           ),
                  //           4.verticalSpace,
                  //           Builder(
                  //             builder: (context) {
                  //               var border = OutlineInputBorder(
                  //                 borderRadius: BorderRadius.circular(8.r),
                  //                 borderSide: BorderSide(
                  //                   color:
                  //                       state.maritalStatusError != null &&
                  //                               state
                  //                                       .maritalStatusError!
                  //                                       .isError ==
                  //                                   true
                  //                           ? AppColors.errorColor
                  //                           : state.selectedMaritalStatus !=
                  //                               null
                  //                           ? AppColors.lightText
                  //                           : AppColors.backButtonBorderColor,
                  //                   width: 1.5,
                  //                 ),
                  //               );

                  //               return DropdownButtonFormField2<String>(
                  //                 isExpanded: true,
                  //                 decoration: InputDecoration(
                  //                   contentPadding: const EdgeInsets.symmetric(
                  //                     vertical: 16,
                  //                   ),
                  //                   border: border,
                  //                   enabledBorder: border,
                  //                   focusedBorder: border,
                  //                   errorBorder: border,
                  //                   focusedErrorBorder: border,
                  //                 ),
                  //                 hint: Text(
                  //                   'Select',
                  //                   style: AppTextStyleSU.regular16(
                  //                     AppColors.lightText,
                  //                   ),
                  //                 ),
                  //                 value: state.selectedMaritalStatus,
                  //                 items:
                  //                     (context
                  //                                 .read<
                  //                                   PersonalInformationCubit
                  //                                 >()
                  //                                 .state
                  //                                 .maritalStatusList ??
                  //                             [])
                  //                         .toSet() // Remove duplicates
                  //                         .toList()
                  //                         .map(
                  //                           (item) => DropdownMenuItem<String>(
                  //                             value: item,
                  //                             child: Text(
                  //                               item,
                  //                               style: AppTextStyleSU.regular14(
                  //                                 AppColors.primaryText,
                  //                               ),
                  //                             ),
                  //                           ),
                  //                         )
                  //                         .toList(),
                  //                 validator: (value) {
                  //                   if (value == null) {
                  //                     return 'Please select gender.';
                  //                   }
                  //                   return null;
                  //                 },
                  //                 onChanged: (value) {
                  //                   context
                  //                       .read<PersonalInformationCubit>()
                  //                       .selectMaritalStatus(value);
                  //                 },
                  //                 buttonStyleData: const ButtonStyleData(
                  //                   padding: EdgeInsets.only(right: 8),
                  //                 ),
                  //                 iconStyleData: const IconStyleData(
                  //                   icon: Icon(
                  //                     Icons.keyboard_arrow_down,
                  //                     color: AppColors.primaryColor,
                  //                   ),
                  //                   iconSize: 24,
                  //                 ),
                  //                 dropdownStyleData: DropdownStyleData(
                  //                   decoration: BoxDecoration(
                  //                     borderRadius: BorderRadius.circular(15),
                  //                   ),
                  //                 ),
                  //                 menuItemStyleData: const MenuItemStyleData(
                  //                   padding: EdgeInsets.symmetric(
                  //                     horizontal: 16,
                  //                   ),
                  //                 ),
                  //               );
                  //             },
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  // 24.verticalSpace,
                  // Text(
                  //   "Credit score",
                  //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  // ),
                  // 12.verticalSpace,
                  // Text(
                  //   "Select your current credit score",
                  //   style: AppTextStyleSU.regular14(AppColors.lightText),
                  // ),
                  // 4.verticalSpace,
                  // Builder(
                  //   builder: (context) {
                  //     var border = OutlineInputBorder(
                  //       borderRadius: BorderRadius.circular(8.r),
                  //       borderSide: BorderSide(
                  //         color:
                  //             state.creditScoreError != null &&
                  //                     state.creditScoreError!.isError == true
                  //                 ? AppColors.errorColor
                  //                 : state.selectedCreditScore != null
                  //                 ? AppColors.lightText
                  //                 : AppColors.backButtonBorderColor,
                  //         width: 1.5,
                  //       ),
                  //     );
                  //     return DropdownButtonFormField2<String>(
                  //       isExpanded: true,
                  //       decoration: InputDecoration(
                  //         contentPadding: const EdgeInsets.symmetric(
                  //           vertical: 16,
                  //         ),
                  //         border: border,
                  //         enabledBorder: border,
                  //         focusedBorder: border,
                  //         errorBorder: border,
                  //         focusedErrorBorder: border,
                  //       ),
                  //       hint: Text(
                  //         'Select',
                  //         style: AppTextStyleSU.regular16(AppColors.lightText),
                  //       ),
                  //       value: state.selectedCreditScore,
                  //       items:
                  //           (context
                  //                       .read<PersonalInformationCubit>()
                  //                       .state
                  //                       .creditScoreList ??
                  //                   [])
                  //               .toSet() // Remove duplicates
                  //               .toList()
                  //               .map(
                  //                 (item) => DropdownMenuItem<String>(
                  //                   value: item,
                  //                   child: Text(
                  //                     item,
                  //                     style: AppTextStyleSU.regular16(
                  //                       AppColors.primaryText,
                  //                     ),
                  //                   ),
                  //                 ),
                  //               )
                  //               .toList(),
                  //       validator: (value) {
                  //         if (value == null) {
                  //           return 'Please select credit score.';
                  //         }
                  //         return null;
                  //       },
                  //       onChanged: (value) {
                  //         context
                  //             .read<PersonalInformationCubit>()
                  //             .selectCreditScore(value);
                  //       },
                  //       buttonStyleData: const ButtonStyleData(
                  //         padding: EdgeInsets.only(right: 8),
                  //       ),
                  //       iconStyleData: const IconStyleData(
                  //         icon: Icon(
                  //           Icons.keyboard_arrow_down,
                  //           color: AppColors.primaryColor,
                  //         ),
                  //         iconSize: 24,
                  //       ),
                  //       dropdownStyleData: DropdownStyleData(
                  //         decoration: BoxDecoration(
                  //           borderRadius: BorderRadius.circular(15),
                  //         ),
                  //       ),
                  //       menuItemStyleData: const MenuItemStyleData(
                  //         padding: EdgeInsets.symmetric(horizontal: 16),
                  //       ),
                  //     );
                  //   },
                  // ),

                  // 24.verticalSpace,
                  // Text(
                  //   "Government ID name",
                  //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  // ),
                  // 12.verticalSpace,
                  // Text(
                  //   "Select your official government ID type",
                  //   style: AppTextStyleSU.regular14(AppColors.lightText),
                  // ),
                  // 4.verticalSpace,
                  // Builder(
                  //   builder: (context) {
                  //     var border = OutlineInputBorder(
                  //       borderRadius: BorderRadius.circular(8.r),
                  //       borderSide: BorderSide(
                  //         color:
                  //             state.governmentIdName != null &&
                  //                     state.governmentIdNameError?.isError ==
                  //                         true
                  //                 ? AppColors.errorColor
                  //                 : state.governmentIdName != null
                  //                 ? AppColors.lightText
                  //                 : AppColors.backButtonBorderColor,
                  //         width: 1.5,
                  //       ),
                  //     );
                  //     return DropdownButtonFormField2<String>(
                  //       isExpanded: true,
                  //       decoration: InputDecoration(
                  //         contentPadding: const EdgeInsets.symmetric(
                  //           vertical: 16,
                  //         ),
                  //         border: border,
                  //         enabledBorder: border,
                  //         focusedBorder: border,
                  //         errorBorder: border,
                  //         focusedErrorBorder: border,
                  //       ),
                  //       hint: Text(
                  //         'Select',
                  //         style: AppTextStyleSU.regular16(AppColors.lightText),
                  //       ),
                  //       selectedItemBuilder: (context) {
                  //         return (context
                  //                     .read<PersonalInformationCubit>()
                  //                     .state
                  //                     .governmentIdList ??
                  //                 [])
                  //             .map((item) {
                  //               return Text(
                  //                 item,
                  //                 maxLines:
                  //                     1, // force selected value to single line
                  //                 overflow: TextOverflow.ellipsis,
                  //                 style: AppTextStyleSU.regular16(
                  //                   AppColors.primaryText,
                  //                 ),
                  //               );
                  //             })
                  //             .toList();
                  //       },
                  //       value:
                  //           state.governmentIdName != null &&
                  //                   (context
                  //                               .read<
                  //                                 PersonalInformationCubit
                  //                               >()
                  //                               .state
                  //                               .governmentIdList ??
                  //                           [])
                  //                       .contains(state.governmentIdName)
                  //               ? state.governmentIdName
                  //               : null,
                  //       items:
                  //           (context
                  //                       .read<PersonalInformationCubit>()
                  //                       .state
                  //                       .governmentIdList ??
                  //                   [])
                  //               .toSet() // Remove duplicates
                  //               .toList()
                  //               .map(
                  //                 (item) => DropdownMenuItem<String>(
                  //                   value: item,
                  //                   child: Text(
                  //                     item,

                  //                     style: AppTextStyleSU.regular16(
                  //                       AppColors.primaryText,
                  //                       textHeight: 18 / 16,
                  //                     ),
                  //                   ),
                  //                 ),
                  //               )
                  //               .toList(),
                  //       validator: (value) {
                  //         if (value == null) {
                  //           return 'Please select gender.';
                  //         }
                  //         return null;
                  //       },
                  //       onChanged: (value) {
                  //         context
                  //             .read<PersonalInformationCubit>()
                  //             .onGovernmentIdNameChanged(value);
                  //         // After selecting government ID type, move focus to government ID number field
                  //         FocusScope.of(
                  //           context,
                  //         ).requestFocus(governmentIDFocusNode);
                  //       },
                  //       buttonStyleData: const ButtonStyleData(
                  //         padding: EdgeInsets.only(right: 8),
                  //       ),
                  //       iconStyleData: const IconStyleData(
                  //         icon: Icon(
                  //           Icons.keyboard_arrow_down,
                  //           color: AppColors.primaryColor,
                  //         ),
                  //         iconSize: 24,
                  //       ),
                  //       dropdownStyleData: DropdownStyleData(
                  //         decoration: BoxDecoration(
                  //           borderRadius: BorderRadius.circular(15),
                  //         ),
                  //       ),
                  //       menuItemStyleData: const MenuItemStyleData(
                  //         padding: EdgeInsets.symmetric(horizontal: 16),
                  //       ),
                  //     );
                  //   },
                  // ),
                  // 24.verticalSpace,
                  // Text(
                  //   "Government ID number",
                  //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  // ),
                  // 12.verticalSpace,
                  // MyAccountTextField(
                  //   hasError:
                  //       state.governmentIdError != null &&
                  //       state.governmentIdError!.isError == true,
                  //   controller: governmentIDController,
                  //   focusNode: governmentIDFocusNode,
                  //   labelText:
                  //       "Enter your official government-issued ID number",
                  //   labelTextSize: 14.sp,
                  //   inputFormatters: [governmentIDFormatter],
                  //   textInputAction: TextInputAction.next,
                  //   onSubmitted: (_) {
                  //     // Move focus to Social Insurance Number field
                  //     FocusScope.of(
                  //       context,
                  //     ).requestFocus(socialInsuranceNumberFocusNode);
                  //   },
                  //   onChanged: (value) {
                  //     context
                  //         .read<PersonalInformationCubit>()
                  //         .onGovernmentIdChanged(value);
                  //   },
                  // ),
                  // 24.verticalSpace,
                  // Text(
                  //   "Social Insurance number",
                  //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  // ),
                  // 12.verticalSpace,
                  // MyAccountTextField(
                  //   hasError:
                  //       state.socialInsuranceNumberError != null &&
                  //       state.socialInsuranceNumberError!.isError == true,
                  //   controller: socialInsuranceNumberController,
                  //   focusNode: socialInsuranceNumberFocusNode,
                  //   keyboardType: TextInputType.number,
                  //   labelText: "Enter your 9-digit social insurance number",
                  //   labelTextSize: 14.sp,
                  //   inputFormatters: [socialInsuranceNumberFormatter],
                  //   textInputAction: TextInputAction.done,
                  //   onSubmitted: (_) {
                  //     // When last field is submitted, submit the form
                  //     _handleFormSubmit();
                  //   },
                  //   onChanged: (value) {
                  //     context
                  //         .read<PersonalInformationCubit>()
                  //         .onSocialInsuranceNumberChanged(value);
                  //   },
                  // ),
                  16.verticalSpace,
                ],
              ),
            ),
            BlocBuilder<PersonalInformationCubit, PersonalInformationState>(
              builder: (context, state) {
                // Check if all required fields are filled: gender, marital status, and date of birth
                final bool isFormValid =
                    state.selectedGender != null &&
                    state.selectedGender!.isNotEmpty &&
                    state.selectedMaritalStatus != null &&
                    state.selectedMaritalStatus!.isNotEmpty &&
                    state.dateOfBirth != null;

                return AppCommonButtonContainer(
                  height: 50.h,
                  onPressed: () {
                    _handleFormSubmit();
                  },
                  isDisabled: !isFormValid,
                  backgroundColor:
                      isFormValid
                          ? AppColors.newPrimaryColor
                          : AppColors.lightWhiteTextColor,
                  text: '',
                  borderRadius: BorderRadius.circular(16.r),
                  child:
                      state.isLoading
                          ? LoadingIndicator()
                          : Text(
                            AppLocalizations.of(
                              context,
                            ).personalInformationSaveButton,
                            style: AppTextStyleSU.semiBold18(
                              isFormValid
                                  ? AppColors.textWhiteColor
                                  : AppColors.buttonDisabledColor,
                            ),
                          ),
                );
              },
            ),
            16.verticalSpace,
            // Visibility(
            //   visible: widget.showStepIndicator,
            //   child: HalfStepIndicator(index: 1, totalSteps: 10),
            // ),
            24.verticalSpace,
          ],
        );
      },
    );
  }

  Widget _buildDateOfBirthField(PersonalInformationState state) {
    final hasValue = state.dateOfBirth != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () async {
            final DateTime now = DateTime.now();
            final DateTime eighteenYearsAgo = DateTime(
              now.year - 18,
              now.month,
              now.day,
            );
            final DateTime initialDate = state.dateOfBirth ?? eighteenYearsAgo;
            final cubit = context.read<PersonalInformationCubit>();
            final DateTime? picked = await constants.showCustomDatePicker(
              context: context,
              initialDate: initialDate,
              firstDate: DateTime(1924),
              lastDate: DateTime.now(),
            );

            if (picked != null) {
              if (mounted) {
                // Check if age is at least 18 years
                final now = DateTime.now();
                int age = now.year - picked.year;
                if (now.month < picked.month ||
                    (now.month == picked.month && now.day < picked.day)) {
                  age--;
                }

                if (age < 18) {
                  dateOfBirthController.clear();
                  // Show snackbar for age less than 18
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).personalInformationMinimumAgeError,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                  return; // Don't update the date
                }

                cubit.onDateOfBirthChanged(picked);
                setState(() {
                  dateOfBirthController.text =
                      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                });
              }
            }
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.backButtonBorderColor,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Row(
                children: [
                  // 12.horizontalSpace,
                  Expanded(
                    child: Text(
                      state.dateOfBirth != null
                          ? '${state.dateOfBirth!.day.toString().padLeft(2, '0')}/${state.dateOfBirth!.month.toString().padLeft(2, '0')}/${state.dateOfBirth!.year}'
                          : AppLocalizations.of(
                            context,
                          ).personalInformationChooseDate,
                      style: AppTextStyleSU.regular18(
                        state.dateOfBirth != null
                            ? AppColors.primaryText
                            : AppColors.lightText,
                      ),
                    ),
                  ),
                  if (hasValue == false)
                    SvgIcon(
                      assetPath: ImagePath.calenderIcon,
                      width: 20.w,
                      height: 20.h,
                    ),
                  if (hasValue)
                    Container(
                      height: 28.h,
                      width: 72.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.fieldBorderColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        _getDetailedAge(state.dateOfBirth!),
                        style: AppTextStyleSU.regular16(AppColors.primaryColor),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _getDetailedAge(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    int days = now.day - birthDate.day;

    if (days < 0) {
      months--;
      days += DateTime(now.year, now.month, 0).day;
    }
    if (months < 0) {
      years--;
      months += 12;
    }

    if (years > 0) {
      return '$years yrs.';
    } else if (months > 0) {
      return '$months mos.';
    } else {
      return '$days days.';
    }
  }
}
