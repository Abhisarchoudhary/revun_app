import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_bullet_dialog.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

import '../cubit/roommate_profile_cubit.dart';
import '../cubit/roommate_profile_state.dart';

class RoommateSourceOfIncomePage extends StatefulWidget {
  final bool? showPopUp;
  final bool isEdit;
  const RoommateSourceOfIncomePage({
    super.key,
    required this.isEdit,
    this.showPopUp = false,
  });

  @override
  State<RoommateSourceOfIncomePage> createState() =>
      _RoommateSourceOfIncomePageState();
}

class _RoommateSourceOfIncomePageState
    extends State<RoommateSourceOfIncomePage> {
  final TextEditingController _monthlyIncomeController =
      TextEditingController();
  final TextEditingController _schoolNameController = TextEditingController();
  final TextEditingController _occupationSearchController =
      TextEditingController();

  // Focus nodes for keyboard navigation
  final FocusNode _monthlyIncomeFocusNode = FocusNode();
  final FocusNode _schoolNameFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  // Dropdown options - using existing app values (matching SourceOfIncomeType enum)
  final List<String> sourceOfIncomeOptions = [
    "Employed",
    "Self Employed",
    "Government Assistance",
    "Student - No Income",
    "Student - Supported by parents or osap",
  ];

  final List<String> creditScoreOptions = [
    "New To Canada",
    "350 - 399",
    "400 - 449",
    "450 - 499",
    "500 - 549",
    "550 - 599",
    "600 - 649",
    "650 - 699",
    "700 - 749",
    "750 - 799",
    "800+",
  ];

  // Additional dropdown options for different source of income types
  final List<String> serviceProvidedOptions = [
    "Professional services (eg., Accountant consultant, therapist)",
    "Trade & contracting (eg., electrician, painter, plumber)",
    "E-commerce (eg., shopify, amazon, drop shipping)",
    "Real estate (eg., Agent, investor property manager",
    "Marketing & media (eg., Social media manager, content creator)",
    "Health & wellness (Eg., Personal trainer, Therapist, esthetician)",
    "Transportation (eg., Uber, delivery driver, Courier)",
    "Tech & IT (eg., app developer, freelancer, IT services)",
    "creative services (eg., photographer, graphics designer, Social media)",
  ];
  final List<String> governmentProgramsOptions = [
    "Assistive Devices Program (ADP)",
    "Canada Pension Plan",
    "Canada Child Benefit (CCB)",
    "Canada Workers Benefit (CWB)",
    "CPP Disability (CCP-D)",
    "Employment Insurance (EI)",
    "Guaranteed Income Supplement (GIS)",
    "Indigenous Services Canada Income Assistance",
    "Legal Aid Ontario Support",
    "Ontario Disability Support Program (ODSP)",
    "Old Age Security (OAS)",
    "Ontario Child Benefit (OCB)",
    "Ontario Guaranteed Annual Income System",
    "Ontario Works (OW)",
    "Parental Leave Benefit",
    "Resettlement Assistance Program (For newcomers or refugees)",
    "Social Assistance (General/Welfare)",
    "Utility Relief (LEAP Program or Ontario Energy Support Program - OESP)",
    "Non Insured Health Benefits (NHB) Program",
    "Veterans Affairs Benefits",
  ];

  void _updateKeyboardVisibility() {
    final hasFocus =
        _monthlyIncomeFocusNode.hasFocus || _schoolNameFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _monthlyIncomeFocusNode.addListener(_updateKeyboardVisibility);
    _schoolNameFocusNode.addListener(_updateKeyboardVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.showPopUp != true) {
        _showGeneratingDialog();
      }
    });
    print("widget.showPopUp: ${widget.showPopUp}");
    // Initialize with existing values if any
    final state = context.read<RoommateProfileCubit>().state;
    _monthlyIncomeController.text = state.monthlyIncome ?? '';
    _schoolNameController.text = state.schoolName ?? '';

    // Clear invalid values that don't match the dropdown options
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<RoommateProfileCubit>();
      final currentState = cubit.state;

      // Clear source of income if it's not in the valid options
      if (currentState.sourceOfIncome != null &&
          !sourceOfIncomeOptions.contains(currentState.sourceOfIncome)) {
        cubit.updateSourceOfIncome(null);
      }

      // Clear occupation if it's not in the valid options
      if (currentState.occupation != null &&
          !occupationList.contains(currentState.occupation)) {
        cubit.updateOccupation(null);
      }

      // Clear credit score if it's not in the valid options
      if (currentState.creditScore != null &&
          !creditScoreOptions.contains(currentState.creditScore)) {
        cubit.updateCreditScore(null);
      }
    });
  }

  @override
  void dispose() {
    _monthlyIncomeController.dispose();
    _schoolNameController.dispose();
    _occupationSearchController.dispose();
    _monthlyIncomeFocusNode.removeListener(_updateKeyboardVisibility);
    _schoolNameFocusNode.removeListener(_updateKeyboardVisibility);
    _monthlyIncomeFocusNode.dispose();
    _schoolNameFocusNode.dispose();
    super.dispose();
  }

  void _syncControllersWithState(RoommateProfileState state) {
    // Only update controllers if they don't have focus (to avoid interfering with typing)
    if (!_monthlyIncomeFocusNode.hasFocus) {
      final currentText = _monthlyIncomeController.text;
      final stateText = state.monthlyIncome ?? '';
      if (currentText != stateText) {
        _monthlyIncomeController.text = stateText;
      }
    }
    if (!_schoolNameFocusNode.hasFocus) {
      final currentText = _schoolNameController.text;
      final stateText = state.schoolName ?? '';
      if (currentText != stateText) {
        _schoolNameController.text = stateText;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText:
            widget.isEdit
                ? AppLocalizations.of(context).roommateEditProfile
                : AppLocalizations.of(context).roommateProfile,
        onBack: () {
          Navigator.pop(context, false);
        },
      ),

      body: BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
        builder: (context, state) {
          // Sync controllers with state to show saved values
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _syncControllersWithState(state);
          });

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                // Source of Income Section
                _buildSectionTitle(
                  AppLocalizations.of(context).roommateSourceOfIncome,
                ),
                SizedBox(height: 8.h),
                _buildSectionHint(
                  AppLocalizations.of(context).roommateFinancialSourceHint,
                ),
                SizedBox(height: 4.h),
                DropdownButtonFormField2<String>(
                  value: state.sourceOfIncome,
                  isExpanded: true,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color:
                            state.sourceOfIncome != null
                                ? AppColors.lightText
                                : AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color:
                            state.sourceOfIncome != null
                                ? AppColors.lightText
                                : AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color:
                            state.sourceOfIncome != null
                                ? AppColors.lightText
                                : AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color:
                            state.sourceOfIncome != null
                                ? AppColors.lightText
                                : AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color:
                            state.sourceOfIncome != null
                                ? AppColors.lightText
                                : AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                  hint: Text(
                    AppLocalizations.of(context).roommateSelect,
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
                    final cubit = context.read<RoommateProfileCubit>();
                    cubit.updateSourceOfIncome(newValue);
                    // Clear dependent fields when source of income changes
                    cubit.updateOccupation(null);
                    cubit.updateServiceProvided(null);
                    cubit.updateGovernmentProgram(null);
                    cubit.updateSchoolName(null);
                    cubit.updateMonthlyIncome(null);
                    cubit.updateCreditScore(null);
                    // Clear the text controllers
                    _monthlyIncomeController.clear();
                    _schoolNameController.clear();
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
                if (state.sourceOfIncome != null) ...[
                  _buildConditionalFields(state),
                  SizedBox(height: 24.h),
                  // Credit Report Section
                  // _buildCreditReportSection(),
                  // SizedBox(height: 40.h),
                ],

                // Bottom spacing for button
              ],
            ),
          );
        },
      ),
      bottomNavigationBar:
          _isKeyboardVisible
              ? KeyboardToolbar(
                focusNodes: [_monthlyIncomeFocusNode, _schoolNameFocusNode],
              )
              : BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
                builder: (context, state) {
                  final cubit = context.read<RoommateProfileCubit>();
                  final isValid = cubit.isFinancialInfoValid;

                  return Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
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
                                      AppLocalizations.of(
                                        context,
                                      ).roommateApiIntegrationPending,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(50.r),
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).roommateAddAdditionalIncome,
                              width: 211.w,
                              height: 32.h,
                              borderWidth: 1.5,
                              fontStyle: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                              borderColor: AppColors.primaryColor,
                              textColor: AppColors.primaryColor,
                              backgroundColor: AppColors.textWhiteColor,
                              prefixIcon: Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primaryColor,
                                size: 20.sp,
                              ),
                            ),
                          ),
                        ),
                        if (widget.isEdit != true) ...[
                          Row(
                            children: [
                              // Skip button (30% width)
                              Expanded(
                                flex: 3,
                                child: AppCommonButton(
                                  height: 50.h,
                                  text: AppLocalizations.of(context).skip,
                                  onPressed: () {
                                    // Handle skip logic or navigate directly
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.roommateProfileSuccessView,
                                    );
                                  },
                                  borderColor: AppColors.primaryColor,
                                  backgroundColor: Colors.white,
                                  textColor: AppColors.primaryColor,
                                ),
                              ),

                              10.horizontalSpace,

                              // Save & Next button (70% width)
                              Expanded(
                                flex: 7,
                                child: AppCommonButton(
                                  height: 50.h,
                                  text:
                                      AppLocalizations.of(
                                        context,
                                      ).roommateSaveAndNext,
                                  onPressed:
                                      isValid
                                          ? () {
                                            showAdditionalIncomeDialog(context);
                                          }
                                          : () {}, // Disabled state
                                  borderColor:
                                      isValid
                                          ? AppColors.primaryColor
                                          : AppColors.lightGrayBorderColor,
                                  backgroundColor:
                                      isValid
                                          ? AppColors.primaryColor
                                          : AppColors.lightGrayBorderColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: PercentageStepIndicator(
                              currentStep: 1,
                              totalSteps: 5,
                              percentageCompleted: 50,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
    );
  }

  void showAdditionalIncomeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AppCommonBulletDialog(
            title:
                AppLocalizations.of(context).roommateTaxBenefitsDialogTitle,
            description:
                AppLocalizations.of(
                  context,
                ).roommateTaxBenefitsDialogDescription,
            bulletPoints: [
              AppLocalizations.of(context).roommateBenefitProvincialTerritorial,
              AppLocalizations.of(context).roommateBenefitCanadaChild,
              AppLocalizations.of(context).roommateBenefitCanadaWorkers,
              AppLocalizations.of(context).roommateBenefitClimateAction,
              AppLocalizations.of(context).roommateBenefitDisabilityTaxCredit,
              AppLocalizations.of(context).roommateBenefitEmploymentInsurance,
              AppLocalizations.of(context).roommateBenefitGstHstCredit,
              AppLocalizations.of(context).roommateBenefitOasGis,
            ],
            primaryButtonText:
                AppLocalizations.of(context).roommateAddAdditionalIncome,
            secondaryButtonText: AppLocalizations.of(context).skip,
            onPrimaryPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context).roommateApiIntegrationPending,
                    textAlign: TextAlign.center,
                  ),
                ),
              ); // Close the dialog
            },
            onSecondaryPressed: () {
              Navigator.pop(context);
              Navigator.of(
                context,
              ).pushNamed(AppRoutes.roommateProfileSuccessView);
            },
          ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyleSU.semiBold18(AppColors.primaryText));
  }

  Widget _buildSectionHint(String hint) {
    return Text(
      hint,
      style: AppTextStyleSU.regular14(AppColors.lightText, textHeight: 20 / 14),
    );
  }

  Widget _buildOccupationSection(RoommateProfileState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Occupation'),
        12.verticalSpace,
        _buildSectionHint('Job title or type of work'),
        SizedBox(height: 4.h),

        DropdownButtonFormField2<String>(
          value: state.occupation,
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
                color:
                    state.occupation != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.occupation != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.occupation != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.occupation != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.occupation != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
          ),
          hint: Text(
            'Select occupation',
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
            context.read<RoommateProfileCubit>().updateOccupation(newValue);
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
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        // Sync controllers with state to show saved values
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _syncControllersWithState(state);
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Monthly income'),
            12.verticalSpace,

            MyAccountTextField(
              controller: _monthlyIncomeController,
              focusNode: _monthlyIncomeFocusNode,

              labelText: "Gross income (before tax) CAD",
              labelTextSize: 14.sp,

              keyboardType: TextInputType.number,

              onChanged: (value) {
                context.read<RoommateProfileCubit>().updateMonthlyIncome(value);
              },
            ),
          ],
        );
      },
    );
  }

  // Widget _buildCreditScoreSection(RoommateProfileState state) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       _buildSectionTitle('Credit score'),
  //       12.verticalSpace,
  //       _buildSectionHint('Enter your current credit score'),
  //       4.verticalSpace,
  //       DropdownButtonFormField2<String>(
  //         value: state.creditScore,
  //         isExpanded: true,
  //         decoration: InputDecoration(
  //           contentPadding: const EdgeInsets.symmetric(vertical: 16),
  //           border: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(8.r),
  //             borderSide: BorderSide(
  //               color:
  //                   state.creditScore != null
  //                       ? AppColors.lightText
  //                       : AppColors.backButtonBorderColor,
  //               width: 1.5,
  //             ),
  //           ),
  //           enabledBorder: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(8.r),
  //             borderSide: BorderSide(
  //               color:
  //                   state.creditScore != null
  //                       ? AppColors.lightText
  //                       : AppColors.backButtonBorderColor,
  //               width: 1.5,
  //             ),
  //           ),
  //           focusedBorder: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(8.r),
  //             borderSide: BorderSide(
  //               color:
  //                   state.creditScore != null
  //                       ? AppColors.lightText
  //                       : AppColors.backButtonBorderColor,
  //               width: 1.5,
  //             ),
  //           ),
  //           errorBorder: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(8.r),
  //             borderSide: BorderSide(
  //               color:
  //                   state.creditScore != null
  //                       ? AppColors.lightText
  //                       : AppColors.backButtonBorderColor,
  //               width: 1.5,
  //             ),
  //           ),
  //           focusedErrorBorder: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(8.r),
  //             borderSide: BorderSide(
  //               color:
  //                   state.creditScore != null
  //                       ? AppColors.lightText
  //                       : AppColors.backButtonBorderColor,
  //               width: 1.5,
  //             ),
  //           ),
  //         ),
  //         hint: Text(
  //           'Select',
  //           style: AppTextStyleSU.regular16(AppColors.lightText),
  //         ),
  //         items:
  //             creditScoreOptions.map((String item) {
  //               return DropdownMenuItem<String>(
  //                 value: item,
  //                 child: Text(
  //                   item,
  //                   style: AppTextStyleSU.regular16(AppColors.primaryText),
  //                 ),
  //               );
  //             }).toList(),
  //         onChanged: (String? newValue) {
  //           context.read<RoommateProfileCubit>().updateCreditScore(newValue);
  //         },
  //         buttonStyleData: const ButtonStyleData(
  //           padding: EdgeInsets.only(right: 8),
  //         ),
  //         iconStyleData: const IconStyleData(
  //           icon: Icon(
  //             Icons.keyboard_arrow_down,
  //             color: AppColors.primaryColor,
  //           ),
  //           iconSize: 24,
  //         ),
  //         dropdownStyleData: DropdownStyleData(
  //           maxHeight: 300.h,
  //           decoration: BoxDecoration(
  //             borderRadius: BorderRadius.circular(15),
  //             color: Colors.white,
  //           ),
  //           elevation: 4,
  //           offset: const Offset(0, 0),
  //         ),
  //         menuItemStyleData: const MenuItemStyleData(
  //           padding: EdgeInsets.symmetric(horizontal: 16),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildConditionalFields(RoommateProfileState state) {
    switch (state.sourceOfIncome) {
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

  Widget _buildServiceProvidedSection(RoommateProfileState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Service Provided'),
        SizedBox(height: 8.h),
        _buildSectionHint('What kind of services do you provide?'),
        SizedBox(height: 12.h),
        DropdownButtonFormField2<String>(
          value: state.serviceProvided,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.serviceProvided != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.serviceProvided != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.serviceProvided != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.serviceProvided != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.serviceProvided != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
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
            context.read<RoommateProfileCubit>().updateServiceProvided(
              newValue,
            );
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

  Widget _buildGovernmentProgramSection(RoommateProfileState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Government assistant programs'),
        SizedBox(height: 8.h),
        _buildSectionHint('Choose applicable government assistance program'),
        SizedBox(height: 12.h),
        DropdownButtonFormField2<String>(
          value: state.governmentProgram,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.governmentProgram != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.governmentProgram != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.governmentProgram != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.governmentProgram != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color:
                    state.governmentProgram != null
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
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
            context.read<RoommateProfileCubit>().updateGovernmentProgram(
              newValue,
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
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        // Sync controllers with state to show saved values
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _syncControllersWithState(state);
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('School Name'),
            SizedBox(height: 8.h),
            _buildSectionHint('Enter your current school name'),
            SizedBox(height: 12.h),
            AppTextField(
              controller: _schoolNameController,
              focusNode: _schoolNameFocusNode,
              hintText: 'Enter school name',
              borderColor:
                  state.schoolName != null && state.schoolName!.isNotEmpty
                      ? AppColors.lightText
                      : AppColors.backButtonBorderColor,
              onChanged: (value) {
                context.read<RoommateProfileCubit>().updateSchoolName(value);
              },
            ),
          ],
        );
      },
    );
  }

  // Widget _buildCreditReportSection() {
  //   return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
  //     builder: (context, state) {
  //       return InkWell(
  //         borderRadius: BorderRadius.circular(24.r),
  //         onTap: () {
  //           // Show generating dialog
  //           CreditReportGeneratingDialog.show(
  //             context,
  //             onContinue: () {
  //               context.read<RoommateProfileCubit>().updateCreditReportOrdered(
  //                 true,
  //               );
  //             },
  //           );
  //         },
  //         child: Container(
  //           height: 72.h,
  //           padding: EdgeInsets.symmetric(horizontal: 8.w),
  //           decoration: BoxDecoration(
  //             border: Border.all(
  //               color: AppColors.disableButtonColor,
  //               width: 1.5.w,
  //             ),
  //             borderRadius: BorderRadius.circular(24.r),
  //           ),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             children: [
  //               Row(
  //                 children: [
  //                   Text(
  //                     "Credit report",
  //                     style: AppTextStyleSU.regular18(AppColors.primaryText),
  //                   ),
  //                 ],
  //               ),
  //               state.creditReportOrdered
  //                   ? Row(
  //                     children: [
  //                       Text(
  //                         "Pending",
  //                         style: AppTextStyleSU.regular12(
  //                           AppColors.lightText,
  //                         ).copyWith(fontStyle: FontStyle.italic),
  //                       ),
  //                       12.horizontalSpace,
  //                       Container(
  //                         height: 35,
  //                         width: 35,
  //                         decoration: BoxDecoration(
  //                           color: Colors.grey.shade300,
  //                           shape: BoxShape.circle,
  //                         ),
  //                         child: IconButton(
  //                           padding: EdgeInsets.all(0),
  //                           icon: Icon(
  //                             Icons.remove_red_eye_rounded,
  //                             color: Colors.black,
  //                             size: 20,
  //                           ),
  //                           onPressed: () {
  //                             if (state.creditReportOrdered) {
  //                               CreditReportPendingDialog.show(context);
  //                             }
  //                           },
  //                         ),
  //                       ),
  //                     ],
  //                   )
  //                   : Row(
  //                     children: [
  //                       // Text(
  //                       //   "Required",
  //                       //   style: AppTextStyleSU.regular12(
  //                       //     AppColors.errorColor,
  //                       //   ).copyWith(fontStyle: FontStyle.italic),
  //                       // ),
  //                       // 12.horizontalSpace,
  //                       Container(
  //                         padding: EdgeInsets.only(
  //                           top: 5.h,
  //                           bottom: 5.h,
  //                           left: 10.w,
  //                           right: 6.w,
  //                         ),
  //                         // padding: EdgeInsets.symmetric(
  //                         //   vertical: 5.h,
  //                         //   horizontal: 6.w,
  //                         // ),
  //                         decoration: BoxDecoration(
  //                           color: AppColors.primaryColor,
  //                           borderRadius: BorderRadius.circular(12.r),
  //                         ),
  //                         child: Row(
  //                           children: [
  //                             Text(
  //                               "Order Report",
  //                               style: AppTextStyleSU.semiBold14(
  //                                 AppColors.textWhiteColor,
  //                               ),
  //                             ),
  //                             8.horizontalSpace,
  //                             Container(
  //                               width: 34.w,
  //                               height: 30.h,
  //                               decoration: BoxDecoration(
  //                                 color: AppColors.textWhiteColor,
  //                                 borderRadius: BorderRadius.circular(8.r),
  //                                 // shape: BoxShape.circle, // circular shape
  //                               ),
  //                               alignment:
  //                                   Alignment.center, // center text inside
  //                               child: Padding(
  //                                 padding: EdgeInsets.all(4.w),
  //                                 child: Text(
  //                                   "\$19",
  //                                   style: AppTextStyleSU.semiBold14(
  //                                     AppColors.blackColor,
  //                                   ),
  //                                 ),
  //                               ),
  //                             ),
  //                             // Show Skip button only if credit score is selected

  //                             // Container(
  //                             //   padding: EdgeInsets.all(4.w),
  //                             //   decoration: BoxDecoration(
  //                             //     color: AppColors.textWhiteColor,
  //                             //     borderRadius: BorderRadius.circular(16.r),
  //                             //   ),
  //                             //   child: Text(
  //                             //     "\$19",
  //                             //     style: AppTextStyleSU.semiBold14(
  //                             //       AppColors.blackColor,
  //                             //     ),
  //                             //   ),
  //                             // ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  void _showGeneratingDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,

      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2), // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with close button
                  Padding(
                    padding: EdgeInsets.only(
                      top: 24.h,
                      right: 16.w,
                      left: 16.w,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 24.w, height: 24.h),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              "Generating....!",
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryText,
                              ),
                              textAlign:
                                  TextAlign.center, // centers text in Expanded
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            width: 24.w,
                            height: 24.h,
                            decoration: BoxDecoration(
                              color: Color(0xFF001D3D4D).withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              const Color(0xFF001D3D),
                              textHeight: 1.25,
                            ),
                            children: [
                              const TextSpan(text: "Your"),
                              TextSpan(
                                text: " credit report",
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              const TextSpan(
                                text:
                                    " is being generated. This may take a few moments. You can proceed, and once ready, it will be available in the ",
                              ),
                              TextSpan(
                                text: '"My Details"',
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              const TextSpan(text: ' page.'),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        // Property image in dialog
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Image.asset(
                            "assets/my_stays/creadit_report.png",
                            height: 239.h,
                            width: double.infinity,
                            fit: BoxFit.fill,
                          ),
                        ),
                        24.verticalSpace,
                        AppCommonButton(
                          height: 50,
                          width: double.infinity,
                          text: "Continue",
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          fontStyle: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                          backgroundColor: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
