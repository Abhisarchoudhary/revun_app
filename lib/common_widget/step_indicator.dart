import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.index,
    required this.totalSteps,
    this.completedColor,
    this.pendingColor,
  });
  final int index;
  final int totalSteps;
  final Color? completedColor;
  final Color? pendingColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 5.w,
      children: List.generate(
        totalSteps,
        (stepIndex) => Expanded(
          child: Container(
            height: 4.h,
            decoration: BoxDecoration(
              color:
                  stepIndex + 1 <= index
                      ? completedColor ?? AppColors.newPrimaryColor
                      : pendingColor ?? AppColors.backButtonBorderColor,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
        ),
      ),
    );
  }
}

class HalfStepIndicator extends StatelessWidget {
  const HalfStepIndicator({
    super.key,
    required this.index,
    required this.totalSteps,
  }) : assert(
         totalSteps % 2 == 0,
         'Total steps must be even for HalfStepIndicator',
       );
  final int index;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        totalSteps ~/ 2,
        (stepIndex) => Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 2.5.w),
            height: 4.h,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.backButtonBorderColor,
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Row(
                children: [
                  // Left half
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            stepIndex * 2 + 1 <= index
                                ? AppColors.newPrimaryColor
                                : AppColors.backButtonBorderColor,
                        borderRadius:
                            stepIndex * 2 + 2 <= index
                                ? BorderRadius.horizontal(
                                  left: Radius.circular(6.r),
                                )
                                : BorderRadius.circular(6.r),
                      ),
                    ),
                  ),
                  // Right half
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            stepIndex * 2 + 2 <= index
                                ? AppColors.newPrimaryColor
                                : AppColors.backButtonBorderColor,
                        borderRadius:
                            stepIndex * 2 + 2 <= index
                                ? BorderRadius.horizontal(
                                  right: Radius.circular(6.r),
                                )
                                : BorderRadius.circular(6.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PercentageStepIndicator extends StatelessWidget {
  const PercentageStepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.percentageCompleted,
  });
  final int currentStep;
  final int totalSteps;
  final double percentageCompleted;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 5.w,
      children: List.generate(totalSteps, (stepIndex) {
        if (currentStep == stepIndex + 1) {
          return Expanded(
            child: Stack(
              children: [
                Container(
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.backButtonBorderColor,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentageCompleted / 100,
                  child: Container(
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.newPrimaryColor,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Expanded(
          child: Container(
            height: 4.h,
            decoration: BoxDecoration(
              color:
                  stepIndex + 1 < currentStep
                      ? AppColors.newPrimaryColor
                      : AppColors.backButtonBorderColor,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
        );
      }),
    );
  }
}

class CustomDivider extends StatelessWidget {
  const CustomDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0),
      child: Divider(
        thickness: 1,
        color: AppColors.backButtonBorderColor, // You can customize this color
      ),
    );
  }
}
