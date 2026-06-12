import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_preferences_page1.dart';
import 'package:revun/app_pages/roomates/widgets/hero_image_overlay.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class RoommatePreferencesStep2Page extends StatefulWidget {
  final bool? isEdit;
  const RoommatePreferencesStep2Page({super.key, required this.isEdit});

  @override
  State<RoommatePreferencesStep2Page> createState() =>
      _RoommatePreferencesStep2PageState();
}

class _RoommatePreferencesStep2PageState
    extends State<RoommatePreferencesStep2Page> {
  // Lifestyle preferences options
  final List<String> lifestyleOptions = [
    'Flexible',
    'Independent',
    'Mostly quiet',
    'Open to hang out',
  ];

  // Cleanliness preferences options
  final List<String> cleanlinessOptions = [
    'Active / outdoors',
    'Chill at home',
    'Flexible',
    'Party / nightlife',
  ];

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
                          RoommatePreferencesPage1(isEdit: widget.isEdit),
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
            // Hero Image
            HeroImageOverlay(
              imagePath: ImagePath.roommatePreferencesImage2,
              text: AppLocalizations.of(context).roommatePrefDayToDay,
              blurIntensity: 15,
              height: 220,
            ),
            24.verticalSpace,
            // Lifestyle Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).roommatePrefWeekdayVibe,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  _buildLifestyleOptions(),
                ],
              ),
            ),

            10.verticalSpace,
            CustomDivider(),
            10.verticalSpace,

            // Cleanliness Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).roommatePrefWeekendVibe,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  _buildCleanlinessOptions(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<
        RoommateProfileCubit,
        RoommateProfileState
      >(
        builder: (context, state) {
          final cubit = context.read<RoommateProfileCubit>();
          final isLifestyleSelected = state.selectedLifestyles.isNotEmpty;
          final isCleanlinessSelected =
              state.cleanliness != null && state.cleanliness!.isNotEmpty;
          final isButtonEnabled = isLifestyleSelected && isCleanlinessSelected;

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
                                      (context) => RoommatePreferencesPage1(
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
                            AppLocalizations.of(context).roommatePrefSaveAndNext,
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
              //             width: double.infinity,
              //             text: "Save & Next",
              //             onPressed:
              //                 isButtonEnabled && !state.isSavingPreferences
              //                     ? () async {
              //                       // Call API to save preferences
              //                       await cubit.saveRoommatePreferences();

              //                       // Navigate to next page after API call
              //                       if (mounted) {
              //                         Navigator.push(
              //                           context,
              //                           MaterialPageRoute(
              //                             builder:
              //                                 (context) =>
              //                                     RoommatePreferencesPage1(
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

              // Progress indicator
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

  Widget _buildLifestyleOptions() {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: lifestyleOptions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 3.4,
          ),
          itemBuilder: (context, index) {
            final option = lifestyleOptions[index];
            final isSelected = state.selectedLifestyles.contains(option);

            return GestureDetector(
              onTap: () {
                context.read<RoommateProfileCubit>().updateLifestyleMultiple(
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

  Widget _buildCleanlinessOptions() {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: cleanlinessOptions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 3.4,
          ),
          itemBuilder: (context, index) {
            final option = cleanlinessOptions[index];
            final isSelected = state.cleanliness == option;

            return GestureDetector(
              onTap: () {
                context.read<RoommateProfileCubit>().updateCleanliness(option);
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
}
