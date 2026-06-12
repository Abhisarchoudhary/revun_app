import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/widgets/roomates_property_features_options.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class RoomatesIncludedUtilities extends StatelessWidget {
  final Map<String, List<String>> includedUtilities;

  const RoomatesIncludedUtilities({super.key, required this.includedUtilities});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                context.read<RoommateProfileCubit>().toggleIncludedUtilities();
              },
              child: Row(
                children: [
                  Text(
                    AppLocalizations.of(context).roommateIncludedUtilities,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.backButtonBGColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      state.showIncludedUtilities
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            if (state.showIncludedUtilities) ...[
              16.verticalSpace,
              ...includedUtilities.entries.map(
                (entry) => RoomatesFeatureCategoryWidget(
                  category: entry.key,
                  features: entry.value,
                  selectedFeatures: state.selectedIncludedUtilities,
                  showAllMap: state.showAllFeatures,
                  isUtility: true,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
