import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_preferences_step2_page.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/app_pages/roomates/widgets/hero_image_overlay.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart'
    show PercentageStepIndicator, CustomDivider;
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class RoommatePreferencesPage extends StatefulWidget {
  final bool? isEdit;
  const RoommatePreferencesPage({super.key, required this.isEdit});

  @override
  State<RoommatePreferencesPage> createState() =>
      _RoommatePreferencesPageState();
}

class _RoommatePreferencesPageState extends State<RoommatePreferencesPage> {
  // Work/Study setup options
  final List<String> workSetupOptions = [
    'Freelancer',
    'Hybrid',
    'I work a 9-5',
    'I work from home',
    'Night shifts',
    'Student',
  ];

  // Sleep schedule options
  final List<String> sleepScheduleOptions = ['Early bird', 'Night owl'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).roommatePreferences,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) =>
                          RoommatePreferencesStep2Page(isEdit: widget.isEdit),
                ),
              );
            },
            child: Text(
              AppLocalizations.of(context).skip,
              style: AppTextStyleSU.regular14(
                AppColors.primaryColor,
                isUnderline: true,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            HeroImageOverlay(
              imagePath: ImagePath.roommatePreferencesImage1,
              text: "",
              blurIntensity: 15,
              height: 220,
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).roommateWorkSetupQuestion,
                    style: AppTextStyleSU.semiBold18(
                      AppColors.primaryText,
                      textHeight: 24 / 18,
                    ),
                  ),
                  16.verticalSpace,
                  _buildWorkSetupOptions(),
                ],
              ),
            ),
            10.verticalSpace,
            CustomDivider(),
            10.verticalSpace,

            // Sleep Schedule Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).roommateSleepScheduleQuestion,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  _buildSleepScheduleOptions(),
                ],
              ),
            ),

            // Space for bottom button
            40.verticalSpace,
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<
        RoommateProfileCubit,
        RoommateProfileState
      >(
        builder: (context, state) {
          final cubit = context.read<RoommateProfileCubit>();
          final isWorkSetupSelected = state.selectedWorkSetups.isNotEmpty;
          final isSleepScheduleSelected =
              state.sleepSchedule != null && state.sleepSchedule!.isNotEmpty;
          final isButtonEnabled =
              isWorkSetupSelected && isSleepScheduleSelected;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Save & Next button
              Padding(
                padding: EdgeInsets.all(16.w),
                child: AppCommonButton(
                  width: double.infinity,
                  text: '',
                  onPressed:
                      isButtonEnabled && !state.isSavingPreferences
                          ? () async {
                            // Call API to save preferences
                            await cubit.saveRoommatePreferences();

                            // Navigate to ethnicity page after API call
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => RoommatePreferencesStep2Page(
                                        isEdit: widget.isEdit,
                                      ),
                                ),
                              );
                            }
                          }
                          : () {},
                  borderColor:
                      isButtonEnabled && !state.isSavingPreferences
                          ? AppColors.primaryColor
                          : AppColors.lightGrayBorderColor,
                  backgroundColor:
                      isButtonEnabled
                          ? AppColors.primaryColor
                          : AppColors.lightGrayBorderColor,
                  child:
                      state.isSavingPreferences
                          ? const LoadingIndicator()
                          : Text(
                            AppLocalizations.of(context).roommateSaveAndNext,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                ),
              ),

              // Padding(
              //   padding: EdgeInsets.all(16.w),
              //   child:
              //       state.isSavingPreferences
              //           ? Container(
              //             height: 50.h,
              //             width: double.infinity,
              //             decoration: BoxDecoration(
              //               color: AppColors.primaryColor,
              //               borderRadius: BorderRadius.circular(8.r),
              //             ),
              //             child: Center(
              //               child: Row(
              //                 mainAxisAlignment: MainAxisAlignment.center,
              //                 children: [
              //                   SizedBox(
              //                     width: 20.w,
              //                     height: 20.h,
              //                     child: CircularProgressIndicator(
              //                       strokeWidth: 2,
              //                       valueColor: AlwaysStoppedAnimation<Color>(
              //                         Colors.white,
              //                       ),
              //                     ),
              //                   ),
              //                   12.horizontalSpace,
              //                   Text(
              //                     "Saving...",
              //                     style: AppTextStyleSU.semiBold16(
              //                       Colors.white,
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //             ),
              //           )
              //           : AppCommonButton(
              //             height: 50.h,
              //             width: double.infinity,
              //             text: "Save & Next",
              //             onPressed:
              //                 isButtonEnabled && !state.isSavingPreferences
              //                     ? () async {
              //                       // Call API to save preferences
              //                       await cubit.saveRoommatePreferences();

              //                       // Navigate to second roommate preferences page after API call
              //                       if (mounted) {
              //                         Navigator.push(
              //                           context,
              //                           MaterialPageRoute(
              //                             builder:
              //                                 (context) =>
              //                                     RoommatePreferencesStep2Page(
              //                                       isEdit: widget.isEdit,
              //                                     ),
              //                           ),
              //                         );
              //                       }
              //                     }
              //                     : () {},
              //             borderColor:
              //                 isButtonEnabled && !state.isSavingPreferences
              //                     ? AppColors.primaryColor
              //                     : AppColors.lightGrayBorderColor,
              //             backgroundColor:
              //                 isButtonEnabled && !state.isSavingPreferences
              //                     ? AppColors.primaryColor
              //                     : AppColors.lightGrayBorderColor,
              //           ),
              // ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: PercentageStepIndicator(
                  currentStep: 3,
                  totalSteps: 5,
                  percentageCompleted: 60,
                ),
              ),

              20.verticalSpace,
            ],
          );
        },
      ),
    );
  }

  Widget _buildWorkSetupOptions() {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: workSetupOptions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 3.4,
          ),
          itemBuilder: (context, index) {
            final option = workSetupOptions[index];
            final isSelected = state.selectedWorkSetups.contains(option);

            return GestureDetector(
              onTap: () {
                context.read<RoommateProfileCubit>().updateWorkSetupMultiple(
                  option,
                );
              },
              child: Container(
                height: 48.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color:
                        isSelected ? AppColors.primaryColor : Colors.grey[300]!,
                    width: isSelected ? 1.3 : 1.0,
                  ),
                ),
                child: Center(
                  child: Text(
                    option,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular16(
                      isSelected
                          ? AppColors.primaryColor
                          : AppColors.primaryText,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSleepScheduleOptions() {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return Row(
          children:
              sleepScheduleOptions.map((option) {
                final isSelected = state.sleepSchedule == option;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      context.read<RoommateProfileCubit>().updateSleepSchedule(
                        option,
                      );
                    },
                    child: Container(
                      height: 48.h,
                      margin: EdgeInsets.only(
                        right: option == sleepScheduleOptions.first ? 8.w : 0,
                        left: option == sleepScheduleOptions.last ? 8.w : 0,
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(
                          color:
                              isSelected
                                  ? AppColors.primaryColor
                                  : Colors.grey[300]!,
                          width: isSelected ? 1.3 : 1.0,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          option,
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.regular16(
                            isSelected
                                ? AppColors.primaryColor
                                : AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
        );
      },
    );
  }
}
