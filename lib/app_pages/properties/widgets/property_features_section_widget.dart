import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/properties/cubit/map_cubit.dart';
import 'package:rypm_app/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:rypm_app/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:rypm_app/app_pages/properties/widgets/feature_category_widget.dart';
import 'package:rypm_app/models/rental_preferences_model.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/debouncer.dart';

class PropertyFeaturesSectionWidget extends StatelessWidget {
  final Map<String, Map<String, String>> propertyFeatures;
  final bool Function(String) getFeatureValue;

  PropertyFeaturesSectionWidget({
    super.key,
    required this.propertyFeatures,
    required this.getFeatureValue,
  });
  final Debouncer _debouncer = Debouncer(milliseconds: 2000);

  int _getSelectedFeaturesCount(RentalPreferencesData? data) {
    if (data == null) return 0;

    int count = 0;
    // Count all boolean features that are true
    count += data.remoteGarage == true ? 1 : 0;
    count += data.visitorParking == true ? 1 : 0;
    count += data.parkingGarage == true ? 1 : 0;
    count += data.subwayAccess == true ? 1 : 0;
    count += data.busTransit == true ? 1 : 0;
    count += data.carWash == true ? 1 : 0;
    count += data.evChargingStation == true ? 1 : 0;
    count += data.bikeStorage == true ? 1 : 0;
    count += data.parkingSecurity == true ? 1 : 0;
    count += data.wheelchairAccess == true ? 1 : 0;
    count += data.barbecueArea == true ? 1 : 0;
    count += data.rooftopPatio == true ? 1 : 0;
    count += data.outdoorPool == true ? 1 : 0;
    count += data.outdoorGames == true ? 1 : 0;
    count += data.patio == true ? 1 : 0;
    count += data.childPlayArea == true ? 1 : 0;
    count += data.cabanas == true ? 1 : 0;
    count += data.firePit == true ? 1 : 0;
    count += data.jacuzzi == true ? 1 : 0;
    count += data.gardenLawn == true ? 1 : 0;
    count += data.sportsFacility == true ? 1 : 0;
    count += data.outdoorLight == true ? 1 : 0;
    count += data.fencing == true ? 1 : 0;
    count += data.meetingRoom == true ? 1 : 0;
    count += data.gym == true ? 1 : 0;
    count += data.gameRoom == true ? 1 : 0;
    // count += data.dataLibrary == true ? 1 : 0;
    count += data.billiardsRoom == true ? 1 : 0;
    count += data.steamRoom == true ? 1 : 0;
    count += data.basketball == true ? 1 : 0;
    count += data.indoorPool == true ? 1 : 0;
    count += data.pianoLounge == true ? 1 : 0;
    count += data.golfRange == true ? 1 : 0;
    count += data.yogaPilatesRoom == true ? 1 : 0;
    count += data.recRoom == true ? 1 : 0;
    count += data.partyRoom == true ? 1 : 0;
    count += data.movieRoom == true ? 1 : 0;
    count += data.whirlpool == true ? 1 : 0;
    count += data.sauna == true ? 1 : 0;
    count += data.tennis == true ? 1 : 0;
    count += data.bowlingAlley == true ? 1 : 0;
    count += data.miniBar == true ? 1 : 0;
    count += data.keylessEntry == true ? 1 : 0;
    count += data.buzzerSystem == true ? 1 : 0;
    count += data.onsiteStaff == true ? 1 : 0;
    count += data.elevator == true ? 1 : 0;
    count += data.securityOnsite == true ? 1 : 0;
    count += data.conciergeService == true ? 1 : 0;
    count += data.bicycleStorage == true ? 1 : 0;
    count += data.guestSuite == true ? 1 : 0;
    count += data.laundryFacility == true ? 1 : 0;
    count += data.lawnSnow == true ? 1 : 0;
    count += data.petSpa == true ? 1 : 0;
    count += data.centralHVAC == true ? 1 : 0;
    count += data.washerAndDryer == true ? 1 : 0;
    count += data.heatingAndAcUnit == true ? 1 : 0;
    count += data.waterHeaterTank == true ? 1 : 0;

    return count;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // InkWell(
            //   onTap: () => context.read<RentalPreferencesCubit>().togglePropertyFeatures(),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       Text(
            //         "Property Features",
            //         style: state.showPropertyFeatures ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.primaryText),
            //       ),
            //       Row(
            //         children: [
            //           if (state.showPropertyFeatures && _getSelectedFeaturesCount(state.data).toString().padLeft(2, '0') != "00") ...[
            //             Container(
            //               height: 24.h,
            //               width: 24.w,
            //               alignment: Alignment.center,
            //               decoration: BoxDecoration(
            //                 color: AppColors.backButtonBGColor,
            //                 borderRadius: BorderRadius.circular(8.r),
            //               ),
            //               child: Text(
            //                 _getSelectedFeaturesCount(state.data).toString().padLeft(2, '0'),
            //                 style: AppTextStyleSU.regular14(
            //                   AppColors.primaryText,
            //                 ),
            //               ),
            //             ),
            //           ],
            //           8.horizontalSpace,
            //           Container(
            //             height: 40.h,
            //             width: 40.w,
            //             alignment: Alignment.center,
            //             padding: EdgeInsets.all(6),
            //             decoration: BoxDecoration(
            //               color:state.showPropertyFeatures ? AppColors.backButtonBGColor : null,
            //               borderRadius: BorderRadius.circular(8),
            //             ),
            //             child: Icon(
            //               state.showPropertyFeatures
            //                   ? Icons.keyboard_arrow_up
            //                   : Icons.keyboard_arrow_down,
            //               color: AppColors.primaryColor,
            //             ),
            //           ),
            //         ],
            //       ),
            //     ],
            //   ),
            // ),
            if (state.showPropertyFeatures) ...[
              32.verticalSpace,
              ...propertyFeatures.entries.map(
                    (entry) => FeatureCategoryWidget(
                  category: entry.key,
                  featuresMap: entry.value,
                  getFeatureValue: getFeatureValue,
                  showAllMap: state.showAllFeatures,
                  isUtility: false,
                  onFeatureToggled: (featureName, isSelected) {
                    context.read<RentalPreferencesCubit>().toggleFeatureSelection(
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
                    context.read<RentalPreferencesCubit>().toggleShowAllFeatures(category);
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