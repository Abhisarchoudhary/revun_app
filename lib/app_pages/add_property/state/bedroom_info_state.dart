part of '../add_property_state.dart';

class BedroomInfoState {
  final FlooringType? flooringType;
  final FireplaceType? fireplaceType;
  final HasWindow? hasWindow;
  final WindowCovering? windowCovering;
  final Closets? closets;
  final HasBathroom? hasBathroom;
  final List<ItemWithOption>? furnitureWithOptionsList;
  final List<Item>? furnitureList;
  final ItemWithCount? nightstand;
  final BathroomInfoState? bathroomInfoState;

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

    // Count nightstand items based on count
    return total + (nightstand?.count ?? 0);
  }

  BedroomInfoState({
    this.flooringType,
    this.fireplaceType,
    this.hasWindow,
    this.windowCovering,
    this.closets,
    this.hasBathroom,
    this.furnitureWithOptionsList = const [],
    this.furnitureList = const [],
    this.nightstand,
    this.bathroomInfoState,
  });

  static BedroomInfoState initial() {
    return BedroomInfoState(
      bathroomInfoState: BathroomInfoState.initial(),
      nightstand: ItemWithCount(
        name: "Nightstand",
        iconPath: ImagePath.nightstand,
      ),
      furnitureWithOptionsList: [
        ItemWithOption(
          name: "Beds/Mattress",
          iconPath: ImagePath.unitBedIcon,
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
          iconPath: ImagePath.fanIcon,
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
        Item(
          name: "Air\nConditioning",
          iconPath: ImagePath.airConditioningIcon,
        ),
        Item(name: "Heating", iconPath: ImagePath.heatingIcon),
        Item(name: "TV", iconPath: ImagePath.unitTVIcon),
        Item(name: "Indoor\nPlants", iconPath: ImagePath.indoorPlants),
        Item(name: "Work\nSpace", iconPath: ImagePath.unitWorkSpaceIcon),
        Item(name: "Pillows", iconPath: ImagePath.unitPillowIcon),
        Item(name: "Dresser", iconPath: ImagePath.unitDresserIcon),
        Item(name: "Mirror", iconPath: ImagePath.unitMirrorIcon),
        Item(name: "Wall\nHangings", iconPath: ImagePath.unitWallHangingsIcon),
        Item(name: "Mini\nFridge", iconPath: ImagePath.unitMiniFridgeIcon),
      ],
    );
  }

  BedroomInfoState copyWith({
    NullableValue<FlooringType>? flooringType,
    NullableValue<FireplaceType>? fireplaceType,
    NullableValue<HasWindow>? hasWindow,
    NullableValue<WindowCovering>? windowCovering,
    NullableValue<Closets>? closets,
    NullableValue<HasBathroom>? hasBathroom,
    List<ItemWithOption>? furnitureWithOptionsList,
    List<Item>? furnitureList,
    ItemWithCount? nightstand,
    BathroomInfoState? bathroomInfoState,
  }) {
    return BedroomInfoState(
      flooringType:
          flooringType == null ? this.flooringType : flooringType.value,
      fireplaceType:
          fireplaceType == null ? this.fireplaceType : fireplaceType.value,
      hasWindow: hasWindow == null ? this.hasWindow : hasWindow.value,
      windowCovering:
          windowCovering == null ? this.windowCovering : windowCovering.value,
      closets: closets == null ? this.closets : closets.value,
      hasBathroom: hasBathroom == null ? this.hasBathroom : hasBathroom.value,
      furnitureWithOptionsList:
          furnitureWithOptionsList ?? this.furnitureWithOptionsList,
      furnitureList: furnitureList ?? this.furnitureList,
      nightstand: nightstand ?? this.nightstand,
      bathroomInfoState: bathroomInfoState ?? this.bathroomInfoState,
    );
  }
}

enum Closets {
  walkIn("Walk-In Closet"),
  reachIn("Reach-In Closet"),
  wardrobe("Wardrobe / Armoire"),
  builtIn("Built-In Closet"),
  slidingDoor("Sliding Door Closet"),
  biFoldDoor("Bi-Fold Door Closet"),
  openShelving("Open Shelving Closet");

  final String displayName;
  const Closets(this.displayName);
}

enum HasBathroom {
  yes("Yes"),
  no("No");

  final String displayName;
  const HasBathroom(this.displayName);
}

class ItemWithCount {
  final String name;
  final String iconPath;
  bool isSelected;
  int count;

  ItemWithCount({
    required this.name,
    required this.iconPath,
    this.isSelected = false,
    this.count = 0,
  });
}
