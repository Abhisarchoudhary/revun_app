part of '../add_property_state.dart';

class KitchenInfoState {
  final CounterTop? counterTop;
  final FlooringType? flooringType;
  final HasWindow? hasWindow;
  final WindowCovering? windowCovering;
  final int? lastRenovatedYear;
  final List<KitchenAppliance> appliances;
  final List<ItemWithOption>? furnitureWithOptions;
  final List<Item>? furnitureItems;

  int get totalSelectedItems {
    return appliances.where((appliance) => appliance.isSelected).length;
  }

  int get totalSelectedFurnitureItems {
    int total = 0;

    // Count selected furniture items
    if (furnitureItems != null) {
      total += furnitureItems!.where((item) => item.isSelected).length;
    }

    // Count selected options from furniture items with options
    if (furnitureWithOptions != null) {
      for (final item in furnitureWithOptions!) {
        // Count all selected options, not just items marked as isSelected
        total +=
            item.selectedOptions.where((option) => option.isNotEmpty).length;
      }
    }

    return total;
  }

  static KitchenInfoState initial() {
    return KitchenInfoState(
      appliances: [
        KitchenAppliance(
          name: "Refrigerator",
          iconPath: ImagePath.refrigeratorIcon,
        ),
        KitchenAppliance(
          name: "Range/Stove",
          iconPath: ImagePath.rangeStoveIcon,
        ),
        KitchenAppliance(
          name: "Wall Oven",
          iconPath: ImagePath.unitWallOvenIcon,
        ),
        KitchenAppliance(name: "Cooktop", iconPath: ImagePath.cooktopIcon),
        KitchenAppliance(
          name: "Dishwasher",
          iconPath: ImagePath.dishwasherIcon,
        ),
        KitchenAppliance(name: "Microwave", iconPath: ImagePath.microwaveIcon),
        KitchenAppliance(
          name: "Wine Fridge",
          iconPath: ImagePath.unitWineFridgeIcon,
        ),
        KitchenAppliance(
          name: "Ventilation Hood",
          iconPath: ImagePath.ventilationHoodIcon,
        ),
        KitchenAppliance(
          name: "Coffee Maker",
          iconPath: ImagePath.unitCoffeeMakerIcon,
        ),
        KitchenAppliance(name: "Blender", iconPath: ImagePath.unitBlenderIcon),
      ],
      furnitureWithOptions: [
        ItemWithOption(
          name: "Utensils",
          iconPath: ImagePath.unitCookingUtensilIcon,
          options: [
            "Silicone Spatula",
            "Stainless Steel Whisk",
            "Wooden Spoon",
            "Non-Stick Baking Sheet",
            "Measuring Cups",
            "Mandolin Slicer",
          ],
        ),
        ItemWithOption(
          name: "Glassware",
          iconPath: ImagePath.unitGlasswareIcon,
          options: [
            "Wine Glass",
            "Mason Jar",
            "Coffee Mug",
            "Bowl",
            "Decanter",
          ],
        ),
        ItemWithOption(
          name: "Pots & Pans",
          iconPath: ImagePath.unitPotsAndPansIcon,
          options: [
            "Cast Iron Skillet",
            "Non-Stick Frying Pan",
            "Stainless Steel Saucepan",
            "Ceramic Bakeware",
            "Copper Stock Pot",
          ],
        ),
      ],
      furnitureItems: [
        Item(
          name: "Dishes and\nCutlery",
          iconPath: ImagePath.unitDishesAndCutleryIcon,
        ),
        Item(
          name: "Cleaning\nProducts",
          iconPath: ImagePath.unitCleaningProductsIcon,
        ),
        Item(name: "Plates &\nCups", iconPath: ImagePath.unitPlatesAndCupsIcon),
        Item(name: "Containers", iconPath: ImagePath.unitContainersIcon),
        Item(name: "Dining\nTable", iconPath: ImagePath.unitDiningTableIcon),
        Item(name: "Kettle", iconPath: ImagePath.unitKettleIcon),
        Item(name: "Trash Bin", iconPath: ImagePath.unitTrashBinIcon),
        Item(
          name: "Fire\nExtinguisher",
          iconPath: ImagePath.unitFireExtinguisherIcon,
        ),
        Item(
          name: "Utensils\nStorage",
          iconPath: ImagePath.unitUtensilsStorageIcon,
        ),
        Item(name: "Toaster", iconPath: ImagePath.unitToasterIcon),
      ],
    );
  }

  KitchenInfoState({
    this.counterTop,
    this.flooringType,
    this.hasWindow,
    this.windowCovering,
    this.lastRenovatedYear,
    this.appliances = const [],
    this.furnitureWithOptions,
    this.furnitureItems,
  });

  KitchenInfoState copyWith({
    NullableValue<FlooringType>? flooringType,
    NullableValue<HasWindow>? hasWindow,
    NullableValue<WindowCovering>? windowCovering,
    NullableValue<CounterTop>? counterTop,
    NullableValue<int>? lastRenovatedYear,
    List<KitchenAppliance>? appliances,
    List<ItemWithOption>? furnitureWithOptions,
    List<Item>? furnitureItems,
  }) {
    return KitchenInfoState(
      flooringType:
          flooringType != null ? flooringType.value : this.flooringType,
      hasWindow: hasWindow != null ? hasWindow.value : this.hasWindow,
      windowCovering:
          windowCovering != null ? windowCovering.value : this.windowCovering,
      counterTop: counterTop != null ? counterTop.value : this.counterTop,
      lastRenovatedYear:
          lastRenovatedYear != null
              ? lastRenovatedYear.value
              : this.lastRenovatedYear,
      appliances: appliances ?? this.appliances,
      furnitureWithOptions: furnitureWithOptions ?? this.furnitureWithOptions,
      furnitureItems: furnitureItems ?? this.furnitureItems,
    );
  }
}

enum CounterTop {
  granite("Granite"),
  marble("Marble"),
  quartz("Quartz"),
  quartzite("Quartzite"),
  laminate("Laminate"),
  butcherBlockWood("Butcher Block / Wood"),
  stainlessSteel("Stainless Steel"),
  concrete("Concrete"),
  ceramicTile("Ceramic Tile"),
  porcelainTile("Porcelain Tile"),
  glass("Glass"),
  acrylicSolidSurface("Acrylic / Solid Surface"),
  recycledMaterial("Recycled Material");

  final String displayName;
  const CounterTop(this.displayName);
}

class KitchenAppliance {
  final String name;
  final String iconPath;
  bool isSelected;
  List<String> availableBrands;
  String? selectedBrand;
  List<String> availableColors;
  String? selectedColor;

  KitchenAppliance({
    required this.name,
    required this.iconPath,
    this.isSelected = false,
    this.availableBrands = const [],
    this.selectedBrand,
    this.availableColors = const [],
    this.selectedColor,
  });
}
