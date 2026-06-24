import 'dart:ui';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_icome_cubit.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_income_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/keyboard_scroll.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../common_widget/app_common_bullet_dialog.dart';
import '../../common_widget/app_common_button.dart';
import '../../common_widget/app_common_button_container.dart';
import '../../routes/app_pages.dart';
import '../../utils/constants.dart' as constants;

part 'widgets/step2_source_of_income_view.dart';
part 'widgets/step3_source_of_income_view.dart';

class SourceOfIncomeView extends StatefulWidget {
  final bool? showStepIndicator;
  final bool hideContinueButton;

  /// When true, open directly on the add-income FORM instead of the summary,
  /// even though saved incomes already exist (used by the "Additional Income"
  /// button on the income list).
  final bool startInForm;

  const SourceOfIncomeView({
    super.key,
    this.showStepIndicator,
    this.hideContinueButton = false,
    this.startInForm = false,
  });

  @override
  State<SourceOfIncomeView> createState() => _SourceOfIncomeViewState();
}

class _SourceOfIncomeViewState extends State<SourceOfIncomeView> {
  int _currentStep = 2;

  /// When true, forces the form to show even when sourceOfIncomeList is not empty
  bool _showForm = false;

  /// Delete mode state
  bool _isDeleteMode = false;
  final Set<int> _selectedForDeletion = {};

  bool _isKeyboardVisible = false;
  List<FocusNode> _activeFocusNodes = const [];

  /// Submit handler of the currently shown form step (step2/step3), so the
  /// keyboard toolbar's "Done" can do the same thing as the bottom button.
  VoidCallback? _onKeyboardDone;

  void _onFocusNodesReady(List<FocusNode> nodes) {
    for (final n in _activeFocusNodes) {
      n.removeListener(_onFocusChanged);
    }
    _activeFocusNodes = nodes;
    for (final n in _activeFocusNodes) {
      n.addListener(_onFocusChanged);
    }
  }

  void _onFocusChanged() {
    final visible = _activeFocusNodes.any((n) => n.hasFocus);
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    for (final n in _activeFocusNodes) {
      n.removeListener(_onFocusChanged);
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Opened explicitly to add another income: show the form, not the summary.
    _showForm = widget.startInForm;
    final cubit = context.read<SourceOfIncomeCubit>();
    cubit.init();
    cubit.loadAllIncomeData();
  }

  void setCurrentStep(int step) {
    setState(() {
      _currentStep = step;
    });
  }

  void _goToNextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _resetFormAndShowList() {
    context.read<SourceOfIncomeCubit>().clearSelectedSource();

    // When opened from the income list purely to add one entry, go back to that
    // list (it auto-refreshes from the shared cubit) instead of showing THIS
    // view's own summary — otherwise two list pages stack up.
    if (widget.startInForm && mounted) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _showForm = false;
      _currentStep = 2;
    });
  }

  void _showContinueDialog() {
    showDialog(
      context: context,
      builder:
          (_) => AppCommonBulletDialog(
            title:
                AppLocalizations.of(
                  context,
                ).sourceIncomeIncludedTaxBenefitsTitle,
            description:
                AppLocalizations.of(
                  context,
                ).sourceIncomeIncludedTaxBenefitsDescription,
            bulletPoints: [
              AppLocalizations.of(
                context,
              ).sourceIncomeProvincialTerritorialBenefits,
              AppLocalizations.of(context).sourceIncomeCanadaChildBenefit,
              AppLocalizations.of(context).sourceIncomeCanadaWorkersBenefit,
              AppLocalizations.of(
                context,
              ).sourceIncomeClimateActionIncentivePayment,
              AppLocalizations.of(context).sourceIncomeDisabilityTaxCredit,
              AppLocalizations.of(context).sourceIncomeEmploymentInsurance,
              AppLocalizations.of(context).sourceIncomeGstHstCredit,
              AppLocalizations.of(context).sourceIncomeOldAgeSecurity,
              AppLocalizations.of(
                context,
              ).sourceIncomeGuaranteedIncomeSupplement,
            ],
            addition: true,
            primaryButtonText:
                AppLocalizations.of(context).sourceIncomeAdditionalIncomeButton,
            secondaryButtonText: AppLocalizations.of(context).sourceIncomeSkip,
            onPrimaryPressed: () {
              Navigator.of(context).pop();
              _startAddingNewIncome();
            },
            onSecondaryPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
              if (widget.showStepIndicator == true) {
                NavigationService.navigateTo(
                  AppRoutes.inviteTenantView,
                  arguments: true,
                );
              }
            },
          ),
    );
  }

  void _startAddingNewIncome() {
    context.read<SourceOfIncomeCubit>().clearSelectedSource();
    setState(() {
      _showForm = true;
      _currentStep = 2;
    });
  }

  void _showDeleteConfirmation() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogContext, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    8.verticalSpace,
                    Text(
                      AppLocalizations.of(
                        context,
                      ).sourceIncomeDeleteSelectedTitle,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    20.verticalSpace,
                    Text(
                      AppLocalizations.of(
                        context,
                      ).sourceIncomeDeleteSelectedConfirm,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 1.25,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: AppCommonButton(
                            height: 50,
                            text:
                                AppLocalizations.of(context).sourceIncomeCancel,
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                            },
                            fontStyle: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                            backgroundColor: AppColors.textWhiteColor,
                            borderColor: AppColors.textWhiteColor,
                            borderWidth: 1.5,
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: AppCommonButton(
                            height: 50,
                            text:
                                AppLocalizations.of(context).sourceIncomeDelete,
                            backgroundColor: AppColors.textWhiteColor,
                            borderColor: AppColors.textWhiteColor,
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              context
                                  .read<SourceOfIncomeCubit>()
                                  .deleteSelectedIncomes(
                                    context,
                                    _selectedForDeletion.toList(),
                                  );
                              setState(() {
                                _selectedForDeletion.clear();
                                _isDeleteMode = false;
                              });
                            },
                            fontStyle: AppTextStyleSU.semiBold18(
                              AppColors.errorColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    8.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getIncomeTypeLabel(SourceOfIncomeType type) {
    switch (type) {
      case SourceOfIncomeType.employed:
        return AppLocalizations.of(context).sourceIncomeTypeEmployed;
      case SourceOfIncomeType.selfEmployed:
        return AppLocalizations.of(context).sourceIncomeTypeSelfEmployed;
      case SourceOfIncomeType.governmentAssistance:
        return AppLocalizations.of(
          context,
        ).sourceIncomeTypeGovernmentAssistance;
      case SourceOfIncomeType.studentNoIncome:
        return AppLocalizations.of(context).sourceIncomeTypeStudentNoIncome;
      case SourceOfIncomeType.studentSupported:
        return AppLocalizations.of(context).sourceIncomeTypeStudentSupported;
    }
  }

  String _getIncomeDisplayName(SourceOfIncomeData income) {
    switch (income.sourceOfIncomeType) {
      case SourceOfIncomeType.employed:
        return income.occupation ??
            AppLocalizations.of(context).sourceIncomeUnknownEmployer;
      case SourceOfIncomeType.selfEmployed:
        return income.serviceProvider ??
            AppLocalizations.of(context).sourceIncomeSelfEmployedBusiness;
      case SourceOfIncomeType.governmentAssistance:
        return income.governmentProgram ??
            AppLocalizations.of(context).sourceIncomeGovernmentProgram;
      case SourceOfIncomeType.studentNoIncome:
      case SourceOfIncomeType.studentSupported:
        return income.schoolName ??
            AppLocalizations.of(context).sourceIncomeEducationalInstitution;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
      builder: (context, state) {
        final incomeList = state.sourceOfIncomeList ?? [];
        final bool hasIncomes = incomeList.isNotEmpty;
        final bool isShowingSummary =
            hasIncomes && state.sourceOfIncomeType == null && !_showForm;

        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: _buildAppBar(isShowingSummary),
          body: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child:
                    (isShowingSummary || _isDeleteMode)
                        ? _buildSummaryView(state, incomeList)
                        : _buildFormView(state, hasIncomes),
              ),
              if (_isKeyboardVisible && _activeFocusNodes.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: KeyboardToolbar(
                    inBottomNavigationBar: true,
                    focusNodes: _activeFocusNodes,
                    showSkip: false,
                    onDone: () => _onKeyboardDone?.call(),
                    doneLabel:
                        _currentStep == 3
                            ? AppLocalizations.of(context).sourceSave
                            : (state.sourceOfIncomeType ==
                                    SourceOfIncomeType.employed
                                ? AppLocalizations.of(context).sourceNext
                                : AppLocalizations.of(context).sourceSave),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(bool isShowingSummary) {
    if (_isDeleteMode) {
      return AppBar(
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
      );
    }

    if (isShowingSummary) {
      return AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: SvgIcon(
            assetPath: ImagePath.backThemeIcon,
            height: 40.h,
            width: 40.w,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context).sourceIncomeTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isDeleteMode = true;
                  _selectedForDeletion.clear();
                });
              },
              child: SizedBox(
                height: 24.h,
                width: 24.w,
                child: SvgIcon(assetPath: ImagePath.deleteIcon2),
              ),
            ),
          ),
        ],
      );
    }

    return CommonAppbar(
      title: AppLocalizations.of(context).sourceIncomeTitle,
      leading: InkWell(
        onTap: () {
          final incomeList =
              context.read<SourceOfIncomeCubit>().state.sourceOfIncomeList ??
              [];
          if (_showForm && incomeList.isNotEmpty) {
            _resetFormAndShowList();
          } else {
            Navigator.of(context).pop();
          }
        },
        borderRadius: BorderRadius.circular(50),
        child: SizedBox(
          height: 40.h,
          width: 40.w,
          child: Center(
            child: SvgIcon(
              assetPath: ImagePath.backThemeIcon,
              height: 40.h,
              width: 40.w,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryView(
    SourceOfIncomeState state,
    List<SourceOfIncomeData> incomeList,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        20.verticalSpace,
        Expanded(
          child: ListView.builder(
            itemCount: incomeList.length,
            itemBuilder: (context, index) {
              final income = incomeList[index];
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
                    // Edit this income
                    context.read<SourceOfIncomeCubit>().editIncomeSource(
                      income,
                      index,
                    );
                    setState(() {
                      _showForm = true;
                      _currentStep = 2;
                    });
                  }
                },
                onLongPress: () {
                  if (!_isDeleteMode) {
                    setState(() {
                      _isDeleteMode = true;
                      _selectedForDeletion.add(index);
                    });
                  }
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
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
                              color: AppColors.newPrimaryColor,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getIncomeDisplayName(income),
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            4.verticalSpace,
                            Text(
                              _getIncomeTypeLabel(income.sourceOfIncomeType),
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
            },
          ),
        ),
        if (_isDeleteMode) ...[
          if (_selectedForDeletion.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 22.h),
              child: Center(
                child: AppCommonButtonContainer(
                  onPressed: _showDeleteConfirmation,
                  borderRadius: BorderRadius.circular(16.r),
                  text: AppLocalizations.of(context).sourceIncomeDeleteIncome,
                  width: 152.w,
                  height: 48.h,
                  borderWidth: 1.5,
                  fontStyle: AppTextStyleSU.semiBold14(AppColors.errorColor),
                  borderColor: AppColors.errorColor,
                  textColor: AppColors.errorColor,
                  backgroundColor: AppColors.textWhiteColor,
                  prefixIcon: SvgIcon(
                    assetPath: ImagePath.deleteIcon2,
                    height: 20.h,
                    width: 20.w,
                    color: AppColors.errorColor,
                  ),
                ),
              ),
            ),
        ] else ...[
          Center(
            child: AppCommonButtonContainer(
              onPressed: _startAddingNewIncome,
              borderRadius: BorderRadius.circular(16.r),
              text: AppLocalizations.of(context).sourceIncomeAdditionalIncome,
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
            ),
          ),
          27.verticalSpace,
          if (!widget.hideContinueButton) ...[
            AppCommonButton(
              height: 50.h,
              width: double.infinity,
              text: AppLocalizations.of(context).sourceIncomeContinue,
              borderColor: Colors.transparent,
              backgroundColor: AppColors.newPrimaryColor,
              onPressed: () => _showContinueDialog(),
            ),
          ],
        ],
        24.verticalSpace,
      ],
    );
  }

  Widget _buildFormView(SourceOfIncomeState state, bool hasIncomes) {
    switch (_currentStep) {
      case 2:
        return Step2SourceOfIncomeView(
          showStepIndicator: widget.showStepIndicator ?? true,
          onNext: _goToNextStep,
          onComplete: _resetFormAndShowList,
          onFocusNodesReady: _onFocusNodesReady,
          onSubmitReady: (handler) => _onKeyboardDone = handler,
        );
      case 3:
        return Step3SourceOfIncomeView(
          showStepIndicator: widget.showStepIndicator ?? true,
          onComplete: _resetFormAndShowList,
          onFocusNodesReady: _onFocusNodesReady,
          onSubmitReady: (handler) => _onKeyboardDone = handler,
        );
      default:
        return Step2SourceOfIncomeView(
          showStepIndicator: widget.showStepIndicator ?? true,
          onNext: _goToNextStep,
          onComplete: _resetFormAndShowList,
          onFocusNodesReady: _onFocusNodesReady,
          onSubmitReady: (handler) => _onKeyboardDone = handler,
        );
    }
  }
}

class SourceOfIncomeView2 extends StatefulWidget {
  final bool? showStepIndicator;

  const SourceOfIncomeView2({super.key, this.showStepIndicator});

  @override
  State<SourceOfIncomeView2> createState() => _SourceOfIncomeView2State();
}

class _SourceOfIncomeView2State extends State<SourceOfIncomeView2> {
  bool _isKeyboardVisible = false;
  List<FocusNode> _activeFocusNodes = const [];

  void _onFocusNodesReady(List<FocusNode> nodes) {
    for (final n in _activeFocusNodes) {
      n.removeListener(_onFocusChanged);
    }
    _activeFocusNodes = nodes;
    for (final n in _activeFocusNodes) {
      n.addListener(_onFocusChanged);
    }
  }

  void _onFocusChanged() {
    final visible = _activeFocusNodes.any((n) => n.hasFocus);
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    for (final n in _activeFocusNodes) {
      n.removeListener(_onFocusChanged);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).sourceIncomeTitleLower,

        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
            // Navigate back to Step 2 of the main flow
            // Navigator.of(context).pushReplacement(
            //   MaterialPageRoute(
            //     builder: (context) {
            //       final view = SourceOfIncomeView(
            //         showStepIndicator: widget.showStepIndicator,
            //       );
            //       // Set the step to 2 when coming from Step 2
            //       WidgetsBinding.instance.addPostFrameCallback((_) {
            //         (view as dynamic).setCurrentStep(2);
            //       });
            //       return view;
            //     },
            //   ),
            // );
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 40.h,
            width: 40.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Step2SourceOfIncomeView(
              showStepIndicator: widget.showStepIndicator ?? true,
              onFocusNodesReady: _onFocusNodesReady,
            ),
          ),
          if (_isKeyboardVisible && _activeFocusNodes.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: KeyboardToolbar(
                inBottomNavigationBar: true,
                focusNodes: _activeFocusNodes,
                showSkip: false,
                doneLabel:
                    context
                                .watch<SourceOfIncomeCubit>()
                                .state
                                .sourceOfIncomeType ==
                            SourceOfIncomeType.employed
                        ? AppLocalizations.of(context).sourceNext
                        : AppLocalizations.of(context).sourceSave,
              ),
            ),
        ],
      ),
    );
  }
}

class SourceOfIncomeView3 extends StatefulWidget {
  final bool? showStepIndicator;

  const SourceOfIncomeView3({super.key, this.showStepIndicator});

  @override
  State<SourceOfIncomeView3> createState() => _SourceOfIncomeView3State();
}

class _SourceOfIncomeView3State extends State<SourceOfIncomeView3> {
  bool _isKeyboardVisible = false;
  List<FocusNode> _activeFocusNodes = const [];

  void _onFocusNodesReady(List<FocusNode> nodes) {
    for (final n in _activeFocusNodes) {
      n.removeListener(_onFocusChanged);
    }
    _activeFocusNodes = nodes;
    for (final n in _activeFocusNodes) {
      n.addListener(_onFocusChanged);
    }
  }

  void _onFocusChanged() {
    final visible = _activeFocusNodes.any((n) => n.hasFocus);
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    for (final n in _activeFocusNodes) {
      n.removeListener(_onFocusChanged);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).sourceIncomeTitle,
        leading: InkWell(
          onTap: () {
            // Just pop back to the existing Step 2 page already sitting below
            // this route. Pushing a fresh SourceOfIncomeView here would stack a
            // duplicate Step 2 on top of the original, so repeated forward/back
            // trips pile up stale Step 2 pages.
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 40.h,
            width: 40.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Step3SourceOfIncomeView(
              showStepIndicator: widget.showStepIndicator ?? true,
              onFocusNodesReady: _onFocusNodesReady,
            ),
          ),
          if (_isKeyboardVisible && _activeFocusNodes.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: KeyboardToolbar(
                inBottomNavigationBar: true,
                focusNodes: _activeFocusNodes,
                showSkip: false,
                doneLabel: AppLocalizations.of(context).sourceSave,
              ),
            ),
        ],
      ),
    );
  }
}
