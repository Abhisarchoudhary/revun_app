import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:rypm_app/app_pages/schedule_tour/cubit/schedule_tour_state.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_bullet_dialog.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/app_textfield.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';

class ScheduleSourceOfIncome extends StatefulWidget {
  const ScheduleSourceOfIncome({super.key});

  @override
  State<ScheduleSourceOfIncome> createState() => _ScheduleSourceOfIncomeState();
}

class _ScheduleSourceOfIncomeState extends State<ScheduleSourceOfIncome> {
  final TextEditingController _monthlyIncomeController =
      TextEditingController();
  final TextEditingController _schoolNameController = TextEditingController();
  final TextEditingController _occupationSearchController =
      TextEditingController();

  final FocusNode _monthlyIncomeFocusNode = FocusNode();
  final FocusNode _schoolNameFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: "Schedule",
        iconHeight: 40,
        onBack: () {
          Navigator.of(context).pop();
        },
      ),
      body: BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
        builder: (context, state) {
          print(
            "state.selectedSourceOfIncome ===> ${state.selectedSourceOfIncome}",
          );

          bool validateOption = _validateForm(state);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                20.verticalSpace,
                RichText(
                  text: TextSpan(
                    text: "Income",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                    children: [
                      TextSpan(
                        text: " details",
                        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      ),
                    ],
                  ),
                ),
                32.verticalSpace,
                _buildSectionTitle('Source of income'),
                4.verticalSpace,
                DropdownButtonFormField2<String>(
                  value: state.selectedSourceOfIncome,
                  isExpanded: true,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color: AppColors.fieldBorderColor,
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color: /*state.selectedOccupation != null
                    ? AppColors.lightText
                    : */
                            AppColors.fieldBorderColor,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color: AppColors.fieldBorderColor,
                        width: 1.5,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color: AppColors.fieldBorderColor,
                        width: 1.5,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color: AppColors.fieldBorderColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                  hint: Text(
                    'Select',
                    style: AppTextStyleSU.regular16(AppColors.lightText),
                  ),
                  items:
                      sourceOfIncomeOptions.map((String item) {
                        return DropdownMenuItem<String>(
                          value: item,
                          child: Text(
                            item,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        );
                      }).toList(),
                  onChanged: (String? newValue) {
                    final cubit = context.read<ScheduleTourCubit>();
                    cubit.updateSourceOfIncome(newValue);
                    // Clear dependent fields when source of income changes
                    cubit.updateOccupation(null);
                    cubit.updateServiceProvided(null);
                    cubit.updateGovernmentProgram(null);
                    cubit.updateSchoolName(null);
                    cubit.updateMonthlyIncome(null);
                    // cubit.updateCreditScore(null);
                    // Clear the text controllers
                    // _monthlyIncomeController.clear();
                    // _schoolNameController.clear();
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
                      color: Colors.white,
                    ),
                    elevation: 4,
                    offset: const Offset(0, 0),
                  ),
                  menuItemStyleData: const MenuItemStyleData(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
                SizedBox(height: 24.h),

                // Show conditional fields based on source of income selection
                if (state.selectedSourceOfIncome != null) ...[
                  _buildConditionalFields(state),
                  SizedBox(height: 24.h),
                  // Credit Report Section
                  // _buildCreditReportSection(),
                  // SizedBox(height: 40.h),
                ],
                Spacer(),
                if (state.selectedSourceOfIncome != null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 22.h,
                    ),
                    child: Center(
                      child: AppCommonButtonContainer(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "This will be work after Api integration",
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16.r),
                        text: 'Additional Income',
                        width: 211.w,
                        height: 40.h,
                        borderWidth: 1.5,
                        fontStyle: AppTextStyleSU.semiBold14(
                          AppColors.newPrimaryColor,
                        ),
                        borderColor: AppColors.newPrimaryColor,
                        textColor: AppColors.newPrimaryColor,
                        backgroundColor: AppColors.textWhiteColor,
                        prefixIcon: Icon(
                          Icons.add,
                          color: AppColors.newPrimaryColor,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    // Skip button (30% width)
                    Expanded(
                      flex: 3,
                      child: AppCommonButton(
                        height: 50.h,
                        text: 'Skip',
                        onPressed: () {
                          Navigator.pop(context);
                          context.read<ScheduleTourCubit>().continueToNextStep3(
                            false,
                          );
                        },
                        borderColor: Colors.transparent,
                        backgroundColor: Colors.white,
                        textColor: AppColors.newPrimaryColor,
                      ),
                    ),

                    10.horizontalSpace,

                    // Save & Next button (70% width)
                    Expanded(
                      flex: 7,
                      child: AppCommonButton(
                        height: 50.h,
                        isDisabled: !validateOption,
                        text: 'Continue',
                        borderColor: Colors.transparent,
                        backgroundColor: AppColors.newPrimaryColor,
                        onPressed: () {
                          if (state.selectedSourceOfIncome != null &&
                              state.selectedSourceOfIncome !=
                                  "Government Assistance") {
                            showAdditionalIncomeDialog(context);
                          } else {
                            Navigator.pop(context);
                            context
                                .read<ScheduleTourCubit>()
                                .addSourceOfIncomeMap();
                            context
                                .read<ScheduleTourCubit>()
                                .callSourceOfIncomeApi();
                            context
                                .read<ScheduleTourCubit>()
                                .continueToNextStep3(false);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: PercentageStepIndicator(
                    currentStep: 3,
                    totalSteps: 4,
                    percentageCompleted: 100,
                  ),
                ),
                24.verticalSpace,
              ],
            ),
          );
        },
      ),
    );
  }

  bool _validateForm(ScheduleTourState state) {
    // bool isStudent = state.selectedSourceOfIncome == "Student - Income" ||
    //     state.selectedSourceOfIncome == "Student - No Income";
    switch (state.selectedSourceOfIncome) {
      case "Employed":
        return state.selectedOccupation != null && state.monthlyIncome != null;
      case "Self Employed":
        return state.selectedServiceProvided != null &&
            state.monthlyIncome != null;
      case "Government Assistance":
        return state.selectedGovernmentProgram != null &&
            state.monthlyIncome != null;
      case "Student - Supported by parents or osap":
        return state.selectedSchoolName != null && state.monthlyIncome != null;
      case "Student - No Income":
        return state.selectedSchoolName != null;
      default:
        return false;
    }
  }

  void showAdditionalIncomeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AppCommonBulletDialog(
            addition: true,
            title: "Have you included all your tax and government benefits?",
            description:
                "To ensure an accurate assessment, please check that you've added the following if applicable:",
            bulletPoints: [
              "Any Provincial or Territorial Benefits (e.g., Ontario Trillium Benefit)",
              "Canada Child Benefit (CCB)",
              "Canada Workers Benefit (CWB)",
              "Climate Action Incentive Payment (CAIP)",
              "Disability Tax Credit (DTC)",
              "Employment Insurance (EI) benefits",
              "GST/HST Credit",
              "Old Age Security (OAS) / Guaranteed Income Supplement (GIS)",
            ],
            primaryButtonText: "Additional income",
            secondaryButtonText: "Skip",
            onPrimaryPressed: () {
              context.read<ScheduleTourCubit>().addSourceOfIncomeMap();
              Navigator.pop(context);
              // Navigator.pop(context);
              final cubit = context.read<ScheduleTourCubit>();
              cubit.updateSourceOfIncome(null);
              // Clear dependent fields when source of income changes
              cubit.updateOccupation(null);
              cubit.updateServiceProvided(null);
              cubit.updateGovernmentProgram(null);
              cubit.updateSchoolName(null);
              cubit.updateMonthlyIncome(null);
              _monthlyIncomeController.clear();
              _schoolNameController.clear();
              _occupationSearchController.clear();
            },
            onSecondaryPressed: () {
              Navigator.pop(context);
              context.read<ScheduleTourCubit>().addSourceOfIncomeMap();
              context
                  .read<ScheduleTourCubit>()
                  .callSourceOfIncomeApi(); // Close the dialog
              // context.read<ScheduleTourCubit>().continueToNextStep3(false);
            },
          ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyleSU.regular16(AppColors.secondaryText),
    );
  }

  Widget _buildConditionalFields(ScheduleTourState state) {
    switch (state.selectedSourceOfIncome) {
      case "Employed":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOccupationSection(state),
            SizedBox(height: 24.h),
            _buildMonthlyIncomeSection(),
            // SizedBox(height: 24.h),
            // _buildCreditScoreSection(state),
          ],
        );

      case "Self Employed":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildServiceProvidedSection(state),
            SizedBox(height: 24.h),
            _buildMonthlyIncomeSection(),
            // SizedBox(height: 24.h),
            // _buildCreditScoreSection(state),
          ],
        );

      case "Government Assistance":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGovernmentProgramSection(state),
            SizedBox(height: 24.h),
            _buildMonthlyIncomeSection(),
            // SizedBox(height: 24.h),
            // _buildCreditScoreSection(state),
          ],
        );

      case "Student - No Income":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSchoolNameSection(),
            // SizedBox(height: 24.h),
            // _buildCreditScoreSection(state),
          ],
        );

      case "Student - Supported by parents or osap":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSchoolNameSection(),
            SizedBox(height: 24.h),
            _buildMonthlyIncomeSection(),
            // SizedBox(height: 24.h),
            // _buildCreditScoreSection(state),
          ],
        );

      default:
        return Container();
    }
  }

  Widget _buildServiceProvidedSection(ScheduleTourState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Service Provided'),
        4.verticalSpace,
        DropdownButtonFormField2<String>(
          value: state.selectedServiceProvided,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: /*state.selectedOccupation != null
                    ? AppColors.lightText
                    : */
                    AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
          ),
          hint: Text(
            'Select',
            style: AppTextStyleSU.regular16(AppColors.lightText),
          ),
          items:
              serviceProvidedOptions.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,

                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 20 / 16,
                    ),
                  ),
                );
              }).toList(),
          onChanged: (String? newValue) {
            context.read<ScheduleTourCubit>().updateServiceProvided(newValue);
          },
          selectedItemBuilder: (context) {
            return serviceProvidedOptions.map((item) {
              return Text(
                item,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              );
            }).toList();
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
              color: Colors.white,
            ),
            elevation: 4,
            offset: const Offset(0, 0),
          ),
          menuItemStyleData: const MenuItemStyleData(
            padding: EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildGovernmentProgramSection(ScheduleTourState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Government Assistant programs'),
        4.verticalSpace,
        DropdownButtonFormField2<String>(
          value: state.selectedGovernmentProgram,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: /*state.selectedOccupation != null
                    ? AppColors.lightText
                    : */
                    AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
          ),
          hint: Text(
            'Select',
            style: AppTextStyleSU.regular16(AppColors.lightText),
          ),
          items:
              governmentProgramsOptions.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 20 / 16,
                    ),
                  ),
                );
              }).toList(),
          selectedItemBuilder: (context) {
            return governmentProgramsOptions.map((item) {
              return Text(
                item,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              );
            }).toList();
          },
          onChanged: (String? newValue) {
            context.read<ScheduleTourCubit>().updateGovernmentProgram(newValue);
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
              color: Colors.white,
            ),
            elevation: 4,
            offset: const Offset(0, 0),
          ),
          menuItemStyleData: const MenuItemStyleData(
            padding: EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildSchoolNameSection() {
    return BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
      builder: (context, state) {
        // Sync controllers with state to show saved values
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // _syncControllersWithState(state);
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('School Name'),
            4.verticalSpace,
            AppTextField(
              controller: _schoolNameController,
              focusNode: _schoolNameFocusNode,
              hintText: 'Enter school name',
              borderColor: AppColors.fieldBorderColor,
              focusedColor: AppColors.fieldBorderColor,
              onChanged: (value) {
                context.read<ScheduleTourCubit>().updateSchoolName(value);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildOccupationSection(ScheduleTourState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Occupation'),
        4.verticalSpace,
        // _buildSectionHint('Job title or type of work'),
        DropdownButtonFormField2<String>(
          value: state.selectedOccupation,
          isExpanded: true,
          dropdownSearchData: DropdownSearchData(
            searchController: _occupationSearchController,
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
                controller: _occupationSearchController,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  hintText: 'Search occupation...',
                  hintStyle: AppTextStyleSU.regular14(AppColors.lightText),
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
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primaryColor,
                    size: 20,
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
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: /*state.selectedOccupation != null
                    ? AppColors.lightText
                    : */
                    AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
          ),
          hint: Text(
            'Select',
            style: AppTextStyleSU.regular16(AppColors.lightText),
          ),
          items:
              occupationList.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                );
              }).toList(),
          onChanged: (String? newValue) {
            context.read<ScheduleTourCubit>().updateOccupation(newValue);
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
              color: Colors.white,
            ),
            elevation: 4,
            offset: const Offset(0, 0),
          ),
          menuItemStyleData: const MenuItemStyleData(
            padding: EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyIncomeSection() {
    return BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
      builder: (context, state) {
        // Sync controllers with state to show saved values
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // _syncControllersWithState(state);
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Monthly income'),
            4.verticalSpace,

            MyAccountTextField(
              controller: _monthlyIncomeController,
              focusNode: _monthlyIncomeFocusNode,
              labelWidget: 0.verticalSpace,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                DollarThousandFormatter(),
              ],
              hintText: "\$0",
              onChanged: (value) {
                context.read<ScheduleTourCubit>().updateMonthlyIncome(
                  _monthlyIncomeController.text,
                );
              },
            ),
            4.verticalSpace,
            _buildSectionHint('Gross income (before tax) CAD'),
          ],
        );
      },
    );
  }

  Widget _buildSectionHint(String hint) {
    return Text(
      hint,
      style: AppTextStyleSU.regular14(AppColors.lightText, textHeight: 20 / 14),
    );
  }
}
