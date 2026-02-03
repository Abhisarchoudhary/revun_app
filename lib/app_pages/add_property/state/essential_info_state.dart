part of '../add_property_state.dart';

class EssentialInfoData {
  final String? selectedNumberOfBedrooms;
  final String? selectedNumberOfBathrooms;
  final String? squareFeet;
  final DateTime? availableDate;
  final String? selectedNumberOfParking;
  final String? selectedNumberOfLocker;
  bool get hasDen => selectedNumberOfBedrooms?.contains("Den") ?? false;
  int get numberOfBedrooms {
    if (hasDen) {
      return int.parse(
        selectedNumberOfBedrooms?.replaceAll(" + Den", "") ?? "0",
      );
    } else {
      return int.parse(selectedNumberOfBedrooms ?? "0");
    }
  }

  EssentialInfoData({
    this.selectedNumberOfBedrooms,
    this.selectedNumberOfBathrooms,
    this.squareFeet,
    this.availableDate,
    this.selectedNumberOfParking,
    this.selectedNumberOfLocker,
  });

  EssentialInfoData copyWith({
    String? selectedNumberOfBedrooms,
    String? selectedNumberOfBathrooms,
    String? squareFeet,
    DateTime? availableDate,
    String? selectedNumberOfParking,
    String? selectedNumberOfLocker,
  }) {
    return EssentialInfoData(
      selectedNumberOfBedrooms:
          selectedNumberOfBedrooms ?? this.selectedNumberOfBedrooms,
      selectedNumberOfBathrooms:
          selectedNumberOfBathrooms ?? this.selectedNumberOfBathrooms,
      squareFeet: squareFeet ?? this.squareFeet,
      availableDate: availableDate ?? this.availableDate,
      selectedNumberOfParking:
          selectedNumberOfParking ?? this.selectedNumberOfParking,
      selectedNumberOfLocker:
          selectedNumberOfLocker ?? this.selectedNumberOfLocker,
    );
  }
}
