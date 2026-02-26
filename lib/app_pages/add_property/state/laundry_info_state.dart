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
        KitchenAppliance(
          name: "Washer",
          iconPath: ImagePath.washerIcon,
          availableBrands: ["Samsung", "LG", "Whirlpool", "Bosch"],
          availableColors: ["Option 1", "Option 2", "Option 3"],
        ),
        KitchenAppliance(
          name: "Dryer",
          iconPath: ImagePath.unitDryerIcon,
          availableBrands: ["Samsung", "LG", "Whirlpool", "Bosch"],
          availableColors: ["Option 1", "Option 2", "Option 3"],
        ),
        KitchenAppliance(
          name: "Heating System",
          iconPath: ImagePath.heatingIcon,
          availableBrands: ["Brand 1", "Brand 2"], // Placeholder
          availableColors: ["Option 1", "Option 2"], // Placeholder
        ),
        KitchenAppliance(
          name: "Air Conditioning",
          iconPath: ImagePath.airConditioningIcon,
          availableBrands: ["Brand 1", "Brand 2"], // Placeholder
          availableColors: ["Option 1", "Option 2"], // Placeholder
        ),
        KitchenAppliance(
          name: "Water Heater Tank",
          iconPath: ImagePath.waterHeaterIcon,
          availableBrands: ["Brand 1", "Brand 2"], // Placeholder
          availableColors: ["Option 1", "Option 2"], // Placeholder
        ),
        KitchenAppliance(
          name: "Vacuum Cleaner",
          iconPath: ImagePath.unitVacuumCleanerIcon,
          availableBrands: ["Brand 1", "Brand 2"], // Placeholder
          availableColors: ["Option 1", "Option 2"], // Placeholder
        ),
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
