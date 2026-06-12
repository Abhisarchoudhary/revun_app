import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' as intl;
import 'package:revun/api/api_service/wishlist_services.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/compare_properties_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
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
    final loc = AppLocalizations.of(context);
    final List<FeatureCategory> _featureCategories = [
      FeatureCategory(
        name: "",
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.priceTagIcon,
            label: loc.propertyComparisonPrice,
            value:
                dummyProperties
                    .map(
                      (e) => "\$${intl.NumberFormat("#,##0").format(e.price)}",
                    )
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitSquareFeetIcon,
            label: loc.propertyComparisonArea,
            value: dummyProperties.map((e) => e.squareFeet).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBedIcon,
            label: loc.propertyComparisonBedroom,
            value: dummyProperties.map((e) => e.bedrooms).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBathroomIcon,
            label: loc.propertyComparisonBathroom,
            value: dummyProperties.map((e) => e.bathrooms).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitParkingIcon,
            label: loc.propertyComparisonParking,
            value: dummyProperties.map((e) => e.parkingGarage).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLockerIcon,
            label: loc.propertyComparisonStorage,
            value: dummyProperties.map((e) => e.lockerStorage).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonUtilities,
        // icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.electricityIcon,
            label: loc.propertyComparisonElectricity,
            value:
                dummyProperties
                    .map(
                      (e) => e.propertyDetails2?.electricityIncludedPercentage,
                    )
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWaterIcon,
            label: loc.propertyComparisonWater,
            value:
                dummyProperties
                    .map(
                      (e) => e.propertyDetails2?.hotWaterTankIncludedPercentage,
                    )
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitGasIcon,
            label: loc.propertyComparisonGas,
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.gasIncludedPercentage)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitHotWaterTankIcon,
            label: loc.propertyComparisonHotWaterTank,
            value:
                dummyProperties
                    .map(
                      (e) => e.propertyDetails2?.hotWaterTankIncludedPercentage,
                    )
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitInternetIcon,
            label: loc.propertyComparisonInternet,
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.internetIncludedPercentage)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCableTVIcon,
            label: loc.propertyComparisonCableTv,
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.cableTvIncludedPercentage)
                    .toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonLivingRoom,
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
            label: loc.propertyComparisonFlooring,
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.floorInUnit)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.fireplaceIcon,
            label: loc.propertyComparisonFireplace,
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.firePit)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.balconyIcon,
            label: loc.propertyComparisonBalcony,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowsIcon,
            label: loc.propertyComparisonWindow,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: loc.propertyComparisonWindowCover,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonFurnishingLivingRoom,
        // icon: ImagePath.tempLivingRoomIcon,
        // icon: dummyProperties.map((e) => ImagePath.tempLivingRoomIcon).toList(),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitSeatingIcon,
            label: loc.propertyComparisonSeating,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTableIcon,
            label: loc.propertyComparisonTable,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLightingIcon,
            label: loc.propertyComparisonLighting,
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.outdoorLight)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLightingIcon,
            label: loc.propertyComparisonLighting,
            value:
                dummyProperties
                    .map((e) => e.propertyDetails2?.outdoorLight)
                    .toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTVIcon,
            label: loc.propertyComparisonTv,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitSoundSystemIcon,
            label: loc.propertyComparisonSoundSystem,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.airConditioningIcon,
            label: loc.propertyComparisonAirConditioning,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.heatingIcon,
            label: loc.propertyComparisonHeating,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDiningTableIcon,
            label: loc.propertyComparisonDiningTable,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitFireExtinguisherIcon,
            label: loc.propertyComparisonExtinguisher,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMiniFridgeIcon,
            label: loc.propertyComparisonMiniFridge,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWallHangingsIcon,
            label: loc.propertyComparisonWallHanging,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitIndoorPlansIcon,
            label: loc.propertyComparisonIndoorPlants,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitGameHubIcon,
            label: loc.propertyComparisonGameHub,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonKitchen,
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
            label: loc.propertyComparisonFlooring,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.countertopIcon,
            label: loc.propertyComparisonCountertop,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLastRenovatedIcon,
            label: loc.propertyComparisonRenovated,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowsIcon,
            label: loc.propertyComparisonWindow,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: loc.propertyComparisonWindowCover,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonKitchenAppliances,
        // icon: ImagePath.kitchenImage,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.refrigeratorIcon,
            label: loc.propertyComparisonRefrigerator,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.rangeStoveIcon,
            label: loc.propertyComparisonRangeStove,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWallOvenIcon,
            label: loc.propertyComparisonWallOven,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.cooktopIcon,
            label: loc.propertyComparisonCooktop,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.dishwasherIcon,
            label: loc.propertyComparisonDishwasher,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.microwaveIcon,
            label: loc.propertyComparisonMicrowave,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWineFridgeIcon,
            label: loc.propertyComparisonWineFridge,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.ventilationHoodIcon,
            label: loc.propertyComparisonVentilationHood,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCoffeeMakerIcon,
            label: loc.propertyComparisonCoffeeMaker,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBlenderIcon,
            label: loc.propertyComparisonBlender,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonFurnishingKitchen,
        // icon: ImagePath.tempPropertyKitchenImage,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitPotsAndPansIcon,
            label: loc.propertyComparisonPotsAndPans,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCookingUtensilIcon,
            label: loc.propertyComparisonCookingUtensil,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitGlasswareIcon,
            label: loc.propertyComparisonGlassware,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitGlasswareIcon,
            label: loc.propertyComparisonGlassware,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDishesAndCutleryIcon,
            label: loc.propertyComparisonDishesAndCutlery,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCleaningProductsIcon,
            label: loc.propertyComparisonCleaningProducts,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitPlatesAndCupsIcon,
            label: loc.propertyComparisonPlatesAndCups,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitContainersIcon,
            label: loc.propertyComparisonContainers,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDiningTableIcon,
            label: loc.propertyComparisonDiningTable,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitFireExtinguisherIcon,
            label: loc.propertyComparisonExtinguisher,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitKettleIcon,
            label: loc.propertyComparisonKettle,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTrashBinIcon,
            label: loc.propertyComparisonTrashBin,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitUtensilsStorageIcon,
            label: loc.propertyComparisonUtensilsStorage,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitToasterIcon,
            label: loc.propertyComparisonToaster,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonBedroom,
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
            label: loc.propertyComparisonFlooring,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.closetsIcon,
            label: loc.propertyComparisonClosets,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.fireplaceIcon,
            label: loc.propertyComparisonFireplace,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowsIcon,
            label: loc.propertyComparisonWindow,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: loc.propertyComparisonWindowCover,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonFurnishingBedroom,
        // icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitBedIcon,
            label: loc.propertyComparisonBeds,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBedIcon,
            label: loc.propertyComparisonBeds,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBedIcon,
            label: loc.propertyComparisonMattress,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLinensIcon,
            label: loc.propertyComparisonLinens,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitAirCirculationIcon,
            label: loc.propertyComparisonAirCirculation,
            value: dummyProperties.map((e) => false).toList(),
          ),
          // FeatureItem(icon: ImagePath.unitTableIcon, label: "Table Lamps"),
          FeatureItem(
            icon: ImagePath.unitLightingIcon,
            label: loc.propertyComparisonLighting,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLightingIcon,
            label: loc.propertyComparisonLighting,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.airConditioningIcon,
            label: loc.propertyComparisonAirConditioning,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.heatingIcon,
            label: loc.propertyComparisonHeating,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTVIcon,
            label: loc.propertyComparisonTv,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.indoorPlants,
            label: loc.propertyComparisonIndoorPlants,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitPillowIcon,
            label: loc.propertyComparisonPillows,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDresserIcon,
            label: loc.propertyComparisonDresser,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMirrorIcon,
            label: loc.propertyComparisonMirror,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWallHangingsIcon,
            label: loc.propertyComparisonWallHanging,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMiniFridgeIcon,
            label: loc.propertyComparisonMiniFridge,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonEnSuiteBathroom,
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
            label: loc.propertyComparisonShowerBath,
            value: dummyProperties.map((e) => loc.propertyComparisonWalkInShower).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCountertopsIcon,
            label: loc.propertyComparisonCountertops,
            value: dummyProperties.map((e) => loc.propertyComparisonGranite).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLastRenovatedIcon,
            label: loc.propertyComparisonRenovated,
            value: dummyProperties.map((e) => "2025").toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWindowIcon,
            label: loc.propertyComparisonWindow,
            value: dummyProperties.map((e) => true).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: loc.propertyComparisonWindowCover,
            value: dummyProperties.map((e) => loc.propertyComparisonRollerBlinds).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonFurnishingEnSuiteBathroom,
        // icon: ImagePath.tempBedRoomIcon,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitTowelsIcon,
            label: loc.propertyComparisonTowels,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTowelsIcon,
            label: loc.propertyComparisonTowels,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBathCurtainIcon,
            label: loc.propertyComparisonBathCurtain,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitIndoorPlansIcon,
            label: loc.propertyComparisonIndoorPlants,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitShelfStorageIcon,
            label: loc.propertyComparisonShelfStorage,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMirrorIcon,
            label: loc.propertyComparisonMirror,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitEssentialsIcon,
            label: loc.propertyComparisonEssentials,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitToiletPaperIcon,
            label: loc.propertyComparisonToiletPaper,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTowelRackIcon,
            label: loc.propertyComparisonTowelRack,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitSoapDispenserIcon,
            label: loc.propertyComparisonSoapDispenser,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonBathroom,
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
            label: loc.propertyComparisonShowerBath,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitCountertopsIcon,
            label: loc.propertyComparisonCountertops,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitLastRenovatedIcon,
            label: loc.propertyComparisonRenovated,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitWindowIcon,
            label: loc.propertyComparisonWindow,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.windowCoverinIcon,
            label: loc.propertyComparisonWindowCover,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonFurnishingBathroom,
        // icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitTowelsIcon,
            label: loc.propertyComparisonTowels,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTowelsIcon,
            label: loc.propertyComparisonTowels,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitBathCurtainIcon,
            label: loc.propertyComparisonBathCurtain,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitIndoorPlansIcon,
            label: loc.propertyComparisonIndoorPlants,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitShelfStorageIcon,
            label: loc.propertyComparisonShelfStorage,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitMirrorIcon,
            label: loc.propertyComparisonMirror,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitEssentialsIcon,
            label: loc.propertyComparisonEssentials,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitToiletPaperIcon,
            label: loc.propertyComparisonToiletPaper,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitTowelRackIcon,
            label: loc.propertyComparisonTowelRack,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitSoapDispenserIcon,
            label: loc.propertyComparisonSoapDispenser,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonLaundryHvac,
        // icon: dummyProperties.map((e) => ImagePath.laundryImage).toList(),
        icon: getShuffleImageAccordingPropertyLength(
          images: [ImagePath.laundryImage, ImagePath.tempLaundryIcon],
        ),
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.unitDryerIcon,
            label: loc.propertyComparisonWasherAndDryer,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.centralHVACIcon,
            label: loc.propertyComparisonCentralHvac,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.heatingACIcon,
            label: loc.propertyComparisonHeatingAc,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.heatedFloorsIcon,
            label: loc.propertyComparisonHeatedFloors,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonExtraAppliances,
        // icon: ImagePath.tempBathroomImage1,
        scrollController: ScrollController(),
        features: [
          FeatureItem(
            icon: ImagePath.washerIcon,
            label: loc.propertyComparisonWasher,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitDryerIcon,
            label: loc.propertyComparisonDryer,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.furnaceIcon,
            label: loc.propertyComparisonFurnaceBoiler,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.waterHeaterIcon,
            label: loc.propertyComparisonWaterHeaterTank,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.airConditioningIcon,
            label: loc.propertyComparisonAirConditioning,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.unitVacuumCleanerIcon,
            label: loc.propertyComparisonVacuumCleaner,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonParkingTransportation,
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
            label: loc.propertyComparisonWheelchairAccess,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingRemoteGarageIcon,
            label: loc.propertyComparisonRemoteGarage,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingVisitorsParkingIcon,
            label: loc.propertyComparisonVisitorsParking,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingParkingGarageIcon,
            label: loc.propertyComparisonParkingGarage,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingBikeStorageIcon,
            label: loc.propertyComparisonBikeStorage,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingBusTransitIcon,
            label: loc.propertyComparisonBusTransit,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingSubwayAccessIcon,
            label: loc.propertyComparisonSubwayAccess,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingEVChargingPointIcon,
            label: loc.propertyComparisonEvCharging,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingCarWashIcon,
            label: loc.propertyComparisonCarWash,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingParkingSecurityIcon,
            label: loc.propertyComparisonParkingSecurity,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonOutdoorAmenities,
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
            label: loc.propertyComparisonBarbecueArea,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.rooftopPatioIcon,
            label: loc.propertyComparisonRooftopPatio,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.outdoorPoolIcon,
            label: loc.propertyComparisonOutdoorPool,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingJacuzziIcon,
            label: loc.propertyComparisonJacuzzi,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.cabanasIcon,
            label: loc.propertyComparisonCabanas,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.patioIcon,
            label: loc.propertyComparisonPatio,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.childPlayAreaAmenitiesIcon,
            label: loc.propertyComparisonChildPlayArea,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.outdoorGames,
            label: loc.propertyComparisonOutdoorGames,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingFirePitIcon,
            label: loc.propertyComparisonFirePit,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingGardenIcon,
            label: loc.propertyComparisonGardenLawn,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingSportsFacilitiesIcon,
            label: loc.propertyComparisonSportsFacilities,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingOutdoorLightIcon,
            label: loc.propertyComparisonOutdoorLight,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingFencingIcon,
            label: loc.propertyComparisonFencing,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
      FeatureCategory(
        name: loc.propertyComparisonRecreationalAmenities,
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
            label: loc.propertyComparisonGym,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.yogaRoomIcon,
            label: loc.propertyComparisonYogaPilatesRoom,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.billiardsRoomIcon,
            label: loc.propertyComparisonBilliardsRoom,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.gamesRoomIcon,
            label: loc.propertyComparisonGamesRoom,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.partyRoomIcon,
            label: loc.propertyComparisonPartyRoom,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.recRoomIcon,
            label: loc.propertyComparisonRecRoom,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.meetingRoomIcon,
            label: loc.propertyComparisonMeetingRoom,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.libraryIcon,
            label: loc.propertyComparisonLibrary,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.movieRoomIcon,
            label: loc.propertyComparisonMovieRoom,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.indoorPoolIcon,
            label: loc.propertyComparisonIndoorPool,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.whirlpoolIcon,
            label: loc.propertyComparisonWhirlpool,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.saunaIcon,
            label: loc.propertyComparisonSauna,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.steamRoomIcon,
            label: loc.propertyComparisonSteamRoom,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.childPlayAreaAmenitiesIcon,
            label: loc.propertyComparisonChildPlayArea,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.basketballIcon,
            label: loc.propertyComparisonBasketball,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.tennisCourtIcon,
            label: loc.propertyComparisonTennis,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.golfRangeIcon,
            label: loc.propertyComparisonGolfRange,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.bowlingAlleyIcon,
            label: loc.propertyComparisonBowlingAlley,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.pianoLoungeIcon,
            label: loc.propertyComparisonPianoLounge,
            value: dummyProperties.map((e) => false).toList(),
          ),
          FeatureItem(
            icon: ImagePath.buildingMiniBarIcon,
            label: loc.propertyComparisonMiniBar,
            value: dummyProperties.map((e) => false).toList(),
          ),
        ],
      ),
    ];
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).propertyComparisonTitle),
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
                                              Container(height: 70.h),
                                            if (e.icon != null &&
                                                (e.name != activeTitle))
                                              SizedBox(height: 160.h),
                                            ...e.features.map((feature) {
                                              return Container(
                                                height: 66.h,
                                                alignment: Alignment.bottomLeft,
                                                margin: EdgeInsets.only(
                                                  left: 16.w,
                                                ),
                                                child: IntrinsicHeight(
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children:
                                                        (feature.value ?? []).map((
                                                          prop,
                                                        ) {
                                                          var textValue = "-";
                                                          if (prop is bool) {
                                                            textValue =
                                                                prop
                                                                    ? loc.propertyComparisonIncluded
                                                                    : loc.propertyComparisonNotIncluded;
                                                          } else if (prop
                                                              is String) {
                                                            textValue = prop;
                                                          } else if (prop
                                                              is int) {
                                                            textValue = "$prop";
                                                          } else if (prop
                                                              is double) {
                                                            textValue = "$prop";
                                                          } else if (prop
                                                              is num) {
                                                            textValue =
                                                                "${prop.toInt()}";
                                                          } else {
                                                            textValue = "-";
                                                          }
                                                          return SizedBox(
                                                            width: 180.w,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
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
                                                          AppTextStyleSU.semiBold18(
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
                                                itemBuilder: (context, index) {
                                                  return SizedBox(
                                                    height: 160.h,
                                                    width: 172.w,
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                      child: Image.asset(
                                                        e.icon?[index] ?? '',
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
                                                      CrossAxisAlignment.start,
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
                      padding: EdgeInsets.only(right: 14.w),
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
    final addressParts =
        (property.address ?? AppLocalizations.of(context).propertyComparisonUnknownAddress)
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
