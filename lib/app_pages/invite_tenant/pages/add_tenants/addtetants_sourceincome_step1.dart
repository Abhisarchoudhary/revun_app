import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetant_sourceIcome_cubit.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetants_sourceincome_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../../../common_widget/app_common_button_container.dart';
import '../../../../common_widget/currency_Input_formatter.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_textstyle_su.dart';
import '../../../../utils/navigation.dart';
import '../../../personal_information/personal_information_view.dart';

class AddTetantStep1SourceOfIncomeView extends StatefulWidget {
  final bool showStepIndicator;
  final VoidCallback? onNext;
  const AddTetantStep1SourceOfIncomeView({
    super.key,
    this.showStepIndicator = true,
    this.onNext,
  });

  @override
  State<AddTetantStep1SourceOfIncomeView> createState() =>
      _AddTetantStep1SourceOfIncomeViewState();
}

class _AddTetantStep1SourceOfIncomeViewState
    extends State<AddTetantStep1SourceOfIncomeView> {
  final TextEditingController monthlyIncomeController = TextEditingController();
  final TextEditingController schoolNameController = TextEditingController();
  final TextEditingController currentRoleController = TextEditingController();

  void clearControllers() {
    monthlyIncomeController.clear();
    schoolNameController.clear();
    currentRoleController.clear();
  }

  @override
  void dispose() {
    monthlyIncomeController.dispose();
    schoolNameController.dispose();
    currentRoleController.dispose();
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
                  Text(
                    AppLocalizations.of(
                      context,
                    ).inviteTenantSourceOfIncomeHeading,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).inviteTenantFinancialSourceSubtitle,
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
                                // style: TextStyle(fontSize: 14),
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
                                  return AppLocalizations.of(
                                    context,
                                  ).inviteTenantSelectSourceOfIncomeError;
                                }
                                return null;
                              },
                              onChanged: (value) {
                                clearControllers();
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
                  16.verticalSpace,
                ],
              ),
            ),
            16.verticalSpace,
            Builder(
              builder: (context) {
                return AppCommonButtonContainer(
                  height: 50.h,
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    if (state.sourceOfIncomeType == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(
                              context,
                            ).inviteTenantSelectSourceOfIncomeMessage,
                          ),
                        ),
                      );
                      return;
                    }
                    print("22");
                    if (widget.onNext != null) {
                      // Use the provided onNext callback
                      widget.onNext!();
                    } else if (widget.showStepIndicator) {
                      // Fallback to existing logic
                      print("223");
                      context
                          .read<AddTetantSourceOfIncomeCubit>()
                          .onNextButton1Pressed();
                    } else {
                      print("22");
                      NavigationService.navigateTo(
                        AppRoutes.sourceOfIncomeView2,
                        arguments: false,
                      );
                    }
                  },
                  isDisabled: state.sourceOfIncomeType == null,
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
        20.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantMonthlyIncome,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          hasError: state.monthlyIncomeError?.isError == true,
          controller: monthlyIncomeController,
          keyboardType: TextInputType.number,
          inputFormatters: [CurrencyInputFormatter()],
          labelText: AppLocalizations.of(context).inviteTenantGrossIncomeLabel,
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
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantSchoolName,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          controller: schoolNameController,
          labelText: AppLocalizations.of(context).inviteTenantWriteSchoolName,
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
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantJobTitleOrTypeOfWork,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        4.verticalSpace,
        Builder(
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
              isExpanded: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: border,
                enabledBorder: border,
                focusedBorder: border,
                errorBorder: border,
                focusedErrorBorder: border,
              ),
              hint: const Text('', style: TextStyle(fontSize: 14)),
              selectedItemBuilder: (context) {
                final items =
                    context
                        .read<AddTetantSourceOfIncomeCubit>()
                        .state
                        .occupationList!;
                return items.map((item) {
                  return Text(
                    item,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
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
                            style: AppTextStyleSU.regular14(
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
                  ).inviteTenantSelectOccupationError;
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
        20.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantPositionTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          hasError: state.currentRoleError?.isError == true,
          controller: currentRoleController,
          labelText: AppLocalizations.of(context).inviteTenantCurrentRole,
          onChanged: (value) {
            context.read<AddTetantSourceOfIncomeCubit>().onCurrentRoleChanged(
              value,
            );
          },
        ),
        20.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantStartDate,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        MyAccountTextField(
          hasError: state.startDateError?.isError == true,
          readOnly: true,
          showCalendarIcon: true,
          hintText: AppLocalizations.of(context).inviteTenantChooseDate,
          labelText: AppLocalizations.of(context).inviteTenantStartDateLabel,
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
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantServiceProvided,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantServiceProvidedSubtitle,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        4.verticalSpace,
        Builder(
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
              isExpanded: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: border,
                enabledBorder: border,
                focusedBorder: border,
                errorBorder: border,
                focusedErrorBorder: border,
              ),
              value: state.serviceProvider,
              hint: Text(
                AppLocalizations.of(context).inviteTenantSelect,
                style: const TextStyle(fontSize: 14),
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
                  ).inviteTenantSelectServiceProviderError;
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
        incomeWidget(state),
      ],
    );
  }

  Widget governmentAssistanceWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantGovernmentAssistantPrograms,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantChooseGovernmentProgram,
          style: AppTextStyleSU.regular12(AppColors.lightText),
        ),
        4.verticalSpace,
        Builder(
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
              isExpanded: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: border,
                enabledBorder: border,
                focusedBorder: focusedBorder,
                errorBorder: errorBorder,
                focusedErrorBorder: errorBorder,
              ),
              hint: const Text('', style: TextStyle(fontSize: 14)),
              // items:[],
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
                  return AppLocalizations.of(
                    context,
                  ).inviteTenantSelectGovernmentProgramError;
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
        incomeWidget(state),
      ],
    );
  }

  Widget studentSupportedWidget(AddTetantSourceOfIncomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [studentWidget(), incomeWidget(state)],
    );
  }

  Widget studentNoIncomeWidget() {
    return studentWidget();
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
}
