part of '../add_property_state.dart';

class OutdoorAmenitiesState {
  final List<Item>? items;

  int get totalSelectedItems {
    int total = 0;
    if (items != null) {
      total += items!.where((item) => item.isSelected).length;
    }
    return total;
  }

  OutdoorAmenitiesState({this.items = const []});

  static OutdoorAmenitiesState initial() {
    return OutdoorAmenitiesState(
      items: [
        Item(name: "Barbecue\nArea", iconPath: ImagePath.barbecueAreaIcon),
        Item(name: "Rooftop\nPatio", iconPath: ImagePath.rooftopPatioIcon),
        Item(name: "Outdoor\nPool", iconPath: ImagePath.outdoorPoolAmenitiesIcon),
        Item(name: "Outdoor\nGames", iconPath: ImagePath.outdoorGames),
        Item(name: "Patio", iconPath: ImagePath.patioIcon),
        Item(name: "Child Play\nArea", iconPath: ImagePath.childPlayAreaAmenitiesIcon),
        Item(name: "Cabanas", iconPath: ImagePath.cabanasIcon),
        Item(name: "Fire pit", iconPath: ImagePath.buildingFirePitIcon),
        Item(name: "Jacuzzi", iconPath: ImagePath.buildingJacuzziIcon),
        Item(name: "Garden/Lawn", iconPath: ImagePath.buildingGardenIcon),
        Item(name: "Sports\nFacilities", iconPath: ImagePath.buildingSportsFacilitiesIcon),
        Item(name: "Outdoor\nLight", iconPath: ImagePath.buildingOutdoorLightIcon),
        Item(name: "Fencing", iconPath: ImagePath.buildingFencingIcon),
      ],
    );
  }

  OutdoorAmenitiesState copyWith({List<Item>? items}) {
    return OutdoorAmenitiesState(items: items ?? this.items);
  }
}
