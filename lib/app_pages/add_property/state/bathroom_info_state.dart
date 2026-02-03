part of '../add_property_state.dart';

class BathroomInfoState {
  final ShowerType? showerType;
  final CounterTop? counterTop;
  final HasWindow? hasWindow;
  final WindowCovering? windowCovering;
  int? lastRenovatedYear;
  final List<ItemWithOption>? furnitureWithOptionsList;
  final List<Item>? furnitureList;

  int get totalSelectedFurnitureItems {
    int total = 0;

    // Count selected furniture items
    if (furnitureList != null) {
      total += furnitureList!.where((item) => item.isSelected).length;
    }

    // Count selected options from furniture items with options
    // Items are considered selected when they have selectedOptions (counter > 0)
    if (furnitureWithOptionsList != null) {
      for (final item in furnitureWithOptionsList!) {
        total += item.selectedOptions.length;
      }
    }

    return total;
  }

  BathroomInfoState({
    this.showerType,
    this.counterTop,
    this.hasWindow,
    this.windowCovering,
    this.furnitureWithOptionsList,
    this.furnitureList,
    this.lastRenovatedYear,
  });

  static BathroomInfoState initial() {
    return BathroomInfoState(
      furnitureWithOptionsList: [
        ItemWithOption(
          name: "Towels",
          iconPath: ImagePath.unitTowelsIcon,
          options: [
            "Cotton Bath Towel",
            "Microfiber Towel",
            "Bamboo Towel",
            "Turkish Towel",
            "Hammam Towel",
            "Quick-Dry Travel Towel",
          ],
        ),
      ],
      furnitureList: [
        Item(name: "Bath Curtain", iconPath: ImagePath.unitBathCurtainIcon),
        Item(name: "Indoor\nPlants", iconPath: ImagePath.indoorPlants),
        Item(name: "Shelf/\nStorage", iconPath: ImagePath.unitShelfStorageIcon),
        Item(name: "Mirror", iconPath: ImagePath.unitMirrorIcon),
        Item(name: "Essentials", iconPath: ImagePath.unitEssentialsIcon),
        Item(name: "Toilet Paper", iconPath: ImagePath.unitToiletPaperIcon),
        Item(name: "Towel\nRack", iconPath: ImagePath.unitTowelRackIcon),
        Item(name: "Soap\nDispenser", iconPath: ImagePath.unitSoapDispenserIcon),
      ],
    );
  }

  BathroomInfoState copyWith({
    NullableValue<ShowerType>? showerType,
    NullableValue<CounterTop>? counterTop,
    NullableValue<HasWindow>? hasWindow,
    NullableValue<WindowCovering>? windowCovering,
    NullableValue<int>? lastRenovatedYear,
    List<ItemWithOption>? furnitureWithOptionsList,
    List<Item>? furnitureList,
  }) {
    return BathroomInfoState(
      showerType: showerType != null ? showerType.value : this.showerType,
      counterTop: counterTop != null ? counterTop.value : this.counterTop,
      hasWindow: hasWindow != null ? hasWindow.value : this.hasWindow,
      windowCovering:
          windowCovering != null ? windowCovering.value : this.windowCovering,
      lastRenovatedYear:
          lastRenovatedYear != null
              ? lastRenovatedYear.value
              : this.lastRenovatedYear,
      furnitureWithOptionsList:
          furnitureWithOptionsList ?? this.furnitureWithOptionsList,
      furnitureList: furnitureList ?? this.furnitureList,
    );
  }
}

enum ShowerType {
  walkInShower("Walk-in Shower"),
  bathtub("Bathtub"),
  showerStall("Shower Stall"),
  jacuzzi("Jacuzzi"),
  none("None");

  final String displayName;
  const ShowerType(this.displayName);
}
