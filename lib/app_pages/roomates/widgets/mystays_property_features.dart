import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/roomates/widgets/roomates_property_features_options.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MyStaysPropertyFeatures extends StatelessWidget {
  final String title;
  final Map<String, List<String>> propertyFeatures;

  const MyStaysPropertyFeatures({
    super.key,
    required this.title,
    required this.propertyFeatures,
  });

  int _getSelectedFeaturesCount(List<String> selectedFeatures) {
    return selectedFeatures.length;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                context.read<RoommateProfileCubit>().togglePropertyFeatures();
              },
              child: Row(
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  Spacer(),
                  Row(
                    children: [
                      // if (state.showPropertyFeatures) ...[
                      //   Container(
                      //     padding: EdgeInsets.all(6),
                      //     decoration: BoxDecoration(
                      //       color: AppColors.backButtonBGColor,
                      //       borderRadius: BorderRadius.circular(8.r),
                      //     ),
                      //     child: Text(
                      //       _getSelectedFeaturesCount(
                      //         state.selectedPropertyFeatures,
                      //       ).toString().padLeft(2, '0'),
                      //       style: AppTextStyleSU.regular14(
                      //         AppColors.primaryText,
                      //       ),
                      //     ),
                      //   ),
                      // ],
                      8.horizontalSpace,
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.backButtonBGColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          state.showPropertyFeatures
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (state.showPropertyFeatures) ...[
              16.verticalSpace,
              ...propertyFeatures.entries.map(
                (entry) => RoomatesFeatureCategoryWidget(
                  category: entry.key,
                  features: entry.value,
                  selectedFeatures: state.selectedPropertyFeatures,
                  showAllMap: state.showAllFeatures,
                  isUtility: false,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
