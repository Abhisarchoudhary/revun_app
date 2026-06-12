import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetant_sourceIcome_cubit.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetants_sourceincome_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../common_widget/app_common_button_container.dart';
import '../../../../common_widget/currency_Input_formatter.dart';
import '../../../../common_widget/keyboard_toolbar.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_textstyle_su.dart';
import '../../../../utils/navigation.dart';
import '../../../personal_information/personal_information_view.dart';

class AddTetantStep2SourceOfIncomeView extends StatefulWidget {
  final bool showStepIndicator;
  final String? passedArgument;
  final VoidCallback? onNext;

  final VoidCallback? onPrevious;
  const AddTetantStep2SourceOfIncomeView({
    super.key,
    this.showStepIndicator = true,
    this.onNext,
    this.onPrevious,
    this.passedArgument,
  });

  @override
  State<AddTetantStep2SourceOfIncomeView> createState() =>
      _AddTetantStep2SourceOfIncomeViewState();
}

class _AddTetantStep2SourceOfIncomeViewState
    extends State<AddTetantStep2SourceOfIncomeView> {
  final TextEditingController monthlyIncomeController = TextEditingController();
  final TextEditingController schoolNameController = TextEditingController();
  final TextEditingController currentRoleController = TextEditingController();
  final TextEditingController occupationSearchController =
      TextEditingController();

  // FocusNode controllers for keyboard navigation
  late FocusNode _monthlyIncomeFocusNode;
  late FocusNode _schoolNameFocusNode;
  late FocusNode _currentRoleFocusNode;

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _monthlyIncomeFocusNode.hasFocus ||
        _schoolNameFocusNode.hasFocus ||
        _currentRoleFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _monthlyIncomeFocusNode = FocusNode();
    _schoolNameFocusNode = FocusNode();
    _currentRoleFocusNode = FocusNode();

    _monthlyIncomeFocusNode.addListener(_updateKeyboardVisibility);
    _schoolNameFocusNode.addListener(_updateKeyboardVisibility);
    _currentRoleFocusNode.addListener(_updateKeyboardVisibility);

    // Clear service provider to prevent value conflicts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AddTetantSourceOfIncomeCubit>().selectServiceProvider(null);
    });
  }

  void clearControllers() {
    monthlyIncomeController.clear();
    schoolNameController.clear();
    currentRoleController.clear();
    occupationSearchController.clear();
  }

  @override
  void dispose() {
    monthlyIncomeController.dispose();
    schoolNameController.dispose();
    currentRoleController.dispose();
    occupationSearchController.dispose();

    // Dispose FocusNode controllers
    _monthlyIncomeFocusNode.removeListener(_updateKeyboardVisibility);
    _schoolNameFocusNode.removeListener(_updateKeyboardVisibility);
    _currentRoleFocusNode.removeListener(_updateKeyboardVisibility);
    _monthlyIncomeFocusNode.dispose();
    _schoolNameFocusNode.dispose();
    _currentRoleFocusNode.dispose();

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
                shrinkWrap: true,
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  20.verticalSpace,
                  Text(
                    AppLocalizations.of(context).inviteTenantSourceOfIncomeHeading,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  Text(
                    AppLocalizations.of(context).inviteTenantFinancialSourceSubtitle,
                    style: AppTextStyleSU.regular14(AppColors.lightText),
                  ),
                  4.verticalSpace,

                  Container(
                    height: 50,
                    child: Builder(
                      builder: (context) {
                        return Builder(
                          builder: (context) {
                            var border = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color:
                                    state.sourceOfIncomeError?.isError == true
                                        ? AppColors.errorColor
                                        : state.sourceOfIncomeType != null
                                        ? AppColors.lightText
                                        : AppColors.backButtonBorderColor,
                                width: 1.5,
                              ),
                            );
                            return DropdownButtonFormField2<
                              AddTetantSourceOfIncomeType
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
                                AppLocalizations.of(context).inviteTenantSelect,
                                style: AppTextStyleSU.regular16(
                                  AppColors.lightText,
                                ),
                              ),
                              items:
                                  AddTetantSourceOfIncomeType.values
                                      .map(
                                        (item) => DropdownMenuItem<
                                          AddTetantSourceOfIncomeType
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
                                  return AppLocalizations.of(context).inviteTenantSelectSourceOfIncomeError;
                                }
                                return null;
                              },
                              onChanged: (value) {
                                clearControllers();
                                // Clear service provider immediately to prevent dropdown error
                                context
                                    .read<AddTetantSourceOfIncomeCubit>()
                                    .selectServiceProvider(null);
                                context
                                    .read<AddTetantSourceOfIncomeCubit>()
                                    .clearSelectedSource();
                                context
                                    .read<AddTetantSourceOfIncomeCubit>()
                                    .AddTetantselectSourceOfIncome(value);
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
                        case AddTetantSourceOfIncomeType.employed:
                          return employedWidget(state);
                        case AddTetantSourceOfIncomeType.selfEmployed:
                          return selfEmployedWidget(state);
                        case AddTetantSourceOfIncomeType.governmentAssistance:
                          return governmentAssistanceWidget(state);
                        case AddTetantSourceOfIncomeType.studentNoIncome:
                          return studentNoIncomeWidget(state);
                        case AddTetantSourceOfIncomeType.studentSupported:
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
            // Builder(
            //   builder: (context) {
            //     final type = state.sourceOfIncomeType;
            //     return Visibility(
            //       visible: type != AddTetantSourceOfIncomeType.employed && type != null,
            //       child: AppCommonButtonContainer(
            //         onPressed: () {
            //           if (isFormDisabled(state)) {
            //             ScaffoldMessenger.of(context).showSnackBar(
            //               SnackBar(content: Text("Fill all required fields")),
            //             );
            //             return;
            //           }
            //           clearControllers();
            //           context
            //               .read<AddTetantSourceOfIncomeCubit>()
            //               .addAdditionalButtonClicked(context);
            //         },
            //         borderRadius: BorderRadius.circular(50.r),
            //         text: 'Add Additional Income',
            //         width: 189.w,
            //         height: 32.h,
            //         borderWidth: 1.5,
            //         fontStyle: AppTextStyleSU.semiBold12(AppColors.primaryText),
            //         borderColor: AppColors.primaryColor,
            //         textColor: AppColors.primaryColor,
            //         backgroundColor: AppColors.textWhiteColor,
            //         prefixIcon: SvgPicture.asset(
            //           ImagePath.addCircleIcon,
            //           height: 16.h,
            //           width: 16.h,
            //         ),
            //       ),
            //     );
            //   },
            // ),
            16.verticalSpace,
            if (_isKeyboardVisible)
              KeyboardToolbar(
                focusNodes: _activeFocusNodes(state),
              )
            else
            Builder(
              builder: (context) {
                return AppCommonButtonContainer(
                  height: 50.h,
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                    if (isFormDisabled(state)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppLocalizations.of(context).inviteTenantFillRequiredFields)),
                      );
                      return;
                    }

                    // For self-employed users, show the tax and government benefits dialog
                    if (state.sourceOfIncomeType ==
                        AddTetantSourceOfIncomeType.selfEmployed) {
                      if (widget.passedArgument == "Add details") {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool("isAddedDetails", true);
                        NavigationService.navigatePopUntil(
                          AppRoutes.inviteTenantView,
                        );
                      } else {
                        NavigationService.navigateTo(
                          AppRoutes.inviteTenantView,
                          arguments: true,
                        );
                      }
                      // Navigator.of(context).pop();
                      // Navigator.of(context).pop();
                      return;
                    }

                    // For government assistance users, go directly to references page
                    if (state.sourceOfIncomeType ==
                        AddTetantSourceOfIncomeType.governmentAssistance) {
                      if (widget.passedArgument == "Add details") {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool("isAddedDetails", true);
                        NavigationService.navigatePopUntil(
                          AppRoutes.inviteTenantView,
                        );
                      } else {
                        NavigationService.navigateTo(
                          AppRoutes.inviteTenantView,
                          arguments: true,
                        );
                      }

                      // Navigator.of(context).pop();
                      // Navigator.of(context).pop();
                      // NavigationService.navigateTo(AppRoutes.referencesView);
                      return;
                    }
                    if (state.sourceOfIncomeType ==
                        AddTetantSourceOfIncomeType.studentNoIncome) {
                      if (widget.passedArgument == "Add details") {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool("isAddedDetails", true);
                        NavigationService.navigatePopUntil(
                          AppRoutes.inviteTenantView,
                        );
                      } else {
                        NavigationService.navigateTo(
                          AppRoutes.inviteTenantView,
                          arguments: true,
                        );
                      }
                      // Navigator.of(context).pop();
                      // Navigator.of(context).pop();
                      // NavigationService.navigateTo(AppRoutes.referencesView);
                      return;
                    }
                    if (state.sourceOfIncomeType ==
                        AddTetantSourceOfIncomeType.studentSupported) {
                      if (widget.passedArgument == "Add details") {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool("isAddedDetails", true);
                        NavigationService.navigatePopUntil(
                          AppRoutes.inviteTenantView,
                        );
                      } else {
                        NavigationService.navigateTo(
                          AppRoutes.inviteTenantView,
                          arguments: true,
                        );
                      }

                      // Navigator.of(context).pop();
                      // Navigator.of(context).pop();
                      // NavigationService.navigateTo(AppRoutes.referencesView);
                      return;
                    }

                    if (state.sourceOfIncomeType ==
                        AddTetantSourceOfIncomeType.employed) {
                      print("223");
                      NavigationService.navigateTo(
                        AppRoutes.AddtetantssourceOfIncomeView3,
                        arguments: widget.passedArgument,
                      );
                    }
                  },
                  isDisabled: isFormDisabled(state),
                  text: AppLocalizations.of(context).inviteTenantSaveAndNext,
                  borderRadius: BorderRadius.circular(16.r),
                );
              },
            ),
            16.verticalSpace,
          ],
        );
      },
    );
  }

  Widget incomeWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantMonthlyIncome,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        MyAccountTextField(
          hasError: state.monthlyIncomeError?.isError == true,
          controller: monthlyIncomeController,
          focusNode: _monthlyIncomeFocusNode,
          textInputAction: TextInputAction.done,
          onSubmitted: (value) {
            // Close keyboard on last field
            FocusScope.of(context).unfocus();
          },
          keyboardType: TextInputType.number,
          inputFormatters: [CurrencyInputFormatter()],
          labelText: AppLocalizations.of(context).inviteTenantGrossIncomeLabel,
          labelTextSize: 14.sp,
          onChanged: (value) {
            context.read<AddTetantSourceOfIncomeCubit>().onMonthlyIncomeChanged(
              value,
            );
          },
        ),
      ],
    );
  }

  Widget studentWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantSchoolName,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        MyAccountTextField(
          controller: schoolNameController,
          focusNode: _schoolNameFocusNode,
          textInputAction: TextInputAction.next,
          onSubmitted: (value) {
            _monthlyIncomeFocusNode.requestFocus();
          },
          labelText: AppLocalizations.of(context).inviteTenantWriteSchoolName,
          labelTextSize: 14.sp,
          onChanged: (value) {
            context.read<AddTetantSourceOfIncomeCubit>().onSchoolNameChanged(
              value,
            );
          },
        ),
      ],
    );
  }

  Widget employedWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteTenantOccupation,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantJobTitleOrTypeOfWork,
          style: AppTextStyleSU.regular14(AppColors.lightText),
        ),
        4.verticalSpace,
        Container(
          height: 50,
          child: Builder(
            builder: (context) {
              var border = OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      state.occupationError?.isError == true
                          ? AppColors.errorColor
                          : state.occupation != null
                          ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              );
              return DropdownButtonFormField2<String>(
                key: ValueKey('occupation_${state.sourceOfIncomeType}'),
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
                        hintText: AppLocalizations.of(context).inviteTenantSearchOccupation,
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
                  AppLocalizations.of(context).inviteTenantSelect,
                  style: AppTextStyleSU.regular16(AppColors.lightText),
                ),
                selectedItemBuilder: (context) {
                  final items =
                      context
                          .read<AddTetantSourceOfIncomeCubit>()
                          .state
                          .occupationList!;
                  return items.map((item) {
                    return Text(
                      item,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis, // truncate with ...
                    );
                  }).toList();
                },
                items:
                    context
                        .read<AddTetantSourceOfIncomeCubit>()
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
                    return AppLocalizations.of(context).inviteTenantSelectOccupationError;
                  }
                  return null;
                },
                onChanged: (value) {
                  context.read<AddTetantSourceOfIncomeCubit>().selectOccupation(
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
        Text(
          AppLocalizations.of(context).inviteTenantPositionTitle,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        MyAccountTextField(
          hasError: state.currentRoleError?.isError == true,
          controller: currentRoleController,
          focusNode: _currentRoleFocusNode,
          textInputAction: TextInputAction.next,
          onSubmitted: (value) {
            _monthlyIncomeFocusNode.requestFocus();
          },
          labelText: AppLocalizations.of(context).inviteTenantCurrentRole,
          labelTextSize: 14.sp,
          onChanged: (value) {
            context.read<AddTetantSourceOfIncomeCubit>().onCurrentRoleChanged(
              value,
            );
          },
        ),
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantStartDate,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        MyAccountTextField(
          hasError: state.startDateError?.isError == true,
          readOnly: true,
          showCalendarIcon: true,
          hintText: AppLocalizations.of(context).inviteTenantChooseDate,
          labelText: AppLocalizations.of(context).inviteTenantStartDateLabel,
          labelTextSize: 14.sp,
          initialValue:
              state.startDate != null
                  ? DateFormat('dd/MM/yyyy').format(state.startDate!)
                  : null,
          onTap: () {
            context.read<AddTetantSourceOfIncomeCubit>().selectStartDate(
              context,
            );
          },
        ),
        incomeWidget(state),
      ],
    );
  }

  Widget selfEmployedWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantServiceProvided,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantServiceProvidedSubtitle,
          style: AppTextStyleSU.regular14(AppColors.lightText),
        ),
        4.verticalSpace,
        Container(
          height: 50,
          child: Builder(
            builder: (context) {
              var border = OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      state.serviceProviderError?.isError == true
                          ? AppColors.errorColor
                          : state.serviceProvider != null
                          ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              );
              return DropdownButtonFormField2<String>(
                key: ValueKey('serviceProvider_${state.sourceOfIncomeType}'),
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
                    context
                            .read<AddTetantSourceOfIncomeCubit>()
                            .state
                            .serviceProviderList!
                            .contains(state.serviceProvider)
                        ? state.serviceProvider
                        : null,
                hint: Text(
                  AppLocalizations.of(context).inviteTenantSelect,
                  style: AppTextStyleSU.regular16(AppColors.lightText),
                ),
                selectedItemBuilder: (context) {
                  final items =
                      context
                          .read<AddTetantSourceOfIncomeCubit>()
                          .state
                          .serviceProviderList!;
                  return items.map((item) {
                    return Text(
                      item,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis, // truncate with ...
                    );
                  }).toList();
                },

                items:
                    context
                        .read<AddTetantSourceOfIncomeCubit>()
                        .state
                        .serviceProviderList!
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item,
                            child: SizedBox(
                              height: 60, // increase item height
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
                    return AppLocalizations.of(context).inviteTenantSelectServiceProviderError;
                  }
                  return null;
                },
                onChanged: (value) {
                  context
                      .read<AddTetantSourceOfIncomeCubit>()
                      .selectServiceProvider(value);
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

  Widget governmentAssistanceWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantGovernmentAssistantPrograms,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        12.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantChooseGovernmentProgram,
          style: AppTextStyleSU.regular14(AppColors.lightText),
        ),
        4.verticalSpace,
        Container(
          height: 50,
          child: Builder(
            builder: (context) {
              var border = OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      state.governmentProgram != null
                          ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              );
              var focusedBorder = OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(color: AppColors.lightText, width: 1.5),
              );
              var errorBorder = OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(color: AppColors.errorColor, width: 1.5),
              );
              return DropdownButtonFormField2<String>(
                key: ValueKey('governmentProgram_${state.sourceOfIncomeType}'),
                isExpanded: true,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: focusedBorder,
                  errorBorder: errorBorder,
                  focusedErrorBorder: errorBorder,
                ),
                hint: Text(
                  AppLocalizations.of(context).inviteTenantSelect,
                  style: AppTextStyleSU.regular16(AppColors.lightText),
                ),

                selectedItemBuilder: (context) {
                  final items =
                      context
                          .read<AddTetantSourceOfIncomeCubit>()
                          .state
                          .governmentProgramList!;
                  return items.map((item) {
                    return Text(
                      item,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis, // truncate with ...
                    );
                  }).toList();
                },
                items:
                    context
                        .read<AddTetantSourceOfIncomeCubit>()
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
                    return AppLocalizations.of(context).inviteTenantSelectGovernmentProgramError;
                  }
                  return null;
                },
                onChanged: (value) {
                  context
                      .read<AddTetantSourceOfIncomeCubit>()
                      .selectgovernmentProgram(value);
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

  Widget studentSupportedWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [studentWidget(), incomeWidget(state), 16.verticalSpace],
    );
  }

  Widget studentNoIncomeWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [studentWidget(), 16.verticalSpace],
    );
  }

  List<FocusNode> _activeFocusNodes(AddTetantSourceOfIncomeState state) {
    switch (state.sourceOfIncomeType) {
      case AddTetantSourceOfIncomeType.employed:
        return [_currentRoleFocusNode, _monthlyIncomeFocusNode];
      case AddTetantSourceOfIncomeType.selfEmployed:
      case AddTetantSourceOfIncomeType.governmentAssistance:
        return [_monthlyIncomeFocusNode];
      case AddTetantSourceOfIncomeType.studentNoIncome:
        return [_schoolNameFocusNode];
      case AddTetantSourceOfIncomeType.studentSupported:
        return [_schoolNameFocusNode, _monthlyIncomeFocusNode];
      default:
        return [_monthlyIncomeFocusNode];
    }
  }

  bool isFormDisabled(AddTetantSourceOfIncomeState state) {
    switch (state.sourceOfIncomeType) {
      case AddTetantSourceOfIncomeType.employed:
        return state.occupation == null ||
            state.occupation!.isEmpty ||
            state.currentRole == null ||
            state.currentRole!.isEmpty ||
            state.startDate == null ||
            state.monthlyIncome == null ||
            state.monthlyIncome!.isEmpty;

      case AddTetantSourceOfIncomeType.selfEmployed:
        return state.serviceProvider == null ||
            state.serviceProvider!.isEmpty ||
            state.monthlyIncome == null ||
            state.monthlyIncome!.isEmpty;

      case AddTetantSourceOfIncomeType.governmentAssistance:
        return state.governmentProgram == null ||
            state.governmentProgram!.isEmpty ||
            state.monthlyIncome == null ||
            state.monthlyIncome!.isEmpty;

      case AddTetantSourceOfIncomeType.studentNoIncome:
        return state.schoolName == null || state.schoolName!.isEmpty;

      case AddTetantSourceOfIncomeType.studentSupported:
        return state.schoolName == null ||
            state.schoolName!.isEmpty ||
            state.monthlyIncome == null ||
            state.monthlyIncome!.isEmpty;
      default:
        return true;
    }
  }

  void showSelfEmployedBottomSheet(BuildContext context) {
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
                    AppLocalizations.of(context).inviteTenantAdditionalBusinessInfo,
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
                          AppLocalizations.of(context).inviteTenantBusinessRegistrationNumberLabel,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        MyAccountTextField(
                          labelText: AppLocalizations.of(context).inviteTenantBusinessRegistrationNumberHint,
                          onChanged: (value) {
                            // Handle business registration number
                          },
                        ),
                        20.verticalSpace,
                        Text(
                          AppLocalizations.of(context).inviteTenantBusinessName,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        MyAccountTextField(
                          labelText: AppLocalizations.of(context).inviteTenantEnterBusinessName,
                          onChanged: (value) {
                            // Handle business name
                          },
                        ),
                        20.verticalSpace,
                        Text(
                          AppLocalizations.of(context).inviteTenantYearsInBusiness,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        MyAccountTextField(
                          labelText:
                              AppLocalizations.of(context).inviteTenantYearsInBusinessHint,
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            // Handle years in business
                          },
                        ),
                        20.verticalSpace,
                        Text(
                          AppLocalizations.of(context).inviteTenantBusinessAddress,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        MyAccountTextField(
                          labelText: AppLocalizations.of(context).inviteTenantEnterBusinessAddress,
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
                                .read<AddTetantSourceOfIncomeCubit>()
                                .showAdditionalIncomeDialog(context);
                          },
                          text: AppLocalizations.of(context).inviteTenantSaveAndContinue,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
