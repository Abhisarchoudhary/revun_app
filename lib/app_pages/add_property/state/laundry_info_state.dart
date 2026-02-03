part of '../add_property_state.dart';

class LaundryInfoState {
  final HasLaundry? hasCentralHVAC;
  final HasLaundry? hasHeatingAndAC;
  final HasLaundry? hasHeatedFloors;
  final HasLaundry? hasWasherAndDryer;
  final List<KitchenAppliance>? appliances;

  int get totalSelectedItems {
    return appliances!.where((appliance) => appliance.isSelected).length;
  }

  LaundryInfoState({
    this.hasCentralHVAC,
    this.hasHeatingAndAC,
    this.hasHeatedFloors,
    this.hasWasherAndDryer,
    this.appliances = const [],
  });

  static LaundryInfoState initial() {
    return LaundryInfoState(
      appliances: [
        KitchenAppliance(name: "Washer", iconPath: ImagePath.washerIcon),
        KitchenAppliance(name: "Dryer", iconPath: ImagePath.unitDryerIcon),
        KitchenAppliance(
            name: "Heating System", iconPath: ImagePath.heatingIcon),
        KitchenAppliance(
            name: "Air Conditioning", iconPath: ImagePath.airConditioningIcon),
        KitchenAppliance(
            name: "Water Heater Tank", iconPath: ImagePath.waterHeaterIcon),
        KitchenAppliance(
            name: "Vacuum Cleaner", iconPath: ImagePath.unitVacuumCleanerIcon),
      ],
    );
  }

  LaundryInfoState copyWith({
    NullableValue<HasLaundry>? hasCentralHVAC,
    NullableValue<HasLaundry>? hasHeatingAndAC,
    NullableValue<HasLaundry>? hasHeatedFloors,
    NullableValue<HasLaundry>? hasWasherAndDryer,
    List<KitchenAppliance>? appliances,
  }) {
    return LaundryInfoState(
      hasCentralHVAC:
          hasCentralHVAC != null ? hasCentralHVAC.value : this.hasCentralHVAC,
      hasHeatingAndAC:
          hasHeatingAndAC != null
              ? hasHeatingAndAC.value
              : this.hasHeatingAndAC,
      hasHeatedFloors:
          hasHeatedFloors != null
              ? hasHeatedFloors.value
              : this.hasHeatedFloors,
      hasWasherAndDryer:
          hasWasherAndDryer != null
              ? hasWasherAndDryer.value
              : this.hasWasherAndDryer,
      appliances: appliances ?? this.appliances,
    );
  }
}

enum HasLaundry {
  yes("Yes"),
  no("No");

  final String displayName;
  const HasLaundry(this.displayName);
}
