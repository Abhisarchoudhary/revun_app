import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class BottomButtonsWidget extends StatelessWidget {
  final VoidCallback? onSaveValues;

  const BottomButtonsWidget({super.key, this.onSaveValues});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        print("state.isClearAllActive ==> ${state.isClearAllActive}");
        return Row(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: state.isClearAllActive ? AppColors.newPrimaryColor : AppColors.disableButtonColor),
                ),
                child: TextButton(
                  onPressed: () {
                    if(!state.isClearAllActive) {
                      return;
                    }
                    FocusScope.of(context).unfocus();
                    // Clear all filters in RentalPreferencesCubit
                    context.read<RentalPreferencesCubit>().clearAllFilters();
                    context.read<RentalPreferencesCubit>().activateClearAllButtonToggle(false);
                    // Clear all filters in MapCubit
                    context.read<MapCubit>().updateFilterValues(
                      isClearFilter: true,
                      bedroom: null,
                      bathroom: null,
                      currentRangeValues: null,
                      selectedPropertyTypes: null,
                      parking: null,
                      moveInDate: null,
                    );

                    // Add delay to ensure state is cleared before navigation
                    Future.delayed(
                      Duration(milliseconds: 300),
                      () => NavigationService.goBack,
                    );
                  },
                  child: Text(
                    AppLocalizations.of(context).filterClearAll,
                    style: AppTextStyleSU.semiBold18(state.isClearAllActive ? AppColors.newPrimaryColor : AppColors.disableButtonColor),
                  ),
                ),
              ),
            ),
            16.horizontalSpace,
            Expanded(
              flex: 6,
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  color: AppColors.newPrimaryColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: TextButton(
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    // Save text field values before navigating
                    onSaveValues?.call();

                    // Save all current values to the cubit
                    context.read<RentalPreferencesCubit>().saveAllValues();

                    // Update MapCubit with all current values
                    context.read<MapCubit>().updateFilterValues(
                      isClearFilter: false,
                      bedroom: state.data?.bedrooms,
                      bathroom: state.data?.bathrooms,
                      currentRangeValues: RangeValues(
                        (state.data?.priceMin??0).toDouble(),
                        (state.data?.priceMax??0).toDouble(),
                      ),
                      parking: state.data?.parking,
                      selectedPropertyTypes: state.data?.propertyType,
                      moveInDate: state.data?.moveInDate,
                    );

                    // Call API with current filter values
                    context.read<MapCubit>().setFilterSelection(false,context);

                    // Add a small delay to ensure state is saved before navigation
                    Future.delayed(Duration(milliseconds: 100), () {
                      NavigationService.goBack;
                    });
                  },
                  child: Text(
                    'Show ${NumberFormat('#,##,###').format(context.watch<MapCubit>().state.propertiesModel?.totalCount??0)} Homes',
                    style: AppTextStyleSU.semiBold18(Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
