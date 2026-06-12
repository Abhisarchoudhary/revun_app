import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class RoomatesFeatureCategoryWidget extends StatelessWidget {
  final String category;
  final List<String> features;
  final List<String> selectedFeatures;
  final Map<String, bool> showAllMap;
  final bool isUtility;

  const RoomatesFeatureCategoryWidget({
    super.key,
    required this.category,
    required this.features,
    required this.selectedFeatures,
    required this.showAllMap,
    this.isUtility = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        bool showAll = showAllMap[category] ?? false;
        List<String> displayFeatures =
            showAll ? features : features.take(4).toList();
        bool hasMoreFeatures = features.length > 4;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            category == 'Included Utilities'
                ? const SizedBox.shrink()
                : Text(
                    category,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
            16.verticalSpace,
            GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: displayFeatures.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10.h,
                crossAxisSpacing: 18.w,
                childAspectRatio: 3.4,
              ),
              itemBuilder: (context, index) {
                final feature = displayFeatures[index];
                bool isSelected = selectedFeatures.contains(feature);

                return GestureDetector(
                  onTap: () {
                    if (isUtility) {
                      context
                          .read<RoommateProfileCubit>()
                          .updateIncludedUtility(feature);
                    } else {
                      context
                          .read<RoommateProfileCubit>()
                          .updatePropertyFeature(feature);
                    }
                  },
                  child: Container(
                    height: 48.h,
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(48.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryColor
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          height: 32.h,
                          width: 32.w,
                          alignment: Alignment.center,
                          child: SvgIcon(
                            assetPath: _getIconForFeature(feature),
                            height: 30.8.h,
                            width: 30.8.w,
                          ),
                        ),
                        10.horizontalSpace,
                        Expanded(
                          child: Text(
                            feature,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ).copyWith(height: 18 / 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (hasMoreFeatures) ...[
              30.verticalSpace,
              Center(
                child: GestureDetector(
                  onTap: () {
                    context.read<RoommateProfileCubit>().toggleShowAllFeatures(
                          category,
                        );
                  },
                  child: Text(
                    showAll
                        ? AppLocalizations.of(context).roommateShowLess
                        : AppLocalizations.of(context).roommateShowMore,
                    style: AppTextStyleSU.bold14(AppColors.primaryColor),
                  ),
                ),
              ),
            ],
            20.verticalSpace,
          ],
        );
      },
    );
  }

  String _getIconForFeature(String feature) {
    // Map each feature to its corresponding icon (only using icons that actually exist)
    switch (feature) {
      // Parking & Transportation (these icons exist)
      case "Remote garage":
        return ImagePath.remoteGarage;
      case "Visitors parking":
        return ImagePath.buildingVisitorsParkingIcon;
      case "Parking garage":
        return ImagePath.buildingParkingGarageIcon;
      case "Bus Transit":
        return ImagePath.buildingBusTransitIcon;
      case "Car wash":
        return ImagePath.buildingCarWashIcon;
      case "Subway access":
        return ImagePath.buildingSubwayAccessIcon;
      case "Bus transit":
        return ImagePath.buildingBusTransitIcon;
      case "EV charging station":
        return ImagePath.buildingEVChargingPointIcon;
      case "Bike storage":
        return ImagePath.buildingBikeStorageIcon;
      case "Parking security":
        return ImagePath.buildingParkingSecurityIcon;
      case "Wheelchair Access":
        return ImagePath.wheelchairAccessIcon;

      // For features without specific icons, use category-based icons
      // Outdoor Amenities - use parking garage icon
      case "Barbecue area":
        return ImagePath.barbecueAreaIcon;
      case "Rooftop Patio":
        return ImagePath.rooftopPatioIcon;
      case "Outdoor Pool":
        return ImagePath.outdoorPoolAmenitiesIcon;
      case "Outdoor Games":
        return ImagePath.outdoorGames;
      case "Patio":
        return ImagePath.patioIcon;
      case "Child Play Area":
        return ImagePath.childPlayAreaAmenitiesIcon;
      case "Cabanas":
        return ImagePath.cabanasIcon;
      case "Fire pit":
        return ImagePath.buildingFirePitIcon;
      case "Jacuzzi":
        return ImagePath.buildingJacuzziIcon;
      case "Garden/Lawn":
        return ImagePath.buildingGardenIcon;
      case "Sports Facilities":
        return ImagePath.buildingSportsFacilitiesIcon;
      case "Outdoor light":
        return ImagePath.buildingOutdoorLightIcon;
      case "Fencing":
        return ImagePath.buildingFencingIcon;

      case "Meeting room":
        return ImagePath.meetingRoomIcon;
      case "Gym":
        return ImagePath.gymIcon;
      case "Games room":
        return ImagePath.gamesRoomIcon;
      case "Library":
        return ImagePath.libraryIcon;
      case "Billiards room":
        return ImagePath.billiardsRoomIcon;
      case "Steam room":
        return ImagePath.steamRoomIcon;
      case "Basketball":
        return ImagePath.basketballIcon;
      case "Indoor pool":
        return ImagePath.indoorPoolIcon;
      case "Piano lounge":
        return ImagePath.pianoLoungeIcon;
      case "Child play area":
        return ImagePath.childPlayAreaAmenitiesIcon;
      case "Golf Range":
        return ImagePath.golfRangeIcon;
      case "Yoga/Pilates Room":
        return ImagePath.yogaRoomIcon; // Use gym icon for yoga
      case "Rec Room":
        return ImagePath.recRoomIcon; // Use games room icon for rec room
      case "Party room":
        return ImagePath.partyRoomIcon;
      case "Movie room":
        return ImagePath.movieRoomIcon; // Use games room for movie room
      case "Whirlpool":
        return ImagePath.whirlpoolIcon; // Use indoor pool for whirlpool
      case "Sauna":
        return ImagePath.saunaIcon; // Use steam room for sauna
      case "Outdoor pool":
        return ImagePath.outdoorPool2;
      case "Tennis":
        return ImagePath.tennisCourtIcon; // Use sports facilities for tennis
      case "Bowling alley":
        return ImagePath
            .bowlingAlleyIcon; // Use sports facilities for bowling alley
      case "Mini Bar":
        return ImagePath
            .buildingMiniBarIcon; // Use subway access for recreational amenities

      // Laundry & HVAC - use bike storage icon
      case "Central HVAC":
        return ImagePath.centralHVACIcon;
      case "Heating & A/C Unit":
        return ImagePath.heatingIcon;
      case "Washer & Dryer":
        return ImagePath.washerIcon;
      case "Water Heater Tank":
        return ImagePath.waterHeaterIcon;

      case "Electricity":
        return ImagePath.electricityIcon;
      case "Water":
        return ImagePath.unitWaterIcon;
      case "Gas":
        return ImagePath.unitGasIcon;
      case "Hot water tank":
        return ImagePath.unitHotWaterTankIcon;
      case "Internet":
        return ImagePath.unitInternetIcon;
      case "Cable TV":
        return ImagePath.unitCableTVIcon;

      // Default fallback
      default:
        return ImagePath.remoteGarage; // Use remote garage as default
    }
  }
}
