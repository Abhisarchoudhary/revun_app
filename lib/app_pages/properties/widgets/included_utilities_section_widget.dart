import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:revun/app_pages/properties/widgets/feature_category_widget.dart';
import 'package:revun/models/rental_preferences_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/debouncer.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class IncludedUtilitiesSectionWidget extends StatelessWidget {
  final Map<String, Map<String, String>> includedUtilities;
  final bool Function(String) getFeatureValue;

  IncludedUtilitiesSectionWidget({
    super.key,
    required this.includedUtilities,
    required this.getFeatureValue,
  });

  int _getSelectedUtilitiesCount(RentalPreferencesData? data) {
    if (data == null) return 0;

    int count = 0;
    count += data.electricityNotCoveredByRent == true ? 1 : 0;
    count += data.waterNotCoveredByRent == true ? 1 : 0;
    count += data.gasNotCoveredByRent == true ? 1 : 0;
    count += data.hotWaterTankNotCoveredByRent == true ? 1 : 0;
    count += data.internetNotCoveredByRent == true ? 1 : 0;
    count += data.cableTvNotCoveredByRent == true ? 1 : 0;

    return count;
  }
  final Debouncer _debouncer = Debouncer(milliseconds: 2000);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => context.read<RentalPreferencesCubit>().toggleIncludedUtilities(),
              child: Row(
                children: [
                  Text(
                    AppLocalizations.of(context).includedUtilitiesTitle,
                    style: state.showIncludedUtilities ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                  Spacer(),
                  Row(
                    children: [
                      if (state.showIncludedUtilities && _getSelectedUtilitiesCount(state.data).toString().padLeft(2, '0') != "00") ...[
                        Container(
                          height: 24.h,
                          width: 24.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.backButtonBGColor,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            _getSelectedUtilitiesCount(state.data).toString().padLeft(2, '0'),
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                      ],
                      8.horizontalSpace,
                      Container(
                        height: 40.h,
                        width: 40.w,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: state.showIncludedUtilities ? AppColors.backButtonBGColor : null,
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
                ],
              ),
            ),
            if (state.showIncludedUtilities) ...[
              16.verticalSpace,
              ...includedUtilities.entries.map(
                    (entry) => FeatureCategoryWidget(
                  category: entry.key,
                  featuresMap: entry.value,
                  getFeatureValue: getFeatureValue,
                  showAllMap: state.showAllUtilities,
                  isUtility: true,
                  onFeatureToggled: (featureName, isSelected) {
                    context.read<RentalPreferencesCubit>().toggleUtilitySelection(
                      featureName,
                      isSelected,
                    );
                    _debouncer.run(() {
                      context.read<MapCubit>().setFilterSelection(false,context).then((value) {
                        context.read<MapCubit>().loadPropertiesList();
                      },);
                    },);
                  },
                  onToggleShowAll: (category) {
                    context.read<RentalPreferencesCubit>().toggleShowAllUtilities(category);
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}