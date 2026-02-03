part of '../add_property_state.dart';

class DenInfoState {
  final DenAsBedroom? denAsBedroom;
  final FlooringType? flooringType;
  final Closets? closets;
  final FireplaceType? fireplaceType;
  final HasWindow? hasWindow;
  final List<ItemWithOption>? furnitureWithOptionsList;
  final List<Item>? furnitureList;
  final ItemWithCount? nightstand;

  int get totalSelectedFurnitureItems {
    int total = 0;

    // Count selected furniture items
    if (furnitureList != null) {
      total += furnitureList!.where((item) => item.isSelected).length;
    }

    // Count selected options from furniture items with options
    if (furnitureWithOptionsList != null) {
      for (final item in furnitureWithOptionsList!) {
        total += item.selectedOptions.length;
      }
    }

    return total + (nightstand != null ? nightstand!.count : 0);
  }

  DenInfoState({
    this.denAsBedroom,
    this.flooringType,
    this.closets,
    this.fireplaceType,
    this.hasWindow,
    this.furnitureWithOptionsList,
    this.furnitureList,
    this.nightstand,
  });

  static DenInfoState initial() {
    return DenInfoState(
      nightstand: ItemWithCount(
        name: "Nightstand",
        iconPath: ImagePath.nightstand,
      ),
      furnitureWithOptionsList: [
        ItemWithOption(
          name: "Beds/Mattress",
          iconPath: ImagePath.bedIcon,
          options: [
            "Single Bed",
            "Double Bed",
            "King Bed",
            "Queen Bed",
            "Small Double",
            "Bunk Bed",
            "Murphy Bed",
            "Air Bed",
            "Water Bed",
            "Toddler bed",
            "Floor Mattress",
            "Hammock",
            "Cot",
          ],
        ),
        ItemWithOption(
          name: "Linens",
          iconPath: ImagePath.unitLinensIcon,
          options: [
            "Mattress Cover",
            "Bedding Sets",
            "Comforters",
            "Blankets",
            "Bedspread",
          ],
        ),
        ItemWithOption(
          name: "Air Circulation",
          iconPath: ImagePath.unitAirCirculationIcon,
          options: [
            "Ceiling Fan",
            "Portable Air Purifier",
            "Window Exhaust Fan",
            "HVAC System",
            "Box Fan",
          ],
        ),
        ItemWithOption(
          name: "Lighting",
          iconPath: ImagePath.unitLightingIcon,
          options: [
            "Table Lamps",
            "Pendant Lights",
            "Wall Sconces",
            "Floor Lamps",
            "Recessed Lighting",
            "Smart Bulbs",
          ],
        ),
      ],
      furnitureList: [
        Item(name: "Air conditioning", iconPath: ImagePath.airConditioningIcon),
        Item(name: "Heating", iconPath: ImagePath.heatingIcon),
        Item(name: "TV", iconPath: ImagePath.unitTVIcon),
        Item(name: "Indoor Plants", iconPath: ImagePath.indoorPlants),
        Item(name: "Work space", iconPath: ImagePath.unitWorkSpaceIcon),
        Item(name: "Pillows", iconPath: ImagePath.unitPillowIcon),
        Item(name: "Dresser", iconPath: ImagePath.unitDresserIcon),
        Item(name: "Mirror", iconPath: ImagePath.unitMirrorIcon),
        Item(name: "Wall Hangings", iconPath: ImagePath.unitWallHangingsIcon),
        Item(name: "Mini fridge", iconPath: ImagePath.unitMiniFridgeIcon),
      ],
    );
  }

  DenInfoState copyWith({
    NullableValue<DenAsBedroom>? denAsBedroom,
    NullableValue<FlooringType>? flooringType,
    NullableValue<Closets>? closets,
    NullableValue<FireplaceType>? fireplaceType,
    NullableValue<HasWindow>? hasWindow,
    List<ItemWithOption>? furnitureWithOptionsList,
    List<Item>? furnitureList,
    ItemWithCount? nightstand,
  }) {
    return DenInfoState(
      denAsBedroom:
          denAsBedroom == null ? this.denAsBedroom : denAsBedroom.value,
      flooringType:
          flooringType == null ? this.flooringType : flooringType.value,
      closets: closets == null ? this.closets : closets.value,
      fireplaceType:
          fireplaceType == null ? this.fireplaceType : fireplaceType.value,
      hasWindow: hasWindow == null ? this.hasWindow : hasWindow.value,
      furnitureWithOptionsList:
          furnitureWithOptionsList ?? this.furnitureWithOptionsList,
      furnitureList: furnitureList ?? this.furnitureList,
      nightstand: nightstand ?? this.nightstand,
    );
  }
}

enum DenAsBedroom {
  yes("Yes"),
  no("No");

  final String displayName;
  const DenAsBedroom(this.displayName);
}
