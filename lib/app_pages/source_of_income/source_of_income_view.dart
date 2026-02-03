import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/app_pages/source_of_income/cubit/source_of_icome_cubit.dart';
import 'package:rypm_app/app_pages/source_of_income/cubit/source_of_income_state.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/loading_indicator.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../../common_widget/app_common_button_container.dart';
import '../../common_widget/currency_Input_formatter.dart';
import '../../routes/app_pages.dart';
import '../../utils/constants.dart' as constants;

part 'widgets/step2_source_of_income_view.dart';
part 'widgets/step3_source_of_income_view.dart';

class SourceOfIncomeView extends StatefulWidget {
  final bool? showStepIndicator;
  const SourceOfIncomeView({super.key, this.showStepIndicator});

  @override
  State<SourceOfIncomeView> createState() => _SourceOfIncomeViewState();
}

class _SourceOfIncomeViewState extends State<SourceOfIncomeView> {
  int _currentStep = 2; // Start from step 2 instead of step 1

  @override
  void initState() {
    context.read<SourceOfIncomeCubit>().init();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: "Source of Income",
        leading: InkWell(
          onTap: () {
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
        padding: const EdgeInsets.symmetric(horizontal: 14.0),
        child: BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
          builder: (context, state) {
            switch (_currentStep) {
              case 2:
                return Step2SourceOfIncomeView(
                  showStepIndicator: widget.showStepIndicator ?? true,
                  onNext: _goToNextStep,
                );
              case 3:
                return Step3SourceOfIncomeView(
                  showStepIndicator: widget.showStepIndicator ?? true,

                  onComplete: () {
                    // Navigate to income list view
                    // Navigator.of(context).pushReplacement(
                    //   MaterialPageRoute(
                    //     builder:
                    //         (context) =>
                    //             IncomeListAndAddView(showStepIndicator: false),
                    //   ),
                    // );
                  },
                );
              default:
                return Step2SourceOfIncomeView(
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

class SourceOfIncomeView2 extends StatefulWidget {
  final bool? showStepIndicator;
  const SourceOfIncomeView2({super.key, this.showStepIndicator});

  @override
  State<SourceOfIncomeView2> createState() => _SourceOfIncomeView2State();
}

class _SourceOfIncomeView2State extends State<SourceOfIncomeView2> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: "Source of income",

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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Step2SourceOfIncomeView(
          showStepIndicator: widget.showStepIndicator ?? true,
        ),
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: "Source of Income",
        leading: InkWell(
          onTap: () {
            // Navigate back to Step 2 of the main flow
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) {
                  final view = SourceOfIncomeView(
                    showStepIndicator: widget.showStepIndicator,
                  );
                  // Set the step to 2 when coming from Step 3
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    (view as dynamic).setCurrentStep(2);
                  });
                  return view;
                },
              ),
            );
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
        child: Step3SourceOfIncomeView(
          showStepIndicator: widget.showStepIndicator ?? true,
        ),
      ),
    );
  }
}
