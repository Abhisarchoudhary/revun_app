import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' as intl;
import 'package:rypm_app/api/api_service/wishlist_services.dart';
import 'package:rypm_app/common_widget/app_cache_image.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/compare_properties_model.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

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

  final ScrollController verticalFullBodyScrollController = ScrollController();
  final ItemScrollController horizontalTabScrollController =
      ItemScrollController();

  final Map<String, GlobalKey> sectionKeys = {};
  String activeTitle = '';
  final titleList = [
    "",
    "Utilities",
    "Living Room",
    "Kitchen",
    "Bedroom",
    "Bathroom",
    "Laundry & HVAC",
    "Parking & transportation",
    "Outdoor Amenities",
    "Recreational Amenities",
  ];
  @override
  void initState() {
    super.initState();
    _setupScrollControllers();
    _loadCompare();
    for (var s in titleList) {
      sectionKeys[s] = GlobalKey();
    }
    tabKeys.clear();
    for (int i = 0; i < titleList.length; i++) {
      tabKeys.add(GlobalKey());
    }
    verticalFullBodyScrollController.addListener(onScroll);
  }

  final List<GlobalKey> tabKeys = [];

  void onScroll() {
    for (var entry in sectionKeys.entries) {
      final context = entry.value.currentContext;
      if (context != null) {
        final box = context.findRenderObject() as RenderBox;
        final position = box.localToGlobal(Offset.zero);

        if (position.dy >= 0 && position.dy < 300) {
          if (activeTitle != entry.key) {
            if (titleList.contains(activeTitle)) {
              setState(() => activeTitle = entry.key);
              _scrollToAndCenterItem(titleList.indexOf(activeTitle));
            }
          }
          break;
        }
      }
    }
  }

  void _scrollToAndCenterItem(int index) {
    horizontalTabScrollController.scrollTo(
      index: index,
      duration: Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      alignment: 0.4, // 0.0 for top, 0.5 for center, 1.0 for bottom
    );
  }

  Future<void> scrollToTitle(String title, int index) async {
    _scrollToAndCenterItem(index);
    setState(() {
      activeTitle = title;
    });
    await Future.delayed(Duration(milliseconds: 300));
    final context = sectionKeys[title]?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _setupScrollControllers() {
    _horizontalScrollControllerHeader.addListener(_syncHeaderToBody);
    _horizontalScrollControllerBody.addListener(_syncBodyToHeader);
  }

  void _syncHeaderToBody() {
    if (_horizontalScrollControllerBody.offset !=
        _horizontalScrollControllerHeader.offset) {
      _horizontalScrollControllerBody.jumpTo(
        _horizontalScrollControllerHeader.offset,
      );
    }
  }

  void _syncBodyToHeader() {
    if (_horizontalScrollControllerHeader.offset !=
        _horizontalScrollControllerBody.offset) {
      _horizontalScrollControllerHeader.jumpTo(
        _horizontalScrollControllerBody.offset,
      );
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

  @override
  Widget build(BuildContext context) {
    final List<FeatureCategory> _featureCategories = [
      FeatureCategory(
        name: "",
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.priceTagIcon,
            label: "Price",
            value:
                dummyProperties
                    .map(
                      (e) => "\$${intl.NumberFormat("#,##0").format(e.price)}",
                    )
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitSquareFeetIcon,
            label: "Area",
            value: dummyProperties.map((e) => e.squareFeet).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBedIcon,
            label: "Bedroom",
            value: dummyProperties.map((e) => e.bedrooms).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBathroomIcon,
            label: "Bathroom",
            value: dummyProperties.map((e) => e.bathrooms).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitParkingIcon,
            label: "Parking",
            value: dummyProperties.map((e) => e.parkingGarage).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLockerIcon,
            label: "Storage",
            value: dummyProperties.map((e) => e.lockerStorage).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Utilities",
        // icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.electricityIcon,
            label: "Electricity",
            value:
                dummyProperties
                    .map(
                      (e) => e.propertyDetails2?.electricityIncludedPercentage,
                    )
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWaterIcon,
            label: "Water",
            value:
                dummyProperties
                    .map(
                      (e) => e.propertyDetails2?.hotWaterTankIncludedPercentage,
                    )
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitGasIcon,
            label: "Gas",
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.gasIncludedPercentage)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitHotWaterTankIcon,
            label: "Hot water tank",
            value:
                dummyProperties
                    .map(
                      (e) => e.propertyDetails2?.hotWaterTankIncludedPercentage,
                    )
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitInternetIcon,
            label: "Internet",
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.internetIncludedPercentage)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCableTVIcon,
            label: "Cable TV",
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.cableTvIncludedPercentage)
                    .toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Living Room",
        icon: getShuffleImageAccordingPropertyLength(
          images: [
            ImagePath.tempLivingRoomIcon,
            ImagePath.tempLivingRoomImage1,
            ImagePath.tempLivingRoomImage2,
          ],
        ),
        // icon: dummyProperties.map((e) => ImagePath.tempLivingRoomIcon).toList(),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.flooringIcon,
            label: "Flooring",
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.floorInUnit)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.fireplaceIcon,
            label: "Fireplace",
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.firePit)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.balconyIcon,
            label: "Balcony",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowsIcon,
            label: "Window",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: "Window Cover",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - Living Room",
        // icon: ImagePath.tempLivingRoomIcon,
        // icon: dummyProperties.map((e) => ImagePath.tempLivingRoomIcon).toList(),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitSeatingIcon,
            label: "Seating",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTableIcon,
            label: "Table",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLightingIcon,
            label: "Lighting",
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.outdoorLight)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLightingIcon,
            label: "Lighting",
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.outdoorLight)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTVIcon,
            label: "TV",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitSoundSystemIcon,
            label: "Sound System",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.airConditioningIcon,
            label: "Air conditioning",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.heatingIcon,
            label: "Heating",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDiningTableIcon,
            label: "Dining Table",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitFireExtinguisherIcon,
            label: "Extinguisher",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMiniFridgeIcon,
            label: "Mini fridge",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWallHangingsIcon,
            label: "Wall Hanging",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitIndoorPlansIcon,
            label: "Indoor Plants",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitGameHubIcon,
            label: "Game Hub",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Kitchen",
        icon: getShuffleImageAccordingPropertyLength(
          images: [
            ImagePath.kitchenImage,
            ImagePath.tempPropertyKitchenImage2,
            ImagePath.tempPropertyKitchenImage3,
          ],
        ),
        // icon: dummyProperties.map((e) => ImagePath.kitchenImage).toList(),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.flooringIcon,
            label: "Flooring",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.countertopIcon,
            label: "Countertop",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLastRenovatedIcon,
            label: "Renovated",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowsIcon,
            label: "Window",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: "Window Cover",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Kitchen Appliances",
        // icon: ImagePath.kitchenImage,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.refrigeratorIcon,
            label: "Refrigerator",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.rangeStoveIcon,
            label: "Range/Stove",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWallOvenIcon,
            label: "Wall Oven",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.cooktopIcon,
            label: "Cooktop",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.dishwasherIcon,
            label: "Dishwasher",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.microwaveIcon,
            label: "Microwave",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWineFridgeIcon,
            label: "Wine Fridge",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.ventilationHoodIcon,
            label: "Ventilation Hood",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCoffeeMakerIcon,
            label: "Coffee Maker",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBlenderIcon,
            label: "Blender",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - Kitchen",
        // icon: ImagePath.tempPropertyKitchenImage,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitPotsAndPansIcon,
            label: "Pots and Pans",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCookingUtensilIcon,
            label: "Cooking Utensil",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitGlasswareIcon,
            label: "Glassware",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitGlasswareIcon,
            label: "Glassware",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDishesAndCutleryIcon,
            label: "Dishes and cutlery",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCleaningProductsIcon,
            label: "Cleaning products",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitPlatesAndCupsIcon,
            label: "Plates & Cups",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitContainersIcon,
            label: "Containers",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDiningTableIcon,
            label: "Dining Table",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitFireExtinguisherIcon,
            label: "Extinguisher",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitKettleIcon,
            label: "Kettle",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTrashBinIcon,
            label: "Trash bin",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitUtensilsStorageIcon,
            label: "Utensils storage",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitToasterIcon,
            label: "Toaster",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Bedroom",
        icon: getShuffleImageAccordingPropertyLength(
          images: [
            ImagePath.bedroomImage,
            ImagePath.tempBedRoomIcon,
            ImagePath.tempLivingRoomImage2,
          ],
        ),
        // icon: dummyProperties.map((e) => ImagePath.bedroomImage).toList(),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.flooringIcon,
            label: "Flooring",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.closetsIcon,
            label: "Closets",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.fireplaceIcon,
            label: "Fireplace",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowsIcon,
            label: "Window",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: "Window Cover",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - Bedroom",
        // icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitBedIcon,
            label: "Beds",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBedIcon,
            label: "Beds",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBedIcon,
            label: "Mattress",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLinensIcon,
            label: "Linens",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitAirCirculationIcon,
            label: "Air Circulation",
            value: dummyProperties.map((e) => false).toList(),
          ),
          // FeatureItem(icon: ImagePath.unitTableIcon, label: "Table Lamps"),
          FeatureItem(
            icon: ImagePath.unitLightingIcon,
            label: "Lighting",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLightingIcon,
            label: "Lighting",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.airConditioningIcon,
            label: "Air conditioning",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.heatingIcon,
            label: "Heating",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTVIcon,
            label: "TV",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.indoorPlants,
            label: "Indoor Plants",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitPillowIcon,
            label: "Pillows",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDresserIcon,
            label: "Dresser",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMirrorIcon,
            label: "Mirror",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWallHangingsIcon,
            label: "Wall Hanging",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMiniFridgeIcon,
            label: "Mini fridge",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "En-Suite Bathroom",
        icon: getShuffleImageAccordingPropertyLength(
          images: [
            ImagePath.tempBathroomImage1,
            ImagePath.tempBathroomImage2,
            ImagePath.bathroomImage3,
          ],
        ),
        // icon: dummyProperties.map((e) => ImagePath.tempBathroomImage1).toList(),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitShowerIcon,
            label: "Shower/bath",
            value: dummyProperties.map((e) => "Walk-In Shower").toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCountertopsIcon,
            label: "Countertops",
            value: dummyProperties.map((e) => "Granite").toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLastRenovatedIcon,
            label: "Renovated",
            value: dummyProperties.map((e) => "2025").toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWindowIcon,
            label: "Window",
            value: dummyProperties.map((e) => true).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: "Window Cover",
            value: dummyProperties.map((e) => "Roller Blinds").toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - En-Suite Bathroom",
        // icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitTowelsIcon,
            label: "Towels",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTowelsIcon,
            label: "Towels",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBathCurtainIcon,
            label: "Bath curtain",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitIndoorPlansIcon,
            label: "Indoor Plants",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitShelfStorageIcon,
            label: "Shelf/Storage",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMirrorIcon,
            label: "Mirror",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitEssentialsIcon,
            label: "Essentials",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitToiletPaperIcon,
            label: "Toilet paper",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTowelRackIcon,
            label: "Towel Rack",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitSoapDispenserIcon,
            label: "Soap dispenser",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Bathroom",
        // icon: dummyProperties.map((e) => ImagePath.tempBathroomImage1).toList(),
        icon: getShuffleImageAccordingPropertyLength(
          images: [
            ImagePath.tempBathroomImage1,
            ImagePath.tempBathroomImage2,
            ImagePath.bathroomImage3,
          ],
          addNull: true,
        ),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitShowerIcon,
            label: "Shower/bath",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCountertopsIcon,
            label: "Countertops",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLastRenovatedIcon,
            label: "Renovated",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWindowIcon,
            label: "Window",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: "Window Cover",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Furnishing - Bathroom",
        // icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitTowelsIcon,
            label: "Towels",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTowelsIcon,
            label: "Towels",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBathCurtainIcon,
            label: "Bath curtain",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitIndoorPlansIcon,
            label: "Indoor Plants",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitShelfStorageIcon,
            label: "Shelf/Storage",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMirrorIcon,
            label: "Mirror",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitEssentialsIcon,
            label: "Essentials",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitToiletPaperIcon,
            label: "Toilet paper",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTowelRackIcon,
            label: "Towel Rack",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitSoapDispenserIcon,
            label: "Soap dispenser",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Laundry & HVAC",
        // icon: dummyProperties.map((e) => ImagePath.laundryImage).toList(),
        icon: getShuffleImageAccordingPropertyLength(
          images: [ImagePath.laundryImage, ImagePath.tempLaundryIcon],
        ),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitDryerIcon,
            label: "Washer & Dryer",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.centralHVACIcon,
            label: "Central HVAC",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.heatingACIcon,
            label: "Heating & A/C",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.heatedFloorsIcon,
            label: "Heated Floors",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Extra Appliances",
        // icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.washerIcon,
            label: "Washer",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDryerIcon,
            label: "Dryer",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.furnaceIcon,
            label: "Furnace/Boiler",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.waterHeaterIcon,
            label: "Water Heater Tank",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.airConditioningIcon,
            label: "Air Conditioning",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitVacuumCleanerIcon,
            label: "Vacuum cleaner",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Parking & transportation",
        // icon: dummyProperties.map((e) => ImagePath.tempBathroomImage1).toList(),
        icon: getShuffleImageAccordingPropertyLength(
          images: [
            ImagePath.tempBathroomImage1,
            ImagePath.parkingImage,
            ImagePath.parkingImage,
          ],
        ),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.wheelchairAccessIcon,
            label: "Wheelchair Access",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingRemoteGarageIcon,
            label: "Remote garage",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingVisitorsParkingIcon,
            label: "Visitors parking",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingParkingGarageIcon,
            label: "Parking garage",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingBikeStorageIcon,
            label: "Bike storage",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingBusTransitIcon,
            label: "Bus transit",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingSubwayAccessIcon,
            label: "Subway access",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingEVChargingPointIcon,
            label: "EV charging",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingCarWashIcon,
            label: "Car wash",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingParkingSecurityIcon,
            label: "Parking security",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Outdoor Amenities",
        // icon: dummyProperties.map((e) => ImagePath.tempBathroomImage1).toList(),
        icon: getShuffleImageAccordingPropertyLength(
          images: [
            ImagePath.outdoorAmenitiesImage,
            ImagePath.tempOutdoorAmenitiesIcon,
          ],
        ),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.barbecueAreaIcon,
            label: "Barbecue area",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.rooftopPatioIcon,
            label: "Rooftop Patio",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.outdoorPoolIcon,
            label: "Outdoor Pool",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingJacuzziIcon,
            label: "Jacuzzi",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.cabanasIcon,
            label: "Cabanas",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.patioIcon,
            label: "Patio",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.childPlayAreaAmenitiesIcon,
            label: "Child Play Area",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.outdoorGames,
            label: "Outdoor Games",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingFirePitIcon,
            label: "Fire pit",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingGardenIcon,
            label: "Garden/Lawn",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingSportsFacilitiesIcon,
            label: "Sports Facilities",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingOutdoorLightIcon,
            label: "Outdoor light",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingFencingIcon,
            label: "Fencing",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: "Recreational Amenities",
        icon: getShuffleImageAccordingPropertyLength(
          images: [
            ImagePath.recreationalAmenitiesImage,
            ImagePath.temprRecreationalAmenitiesIcon,
          ],
        ),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.gymIcon,
            label: "Gym",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.yogaRoomIcon,
            label: "Yoga/Pilates Room",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.billiardsRoomIcon,
            label: "Billiards room",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.gamesRoomIcon,
            label: "Games room",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.partyRoomIcon,
            label: "Party room",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.recRoomIcon,
            label: "Rec Room",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.meetingRoomIcon,
            label: "Meeting room",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.libraryIcon,
            label: "Library",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.movieRoomIcon,
            label: "Movie room",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.indoorPoolIcon,
            label: "Indoor pool",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.whirlpoolIcon,
            label: "Whirlpool",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.saunaIcon,
            label: "Sauna",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.steamRoomIcon,
            label: "Steam room",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.childPlayAreaAmenitiesIcon,
            label: "Child play area",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.basketballIcon,
            label: "Basketball",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.tennisCourtIcon,
            label: "Tennis",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.golfRangeIcon,
            label: "Golf Range",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.bowlingAlleyIcon,
            label: "Bowling alley",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.pianoLoungeIcon,
            label: "Piano lounge",
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingMiniBarIcon,
            label: "Mini Bar",
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
    ];
    return Scaffold(
      appBar: CommonAppbar(title: "Comparison"),
      body:
          dummyProperties.isEmpty
              ? const AppLoader()
              : Column(
                children: [
                  8.verticalSpace,
                  SizedBox(
                    height: 64.h,
                    child: ScrollablePositionedList.separated(
                      shrinkWrap: true,
                      itemScrollController: horizontalTabScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(
                        vertical: 2.h,
                        horizontal: 16.w,
                      ),
                      itemBuilder:
                          (context, index) => Visibility(
                            visible: titleList[index].isNotEmpty,
                            replacement: 0.horizontalSpace,
                            child: IntrinsicWidth(
                              key: tabKeys[index],
                              child: GestureDetector(
                                onTap:
                                    () =>
                                        scrollToTitle(titleList[index], index),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 11,
                                      ),
                                      child: Text(
                                        titleList[index],
                                        style: AppTextStyleSU.regular16(
                                          titleList[index] == activeTitle
                                              ? AppColors.primaryText
                                              : AppColors.secondaryText,
                                        ),
                                      ),
                                    ),

                                    if (titleList.indexOf(activeTitle) == index)
                                      Container(
                                        height: 2,
                                        width:
                                            double
                                                .infinity, // <-- now works dynamically
                                        color: AppColors.primaryText,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      separatorBuilder: (context, index) => 8.verticalSpace,
                      itemCount: titleList.length,
                    ),
                  ),
                  //properties photo and address
                  Builder(
                    builder: (context) {
                      final firstWhere = _featureCategories.firstWhere(
                        (element) => element.name == activeTitle,
                      );
                      if (firstWhere.icon != null) {
                        return _buildComparisonTable(
                          imagePath: firstWhere.icon,
                        );
                      }
                      return _buildComparisonTable();
                    },
                  ),
                  if (activeTitle.isNotEmpty)
                    Container(
                      alignment: AlignmentGeometry.centerLeft,
                      padding: EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      color: Colors.white,
                      child: Text(
                        activeTitle,
                        style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: verticalFullBodyScrollController,
                      child: Column(
                        spacing: 16,
                        children: [
                          Stack(
                            children: [
                              ///values
                              Padding(
                                padding: EdgeInsets.only(left: 48.w),
                                child: SingleChildScrollView(
                                  controller: _horizontalScrollControllerBody,
                                  scrollDirection: Axis.horizontal,
                                  child: Column(
                                    children: [
                                      ..._featureCategories.map((e) {
                                        return Column(
                                          key: sectionKeys[e.name],
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            if (e.name.isNotEmpty &&
                                                (e.name != activeTitle))
                                              Container(
                                                height: 70.h,
                                              ),
                                            if (e.icon != null &&
                                                (e.name != activeTitle))
                                              SizedBox(height: 160.h),
                                            ...e.features.map((feature) {
                                              return Container(
                                                height: 67.7,
                                                alignment: Alignment.bottomLeft,
                                                margin: EdgeInsets.only(left: 16.w),
                                                child: IntrinsicHeight(
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .start,
                                                    children:
                                                    (feature.value ?? []).map((
                                                        prop,
                                                        ) {
                                                      var textValue = "-";
                                                      if (prop
                                                      is bool) {
                                                        textValue =
                                                        prop
                                                            ? "Included"
                                                            : "Not Included";
                                                      } else if (prop
                                                      is String) {
                                                        textValue =
                                                            prop;
                                                      } else if (prop
                                                      is int) {
                                                        textValue =
                                                        "$prop";
                                                      } else if (prop
                                                      is double) {
                                                        textValue =
                                                        "$prop";
                                                      } else if (prop
                                                      is num) {
                                                        textValue =
                                                        "${prop.toInt()}";
                                                      } else {
                                                        textValue =
                                                        "-";
                                                      }
                                                      return SizedBox(
                                                        width:
                                                        180.w,
                                                        child: Text(
                                                          textValue,
                                                          style: AppTextStyleSU.regular16(
                                                            AppColors
                                                                .subTextColor,
                                                          ),
                                                        ),
                                                      );
                                                    }).toList(),
                                                  ),
                                                ),
                                              );
                                            }),
                                          ],
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              ),

                              ///headers
                              Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                  MainAxisAlignment.start,
                                  children: [
                                    ..._featureCategories.map((e) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (e.name.isNotEmpty &&
                                              (e.name != activeTitle))
                                            if (e.name.contains(" - "))
                                              Container(
                                                height: 70.h,
                                                width:
                                                    MediaQuery.of(
                                                      context,
                                                    ).size.width,
                                                padding: EdgeInsets.only(
                                                  bottom: 24.h,
                                                  top: 28.h,
                                                ),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      e.name.split(" - ")[0],
                                                      style:
                                                          AppTextStyleSU.semiBold18(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                    Text(
                                                      " - ",
                                                      style:
                                                      AppTextStyleSU.semiBold18(
                                                        AppColors
                                                            .primaryText,
                                                      ),
                                                    ),
                                                    Text(
                                                      e.name.split(" - ")[1],
                                                      style:
                                                          AppTextStyleSU.regular18(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                            else
                                              Container(
                                                height: 70.h,
                                                width:
                                                    MediaQuery.of(
                                                      context,
                                                    ).size.width,
                                                padding: EdgeInsets.only(
                                                  bottom: 24.h,
                                                  top: 28.h,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      e.name,
                                                      style:
                                                          AppTextStyleSU.semiBold18(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          if (e.icon != null &&
                                              (e.name != activeTitle))
                                            SizedBox(
                                              height: 160.h,
                                              child: ListView.separated(
                                                shrinkWrap: true,
                                                scrollDirection:
                                                Axis.horizontal,
                                                itemCount:
                                                widget
                                                    .comparePropertyIds
                                                    .length,
                                                separatorBuilder:
                                                    (context, index) =>
                                                15.horizontalSpace,
                                                itemBuilder: (
                                                    context,
                                                    index,
                                                    ) {
                                                  return SizedBox(
                                                    height: 160.h,
                                                    width: 172.w,
                                                    child: ClipRRect(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                        16,
                                                      ),
                                                      child: Image.asset(
                                                        e.icon?[index] ??
                                                            '',
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ...e.features.map((feature) {
                                            return Container(
                                              height: 66.h,
                                              alignment: Alignment.topLeft,
                                              padding: EdgeInsets.symmetric(
                                                vertical: 16.h,
                                              ),
                                              child: IntrinsicHeight(
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Container(
                                                      height: 66.h,
                                                      color:
                                                          AppColors
                                                              .textWhiteColor,
                                                      child: SvgPicture.asset(
                                                        feature.icon,
                                                        height: 32.h,
                                                        width: 32.w,
                                                      ),
                                                    ),
                                                    12.horizontalSpace,
                                                    Text(
                                                      feature.label,
                                                      style:
                                                          AppTextStyleSU.regular18(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }),
                                        ],
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          24.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }

  Widget _buildComparisonTable({List<String?>? imagePath}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: _horizontalScrollControllerHeader,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: SizedBox(
        height: 227.h,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
                  dummyProperties.map((p) {
                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: SizedBox(
                        width: 173.w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FeatureColumnWithLabels(
                              property: p,
                              imagePath:
                                  imagePath == null
                                      ? null
                                      : imagePath[widget.comparePropertyIds
                                          .indexOf(p.id ?? '')],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  List<String?>? getShuffleImageAccordingPropertyLength({
    required List<String> images,
    bool addNull = false,
  }) {
    List<String?> output = [];

    if (images.isEmpty) {
      return [null, null, null, null];
    }

    // Fill exactly 4 items
    for (int i = 0; i < widget.comparePropertyIds.length; i++) {
      if (i < images.length) {
        output.add(images[i % images.length]); // repeat when index exceeds
      } else {
        output.add(addNull ? null : images[i % images.length]);
      }
    }

    return output;
  }
}

// Supporting data classes
class FeatureCategory {
  final String name;
  final List<String?>? icon;
  final ScrollController scrollController;
  final List<FeatureItem> features;

  FeatureCategory({
    required this.name,
    this.icon,
    required this.scrollController,
    required this.features,
  });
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
    final addressParts = (property.address ?? "Unknown Address, Unknown City")
        .split(',');
    final mainAddress = addressParts.first.trim();
    final cityState =
        addressParts.length > 1 ? addressParts.sublist(1).join(',').trim() : "";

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
  final String? imagePath;
  final bool isRequestMedia;
  const FeatureColumnWithLabels({
    super.key,
    required this.property,
    this.imagePath,
    this.isRequestMedia = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child:
              isRequestMedia
                  ? Image.asset(
                    ImagePath.requestMediaImage,
                    height: 173.h,
                    width: 173.w,
                    fit: BoxFit.cover,
                  )
                  : imagePath != null
                  ? Image.asset(
                    imagePath!,
                    height: 173.h,
                    width: 173.w,
                    fit: BoxFit.cover,
                  )
                  : AppCacheImage(
                    url: property.thumbnailUrl ?? '',
                    height: 173.h,
                    width: 173.w,
                    fit: BoxFit.cover,
                  ),
        ),
        16.verticalSpace,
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
                  property.address ?? '',
                  style: AppTextStyleSU.regular18(AppColors.textBlackColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
