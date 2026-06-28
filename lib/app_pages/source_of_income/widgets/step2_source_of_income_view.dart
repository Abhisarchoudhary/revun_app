part of '../source_of_income_view.dart';

class Step2SourceOfIncomeView extends StatefulWidget {
  final bool showStepIndicator;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onComplete;
  final ValueChanged<List<FocusNode>>? onFocusNodesReady;

  /// Registers this step's submit handler with the parent so the keyboard
  /// toolbar's "Done" can trigger the same action as the bottom button.
  final ValueChanged<VoidCallback>? onSubmitReady;
  const Step2SourceOfIncomeView({
    super.key,
    this.showStepIndicator = true,
    this.onNext,
    this.onPrevious,
    this.onComplete,
    this.onFocusNodesReady,
    this.onSubmitReady,
  });

  @override
  State<Step2SourceOfIncomeView> createState() =>
      _Step2SourceOfIncomeViewState();
}

class _Step2SourceOfIncomeViewState extends State<Step2SourceOfIncomeView> {
  final TextEditingController monthlyIncomeController = TextEditingController();
  final TextEditingController schoolNameController = TextEditingController();
  final TextEditingController currentRoleController = TextEditingController();
  final TextEditingController occupationSearchController =
      TextEditingController();
  final TextEditingController serviceProviderSearchController =
      TextEditingController();

  // Add FocusNodes for all text fields
  final FocusNode monthlyIncomeFocusNode = FocusNode();
  final FocusNode schoolNameFocusNode = FocusNode();
  final FocusNode currentRoleFocusNode = FocusNode();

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
        return [currentRoleFocusNode, monthlyIncomeFocusNode];
      case SourceOfIncomeType.selfEmployed:
      case SourceOfIncomeType.governmentAssistance:
        return [monthlyIncomeFocusNode];
      case SourceOfIncomeType.studentSupported:
        return [schoolNameFocusNode, monthlyIncomeFocusNode];
      case SourceOfIncomeType.studentNoIncome:
        return [schoolNameFocusNode];
      default:
        return const [];
    }
  }

  void _registerVisibleFocusNodes(SourceOfIncomeType? type) {
    if (_registeredType == type) return;
    _registeredType = type;
    widget.onFocusNodesReady?.call(_visibleFocusNodes(type));
  }

  void clearControllers() {
    monthlyIncomeController.clear();
    schoolNameController.clear();
    currentRoleController.clear();
    occupationSearchController.clear();
    serviceProviderSearchController.clear();
  }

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
      monthlyIncomeFocusNode,
      schoolNameFocusNode,
      currentRoleFocusNode,
    ]) {
      node.addListener(() => _autoScrollOnFocus(node));
    }
    // Let the keyboard toolbar's "Done" run the same submit as the bottom button.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onSubmitReady?.call(_handleFormSubmit);
    });
    // Delay the initialization to avoid conflicts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeControllers();
    });
  }

  void _initializeControllers() {
    final state = context.read<SourceOfIncomeCubit>().state;
    if (state.monthlyIncome != null && monthlyIncomeController.text.isEmpty) {
      // Extract digits from the income value
      String incomeValue = state.monthlyIncome!.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      if (incomeValue.isNotEmpty) {
        // Format with commas and add $ sign
        String formatted = NumberFormat(
          '#,###',
          'en_US',
        ).format(int.parse(incomeValue));
        monthlyIncomeController.text = '\$$formatted';
      }
    }
    if (state.schoolName != null && schoolNameController.text.isEmpty) {
      schoolNameController.text = state.schoolName!;
    }
    if (state.currentRole != null && currentRoleController.text.isEmpty) {
      currentRoleController.text = state.currentRole!;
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

    // Validate step 2 fields
    if (!context.read<SourceOfIncomeCubit>().validateStep2()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).sourcePleaseFillAllRequiredFields,
          ),
        ),
      );
      return;
    }

    // For employed users, don't save here - go to step 3 to collect additional info
    if (state.sourceOfIncomeType == SourceOfIncomeType.employed) {
      if (widget.showStepIndicator) {
        context.read<SourceOfIncomeCubit>().onNextButton2Pressed();
      } else {
        NavigationService.navigateTo(
          AppRoutes.sourceOfIncomeView3,
          arguments: false,
        );
      }
      return;
    }

    // For other income types, save data here
    final success = await context.read<SourceOfIncomeCubit>().saveIncomeData(
      context,
    );

    if (success) {
      // If onComplete provided (inline summary flow), go to summary list
      if (widget.onComplete != null) {
        await context.read<SourceOfIncomeCubit>().loadAllIncomeData();
        widget.onComplete!();
        return;
      }

      // Handle navigation based on income type
      if (state.sourceOfIncomeType == SourceOfIncomeType.selfEmployed) {
        context.read<SourceOfIncomeCubit>().showAdditionalIncomeDialog(
          context,
          isGotoInvite: widget.showStepIndicator,
        );
        return;
      }

      if (state.sourceOfIncomeType == SourceOfIncomeType.governmentAssistance ||
          state.sourceOfIncomeType == SourceOfIncomeType.studentNoIncome ||
          state.sourceOfIncomeType == SourceOfIncomeType.studentSupported) {
        Navigator.of(context).pop();
        Navigator.of(context).pop();
        return;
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
    monthlyIncomeController.dispose();
    schoolNameController.dispose();
    currentRoleController.dispose();
    occupationSearchController.dispose();
    serviceProviderSearchController.dispose();

    monthlyIncomeFocusNode.dispose();
    schoolNameFocusNode.dispose();
    currentRoleFocusNode.dispose();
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
        if (state.monthlyIncome != null &&
            monthlyIncomeController.text != state.monthlyIncome) {
          // Extract digits from the income value
          String incomeValue = state.monthlyIncome!.replaceAll(
            RegExp(r'[^0-9]'),
            '',
          );
          if (incomeValue.isNotEmpty) {
            // Format with commas and add $ sign
            String formatted = NumberFormat(
              '#,###',
              'en_US',
            ).format(int.parse(incomeValue));
            monthlyIncomeController.text = '\$$formatted';
          } else {
            monthlyIncomeController.text = '';
          }
        }
        if (state.schoolName != null &&
            schoolNameController.text != state.schoolName) {
          schoolNameController.text = state.schoolName!;
        }
        if (state.currentRole != null &&
            currentRoleController.text != state.currentRole) {
          currentRoleController.text = state.currentRole!;
        }
      },
      child: BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
        builder: (context, state) {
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
                    20.verticalSpace,

                    // Text(
                    //   (state.sourceOfIncomeType == null)
                    //       ? "Source of income"
                    //       : state.sourceOfIncomeType ==
                    //           SourceOfIncomeType.employed
                    //       ? "Source of income"
                    //       : "Source of income",
                    //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    // ),
                    // 12.verticalSpace,
                    Text(
                      AppLocalizations.of(context).sourceSourceOfIncomeLabel,
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                    8.verticalSpace,
                    SizedBox(
                      height: 50,
                      child: Builder(
                        builder: (context) {
                          return Builder(
                            builder: (context) {
                              var border = OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  color:
                                      (hasAttemptedSubmit &&
                                              state
                                                      .sourceOfIncomeError
                                                      ?.isError ==
                                                  true)
                                          ? AppColors.errorColor
                                          // : state.sourceOfIncomeType != null
                                          // ? AppColors.lightText
                                          : AppColors.backButtonBorderColor,
                                  width: 1.5,
                                ),
                              );
                              return DropdownButtonFormField2<
                                SourceOfIncomeType
                              >(
                                key: ValueKey(state.sourceOfIncomeType),
                                value: state.sourceOfIncomeType,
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
                                  AppLocalizations.of(context).sourceSelectHint,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.lightText,
                                  ),
                                ),
                                selectedItemBuilder: (context) {
                                  return SourceOfIncomeType.values.map((item) {
                                    return Text(
                                      item.label,
                                      style: AppTextStyleSU.regular18(
                                        AppColors.primaryText,
                                      ),
                                    );
                                  }).toList();
                                },
                                items:
                                    SourceOfIncomeType.values
                                        .map(
                                          (item) => DropdownMenuItem<
                                            SourceOfIncomeType
                                          >(
                                            value: item,
                                            child: Text(
                                              item.label,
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
                                    ).sourcePleaseSelectSourceOfIncome;
                                  }
                                  return null;
                                },
                                onChanged: (value) async {
                                  if (state.sourceOfIncomeType != value) {
                                    clearControllers();
                                    context
                                        .read<SourceOfIncomeCubit>()
                                        .clearSelectedSource();
                                    // Reset submit attempt flag when changing source
                                    setState(() {
                                      hasAttemptedSubmit = false;
                                    });
                                  }
                                  context
                                      .read<SourceOfIncomeCubit>()
                                      .selectSourceOfIncome(value);

                                  // Move focus to the first text field based on income type
                                  if (value == SourceOfIncomeType.employed) {
                                    // For employed, after selecting occupation dropdown, focus will go to currentRole
                                    // But we can't focus directly here since dropdown comes first
                                  } else if (value ==
                                      SourceOfIncomeType.studentNoIncome) {
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(schoolNameFocusNode);
                                  } else if (value ==
                                      SourceOfIncomeType.studentSupported) {
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(schoolNameFocusNode);
                                  }
                                  // For other types, focus will be set after dropdown selection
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
                                    color: Colors.white,
                                  ),
                                  elevation: 4,
                                  offset: const Offset(0, 0),
                                ),
                                menuItemStyleData: const MenuItemStyleData(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    24.verticalSpace,
                    Builder(
                      builder: (context) {
                        switch (state.sourceOfIncomeType) {
                          case SourceOfIncomeType.employed:
                            return employedWidget(state);
                          case SourceOfIncomeType.selfEmployed:
                            return selfEmployedWidget(state);
                          case SourceOfIncomeType.governmentAssistance:
                            return governmentAssistanceWidget(state);
                          case SourceOfIncomeType.studentNoIncome:
                            return studentNoIncomeWidget(state);
                          case SourceOfIncomeType.studentSupported:
                            return studentSupportedWidget(state);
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
              Builder(
                builder: (context) {
                  final type = state.sourceOfIncomeType;
                  return Visibility(
                    visible:
                        type != SourceOfIncomeType.employed && type != null,
                    child: AppCommonButtonContainer(
                      height: 40.h,
                      width: 188.w,
                      onPressed: () {
                        if (isFormDisabled(state)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppLocalizations.of(
                                  context,
                                ).sourceFillAllRequiredFields,
                              ),
                            ),
                          );
                          return;
                        }
                        clearControllers();
                        context
                            .read<SourceOfIncomeCubit>()
                            .addAdditionalButtonClicked(context);
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      text: AppLocalizations.of(context).sourceAdditionalIncome,

                      borderWidth: 1.5,
                      fontStyle: AppTextStyleSU.semiBold14(
                        AppColors.newPrimaryColor,
                      ),
                      borderColor: AppColors.newPrimaryColor,
                      textColor: AppColors.newPrimaryColor,
                      backgroundColor: AppColors.textWhiteColor,
                      prefixIcon: SvgPicture.asset(
                        ImagePath.additionalIcon,
                        height: 16.h,
                        width: 16.h,
                        color: AppColors.newPrimaryColor,
                      ),
                    ),
                  );
                },
              ),
              30.verticalSpace,
              BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
                builder: (context, state) {
                  return AppCommonButtonContainer(
                    height: 50.h,
                    backgroundColor:
                        context.read<SourceOfIncomeCubit>().validateStep2()
                            ? AppColors.newPrimaryColor
                            : AppColors.lightWhiteTextColor,
                    onPressed: () async {
                      _handleFormSubmit();
                    },
                    text: '',
                    borderRadius: BorderRadius.circular(16.r),
                    child:
                        (state.isLoading == true)
                            ? LoadingIndicator()
                            : Text(
                              // Employed users continue to step 3 (additional
                              // info); all other income types finish here.
                              state.sourceOfIncomeType ==
                                      SourceOfIncomeType.employed
                                  ? AppLocalizations.of(context).sourceNext
                                  : AppLocalizations.of(context).sourceSave,
                              style: AppTextStyleSU.semiBold16(
                                context
                                        .read<SourceOfIncomeCubit>()
                                        .validateStep2()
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
              //   child: HalfStepIndicator(index: 4, totalSteps: 10),
              // ),
              24.verticalSpace,
            ],
          );
        },
      ),
    );
  }

  Widget incomeWidget(SourceOfIncomeState state) {
    // Determine the TextInputAction based on if this is the last field
    final isLastField =
        state.sourceOfIncomeType == SourceOfIncomeType.selfEmployed ||
        state.sourceOfIncomeType == SourceOfIncomeType.governmentAssistance ||
        state.sourceOfIncomeType == SourceOfIncomeType.studentSupported ||
        state.sourceOfIncomeType == SourceOfIncomeType.employed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        24.verticalSpace,
        // Text(
        //   "Monthly income",
        //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        // ),
        // 12.verticalSpace,
        MyAccountTextField(
          hasError:
              hasAttemptedSubmit && state.monthlyIncomeError?.isError == true,
          controller: monthlyIncomeController,
          focusNode: monthlyIncomeFocusNode,
          keyboardType: TextInputType.number,
          inputFormatters: [
            TextInputFormatter.withFunction((oldValue, newValue) {
              if (newValue.text.isEmpty) {
                return const TextEditingValue(text: '');
              }

              // Extract only numbers
              String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

              // If empty after cleaning
              if (digits.isEmpty) {
                return const TextEditingValue(text: '');
              }

              // Format with commas
              String formatted = NumberFormat(
                '#,###',
                'en_US',
              ).format(int.parse(digits));

              // Add $ sign
              String newText = '\$$formatted';

              return TextEditingValue(
                text: newText,
                selection: TextSelection.collapsed(offset: newText.length),
              );
            }),
          ],

          labelText: AppLocalizations.of(context).sourceMonthlyIncome,
          labelTextSize: 16.sp,
          hintText: AppLocalizations.of(context).sourceMonthlyIncomeHint,
          textInputAction:
              isLastField ? TextInputAction.done : TextInputAction.next,
          onSubmitted: (_) {
            if (isLastField) {
              _handleFormSubmit();
            }
          },
          onChanged: (value) {
            context.read<SourceOfIncomeCubit>().onMonthlyIncomeChanged(value);
          },
        ),

        8.verticalSpace,
        Text(
          AppLocalizations.of(context).sourceGrossIncomeBeforeTaxCad,
          style: AppTextStyleSU.regular14(AppColors.subTextColor2),
        ),
      ],
    );
  }

  Widget studentWidget() {
    final state = context.read<SourceOfIncomeCubit>().state;
    final hasIncomeField =
        state.sourceOfIncomeType == SourceOfIncomeType.studentSupported;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   "School Name",
        //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        // ),
        // 12.verticalSpace,
        MyAccountTextField(
          // hasError: hasAttemptedSubmit &&   state.schoolName != null,
          controller: schoolNameController,
          focusNode: schoolNameFocusNode,
          labelText: AppLocalizations.of(context).sourceSchoolName,
          labelTextSize: 16.sp,
          textInputAction:
              hasIncomeField ? TextInputAction.next : TextInputAction.done,
          onSubmitted: (_) {
            if (hasIncomeField) {
              // Move to monthly income field
              FocusScope.of(context).requestFocus(monthlyIncomeFocusNode);
            } else {
              // Submit form for student with no income
              _handleFormSubmit();
            }
          },
          onChanged: (value) {
            context.read<SourceOfIncomeCubit>().onSchoolNameChanged(value);
          },
        ),
      ],
    );
  }

  Widget employedWidget(SourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   "Occupation",
        //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        // ),
        // 12.verticalSpace,
        Text(
          AppLocalizations.of(context).sourceOccupation,
          style: AppTextStyleSU.regular16(AppColors.subTextColor2),
        ),
        8.verticalSpace,
        SizedBox(
          height: 50,
          child: Builder(
            builder: (context) {
              var border = OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      (hasAttemptedSubmit &&
                              state.occupationError?.isError == true)
                          ? AppColors.errorColor
                          // : state.occupation != null
                          // ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              );
              return DropdownButtonFormField2<String>(
                value: state.occupation,
                isExpanded: true,
                dropdownSearchData: DropdownSearchData(
                  searchController: occupationSearchController,
                  searchInnerWidgetHeight: 50,
                  searchInnerWidget: Container(
                    height: 50,
                    padding: const EdgeInsets.only(
                      top: 8,
                      bottom: 4,
                      right: 8,
                      left: 8,
                    ),
                    child: TextFormField(
                      expands: true,
                      maxLines: null,
                      controller: occupationSearchController,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        hintText:
                            AppLocalizations.of(context).sourceSearchOccupation,
                        hintStyle: AppTextStyleSU.regular14(
                          AppColors.lightText,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.lightGrayBorderColor,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.lightGrayBorderColor,
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.primaryColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  searchMatchFn: (item, searchValue) {
                    return item.value.toString().toLowerCase().contains(
                      searchValue.toLowerCase(),
                    );
                  },
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border,
                  errorBorder: border,
                  focusedErrorBorder: border,
                ),
                hint: Text(
                  AppLocalizations.of(context).sourceSelectHint,
                  style: AppTextStyleSU.regular16(AppColors.lightText),
                ),
                selectedItemBuilder: (context) {
                  final items =
                      context.read<SourceOfIncomeCubit>().state.occupationList!;
                  return items.map((item) {
                    return Text(
                      item,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    );
                  }).toList();
                },

                items:
                    context
                        .read<SourceOfIncomeCubit>()
                        .state
                        .occupationList!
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
                    ).sourcePleaseSelectOccupation;
                  }
                  return null;
                },
                onChanged: (value) {
                  context.read<SourceOfIncomeCubit>().selectOccupation(value);
                  // After selecting occupation, move focus to current role field
                  FocusScope.of(context).requestFocus(currentRoleFocusNode);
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
                  maxHeight: 300.h,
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
        ),

        24.verticalSpace,
        // Text(
        //   "Position/ Title",
        //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        // ),
        // 12.verticalSpace,
        MyAccountTextField(
          hasError:
              hasAttemptedSubmit && state.currentRoleError?.isError == true,
          controller: currentRoleController,
          focusNode: currentRoleFocusNode,
          labelText: AppLocalizations.of(context).sourcePositionTitle,
          labelTextSize: 16.sp,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            // After current role, focus moves to monthly income
            // Note: Start date is a date picker, not a text field
            FocusScope.of(context).requestFocus(monthlyIncomeFocusNode);
          },
          onChanged: (value) {
            context.read<SourceOfIncomeCubit>().onCurrentRoleChanged(value);
          },
        ),
        24.verticalSpace,
        // Text(
        //   "Start date",
        //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        // ),
        // 12.verticalSpace,
        MyAccountTextField(
          hasError: hasAttemptedSubmit && state.startDateError?.isError == true,
          readOnly: true,
          showCalendarIcon: false,
          suffixIcon: Padding(
            padding: EdgeInsets.only(left: 16.w, right: 20.w),
            child: GestureDetector(
              onTap: () {
                context.read<SourceOfIncomeCubit>().selectStartDate(context);
              },
              child: SvgPicture.asset(
                "assets/svg_icons/rented_calender.svg",
                fit: BoxFit.scaleDown,
                height: 20.h,
                width: 20.w,
              ),
            ),
          ),
          hintText: AppLocalizations.of(context).sourceChooseDate,
          labelText: AppLocalizations.of(context).sourceStartDate,
          labelTextSize: 16.sp,
          initialValue:
              state.startDate != null
                  ? DateFormat('dd/MM/yyyy').format(state.startDate!)
                  : null,
          onTap: () {
            context.read<SourceOfIncomeCubit>().selectStartDate(context);
          },
        ),
        incomeWidget(state),
      ],
    );
  }

  Widget selfEmployedWidget(SourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   "Service Provided",
        //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        // ),
        // 12.verticalSpace,
        Text(
          AppLocalizations.of(context).sourceServiceProvided,
          style: AppTextStyleSU.regular16(AppColors.subTextColor2),
        ),
        4.verticalSpace,
        SizedBox(
          height: 60.h,
          child: Builder(
            builder: (context) {
              var border = OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      (hasAttemptedSubmit &&
                              state.serviceProviderError?.isError == true)
                          ? AppColors.errorColor
                          // : state.serviceProvider != null
                          // ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              );
              return DropdownButtonFormField2<String>(
                isExpanded: true,
                dropdownSearchData: DropdownSearchData(
                  searchController: serviceProviderSearchController,
                  searchInnerWidgetHeight: 50,
                  searchInnerWidget: Container(
                    height: 50,
                    padding: const EdgeInsets.only(
                      top: 8,
                      bottom: 4,
                      right: 8,
                      left: 8,
                    ),
                    child: TextFormField(
                      expands: true,
                      maxLines: null,
                      controller: serviceProviderSearchController,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        hintText: AppLocalizations.of(context).sourceSearchHint,
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.lightGrayBorderColor,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.lightGrayBorderColor,
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.lightGrayBorderColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  searchMatchFn: (item, searchValue) {
                    return item.value.toString().toLowerCase().contains(
                      searchValue.toLowerCase(),
                    );
                  },
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border,
                  errorBorder: border,
                  focusedErrorBorder: border,
                ),
                value:
                    state.serviceProvider != null &&
                            state.serviceProviderList != null &&
                            state.serviceProviderList!.contains(
                              state.serviceProvider,
                            )
                        ? state.serviceProvider
                        : null,
                hint: Text(
                  AppLocalizations.of(context).sourceSelectHint,
                  style: AppTextStyleSU.regular16(AppColors.lightText),
                ),
                selectedItemBuilder: (context) {
                  final items =
                      context
                          .read<SourceOfIncomeCubit>()
                          .state
                          .serviceProviderList!;
                  return items.map((item) {
                    return Text(
                      item,
                      style: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                        textHeight: 24 / 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    );
                  }).toList();
                },
                items:
                    context
                        .read<SourceOfIncomeCubit>()
                        .state
                        .serviceProviderList!
                        .toSet()
                        .toList()
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item,
                            child: SizedBox(
                              height: 70,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  item,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                    textHeight: 20 / 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                validator: (value) {
                  if (value == null) {
                    return AppLocalizations.of(
                      context,
                    ).sourcePleaseSelectServiceProvider;
                  }
                  return null;
                },
                onChanged: (value) {
                  context.read<SourceOfIncomeCubit>().selectServiceProvider(
                    value,
                  );
                  // After selecting service provider, move focus to monthly income
                  FocusScope.of(context).requestFocus(monthlyIncomeFocusNode);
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
                  maxHeight: 300.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                menuItemStyleData: const MenuItemStyleData(
                  height: 70,
                  padding: EdgeInsets.symmetric(horizontal: 24),
                ),
              );
            },
          ),
        ),

        incomeWidget(state),
      ],
    );
  }

  Widget governmentAssistanceWidget(SourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).sourceGovernmentAssistantPrograms,
          style: AppTextStyleSU.regular16(AppColors.subTextColor2),
        ),
        // 12.verticalSpace,
        // Text(
        //   "Choose applicable government program",
        //   style: AppTextStyleSU.regular14(AppColors.lightText),
        // ),
        8.verticalSpace,
        Container(
          height: 50,
          child: Builder(
            builder: (context) {
              var border = OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      (hasAttemptedSubmit &&
                              state.governmentProgramError?.isError == true)
                          ? AppColors.errorColor
                          // : state.governmentProgram != null
                          // ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              );
              return DropdownButtonFormField2<String>(
                isExpanded: true,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border,
                  errorBorder: border,
                  focusedErrorBorder: border,
                ),
                value:
                    state.governmentProgram != null &&
                            state.governmentProgramList != null &&
                            state.governmentProgramList!.contains(
                              state.governmentProgram,
                            )
                        ? state.governmentProgram
                        : null,
                hint: Text(
                  AppLocalizations.of(context).sourceSelectHint,
                  style: AppTextStyleSU.regular16(AppColors.lightText),
                ),
                selectedItemBuilder: (context) {
                  final items =
                      context
                          .read<SourceOfIncomeCubit>()
                          .state
                          .governmentProgramList!;
                  return items.map((item) {
                    return Text(
                      item,
                      style: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    );
                  }).toList();
                },
                items:
                    context
                        .read<SourceOfIncomeCubit>()
                        .state
                        .governmentProgramList!
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(
                              item,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                                textHeight: 20 / 16,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                validator: (value) {
                  if (value == null) {
                    return AppLocalizations.of(
                      context,
                    ).sourcePleaseSelectGovernmentAssistanceProgram;
                  }
                  return null;
                },
                onChanged: (value) {
                  context.read<SourceOfIncomeCubit>().selectgovernmentProgram(
                    value,
                  );
                  // After selecting government program, move focus to monthly income
                  FocusScope.of(context).requestFocus(monthlyIncomeFocusNode);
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
                  maxHeight: 300.h,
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
        ),
        incomeWidget(state),
      ],
    );
  }

  Widget studentSupportedWidget(SourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [studentWidget(), incomeWidget(state), 16.verticalSpace],
    );
  }

  Widget studentNoIncomeWidget(SourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [studentWidget(), 16.verticalSpace],
    );
  }

  bool isFormDisabled(SourceOfIncomeState state) {
    switch (state.sourceOfIncomeType) {
      case SourceOfIncomeType.employed:
        return state.occupation == null ||
            state.occupation!.isEmpty ||
            state.currentRole == null ||
            state.currentRole!.isEmpty ||
            state.startDate == null ||
            state.monthlyIncome == null ||
            state.monthlyIncome!.isEmpty;

      case SourceOfIncomeType.selfEmployed:
        return state.serviceProvider == null ||
            state.serviceProvider!.isEmpty ||
            state.monthlyIncome == null ||
            state.monthlyIncome!.isEmpty;

      case SourceOfIncomeType.governmentAssistance:
        return state.governmentProgram == null ||
            state.governmentProgram!.isEmpty ||
            state.monthlyIncome == null ||
            state.monthlyIncome!.isEmpty;

      case SourceOfIncomeType.studentNoIncome:
        return state.schoolName == null || state.schoolName!.isEmpty;

      case SourceOfIncomeType.studentSupported:
        return state.schoolName == null ||
            state.schoolName!.isEmpty ||
            state.monthlyIncome == null ||
            state.monthlyIncome!.isEmpty;
      default:
        return true;
    }
  }

  void showSelfEmployedBottomSheet(BuildContext context) {
    // FocusNodes for bottom sheet fields
    final businessRegFocusNode = FocusNode();
    final businessNameFocusNode = FocusNode();
    final yearsInBusinessFocusNode = FocusNode();
    final businessAddressFocusNode = FocusNode();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Title
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    AppLocalizations.of(
                      context,
                    ).sourceAdditionalBusinessInformation,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                ),
                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).sourceBusinessRegistrationNumberIfApplicable,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        MyAccountTextField(
                          focusNode: businessRegFocusNode,
                          labelText:
                              AppLocalizations.of(
                                context,
                              ).sourceBusinessRegistrationNumber,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) {
                            FocusScope.of(
                              context,
                            ).requestFocus(businessNameFocusNode);
                          },
                          onChanged: (value) {
                            // Handle business registration number
                          },
                        ),
                        20.verticalSpace,
                        Text(
                          AppLocalizations.of(context).sourceBusinessName,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        MyAccountTextField(
                          focusNode: businessNameFocusNode,
                          labelText:
                              AppLocalizations.of(
                                context,
                              ).sourceEnterYourBusinessName,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) {
                            FocusScope.of(
                              context,
                            ).requestFocus(yearsInBusinessFocusNode);
                          },
                          onChanged: (value) {
                            // Handle business name
                          },
                        ),
                        20.verticalSpace,
                        Text(
                          AppLocalizations.of(context).sourceYearsInBusiness,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        MyAccountTextField(
                          focusNode: yearsInBusinessFocusNode,
                          labelText:
                              AppLocalizations.of(
                                context,
                              ).sourceHowManyYearsInBusiness,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) {
                            FocusScope.of(
                              context,
                            ).requestFocus(businessAddressFocusNode);
                          },
                          onChanged: (value) {
                            // Handle years in business
                          },
                        ),
                        20.verticalSpace,
                        Text(
                          AppLocalizations.of(context).sourceBusinessAddress,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        MyAccountTextField(
                          focusNode: businessAddressFocusNode,
                          labelText:
                              AppLocalizations.of(
                                context,
                              ).sourceEnterYourBusinessAddress,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            // Submit the bottom sheet form
                            Navigator.pop(context);
                            // Show the tax and government benefits dialog
                            context
                                .read<SourceOfIncomeCubit>()
                                .showAdditionalIncomeDialog(context);
                          },
                          onChanged: (value) {
                            // Handle business address
                          },
                        ),
                        40.verticalSpace,
                      ],
                    ),
                  ),
                ),
                // Buttons
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppCommonButtonContainer(
                          onPressed: () {
                            Navigator.pop(context);
                            // Show the tax and government benefits dialog
                            context
                                .read<SourceOfIncomeCubit>()
                                .showAdditionalIncomeDialog(context);
                          },
                          text: AppLocalizations.of(context).sourceSaveContinue,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    ).whenComplete(() {
      // Dispose focus nodes when bottom sheet is closed
      businessRegFocusNode.dispose();
      businessNameFocusNode.dispose();
      yearsInBusinessFocusNode.dispose();
      businessAddressFocusNode.dispose();
    });
  }
}
