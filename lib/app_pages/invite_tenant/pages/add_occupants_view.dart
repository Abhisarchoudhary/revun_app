import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_tenants/personal_information_adults.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../common_widget/app_common_button_container.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/app_textstyle_su.dart';
import '../../personal_information/cubit/personal_information_cubit.dart';
import '../cubit/occupants_cubit.dart';

class AddOccupantsView extends StatelessWidget {
  const AddOccupantsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OccupantsInformationCubit(),
      child: Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).inviteTenantPersonalInformation,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: TenantsOccupants(
            showStepIndicator: true,
            onPressed: () {
              NavigationService.goBack;
            },
          ),
        ),
      ),
    );
  }
}

class TenantsOccupants extends StatefulWidget {
  final bool showStepIndicator;
  final VoidCallback? onPressed;

  const TenantsOccupants({
    super.key,
    this.showStepIndicator = true,
    this.onPressed,
  });

  @override
  State<TenantsOccupants> createState() => _TenantsOccupantsState();
}

class _TenantsOccupantsState extends State<TenantsOccupants> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController middleNameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();

  // FocusNode controllers for keyboard navigation
  late FocusNode _firstNameFocusNode;
  late FocusNode _middleNameFocusNode;
  late FocusNode _surnameFocusNode;
  late FocusNode _dateOfBirthFocusNode;

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _firstNameFocusNode.hasFocus ||
        _middleNameFocusNode.hasFocus ||
        _surnameFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();

    // Initialize FocusNode controllers
    _firstNameFocusNode = FocusNode();
    _middleNameFocusNode = FocusNode();
    _surnameFocusNode = FocusNode();
    _dateOfBirthFocusNode = FocusNode();

    _firstNameFocusNode.addListener(_updateKeyboardVisibility);
    _middleNameFocusNode.addListener(_updateKeyboardVisibility);
    _surnameFocusNode.addListener(_updateKeyboardVisibility);

    // Single delayed check for auto-fill
    Future.delayed(Duration(milliseconds: 500), () {
      if (!mounted) return;

      final cubit = context.read<PersonalInformationCubit>();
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
    });
  }

  @override
  void dispose() {
    firstNameController.dispose();
    middleNameController.dispose();
    surnameController.dispose();
    dateOfBirthController.dispose();

    // Dispose FocusNode controllers
    _firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    _middleNameFocusNode.removeListener(_updateKeyboardVisibility);
    _surnameFocusNode.removeListener(_updateKeyboardVisibility);
    _firstNameFocusNode.dispose();
    _middleNameFocusNode.dispose();
    _surnameFocusNode.dispose();
    _dateOfBirthFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OccupantsInformationCubit, OccupantsInformationState>(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  20.verticalSpace,
                  // Legal name section
                  // Text(
                  //   "Legal name",
                  //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  // ),
                  // 12.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: MyAccountTextField(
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
                          labelTextSize: 16.sp,
                          hasError: state.firstNameError != null,
                          onChanged: (value) {
                            context
                                .read<OccupantsInformationCubit>()
                                .onFirstNameChanged(value);
                          },
                        ),
                      ),
                      16.horizontalSpace,
                      Expanded(
                        child: MyAccountTextField(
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
                          labelTextSize: 16.sp,
                          hasError: false,
                          onChanged: (value) {
                            context
                                .read<OccupantsInformationCubit>()
                                .onMiddleNameChanged(value);
                          },
                        ),
                      ),
                    ],
                  ),
                  12.verticalSpace,
                  MyAccountTextField(
                    controller: surnameController,
                    focusNode: _surnameFocusNode,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (value) {
                      FocusScope.of(context).unfocus();
                    },
                    labelText:
                        AppLocalizations.of(
                          context,
                        ).inviteTenantLastNameAsPerId,
                    labelTextSize: 16.sp,
                    hasError: state.surnameError != null,
                    onChanged: (value) {
                      context
                          .read<OccupantsInformationCubit>()
                          .onSurnameChanged(value);
                    },
                  ),
                  4.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).inviteTenantMatchGovernmentIdName,
                    style: AppTextStyleSU.regular14(
                      AppColors.lightText,
                      textHeight: 16 / 14,
                    ),
                  ),
                  24.verticalSpace,

                  // Relationship section
                  // Text(
                  //   "Relationship",
                  //   style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  // ),
                  // 8.verticalSpace,
                  Text(
                    AppLocalizations.of(context).inviteTenantRelationship,
                    style: AppTextStyleSU.regular16(AppColors.lightText),
                  ),
                  4.verticalSpace,
                  Builder(
                    builder: (context) {
                      var border = OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(
                          color:
                              state.relationError != null
                                  ? AppColors.errorColor
                                  : state.relationship != null
                                  ? AppColors.lightText
                                  : AppColors.backButtonBorderColor,
                          width: 1.5,
                        ),
                      );

                      return DropdownButtonFormField2<RelationshipType>(
                        key: ValueKey(state.relationship),
                        value: state.relationship,
                        isExpanded: true,
                        decoration: InputDecoration(
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          errorBorder: border,
                          focusedErrorBorder: border,
                          contentPadding: EdgeInsets.only(
                            right: 12.w,
                            top: 0.h,
                          ),
                        ),
                        hint: Text(
                          AppLocalizations.of(context).inviteTenantSelect,
                          style: AppTextStyleSU.regular16(AppColors.lightText),
                        ),
                        items:
                            RelationshipType.values
                                .map(
                                  (item) => DropdownMenuItem(
                                    value: item,
                                    child: Text(item.label),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          context
                              .read<OccupantsInformationCubit>()
                              .onRelationshipChanged(value);
                        },
                        validator:
                            (value) =>
                                value == null
                                    ? AppLocalizations.of(
                                      context,
                                    ).inviteTenantPleaseSelectRelationship
                                    : null,
                        iconStyleData: const IconStyleData(
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.primaryColor,
                          ),
                          iconSize: 24,
                        ),
                        style: AppTextStyleSU.regular16(
                          AppColors.textBlackColor,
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
                  ),
                  24.verticalSpace,

                  // Age section
                  // Text(
                  //   "Age",
                  //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  // ),
                  // 8.verticalSpace,
                  Text(
                    AppLocalizations.of(context).inviteTenantDateOfBirth,
                    style: AppTextStyleSU.regular14(AppColors.lightText),
                  ),
                  4.verticalSpace,
                  _buildDateOfBirthField(state),

                  // Show income section by default, hide only if user is under 18
                  if (state.dateOfBirth == null ||
                      _calculateAgeStatic(state.dateOfBirth!) >= 18) ...[
                    24.verticalSpace,

                    // Income section
                    // Text(
                    //   "Income",
                    //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    // ),
                    // 8.verticalSpace,
                    Text(
                      AppLocalizations.of(
                        context,
                      ).inviteTenantOccupantSourceOfIncome,
                      style: AppTextStyleSU.regular16(AppColors.lightText),
                    ),
                    4.verticalSpace,
                    Builder(
                      builder: (context) {
                        var border = OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color:
                                state.incomeError != null
                                    ? AppColors.errorColor
                                    : state.incomeSource != null
                                    ? AppColors.lightText
                                    : AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        );

                        return DropdownButtonFormField2<String>(
                          key: ValueKey(state.incomeSource),
                          value: state.incomeSource,
                          isExpanded: true,
                          decoration: InputDecoration(
                            border: border,
                            enabledBorder: border,
                            focusedBorder: border,
                            errorBorder: border,
                            focusedErrorBorder: border,
                            contentPadding: EdgeInsets.only(
                              right: 12.w,
                              top: 0.h,
                            ),
                          ),
                          hint: Text(
                            AppLocalizations.of(context).inviteTenantSelect,
                            style: AppTextStyleSU.regular16(
                              AppColors.lightText,
                            ),
                          ),
                          items:
                              ['Yes', 'No']
                                  .map(
                                    (item) => DropdownMenuItem(
                                      value: item,
                                      child: Text(item),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            context
                                .read<OccupantsInformationCubit>()
                                .onIncomeSourceChanged(value);
                          },
                          validator:
                              (value) =>
                                  value == null
                                      ? AppLocalizations.of(
                                        context,
                                      ).inviteTenantPleaseSelectIncomeSource
                                      : null,
                          iconStyleData: const IconStyleData(
                            icon: Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.primaryColor,
                            ),
                            iconSize: 24,
                          ),
                          style: AppTextStyleSU.regular16(
                            AppColors.textBlackColor,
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
                    ),
                    8.verticalSpace,
                    Text(
                      AppLocalizations.of(
                        context,
                      ).inviteTenantIncomeSourceHelp,
                      style: AppTextStyleSU.regular16(
                        AppColors.lightText,
                      ).copyWith(height: 20 / 14),
                    ),
                  ],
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
                ],
              )
            else
              AppCommonButtonContainer(
              height: 50.h,
              onPressed:
                  state.isFormValid && !state.isLoading
                      ? () async {
                        if (state.dateOfBirth != null) {
                          final age = _calculateAgeStatic(state.dateOfBirth!);

                          context
                              .read<OccupantsInformationCubit>()
                              .onNextButton1Pressed(widget.showStepIndicator);

                          if (age < 18) {
                            // Under 18: save and go back
                            Navigator.pop(context);
                          } else if (state.incomeSource == "Yes") {
                            // 18+ with income → Adults page with income fields
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => PersonalInformationAdultsView(
                                      isFromAddAdult: true,
                                    ),
                              ),
                            );
                          } else {
                            // 18+ with no income → Adults page without income/credit
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => PersonalInformationAdultsView(
                                      hasNoIncome: true,
                                    ),
                              ),
                            );
                          }
                        }
                      }
                      : () {},
              backgroundColor:
                  state.isFormValid ? AppColors.primaryColor : Colors.grey[300],
              text: AppLocalizations.of(context).inviteTenantSaveAndNext,
              borderRadius: BorderRadius.circular(16.r),
              isDisabled: !state.isFormValid,
              isLoading: state.isLoading,
            ),

            24.verticalSpace,
          ],
        );
      },
    );
  }

  static int _calculateAgeStatic(DateTime birthDate) {
    DateTime today = DateTime.now();
    int age = today.year - birthDate.year;

    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--; // subtract 1 if birthday hasn't happened yet this year
    }

    return age;
  }

  Widget _buildDateOfBirthField(OccupantsInformationState state) {
    final hasValue = state.dateOfBirth != null;

    return GestureDetector(
      onTap: () async {
        final DateTime now = DateTime.now();
        final DateTime eighteenYearsAgo = DateTime(
          now.year - 18,
          now.month,
          now.day,
        );
        final DateTime initialDate = state.dateOfBirth ?? eighteenYearsAgo;

        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: DateTime(1924),
          // 100 years ago
          lastDate: DateTime.now(),
          // 18 years ago
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: AppColors.primaryColor,
                  onPrimary: AppColors.textWhiteColor,
                  onSurface: AppColors.primaryText,
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryColor,
                  ),
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          if (mounted) {
            // Update the cubit with the selected date
            context.read<OccupantsInformationCubit>().onDateOfBirthChanged(
              picked,
            );

            // Update the text field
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
            // hasValue
            //     ? AppColors.lightText
            //     : AppColors.backButtonBorderColor,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  state.dateOfBirth != null
                      ? '${state.dateOfBirth!.day.toString().padLeft(2, '0')}/${state.dateOfBirth!.month.toString().padLeft(2, '0')}/${state.dateOfBirth!.year}'
                      : AppLocalizations.of(context).inviteTenantChooseDate,
                  style: AppTextStyleSU.regular14(
                    state.dateOfBirth != null
                        ? AppColors.primaryText
                        : AppColors.lightText,
                  ),
                ),
              ),
              if (!hasValue)
                SvgIcon(
                  assetPath: ImagePath.calenderIcon,
                  color: AppColors.primaryColor,
                  height: 20.h,
                ),
              if (hasValue)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.fieldBorderColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    _getDetailedAge(state.dateOfBirth!),
                    style: AppTextStyleSU.regular14(AppColors.lightText),
                  ),
                ),
            ],
          ),
        ),
      ),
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
      return '$years yrs';
    } else if (months > 0) {
      return '$months mos';
    } else {
      return '$days days';
    }
  }
}
