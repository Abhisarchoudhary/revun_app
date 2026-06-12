import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_ethnicity_page.dart';
import 'package:revun/app_pages/roomates/widgets/hero_image_overlay.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class RoommateReligiousViewsPage extends StatefulWidget {
  final bool? isEdit;
  const RoommateReligiousViewsPage({super.key, required this.isEdit});

  @override
  State<RoommateReligiousViewsPage> createState() =>
      _RoommateReligiousViewsPageState();
}

class _RoommateReligiousViewsPageState
    extends State<RoommateReligiousViewsPage> {
  // Religious views options
  final List<String> religiousViewsOptions = [
    'Atheist / Agnostic',
    'Buddhist',
    'Christian',
    'Catholic',
    'Hindu',
    'Jewish',
    'Muslim',
    'Only Spiritual',
    'Prefer not to say',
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
                      (context) => RoommateEthnicityPage(isEdit: widget.isEdit),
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
              imagePath: ImagePath.roommatePreferencesImage14,
              text: AppLocalizations.of(context).roommateShareYourBackground,
              blurIntensity: 15,
              height: 220,
            ),
            24.verticalSpace,

            // Religious Views Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).roommateReligiousViewsTitle,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  _buildReligiousViewsOptions(),
                ],
              ),
            ),

            // Space for bottom button
            40.verticalSpace,
          ],
        ),
      ),
      bottomNavigationBar:
          BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
            builder: (context, state) {
              final cubit = context.read<RoommateProfileCubit>();
              final isReligiousViewsSelected = state.religiousViews != null;
              final isButtonEnabled = isReligiousViewsSelected;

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
                                          (context) => RoommateEthnicityPage(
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

                  // Progress indicator
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: PercentageStepIndicator(
                      currentStep: 5,
                      totalSteps: 5,
                      percentageCompleted: 50,
                    ),
                  ),
                  20.verticalSpace,
                ],
              );
            },
          ),
    );
  }

  Widget _buildReligiousViewsOptions() {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: religiousViewsOptions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 3.4,
          ),
          itemBuilder: (context, index) {
            final option = religiousViewsOptions[index];
            final isSelected = state.religiousViews == option;

            return GestureDetector(
              onTap: () {
                context.read<RoommateProfileCubit>().updateReligiousViews(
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
