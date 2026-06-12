import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../cubit/roommate_profile_cubit.dart';
import '../cubit/roommate_profile_state.dart';

class RoommateProfile extends StatelessWidget {
  const RoommateProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).roommateProfileTitle,
      ),
      body: BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,

                // Main heading
                Text(
                  AppLocalizations.of(context).roommateWhosMovingIn,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                ),

                12.verticalSpace,

                // Subtitle
                Text(
                  AppLocalizations.of(context).roommateMovingInSubtitle,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),

                32.verticalSpace,

                // Single occupant option
                _buildOccupantOption(
                  title: AppLocalizations.of(context).roommateJustYouMovingIn,
                  subtitle: AppLocalizations.of(context).roommateSingleOccupant,
                  svgIcon: ImagePath.singleOccupants,
                  isSelected: state.occupantType == "single",
                  onTap: () {
                    context.read<RoommateProfileCubit>().updateOccupantType(
                      "single",
                    );
                  },
                ),

                24.verticalSpace,

                // Multiple occupants - Group option
                _buildOccupantOption(
                  title: AppLocalizations.of(context).roommateAddCoOccupants,
                  subtitle:
                      AppLocalizations.of(context).roommateMultipleOccupantsGroup,
                  svgIcon: ImagePath.multipleOccupants,
                  isSelected: state.occupantType == "multiple_group",
                  onTap: () {
                    context.read<RoommateProfileCubit>().updateOccupantType(
                      "multiple_group",
                    );
                  },
                ),

                24.verticalSpace,

                // Multiple occupants - Family option
                _buildOccupantOption(
                  title: AppLocalizations.of(context).roommateAddCoOccupantsNext,
                  subtitle: AppLocalizations.of(
                    context,
                  ).roommateMultipleOccupantsFamily,
                  svgIcon: ImagePath.multipleOccupants,
                  isSelected: state.occupantType == "multiple_family",
                  onTap: () {
                    context.read<RoommateProfileCubit>().updateOccupantType(
                      "multiple_family",
                    );
                  },
                ),

                100.verticalSpace, // Space for bottom button
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<
        RoommateProfileCubit,
        RoommateProfileState
      >(
        builder: (context, state) {
          final isOccupantTypeSelected = state.occupantType != null;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Save & Next button
              Padding(
                padding: EdgeInsets.all(16.w),
                child: AppCommonButton(
                  height: 50.h,
                  width: double.infinity,

                  text: AppLocalizations.of(context).roommateSaveAndNext,
                  onPressed:
                      isOccupantTypeSelected
                          ? () {
                            if (state.occupantType == "single") {
                              // Navigate to upload picture page for single occupant
                              Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.uploadPictureView);
                            } else {
                              // Navigate to occupants details page for multiple occupants
                              Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.occupantsDetailsView);
                            }
                          }
                          : () {},
                  borderColor:
                      isOccupantTypeSelected
                          ? AppColors.primaryColor
                          : AppColors.lightGrayBorderColor,
                  backgroundColor:
                      isOccupantTypeSelected
                          ? AppColors.primaryColor
                          : AppColors.lightGrayBorderColor,
                ),
              ),

              // Progress indicator
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: PercentageStepIndicator(
                  currentStep: 1,
                  totalSteps: 5,
                  percentageCompleted: 40,
                ),
              ),
              20.verticalSpace,
            ],
          );
        },
      ),
    );
  }

  Widget _buildOccupantOption({
    required String title,
    required String subtitle,
    required String svgIcon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyleSU.regular14(AppColors.lightText)),

        8.verticalSpace,

        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    isSelected
                        ? AppColors.primaryColor
                        : AppColors.lightGrayBorderColor,
                width: isSelected ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                SvgIcon(assetPath: svgIcon, height: 24.w, width: 24.w),

                12.horizontalSpace,

                Text(
                  subtitle,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
