import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/api/api_service/wishlist_services.dart';
import 'package:rypm_app/common_widget/app_cache_image.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/compare_properties_model.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class PropertyComparisonPage extends StatefulWidget {
  final List<String> comparePropertyIds;
  const PropertyComparisonPage({super.key, required this.comparePropertyIds});

  @override
  State<PropertyComparisonPage> createState() => _PropertyComparisonPageState();
}

class _PropertyComparisonPageState extends State<PropertyComparisonPage> {
  List<ComparePropertiesData> dummyProperties = [];
  final ScrollController _horizontalScrollControllerHeader = ScrollController();
  final ScrollController _horizontalScrollControllerBody = ScrollController();

  // Track expanded state for categories
  final Map<String, bool> _expandedState = {};

  // Complete feature categories matching your reference image

  @override
  void initState() {
    super.initState();
    _setupScrollControllers();
    _loadCompare();
    // Initialize all categories as expanded
    // for (var category in _featureCategories) {
    //   _expandedState[category.name] = true;
    // }
  }

  void _setupScrollControllers() {
    _horizontalScrollControllerHeader.addListener(_syncHeaderToBody);
    _horizontalScrollControllerBody.addListener(_syncBodyToHeader);
  }

  void _syncHeaderToBody() {
    if (_horizontalScrollControllerBody.offset != _horizontalScrollControllerHeader.offset) {
      _horizontalScrollControllerBody.jumpTo(_horizontalScrollControllerHeader.offset);
    }
  }

  void _syncBodyToHeader() {
    if (_horizontalScrollControllerHeader.offset != _horizontalScrollControllerBody.offset) {
      _horizontalScrollControllerHeader.jumpTo(_horizontalScrollControllerBody.offset);
    }
  }

  @override
  void dispose() {
    _horizontalScrollControllerHeader.removeListener(_syncHeaderToBody);
    _horizontalScrollControllerBody.removeListener(_syncBodyToHeader);
    _horizontalScrollControllerHeader.dispose();
    _horizontalScrollControllerBody.dispose();
    super.dispose();
  }

  Future<void> _loadCompare() async {
    dummyProperties = await WishlistServices.compareProperties(
      propertyIds: widget.comparePropertyIds,
    );
    setState(() {});
  }

  void _toggleCategory(String categoryName) {
    setState(() {
      _expandedState[categoryName] = !(_expandedState[categoryName] ?? true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<FeatureCategory> _featureCategories = [
      FeatureCategory(
        name: "",
        icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.priceTagIcon, label: "Price",value: dummyProperties.map((e) => e.price).toList()),
          FeatureItem(icon: ImagePath.squareFeetIcon, label: "Area",value: dummyProperties.map((e) => e.squareFeet).toList()),
          FeatureItem(icon: ImagePath.bedroomsIcon, label: "Bedroom",value: dummyProperties.map((e) => e.bedrooms).toList()),
          FeatureItem(icon: ImagePath.bathroomIcon, label: "Bathroom",value: dummyProperties.map((e) => e.bathrooms).toList()),
          FeatureItem(icon: ImagePath.parkingIcon, label: "Parking",value: dummyProperties.map((e) => e.parkingGarage).toList()),
          FeatureItem(icon: ImagePath.unitLockerIcon, label: "Storage",value: dummyProperties.map((e) => e.lockerStorage).toList()),
        ],
      ),
      FeatureCategory(
        name: "Utilities",
        icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.electricityIcon, label: "Electricity",value: dummyProperties.map((e) => e.propertyDetails2?.electricityIncludedPercentage).toList()),
          FeatureItem(icon: ImagePath.unitWaterIcon, label: "Water",value: dummyProperties.map((e) => e.propertyDetails2?.hotWaterTankIncludedPercentage).toList()),
          FeatureItem(icon: ImagePath.unitHotWaterTankIcon, label: "Hot water tank",value: dummyProperties.map((e) => e.propertyDetails2?.hotWaterTankIncludedPercentage).toList()),
          FeatureItem(icon: ImagePath.unitInternetIcon, label: "Internet",value: dummyProperties.map((e) => e.propertyDetails2?.internetIncludedPercentage).toList()),
          FeatureItem(icon: ImagePath.unitCableTVIcon, label: "Cable TV",value: dummyProperties.map((e) => e.propertyDetails2?.cableTvIncludedPercentage).toList()),
        ],
      ),
      FeatureCategory(
        name: "Living Room",
        icon: ImagePath.tempLivingRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.flooringIcon, label: "Flooring",value: dummyProperties.map((e) => e.propertyDetails2?.floorInUnit).toList()),
          FeatureItem(icon: ImagePath.fireplaceIcon, label: "Fireplace",value: dummyProperties.map((e) => e.propertyDetails2?.firePit).toList()),
          FeatureItem(icon: ImagePath.balconyIcon, label: "Balcony",value: dummyProperties.map((e) => false).toList()),
          FeatureItem(icon: ImagePath.windowsIcon, label: "Window",value: dummyProperties.map((e) => false).toList()),
          FeatureItem(icon: ImagePath.windowCoverinIcon, label: "Window Cover",value: dummyProperties.map((e) => false).toList()),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - Living Room",
        icon: ImagePath.tempLivingRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.unitSeatingIcon, label: "Seating"),
          FeatureItem(icon: ImagePath.unitTableIcon, label: "Table"),
          FeatureItem(icon: ImagePath.unitLightingIcon, label: "Lighting"),
          FeatureItem(icon: ImagePath.unitLightingIcon, label: "Lighting"),
          FeatureItem(icon: ImagePath.unitTVIcon, label: "TV"),
          FeatureItem(icon: ImagePath.unitSoundSystemIcon, label: "Sound System"),
          FeatureItem(icon: ImagePath.airConditioningIcon, label: "Air conditioning"),
          FeatureItem(icon: ImagePath.heatingIcon, label: "Heating"),
          FeatureItem(icon: ImagePath.unitDiningTableIcon, label: "Dining Table"),
          FeatureItem(icon: ImagePath.unitFireExtinguisherIcon, label: "Extinguisher"),
          FeatureItem(icon: ImagePath.unitMiniFridgeIcon, label: "Mini fridge"),
          FeatureItem(icon: ImagePath.unitWallHangingsIcon, label: "Wall Hanging"),
          FeatureItem(icon: ImagePath.unitIndoorPlansIcon, label: "Indoor Plants"),
          FeatureItem(icon: ImagePath.unitGameHubIcon, label: "Game Hub"),
        ],
      ),
      FeatureCategory(
        name: "Kitchen",
        icon: ImagePath.upgradedKitchenIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.flooringIcon, label: "Flooring"),
          FeatureItem(icon: ImagePath.countertopIcon, label: "Countertop"),
          FeatureItem(icon: ImagePath.unitLastRenovatedIcon, label: "Renovated"),
          FeatureItem(icon: ImagePath.windowsIcon, label: "Window"),
          FeatureItem(icon: ImagePath.windowCoverinIcon, label: "Window Cover"),
        ],
      ),
      FeatureCategory(
        name: "Kitchen Appliances",
        icon: ImagePath.unitKitchenAppliancesIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.refrigeratorIcon, label: "Refrigerator"),
          FeatureItem(icon: ImagePath.rangeStoveIcon, label: "Range/Stove"),
          FeatureItem(icon: ImagePath.unitWallOvenIcon, label: "Wall Oven"),
          FeatureItem(icon: ImagePath.cooktopIcon, label: "Cooktop"),
          FeatureItem(icon: ImagePath.dishwasherIcon, label: "Dishwasher"),
          FeatureItem(icon: ImagePath.microwaveIcon, label: "Microwave"),
          FeatureItem(icon: ImagePath.unitWineFridgeIcon, label: "Wine Fridge"),
          FeatureItem(icon: ImagePath.ventilationHoodIcon, label: "Ventilation Hood"),
          FeatureItem(icon: ImagePath.unitCoffeeMakerIcon, label: "Coffee Maker"),
          FeatureItem(icon: ImagePath.unitBlenderIcon, label: "Blender"),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - Kitchen",
        icon: ImagePath.tempPropertyKitchenImage,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.unitPotsAndPansIcon, label: "Pots and Pans"),
          FeatureItem(icon: ImagePath.unitCookingUtensilIcon, label: "Cooking Utensil"),
          FeatureItem(icon: ImagePath.unitGlasswareIcon, label: "Glassware"),
          FeatureItem(icon: ImagePath.unitGlasswareIcon, label: "Glassware"),
          FeatureItem(icon: ImagePath.unitDishesAndCutleryIcon, label: "Dishes and cutlery"),
          FeatureItem(icon: ImagePath.unitCleaningProductsIcon, label: "Cleaning products"),
          FeatureItem(icon: ImagePath.unitPlatesAndCupsIcon, label: "Plates & Cups"),
          FeatureItem(icon: ImagePath.unitContainersIcon, label: "Containers"),
          FeatureItem(icon: ImagePath.unitDiningTableIcon, label: "Dining Table"),
          FeatureItem(icon: ImagePath.unitFireExtinguisherIcon, label: "Extinguisher"),
          FeatureItem(icon: ImagePath.unitKettleIcon, label: "Kettle"),
          FeatureItem(icon: ImagePath.unitTrashBinIcon, label: "Trash bin"),
          FeatureItem(icon: ImagePath.unitUtensilsStorageIcon, label: "Utensils storage"),
          FeatureItem(icon: ImagePath.unitToasterIcon, label: "Toaster"),
        ],
      ),
      FeatureCategory(
        name: "Bedroom",
        icon: ImagePath.bedroomsIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.flooringIcon, label: "Flooring"),
          FeatureItem(icon: ImagePath.closetsIcon, label: "Closets"),
          FeatureItem(icon: ImagePath.fireplaceIcon, label: "Fireplace"),
          FeatureItem(icon: ImagePath.windowsIcon, label: "Window"),
          FeatureItem(icon: ImagePath.windowCoverinIcon, label: "Window Cover"),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - Bedroom",
        icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.unitBedIcon, label: "Beds"),
          FeatureItem(icon: ImagePath.unitBedIcon, label: "Beds"),
          FeatureItem(icon: ImagePath.unitBedIcon, label: "Mattress"),
          FeatureItem(icon: ImagePath.unitLinensIcon, label: "Linens"),
          FeatureItem(icon: ImagePath.unitAirCirculationIcon, label: "Air Circulation"),
          // FeatureItem(icon: ImagePath.unitTableIcon, label: "Table Lamps"),
          FeatureItem(icon: ImagePath.unitLightingIcon, label: "Lighting"),
          FeatureItem(icon: ImagePath.unitLightingIcon, label: "Lighting"),
          FeatureItem(icon: ImagePath.airConditioningIcon, label: "Air conditioning"),
          FeatureItem(icon: ImagePath.heatingIcon, label: "Heating"),
          FeatureItem(icon: ImagePath.unitTVIcon, label: "TV"),
          FeatureItem(icon: ImagePath.indoorPlants, label: "Indoor Plants"),
          FeatureItem(icon: ImagePath.unitPillowIcon, label: "Pillows"),
          FeatureItem(icon: ImagePath.unitDresserIcon, label: "Dresser"),
          FeatureItem(icon: ImagePath.unitMirrorIcon, label: "Mirror"),
          FeatureItem(icon: ImagePath.unitWallHangingsIcon, label: "Wall Hanging"),
          FeatureItem(icon: ImagePath.unitMiniFridgeIcon, label: "Mini fridge"),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - En-Suite Bathroom",
        icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.unitTowelsIcon, label: "Towels"),
          FeatureItem(icon: ImagePath.unitTowelsIcon, label: "Towels"),
          FeatureItem(icon: ImagePath.unitBathCurtainIcon, label: "Bath curtain"),
          FeatureItem(icon: ImagePath.unitIndoorPlansIcon, label: "Indoor Plants"),
          FeatureItem(icon: ImagePath.unitShelfStorageIcon, label: "Shelf/Storage"),
          FeatureItem(icon: ImagePath.unitMirrorIcon, label: "Mirror"),
          FeatureItem(icon: ImagePath.unitEssentialsIcon, label: "Essentials"),
          FeatureItem(icon: ImagePath.unitToiletPaperIcon, label: "Toilet paper"),
          FeatureItem(icon: ImagePath.unitTowelRackIcon, label: "Towel Rack"),
          FeatureItem(icon: ImagePath.unitSoapDispenserIcon, label: "Soap dispenser"),
        ],
      ),
      FeatureCategory(
        name: "Bathroom",
        icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.unitShowerIcon, label: "Shower/bath"),
          FeatureItem(icon: ImagePath.unitCountertopsIcon, label: "Countertops"),
          FeatureItem(icon: ImagePath.unitLastRenovatedIcon, label: "Renovated"),
          FeatureItem(icon: ImagePath.unitWindowIcon, label: "Window"),
          FeatureItem(icon: ImagePath.windowCoverinIcon, label: "Window Cover"),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - Bathroom",
        icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.unitTowelsIcon, label: "Towels"),
          FeatureItem(icon: ImagePath.unitTowelsIcon, label: "Towels"),
          FeatureItem(icon: ImagePath.unitBathCurtainIcon, label: "Bath curtain"),
          FeatureItem(icon: ImagePath.unitIndoorPlansIcon, label: "Indoor Plants"),
          FeatureItem(icon: ImagePath.unitShelfStorageIcon, label: "Shelf/Storage"),
          FeatureItem(icon: ImagePath.unitMirrorIcon, label: "Mirror"),
          FeatureItem(icon: ImagePath.unitEssentialsIcon, label: "Essentials"),
          FeatureItem(icon: ImagePath.unitToiletPaperIcon, label: "Toilet paper"),
          FeatureItem(icon: ImagePath.unitTowelRackIcon, label: "Towel Rack"),
          FeatureItem(icon: ImagePath.unitSoapDispenserIcon, label: "Soap dispenser"),
        ],
      ),
      FeatureCategory(
        name: "Laundry & HVAC",
        icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.unitDryerIcon, label: "Washer & Dryer"),
          FeatureItem(icon: ImagePath.centralHVACIcon, label: "Central HVAC"),
          FeatureItem(icon: ImagePath.heatingACIcon, label: "Heating & A/C"),
          FeatureItem(icon: ImagePath.heatedFloorsIcon, label: "Heated Floors"),
        ],
      ),
      FeatureCategory(
        name: "Extra appliances",
        icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.washerIcon, label: "Washer"),
          FeatureItem(icon: ImagePath.unitDryerIcon, label: "Dryer"),
          FeatureItem(icon: ImagePath.furnaceIcon, label: "Furnace/Boiler"),
          FeatureItem(icon: ImagePath.waterHeaterIcon, label: "Water Heater Tank"),
          FeatureItem(icon: ImagePath.airConditioningIcon, label: "Air Conditioning"),
          FeatureItem(icon: ImagePath.unitVacuumCleanerIcon, label: "Vacuum cleaner"),
        ],
      ),
      FeatureCategory(
        name: "Parking & transportation",
        icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.wheelchairAccessIcon, label: "Wheelchair Access"),
          FeatureItem(icon: ImagePath.buildingRemoteGarageIcon, label: "Remote garage"),
          FeatureItem(icon: ImagePath.buildingVisitorsParkingIcon, label: "Visitors parking"),
          FeatureItem(icon: ImagePath.buildingParkingGarageIcon, label: "Parking garage"),
          FeatureItem(icon: ImagePath.buildingBikeStorageIcon, label: "Bike storage"),
          FeatureItem(icon: ImagePath.buildingBusTransitIcon, label: "Bus transit"),
          FeatureItem(icon: ImagePath.buildingSubwayAccessIcon, label: "Subway access"),
          FeatureItem(icon: ImagePath.buildingEVChargingPointIcon, label: "EV charging"),
          FeatureItem(icon: ImagePath.buildingCarWashIcon, label: "Car wash"),
          FeatureItem(icon: ImagePath.buildingParkingSecurityIcon, label: "Parking security"),
        ],
      ),
      FeatureCategory(
        name: "Outdoor Amenities",
        icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.barbecueAreaIcon, label: "Barbecue area"),
          FeatureItem(icon: ImagePath.rooftopPatioIcon, label: "Rooftop Patio"),
          FeatureItem(icon: ImagePath.outdoorPoolIcon, label: "Outdoor Pool"),
          FeatureItem(icon: ImagePath.buildingJacuzziIcon, label: "Jacuzzi"),
          FeatureItem(icon: ImagePath.cabanasIcon, label: "Cabanas"),
          FeatureItem(icon: ImagePath.patioIcon, label: "Patio"),
          FeatureItem(icon: ImagePath.childPlayAreaAmenitiesIcon, label: "Child Play Area"),
          FeatureItem(icon: ImagePath.outdoorGames, label: "Outdoor Games"),
          FeatureItem(icon: ImagePath.buildingFirePitIcon, label: "Fire pit"),
          FeatureItem(icon: ImagePath.buildingGardenIcon, label: "Garden/Lawn"),
          FeatureItem(icon: ImagePath.buildingSportsFacilitiesIcon, label: "Sports Facilities"),
          FeatureItem(icon: ImagePath.buildingOutdoorLightIcon, label: "Outdoor light"),
          FeatureItem(icon: ImagePath.buildingFencingIcon, label: "Fencing"),
        ],
      ),
      FeatureCategory(
        name: "Recreational Amenities",
        icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(icon: ImagePath.gymIcon, label: "Gym"),
          FeatureItem(icon: ImagePath.yogaRoomIcon, label: "Yoga/Pilates Room"),
          FeatureItem(icon: ImagePath.billiardsRoomIcon, label: "Billiards room"),
          FeatureItem(icon: ImagePath.gamesRoomIcon, label: "Games room"),
          FeatureItem(icon: ImagePath.partyRoomIcon, label: "Party room"),
          FeatureItem(icon: ImagePath.recRoomIcon, label: "Rec Room"),
          FeatureItem(icon: ImagePath.meetingRoomIcon, label: "Meeting room"),
          FeatureItem(icon: ImagePath.libraryIcon, label: "Library"),
          FeatureItem(icon: ImagePath.movieRoomIcon, label: "Movie room"),
          FeatureItem(icon: ImagePath.indoorPoolIcon, label: "Indoor pool"),
          FeatureItem(icon: ImagePath.whirlpoolIcon, label: "Whirlpool"),
          FeatureItem(icon: ImagePath.saunaIcon, label: "Sauna"),
          FeatureItem(icon: ImagePath.steamRoomIcon, label: "Steam room"),
          FeatureItem(icon: ImagePath.childPlayAreaAmenitiesIcon, label: "Child play area"),
          FeatureItem(icon: ImagePath.basketballIcon, label: "Basketball"),
          FeatureItem(icon: ImagePath.tennisCourtIcon, label: "Tennis"),
          FeatureItem(icon: ImagePath.golfRangeIcon, label: "Golf Range"),
          FeatureItem(icon: ImagePath.bowlingAlleyIcon, label: "Bowling alley"),
          FeatureItem(icon: ImagePath.pianoLoungeIcon, label: "Piano lounge"),
          FeatureItem(icon: ImagePath.buildingMiniBarIcon, label: "Mini Bar"),
        ],
      ),
    ];
    return Scaffold(
      appBar: CommonAppbar(
        title: "Comparison",
      ),
      body: dummyProperties.isEmpty
          ? const AppLoader()
          : Column(
            children: [
              SizedBox(
              height: 64.h,
                child: ListView.separated(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(vertical:2.h),
                  itemBuilder: (context, index) => Visibility(
                    visible: _featureCategories[index].name.isNotEmpty,
                    replacement: 0.horizontalSpace,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0,vertical: 11),
                          child: Text(_featureCategories[index].name,style: AppTextStyleSU.regular16(AppColors.primaryText),),
                        ),
                        if(index == 0)
                          Container(
                            height: 2,
                            width: 40,
                            color: AppColors.primaryText,
                          )
                      ],
                    ),
                  ), separatorBuilder: (context, index) => 8.verticalSpace, itemCount: _featureCategories.length),
            ),
              _buildComparisonTable(),
              Expanded(
                child: SingleChildScrollView(
                child: Column(
                  spacing: 16,
                  children: [
                    // 14.verticalSpace,
                    ..._featureCategories.map((e) {
                      return Column(
                        // spacing: 12,
                        children: [
                          if(e.name.isNotEmpty)
                          GestureDetector(
                            // onTap: () => _toggleCategory(e.name),
                            child: Container(
                              width: MediaQuery.of(context).size.width,
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              // color: Colors.green,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(e.name, style: AppTextStyleSU.semiBold20(AppColors.primaryText),),
                                ],
                              ),
                            ),
                          ),
                          // if(_expandedState[e.name] == true)
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // 🔹 FIXED LEFT COLUMN (Icon + Label)
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          controller: _horizontalScrollControllerBody,
                                          padding: EdgeInsets.only(left: 44.w),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: e.features.map((feature) {
                                              return Container(
                                                height: 66,
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  children: (feature.value??[]).map((prop) {
                                                    // final textValue = prop
                                                    //     ? "${prop}% Included"
                                                    //     : "Not Included";

                                                    var textValue;
                                                    if(prop is bool) {
                                                       textValue = prop ? "Included" : "Not Included";
                                                    } else if(prop is String) {
                                                      textValue = prop;
                                                    } else if(prop is int) {
                                                      textValue = "$prop";
                                                    } else if(prop is double) {
                                                      textValue = "$prop";
                                                    } else if(prop is num) {
                                                      textValue = "${prop.toInt()}";
                                                    } else {
                                                      print("textValue ==> ${textValue.runtimeType}");
                                                      textValue = "-";
                                                    }
                                                    return Padding(
                                                      padding: EdgeInsets.only(top: 24.0),
                                                      child: SizedBox(
                                                        width: 180.w,
                                                        child: Text(
                                                          textValue,
                                                          style: AppTextStyleSU.regular16(AppColors.lightText),
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: e.features.map((feature) {
                                            return SizedBox(
                                              height: 66.h,
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                                child: IntrinsicHeight(
                                                  child: Row(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    children: [
                                                      Container(
                                                        height: 66.h,
                                                        // width: 32.w,
                                                        color: AppColors.textWhiteColor,
                                                        child: SvgPicture.asset(
                                                          feature.icon,
                                                          height: 32.h,
                                                          width: 32.w,
                                                        ),
                                                      ),
                                                      12.horizontalSpace,
                                                      Text(
                                                        feature.label,
                                                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                        ],
                      );
                    },),
                    24.verticalSpace
                  ],
                ),
                      ),
              ),
            ],
          ),
    );
  }

  Widget _buildComparisonTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: _horizontalScrollControllerHeader,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Scrollable Property Columns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: dummyProperties.map((p) {
              return Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: SizedBox(
                  width: 180.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Property header column (top image/title)
                      FeatureColumnWithLabels(property: p),
                      // 28.verticalSpace,
                      //
                      // // Price
                      // Text(
                      //   "\$${NumberFormat('#,###').format(p.price ?? 0)}",
                      //   style: AppTextStyleSU.regular16(AppColors.lightText),
                      // ),
                      // 36.verticalSpace,
                      //
                      // // Area
                      // Text(
                      //   "${NumberFormat('#,###').format(p.squareFeet ?? 0)} sqft",
                      //   style: AppTextStyleSU.regular16(AppColors.lightText),
                      // ),
                      // 28.verticalSpace,
                      //
                      // // Bedroom
                      // Text(
                      //   "${p.bedrooms ?? '-'}",
                      //   style: AppTextStyleSU.regular16(AppColors.lightText),
                      // ),
                      // 32.verticalSpace,
                      //
                      // // Bathroom
                      // Text(
                      //   "${p.bathrooms ?? '-'}",
                      //   style: AppTextStyleSU.regular16(AppColors.lightText),
                      // ),
                      // 32.verticalSpace,
                      //
                      // // Parking
                      // Text(
                      //   "${p.parkingGarage ?? '-'}",
                      //   style: AppTextStyleSU.regular16(AppColors.lightText),
                      // ),
                      // 32.verticalSpace,
                      //
                      // // Storage
                      // Text(
                      //   "${p.lockerStorage ?? '-'}",
                      //   style: AppTextStyleSU.regular16(AppColors.lightText),
                      // ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelRow(String iconPath, String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          SvgPicture.asset(iconPath, height: 32.h, width: 32.w),
          8.horizontalSpace,
          Text(
            title,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
          ),
        ],
      ),
    );
  }
}

// Supporting data classes
class FeatureCategory {
  final String name;
  final String icon;
  final ScrollController scrollController;
  final List<FeatureItem> features;

  FeatureCategory({required this.name, required this.icon,required this.scrollController, required this.features});
}

class FeatureItem {
  final String icon;
  final String label;
  final List<dynamic>? value;

  FeatureItem({required this.icon, required this.label, this.value});
}

// Property Header Card Widget
class PropertyHeaderCard extends StatelessWidget {
  final ComparePropertiesData property;

  const PropertyHeaderCard({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final addressParts = (property.address ?? "Unknown Address, Unknown City").split(',');
    final mainAddress = addressParts.first.trim();
    final cityState = addressParts.length > 1 ? addressParts.sublist(1).join(',').trim() : "";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          mainAddress,
          style: AppTextStyleSU.semiBold14(AppColors.primaryText),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 4.h),
        Text(
          cityState,
          style: AppTextStyleSU.regular12(AppColors.lightText),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class FeatureColumnWithLabels extends StatelessWidget {
  final ComparePropertiesData property;
  const FeatureColumnWithLabels({super.key, required this.property});

  Widget _checkIcon(bool value) => SvgPicture.asset(
    value ? ImagePath.greenCheckIcon : ImagePath.redCloseIcon,
    height: 16.h,
    width: 16.w,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      // width: 167.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: AppCacheImage(
              url: property.thumbnailUrl??'',
              height: 173.h,
              width: 173.w,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // Text(
          //   "\$${NumberFormat('#,###').format(property.price)}",
          //   style: AppTextStyleSU.semiBold18(AppColors.textBlackColor),
          // ),
          // 16.verticalSpace,
          SizedBox(
            height: 36.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(Icons.location_on, size: 15),
                4.horizontalSpace,
                Expanded(
                  child: Text(
                    property.address??'',
                    style: AppTextStyleSU.regular18(AppColors.textBlackColor),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // 16.verticalSpace,
          // Padding(
          //   padding: EdgeInsets.only(right: 10.w),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          //     children: [
          //       // Expanded(
          //       //   child: AppCommonOutlineButton(
          //       //     text: "Schedule",
          //       //     onPressed: () {},
          //       //     borderRadius: BorderRadius.circular(16.r),
          //       //     borderWidth: 1.2,
          //       //     fontStyle: AppTextStyleSU.semiBold12(
          //       //       AppColors.textBlackColor,
          //       //     ),
          //       //     height: 32.h,
          //       //     padding: EdgeInsets.zero,
          //       //   ),
          //       // ),
          //       // 4.horizontalSpace,
          //       Expanded(
          //         child: AppCommonButton(
          //           text: "View Details",
          //           onPressed: () {
          //             NavigationService.navigateTo(
          //               AppRoutes.propertyDetailsView,
          //               arguments: {"id": property.id},
          //             );
          //           },
          //           borderRadius: BorderRadius.circular(16.r),
          //           fontStyle: AppTextStyleSU.semiBold16(
          //             AppColors.textWhiteColor,
          //           ),
          //           height: 50.h,
          //           padding: EdgeInsets.zero,
          //         ),
          //       ),
          //       10.horizontalSpace,
          //     ],
          //   ),
          // ),
          // 30.verticalSpace,
        ],
      ),
    );
  }
}