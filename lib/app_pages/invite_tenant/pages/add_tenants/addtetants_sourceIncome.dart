import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_tenants/addtetants_sourceincome_step1.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_tenants/addtetants_sourceincome_step2.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_tenants/addtetants_sourceincome_step3.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_icome_cubit.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_income_state.dart';
import 'package:revun/common_widget/app_common_bullet_dialog.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../../common_widget/app_common_button_container.dart';
import '../../cubit/addtetant_sourceIcome_cubit.dart';
import '../../cubit/addtetants_sourceincome_state.dart';

// Income List and Add View
class AddtetantsSourceincomeView extends StatefulWidget {
  final bool? showStepIndicator;
  final int? initialStep;
  const AddtetantsSourceincomeView({
    super.key,
    this.showStepIndicator,
    this.initialStep,
  });

  @override
  State<AddtetantsSourceincomeView> createState() =>
      _AddtetantsSourceincomeViewState();
}

class _AddtetantsSourceincomeViewState
    extends State<AddtetantsSourceincomeView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantIncomeSourcesTitle,
        leading: InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 30.h,
            width: 30.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 30.h,
                width: 30.w,
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<
        AddTetantSourceOfIncomeCubit,
        AddTetantSourceOfIncomeState
      >(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      16.verticalSpace,
                      Text(
                        AppLocalizations.of(context).inviteTenantYourIncomeSources,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      16.verticalSpace,
                      // Show existing income sources
                      if (state.sourceOfIncomeList != null &&
                          state.sourceOfIncomeList!.isNotEmpty)
                        ...state.sourceOfIncomeList!.map(
                          (income) => _buildIncomeCard(income),
                        )
                      else
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.grey[100]!,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            AppLocalizations.of(context).inviteTenantNoIncomeSourcesYet,
                            style: AppTextStyleSU.regular14(Colors.grey[600]!),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
                // Add Additional Income Button
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: AppCommonButtonContainer(
                    onPressed: () {
                      // Navigate back to step 1 to add new income
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder:
                              (context) => AddTetantSourceOfIncomeView(
                                showStepIndicator: false,
                                initialStep: 1,
                              ),
                        ),
                      );
                    },
                    backgroundColor: AppColors.primaryColor,
                    text: AppLocalizations.of(context).inviteTenantAddAdditionalIncome,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                if (widget.showStepIndicator ?? true) ...[
                  16.verticalSpace,
                  HalfStepIndicator(
                    index: 6,
                    totalSteps: 10,
                  ), // Updated since we skip step 1
                  16.verticalSpace,
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildIncomeCard(dynamic income) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lightText.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8.r),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Income Source",
                style: AppTextStyleSU.semiBold14(AppColors.primaryText),
              ),
              Icon(
                Icons.check_circle,
                color: AppColors.primaryColor,
                size: 20.sp,
              ),
            ],
          ),
          8.verticalSpace,
          Text(
            "Type: ${income.type ?? 'N/A'}",
            style: AppTextStyleSU.regular12(AppColors.lightText),
          ),
          if (income.amount != null) ...[
            4.verticalSpace,
            Text(
              "Amount: \$${income.amount}",
              style: AppTextStyleSU.regular12(AppColors.lightText),
            ),
          ],
          if (income.frequency != null) ...[
            4.verticalSpace,
            Text(
              "Frequency: ${income.frequency}",
              style: AppTextStyleSU.regular12(AppColors.lightText),
            ),
          ],
        ],
      ),
    );
  }
}

class AddTetantSourceOfIncomeView extends StatefulWidget {
  final bool? showStepIndicator;
  final int? initialStep;
  final String? passedArgument;
  const AddTetantSourceOfIncomeView({
    super.key,
    this.showStepIndicator,
    this.initialStep,
    this.passedArgument,
  });

  @override
  State<AddTetantSourceOfIncomeView> createState() =>
      _AddTetantSourceOfIncomeViewState();
}

class _AddTetantSourceOfIncomeViewState
    extends State<AddTetantSourceOfIncomeView> {
  int _currentStep = 2; // Start from step 2 instead of step 1

  @override
  void initState() {
    context.read<SourceOfIncomeCubit>().init();
    if (widget.initialStep != null) {
      _currentStep = widget.initialStep!;
    }

    // Print the passed argument
    if (widget.passedArgument != null) {
      print(
        "Passed argument to AddTetantSourceOfIncomeView: ${widget.passedArgument}",
      );
    }

    super.initState();
  }

  // Method to set the current step (useful when navigating from separate views)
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

  void _goToPreviousStep() {
    if (_currentStep > 2) {
      // Changed from 1 to 2 since we start from step 2
      setState(() {
        _currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantSourceOfIncomeTitle,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: InkWell(
            onTap: () {
              NavigationService.goBack;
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
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0),
        child: BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
          builder: (context, state) {
            switch (_currentStep) {
              case 1:
                return AddTetantStep1SourceOfIncomeView(
                  showStepIndicator: widget.showStepIndicator ?? true,
                  onNext: _goToNextStep,
                );
              case 2:
                return AddTetantStep2SourceOfIncomeView(
                  showStepIndicator: widget.showStepIndicator ?? true,
                  onNext: _goToNextStep,
                  onPrevious: _goToPreviousStep,
                  passedArgument: widget.passedArgument,
                );
              case 3:
                return AddTetantsStep3SourceOfIncomeView(
                  showStepIndicator: widget.showStepIndicator ?? true,
                  passedArgument: widget.passedArgument,
                  onPrevious: _goToPreviousStep,
                  onComplete: () {
                    // Navigate to income list view
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder:
                            (context) => AddtetantsSourceincomeView(
                              showStepIndicator: false,
                            ),
                      ),
                    );
                  },
                );
              default:
                return AddTetantStep1SourceOfIncomeView(
                  showStepIndicator: widget.showStepIndicator ?? true,
                  onNext: _goToNextStep,
                );
            }
          },
        ),
      ),
    );
  }
}

class AddTetantSourceOfIncomeView2 extends StatefulWidget {
  final bool? showStepIndicator;
  const AddTetantSourceOfIncomeView2({super.key, this.showStepIndicator});

  @override
  State<AddTetantSourceOfIncomeView2> createState() =>
      _AddTetantSourceOfIncomeView2State();
}

class _AddTetantSourceOfIncomeView2State
    extends State<AddTetantSourceOfIncomeView2> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantSourceOfIncomeTitle,

        leading: InkWell(
          onTap: () {
            NavigationService.goBack();
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 30.h,
            width: 30.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 30.h,
                width: 30.w,
              ),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: AddTetantStep2SourceOfIncomeView(
          showStepIndicator: widget.showStepIndicator ?? true,
        ),
      ),
    );
  }
}

class AddTetantSourceOfIncomeView3 extends StatefulWidget {
  final String? passedArgument;
  final bool? showStepIndicator;
  const AddTetantSourceOfIncomeView3({
    super.key,
    this.showStepIndicator,
    this.passedArgument,
  });

  @override
  State<AddTetantSourceOfIncomeView3> createState() =>
      _AddTetantSourceOfIncomeView3State();
}

class _AddTetantSourceOfIncomeView3State
    extends State<AddTetantSourceOfIncomeView3> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantSourceOfIncomeTitle,
        leading: InkWell(
          onTap: () {
            print("back");
            // Navigate back to Step 2 of the main flow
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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: AddTetantsStep3SourceOfIncomeView(
          showStepIndicator: widget.showStepIndicator ?? true,
          passedArgument: widget.passedArgument,
        ),
      ),
    );
  }
}
