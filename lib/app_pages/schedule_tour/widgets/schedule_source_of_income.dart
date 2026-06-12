import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_state.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_bullet_dialog.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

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
  bool _isKeyboardVisible = false;

  /// Index of the income entry being edited, or null if adding new
  int? _editingIndex;

  /// When true, forces the form to show even when sourceOfIncomeList is not empty
  bool _showForm = false;

  /// Delete mode state
  bool _isDeleteMode = false;
  final Set<int> _selectedForDeletion = {};

  @override
  void initState() {
    super.initState();
    _monthlyIncomeFocusNode.addListener(_updateKeyboardVisibility);
    _schoolNameFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _monthlyIncomeFocusNode.hasFocus || _schoolNameFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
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

  @override
  Widget build(BuildContext context) {
    final cubitState = context.read<ScheduleTourCubit>().state;
    final bool isSummaryForAppBar =
        cubitState.sourceOfIncomeList.isNotEmpty &&
        cubitState.selectedSourceOfIncome == null &&
        !_showForm;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar:
          _isDeleteMode
              ? AppBar(
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.transparent,
                leading: IconButton(
                  icon: Icon(Icons.close, color: AppColors.primaryText),
                  onPressed: () {
                    setState(() {
                      _isDeleteMode = false;
                      _selectedForDeletion.clear();
                    });
                  },
                ),
                centerTitle: false,
                actions: [
                  Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: Center(
                      child: Text(
                        '${_selectedForDeletion.length} selected',
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                    ),
                  ),
                ],
              )
              : isSummaryForAppBar
              ? AppBar(
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.transparent,
                leading: IconButton(
                  icon: Padding(
                    padding: EdgeInsets.only(left: 4.0, bottom: 4.0),
                    child: SvgPicture.asset(
                      ImagePath.backThemeIcon,
                      height: 40.h,
                      width: 40.w,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: Text(
                  AppLocalizations.of(context).scheduleTourScheduleTitle,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _isDeleteMode = true;
                        _selectedForDeletion.clear();
                      });
                    },
                    icon: SvgPicture.string(
                      '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<foreignObject x="-5.33333" y="-5.33333" width="50.6667" height="50.6667"><div xmlns="http://www.w3.org/1999/xhtml" style="backdrop-filter:blur(2.67px);clip-path:url(#bgblur_0_30254_392980_clip_path);height:100%;width:100%"></div></foreignObject><circle data-figma-bg-blur-radius="5.33333" cx="20" cy="20" r="20" fill="white"/>
<path d="M17 11H23M11 14H29M27 14L26.2987 24.5193C26.1935 26.0975 26.1409 26.8867 25.8 27.485C25.4999 28.0118 25.0472 28.4353 24.5017 28.6997C23.882 29 23.0911 29 21.5093 29H18.4907C16.9089 29 16.118 29 15.4983 28.6997C14.9528 28.4353 14.5001 28.0118 14.2 27.485C13.8591 26.8867 13.8065 26.0975 13.7013 24.5193L13 14M18 18.5V23.5M22 18.5V23.5" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<defs>
<clipPath id="bgblur_0_30254_392980_clip_path" transform="translate(5.33333 5.33333)"><circle cx="20" cy="20" r="20"/>
</clipPath></defs>
</svg>
''',
                    ),
                  ),
                ],
              )
              : AppBarCommon(
                assetPath: ImagePath.backThemeIcon,
                titleText: AppLocalizations.of(context).scheduleTourScheduleTitle,
                iconHeight: 40,
                onBack: () {
                  Navigator.of(context).pop();
                },
              ),
      body: Stack(
        children: [
          BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
            builder: (context, state) {
              print(
                "state.selectedSourceOfIncome ===> ${state.selectedSourceOfIncome}",
              );

              final bool hasIncomes = state.sourceOfIncomeList.isNotEmpty;
              final bool isShowingSummary =
                  hasIncomes &&
                  state.selectedSourceOfIncome == null &&
                  !_showForm;
              bool validateOption = _validateForm(state);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    RichText(
                      text: TextSpan(
                        text: AppLocalizations.of(context).scheduleTourIncome,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.newPrimaryColor,
                        ),
                        children: [
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).scheduleTourDetailsSuffix,
                            style: AppTextStyleSU.semiBold24(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),

                    32.verticalSpace,

                    if (isShowingSummary || _isDeleteMode) ...[
                      // Show saved incomes list
                      ...state.sourceOfIncomeList.asMap().entries.map((entry) {
                        final index = entry.key;
                        final income = entry.value;
                        final occupation =
                            income['occupation'] ??
                            income['service_provided'] ??
                            income['government_program'] ??
                            '';
                        final sourceType =
                            income['source_of_income'] as String? ?? '';
                        final isSelected = _selectedForDeletion.contains(index);
                        return InkWell(
                          onTap: () {
                            if (_isDeleteMode) {
                              setState(() {
                                if (isSelected) {
                                  _selectedForDeletion.remove(index);
                                } else {
                                  _selectedForDeletion.add(index);
                                }
                              });
                            } else {
                              _editingIndex = index;
                              final cubit = context.read<ScheduleTourCubit>();
                              cubit.loadSourceOfIncomeForEditing(index);
                              final monthlyIncome = income['monthly_income'];
                              if (monthlyIncome != null) {
                                _monthlyIncomeController.text =
                                    '\$$monthlyIncome';
                              }
                              final schoolName = income['school_name'];
                              if (schoolName != null) {
                                _schoolNameController.text =
                                    schoolName.toString();
                              }
                            }
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Row(
                              children: [
                                if (_isDeleteMode) ...[
                                  Container(
                                    height: 24,
                                    width: 24,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      color:
                                          isSelected
                                              ? AppColors.newPrimaryColor
                                              : Colors.transparent,
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? AppColors.newPrimaryColor
                                                : AppColors.newPrimaryColor,
                                        width: 2,
                                      ),
                                    ),
                                    child:
                                        isSelected
                                            ? const Icon(
                                              Icons.check,
                                              size: 16,
                                              color: Colors.white,
                                            )
                                            : null,
                                  ),
                                  16.horizontalSpace,
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        occupation.toString(),
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.primaryText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      4.verticalSpace,
                                      Text(
                                        sourceType,
                                        style: AppTextStyleSU.regular14(
                                          AppColors.secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!_isDeleteMode)
                                  Icon(
                                    Icons.chevron_right,
                                    color: AppColors.primaryText,
                                    size: 24,
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ] else ...[
                      // Show the form
                      _buildSectionTitle(
                        AppLocalizations.of(context).scheduleTourSourceOfIncome,
                      ),
                      4.verticalSpace,
                      DropdownButtonFormField2<String>(
                        value: state.selectedSourceOfIncome,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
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
                              color: AppColors.fieldBorderColor,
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
                          AppLocalizations.of(context).scheduleTourSelect,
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
                          cubit.updateOccupation(null);
                          cubit.updateServiceProvided(null);
                          cubit.updateGovernmentProgram(null);
                          cubit.updateSchoolName(null);
                          cubit.updateMonthlyIncome(null);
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

                      if (state.selectedSourceOfIncome != null) ...[
                        _buildConditionalFields(state),
                        SizedBox(height: 24.h),
                      ],
                    ],
                    const Spacer(),
                    if (_isDeleteMode) ...[
                      // Delete Income button
                      if (_selectedForDeletion.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 22.h,
                          ),
                          child: Center(
                            child: AppCommonButtonContainer(
                              onPressed: () => _showDeleteConfirmation(context),
                              borderRadius: BorderRadius.circular(16.r),
                              text: AppLocalizations.of(context).scheduleTourDeleteIncome,
                              width: 152.w,
                              height: 48.h,
                              borderWidth: 1.5,
                              fontStyle: AppTextStyleSU.semiBold14(
                                AppColors.errorColor,
                              ),
                              borderColor: AppColors.errorColor,
                              textColor: AppColors.errorColor,
                              backgroundColor: AppColors.textWhiteColor,
                              prefixIcon: SvgPicture.string(
                                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.75 0.75H12.75M0.75 3.75H18.75M16.75 3.75L16.0487 14.2693C15.9435 15.8475 15.8909 16.6367 15.55 17.235C15.2499 17.7618 14.7972 18.1853 14.2517 18.4497C13.632 18.75 12.8411 18.75 11.2593 18.75H8.24065C6.65891 18.75 5.86803 18.75 5.24834 18.4497C4.70276 18.1853 4.25009 17.7618 3.94998 17.235C3.60911 16.6367 3.5565 15.8475 3.45129 14.2693L2.75 3.75M7.75 8.25V13.25M11.75 8.25V13.25" stroke="#EB1C26" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                width: 18,
                                height: 18,
                              ),
                              prefixIconPadding: EdgeInsets.only(right: 11),
                            ),
                          ),
                        ),
                    ] else ...[
                      // Additional Income button
                      if (state.selectedSourceOfIncome != null ||
                          isShowingSummary)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 22.h,
                          ),
                          child: Center(
                            child: AppCommonButtonContainer(
                              onPressed: () {
                                if (isShowingSummary) {
                                  _editingIndex = null;
                                  final cubit =
                                      context.read<ScheduleTourCubit>();
                                  cubit.updateSourceOfIncome(null);
                                  cubit.updateOccupation(null);
                                  cubit.updateServiceProvided(null);
                                  cubit.updateGovernmentProgram(null);
                                  cubit.updateSchoolName(null);
                                  cubit.updateMonthlyIncome(null);
                                  _monthlyIncomeController.clear();
                                  _schoolNameController.clear();
                                  _occupationSearchController.clear();
                                  setState(() {
                                    _showForm = true;
                                  });
                                } else {
                                  _addAdditionalIncome();
                                }
                              },
                              borderRadius: BorderRadius.circular(16.r),
                              text: AppLocalizations.of(context).scheduleTourAdditionalIncome,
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
                      // Buttons row
                      if (isShowingSummary)
                        AppCommonButton(
                          height: 50.h,
                          width: getScreenWidth() - 32,
                          text: AppLocalizations.of(context).scheduleTourContinue,
                          borderColor: Colors.transparent,
                          backgroundColor: AppColors.newPrimaryColor,
                          onPressed: () {
                            showAdditionalIncomeDialog(context);
                          },
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: AppCommonButton(
                                height: 50.h,
                                text: AppLocalizations.of(context).scheduleTourSkip,
                                onPressed: () {
                                  if (hasIncomes) {
                                    // Go back to summary without saving current form
                                    final cubit =
                                        context.read<ScheduleTourCubit>();
                                    cubit.updateSourceOfIncome(null);
                                    cubit.updateOccupation(null);
                                    cubit.updateServiceProvided(null);
                                    cubit.updateGovernmentProgram(null);
                                    cubit.updateSchoolName(null);
                                    cubit.updateMonthlyIncome(null);
                                    _monthlyIncomeController.clear();
                                    _schoolNameController.clear();
                                    _occupationSearchController.clear();
                                    _editingIndex = null;
                                    setState(() {
                                      _showForm = false;
                                    });
                                  } else {
                                    Navigator.of(context).pop();
                                    context
                                        .read<ScheduleTourCubit>()
                                        .continueToNextStep3(false);
                                  }
                                },
                                borderColor: Colors.transparent,
                                backgroundColor: Colors.white,
                                textColor: AppColors.newPrimaryColor,
                              ),
                            ),
                            10.horizontalSpace,
                            Expanded(
                              flex: 7,
                              child: AppCommonButton(
                                height: 50.h,
                                isDisabled: !validateOption,
                                text: AppLocalizations.of(context).scheduleTourContinue,
                                borderColor: Colors.transparent,
                                backgroundColor: AppColors.newPrimaryColor,
                                onPressed: () {
                                  if (state.selectedSourceOfIncome != null &&
                                      state.selectedSourceOfIncome !=
                                          "Government Assistance") {
                                    if (_editingIndex != null) {
                                      _saveEditedIncome(showForm: false);
                                    } else {
                                      _saveAndShowSummary();
                                    }
                                  } else {
                                    context
                                        .read<ScheduleTourCubit>()
                                        .addSourceOfIncomeMap();
                                    context
                                        .read<ScheduleTourCubit>()
                                        .callSourceOfIncomeApi();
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
                    ],
                    24.verticalSpace,
                  ],
                ),
              );
            },
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [_monthlyIncomeFocusNode, _schoolNameFocusNode],
              ),
            ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              AppLocalizations.of(context).scheduleTourDeleteSelectedIncome,
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
            content: Text(
              AppLocalizations.of(
                context,
              ).scheduleTourDeleteIncomeConfirmation,
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
              textAlign: TextAlign.center,
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            insetPadding: const EdgeInsets.symmetric(horizontal: 16),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actionsPadding: EdgeInsets.fromLTRB(60, 0, 60, 20),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  AppLocalizations.of(context).scheduleTourCancel,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  final cubit = this.context.read<ScheduleTourCubit>();
                  // Remove in reverse order to preserve indices
                  final sortedIndices =
                      _selectedForDeletion.toList()
                        ..sort((a, b) => b.compareTo(a));
                  for (final index in sortedIndices) {
                    cubit.removeSourceOfIncome(index);
                  }
                  setState(() {
                    _selectedForDeletion.clear();
                    _isDeleteMode = false;
                  });
                },
                child: Text(
                  AppLocalizations.of(context).scheduleTourDelete,
                  style: AppTextStyleSU.semiBold16(AppColors.errorColor),
                ),
              ),
            ],
          ),
    );
  }

  void _saveEditedIncome({required bool showForm}) {
    final cubit = context.read<ScheduleTourCubit>();
    final state = cubit.state;
    final data = {
      "source_of_income": state.selectedSourceOfIncome,
      "occupation": state.selectedOccupation,
      "start_date": "2021-01-15",
      "monthly_income":
          state.monthlyIncome != null
              ? double.parse(
                state.monthlyIncome!.replaceAll("\$", "").replaceAll(",", ""),
              )
              : null,
      "government_program": state.selectedGovernmentProgram,
      "service_provided": state.selectedServiceProvided,
    };
    cubit.updateSourceOfIncomeAt(_editingIndex!, data);
    _editingIndex = null;
    // Reset form fields and go back to summary
    cubit.updateSourceOfIncome(null);
    cubit.updateOccupation(null);
    cubit.updateServiceProvided(null);
    cubit.updateGovernmentProgram(null);
    cubit.updateSchoolName(null);
    cubit.updateMonthlyIncome(null);
    _monthlyIncomeController.clear();
    _schoolNameController.clear();
    _occupationSearchController.clear();
    setState(() {
      _showForm = showForm;
    });
  }

  void _saveAndShowSummary() {
    context.read<ScheduleTourCubit>().addSourceOfIncomeMap();
    final cubit = context.read<ScheduleTourCubit>();
    cubit.updateSourceOfIncome(null);
    cubit.updateOccupation(null);
    cubit.updateServiceProvided(null);
    cubit.updateGovernmentProgram(null);
    cubit.updateSchoolName(null);
    cubit.updateMonthlyIncome(null);
    _monthlyIncomeController.clear();
    _schoolNameController.clear();
    _occupationSearchController.clear();
    setState(() {
      _showForm = false;
    });
  }

  void _addAdditionalIncome() {
    context.read<ScheduleTourCubit>().addSourceOfIncomeMap();
    final cubit = context.read<ScheduleTourCubit>();
    cubit.updateSourceOfIncome(null);

    cubit.updateOccupation(null);
    cubit.updateServiceProvided(null);
    cubit.updateGovernmentProgram(null);
    cubit.updateSchoolName(null);
    cubit.updateMonthlyIncome(null);
    _monthlyIncomeController.clear();
    _schoolNameController.clear();
    _occupationSearchController.clear();
    setState(() {
      _showForm = true;
    });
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
            title:
                AppLocalizations.of(
                  context,
                ).scheduleTourTaxAndBenefitsDialogTitle,
            description:
                AppLocalizations.of(
                  context,
                ).scheduleTourTaxAndBenefitsDialogDescription,
            bulletPoints: [
              AppLocalizations.of(context).scheduleTourProvincialOrTerritorialBenefits,
              AppLocalizations.of(context).scheduleTourCanadaChildBenefit,
              AppLocalizations.of(context).scheduleTourCanadaWorkersBenefit,
              AppLocalizations.of(context).scheduleTourClimateActionIncentivePayment,
              AppLocalizations.of(context).scheduleTourDisabilityTaxCredit,
              AppLocalizations.of(context).scheduleTourEmploymentInsurance,
              AppLocalizations.of(context).scheduleTourGstHstCredit,
              AppLocalizations.of(context).scheduleTourOldAgeSecurity,
              AppLocalizations.of(context).scheduleTourGuaranteedIncomeSupplement,
            ],
            primaryButtonText:
                AppLocalizations.of(context).scheduleTourAdditionalIncomeButton,
            secondaryButtonText: AppLocalizations.of(context).scheduleTourSkip,
            onPrimaryPressed: () {
              Navigator.of(context).pop();
              _editingIndex = null;
              final cubit = context.read<ScheduleTourCubit>();
              cubit.updateSourceOfIncome(null);
              cubit.updateOccupation(null);
              cubit.updateServiceProvided(null);
              cubit.updateGovernmentProgram(null);
              cubit.updateSchoolName(null);
              cubit.updateMonthlyIncome(null);
              _monthlyIncomeController.clear();
              _schoolNameController.clear();
              _occupationSearchController.clear();
              setState(() {
                _showForm = true;
              });
            },
            onSecondaryPressed: () {
              Navigator.of(context).pop();
              context.read<ScheduleTourCubit>().callSourceOfIncomeApi();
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
        _buildSectionTitle(
          AppLocalizations.of(context).scheduleTourServiceProvided,
        ),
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
            AppLocalizations.of(context).scheduleTourSelect,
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
        _buildSectionTitle(
          AppLocalizations.of(context).scheduleTourGovernmentAssistantPrograms,
        ),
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
            AppLocalizations.of(context).scheduleTourSelect,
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
            _buildSectionTitle(
              AppLocalizations.of(context).scheduleTourSchoolName,
            ),
            4.verticalSpace,
            AppTextField(
              controller: _schoolNameController,
              focusNode: _schoolNameFocusNode,
              hintText: AppLocalizations.of(context).scheduleTourEnterSchoolName,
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
        _buildSectionTitle(AppLocalizations.of(context).scheduleTourOccupation),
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
                  hintText: AppLocalizations.of(context).scheduleTourSearchOccupation,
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
            AppLocalizations.of(context).scheduleTourSelect,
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
            _buildSectionTitle(
              AppLocalizations.of(context).scheduleTourMonthlyIncome,
            ),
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
              hintText: AppLocalizations.of(context).scheduleTourMonthlyIncomeHint,
              onChanged: (value) {
                context.read<ScheduleTourCubit>().updateMonthlyIncome(
                  _monthlyIncomeController.text,
                );
              },
            ),
            4.verticalSpace,
            _buildSectionHint(
              AppLocalizations.of(context).scheduleTourGrossIncomeBeforeTaxCad,
            ),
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
