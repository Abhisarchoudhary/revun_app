import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class FeatureCategoryWidget extends StatelessWidget {
  final String category;
  final Map<String, String> featuresMap; // Changed from List<String> to Map
  final bool Function(String) getFeatureValue;
  final Map<String, bool> showAllMap;
  final bool isUtility;
  final Function(String, bool) onFeatureToggled;
  final Function(String) onToggleShowAll;

  const FeatureCategoryWidget({
    super.key,
    required this.category,
    required this.featuresMap,
    required this.getFeatureValue,
    required this.showAllMap,
    required this.isUtility,
    required this.onFeatureToggled,
    required this.onToggleShowAll,
  });

  @override
  Widget build(BuildContext context) {
    bool showAll = showAllMap[category] ?? false;
    List<MapEntry<String, String>> displayFeatures = showAll
        ? featuresMap.entries.toList()
        : featuresMap.entries.take(4).toList();
    bool hasMoreFeatures = featuresMap.length > 4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        category == 'Included Utilities'
            ? const SizedBox.shrink()
            : Text(
          category,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
        16.verticalSpace,
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: displayFeatures.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14.h,
            crossAxisSpacing: 18.w,
            childAspectRatio: 2.7,
          ),
          itemBuilder: (context, index) {
            final entry = displayFeatures[index];
            final displayName = entry.key;
            final fieldName = entry.value;
            bool isSelected = getFeatureValue(fieldName);

            return GestureDetector(
              onTap: () {
                onFeatureToggled(fieldName, !isSelected);
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 12.h,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.newPrimaryColor.withValues(alpha: 0.04)  : Colors.white,
                  borderRadius: BorderRadius.circular(48.r),
                  border: Border.all(
                    color: isSelected ? AppColors.newPrimaryColor : Colors.grey[300]!,
                    width: isSelected ? 2.w : 1.w,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SvgIcon(
                      assetPath: _getIconForFeature(displayName),
                      height: 32.h,
                      width: 32.w,
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(
                        displayName,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                          textHeight: 1.125
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        12.verticalSpace,
        if (hasMoreFeatures) ...[
          Center(
            child: GestureDetector(
              onTap: () {
                onToggleShowAll(category);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                alignment: Alignment.center,
                color: Colors.transparent,
                child: Text(
                  showAll
                      ? AppLocalizations.of(context).propertyFeaturesShowLess
                      : AppLocalizations.of(context).propertyFeaturesShowMore,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
                ),
              ),
            ),
          ),
          32.verticalSpace,
        ],
      ],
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

    // Outdoor Amenities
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

    // Recreational Amenities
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
        return ImagePath.yogaRoomIcon;
      case "Rec Room":
        return ImagePath.recRoomIcon;
      case "Party room":
        return ImagePath.partyRoomIcon;
      case "Movie room":
        return ImagePath.movieRoomIcon;
      case "Whirlpool":
        return ImagePath.whirlpoolIcon;
      case "Sauna":
        return ImagePath.saunaIcon;
      case "Outdoor pool":
        return ImagePath.outdoorPool2;
      case "Tennis":
        return ImagePath.tennisCourtIcon;
      case "Bowling alley":
        return ImagePath.bowlingAlleyIcon;
      case "Mini Bar":
        return ImagePath.buildingMiniBarIcon;

    // Building Features
      case "Keyless entry":
        return ImagePath.keylessEntryIcon;
      case "Buzzer system":
        return ImagePath.buzzerSystemIcon;
      case "Onsite staff":
        // return ImagePath.onsiteStaff;
        return ImagePath.bicycleStorageIcon;
      case "Elevator":
        return ImagePath.elevatorsIcon;
      case "Security onsite":
        return ImagePath.securityOnsiteIcon;
      case "Concierge service":
        return ImagePath.bicycleStorageIcon;
        // return ImagePath.conciergeService;
      case "Bicycle storage":
        return ImagePath.bicycleStorageIcon;
      case "Guest suite":
        return ImagePath.guestSuitesIcon;
      case "Laundry facility":
        return ImagePath.laundryFacilitiesIcon;
      case "Lawn snow":
        return ImagePath.lawnSnowIcon;
      case "Pet spa":
        return ImagePath.petSpaIcon;

    // Laundry & HVAC
      case "Central HVAC":
        return ImagePath.centralHVACIcon;
      case "Heating &\nA/C Unit":
        return ImagePath.heatingIcon;
      case "Washer & Dryer":
        return ImagePath.washerIcon;
      case "Water Heater Tank":
        return ImagePath.waterHeaterIcon;

    // Included Utilities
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
        return ImagePath.remoteGarage;
    }
  }
}