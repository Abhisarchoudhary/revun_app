import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class CounterSectionWidget extends StatelessWidget {
  final String title;
  final String value;
  final Function(String) onChanged;

  const CounterSectionWidget({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Parse current value
    int currentValue =
        int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

    // Show "All" if value is 0 or less, otherwise show 2-digit format
    String displayValue =
        (currentValue <= 0)
            ? AppLocalizations.of(context).counterAll
            : currentValue.toString().padLeft(2, '0');

    return Row(
      children: [
        Text(title, style: AppTextStyleSU.regular18(AppColors.primaryText)),
        Spacer(),
        Container(
          height: 56.h,
          width: 180.w,
          // decoration: BoxDecoration(
          //   borderRadius: BorderRadius.circular(8.r),
          //   border: Border.all(color: AppColors.outlineBorderColor),
          // ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCounterButton(currentValue <= 0 ? ImagePath.disabledMinusIcon : ImagePath.minusIcon, () {
                  if (currentValue > 1) {
                    onChanged("${currentValue - 1}");
                  } else if (currentValue == 1) {
                    onChanged("0"); // Go to "All"
                  }
                }),
                Container(
                  width: 60.w,
                  height: 40.h,
                  alignment: Alignment.center,
                  child: Text(
                    displayValue,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
                _buildCounterButton(ImagePath.plusIcon, () {
                  if (currentValue == 0) {
                    onChanged("1"); // Go from "All" to "01"
                  } else if (currentValue < 10) {
                    onChanged("${currentValue + 1}");
                  }
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCounterButton(String assetPath, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: SvgIcon(assetPath: assetPath,
          width: 32.w,
          height: 32.h,
        ),
      ),
    );
  }
}

class BedroomBathroomParkingSectionWidget extends StatelessWidget {
  const BedroomBathroomParkingSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        return Column(
          children: [
            CounterSectionWidget(
              title: AppLocalizations.of(context).counterBedrooms,
              value: state.data?.bedrooms ?? '',
              onChanged:
                  (value) => context
                      .read<RentalPreferencesCubit>()
                      .updateBedroomCount(value),
            ),
            24.verticalSpace,
            CounterSectionWidget(
              title: AppLocalizations.of(context).counterBathrooms,
              value: state.data?.bathrooms ?? '',
              onChanged:
                  (value) => context
                      .read<RentalPreferencesCubit>()
                      .updateBathroomCount(value),
            ),
            24.verticalSpace,
            CounterSectionWidget(
              title: AppLocalizations.of(context).counterParking,
              value: state.data?.parking ?? '',
              onChanged:
                  (value) => context
                      .read<RentalPreferencesCubit>()
                      .updateParkingCount(value),
            ),
          ],
        );
      },
    );
  }
}
