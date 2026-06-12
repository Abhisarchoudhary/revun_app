import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/smoking-habits.dart';
import 'package:revun/app_pages/roomates/widgets/hero_image_overlay.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class RoommatePetBoundariesPage extends StatefulWidget {
  final bool? isEdit;
  const RoommatePetBoundariesPage({super.key, required this.isEdit});

  @override
  State<RoommatePetBoundariesPage> createState() =>
      _RoommatePetBoundariesPageState();
}

class _RoommatePetBoundariesPageState extends State<RoommatePetBoundariesPage> {
  // Pet boundaries options
  final List<String> petBoundariesOptions = [
    'In common areas',
    'Not comfortable',
    'Open to pet care',
    'Out of bedrooms',
  ];

  // Pet allergies options
  final List<String> petAllergiesOptions = [
    'Birds',
    'Cats',
    'Dogs',
    'Fish',
    'None',
    'Rabbits/rodents',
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
                          RoommateSmokingHabitsPage(isEdit: widget.isEdit),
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
              imagePath: ImagePath.roommatePreferencesImage8,
              text: AppLocalizations.of(context).roommatePetsLifestyleTitle,
              blurIntensity: 15,
              height: 220,
            ),
            24.verticalSpace,

            // Pet Boundaries Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).roommatePetBoundariesQuestion,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  _buildPetBoundariesOptions(),
                ],
              ),
            ),

            10.verticalSpace,
            CustomDivider(),
            10.verticalSpace,

            // Pet Allergies Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).roommatePetAllergiesQuestion,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  _buildPetAllergiesOptions(),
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
          final isPetBoundariesSelected =
              state.selectedPetBoundaries.isNotEmpty;
          final isPetAllergiesSelected = state.selectedPetAllergies.isNotEmpty;
          final isButtonEnabled =
              isPetBoundariesSelected && isPetAllergiesSelected;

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
                            // Call API to save preferences for pet boundaries
                            await cubit.saveRoommatePreferences(
                              pageType: 'roommate_pet_boundaries',
                            );

                            // Navigate to ethnicity page after API call
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => RoommateSmokingHabitsPage(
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
              //             width: double.infinity,
              //             text: "Save & Next",
              //             onPressed:
              //                 isButtonEnabled && !state.isSavingPreferences
              //                     ? () async {
              //                       // Call API to save preferences
              //                       await cubit.saveRoommatePreferences();

              //                       // Navigate to smoking habits page after API call
              //                       if (mounted) {
              //                         Navigator.push(
              //                           context,
              //                           MaterialPageRoute(
              //                             builder:
              //                                 (context) =>
              //                                     RoommateSmokingHabitsPage(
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
                  currentStep: 4,
                  totalSteps: 5,
                  percentageCompleted: 30,
                ),
              ),
              20.verticalSpace,
            ],
          );
        },
      ),
    );
  }

  Widget _buildPetBoundariesOptions() {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: petBoundariesOptions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 3.4,
          ),
          itemBuilder: (context, index) {
            final option = petBoundariesOptions[index];
            final isSelected = state.selectedPetBoundaries.contains(option);

            return GestureDetector(
              onTap: () {
                context
                    .read<RoommateProfileCubit>()
                    .updatePetBoundariesMultiple(option);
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

  Widget _buildPetAllergiesOptions() {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: petAllergiesOptions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 3.4,
          ),
          itemBuilder: (context, index) {
            final option = petAllergiesOptions[index];
            final isSelected = state.selectedPetAllergies.contains(option);

            return GestureDetector(
              onTap: () {
                context.read<RoommateProfileCubit>().updatePetAllergiesMultiple(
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
}
