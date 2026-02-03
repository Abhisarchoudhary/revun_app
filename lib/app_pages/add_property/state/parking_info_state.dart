part of '../add_property_state.dart';

class ParkingInfoState {
  final List<Item>? items;

  ParkingInfoState({this.items = const []});

  int get totalSelectedItems {
    int total = 0;
    if (items != null) {
      total += items!.where((item) => item.isSelected).length;
    }
    return total;
  }

  static ParkingInfoState initial() {
    return ParkingInfoState(
      items: [
        Item(name: "Remote garage", iconPath: ImagePath.remoteGarage),
        Item(name: "Visitors parking", iconPath: ImagePath.buildingVisitorsParkingIcon),
        Item(name: "Parking garage", iconPath: ImagePath.buildingParkingGarageIcon),
        Item(name: "Subway access", iconPath: ImagePath.buildingSubwayAccessIcon),
        Item(name: "Bus transit", iconPath: ImagePath.buildingBusTransitIcon),
        Item(name: "Car wash", iconPath: ImagePath.buildingCarWashIcon),
        Item(
          name: "EV charging station",
          iconPath: ImagePath.buildingEVChargingPointIcon,
        ),
        Item(name: "Bike storage", iconPath: ImagePath.buildingBikeStorageIcon),
        Item(name: "Parking security", iconPath: ImagePath.buildingParkingSecurityIcon),
        Item(name: "Wheelchair Access", iconPath: ImagePath.wheelchairAccessIcon),
      ],
    );
  }

  ParkingInfoState copyWith({List<Item>? items}) {
    return ParkingInfoState(items: items ?? this.items);
  }
}
