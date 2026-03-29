import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:rypm_app/models/rental_preferences_model.dart';
import 'package:rypm_app/utils/text_field_storage.dart';

class RentalPreferencesCubit extends Cubit<RentalPreferencesState> {
  RentalPreferencesCubit() : super(RentalPreferencesState.initial());

  // Update price range
  void updatePriceRange(double start, double end) {
    emit(state.copyWith(
      data: state.data?.copyWith(
        priceMin: start.toInt(),
        priceMax: end.toInt(),
      ),
    ));
  }

  // Update selected city
  void updateSelectedCity(String city) {
    emit(state.copyWith(
      data: state.data?.copyWith(city: city),
    ));
  }

  // Add/Remove location
  void addLocation(String location) {
    if (!(state.data?.localities?.contains(location) ?? false)) {
      List<dynamic> updatedLocations = List.from(state.data?.localities ?? []);
      updatedLocations.add(location);
      emit(state.copyWith(
        data: state.data?.copyWith(localities: updatedLocations),
      ));
    }
  }

  void removeLocation(String location) {
    List<dynamic> updatedLocations = List.from(state.data?.localities ?? []);
    updatedLocations.remove(location);
    emit(state.copyWith(
      data: state.data?.copyWith(localities: updatedLocations),
    ));
  }

  // Clear all selected locations
  void clearAllLocations() {
    emit(state.copyWith(
      data: state.data?.copyWith(localities: []),
    ));
  }

  // Update property type
  void updatePropertyType(String propertyType) {
    if(state.data?.propertyType?.contains(propertyType) == true) {
      List<String> updatedPropertyTypes = List.from(state.data?.propertyType ?? []);
      updatedPropertyTypes.remove(propertyType);
      emit(state.copyWith(
        data: state.data?.copyWith(propertyType: updatedPropertyTypes),
      ));
    } else {
      List<String> updatedPropertyTypes = List.from(state.data?.propertyType ?? []);
      updatedPropertyTypes.add(propertyType);
      emit(state.copyWith(
        data: state.data?.copyWith(propertyType: updatedPropertyTypes),
      ));
    }
  }

  // Update move-in date
  void updateMoveInDate(DateTime? date) {
    emit(state.copyWith(
      data: state.data?.copyWith(moveInDate: date?.toIso8601String()),
    ));
  }

  // Update bedroom count
  void updateBedroomCount(String count) {
    emit(state.copyWith(
      data: state.data?.copyWith(bedrooms: count),
    ));
  }

  // Update bathroom count
  void updateBathroomCount(String count) {
    emit(state.copyWith(
      data: state.data?.copyWith(bathrooms: count),
    ));
  }

  // Update parking count
  void updateParkingCount(String count) {
    emit(state.copyWith(
      data: state.data?.copyWith(parking: count),
    ));
  }

  // Update furnished status
  void updateFurnishedStatus(bool isFurnished) {
    print("Hellooooooooo");
    emit(state.copyWith(
      data: state.data?.copyWith(furnished: isFurnished),
    ));
  }

  // Toggle property features section
  void togglePropertyFeatures() {
    emit(state.copyWith(showPropertyFeatures: !state.showPropertyFeatures));
  }

  // Toggle included utilities section
  void toggleIncludedUtilities() {
    emit(state.copyWith(showIncludedUtilities: !state.showIncludedUtilities));
  }

  // Toggle feature selection
  void toggleFeatureSelection(String featureName, bool value) {
    final currentData = state.data;
    if (currentData == null) return;

    // Create a copy with the updated feature based on field name
    final updatedData = _updateFeatureInData(currentData, featureName, value);

    emit(state.copyWith(data: updatedData, isClearAllActive: true));
  }

  void toggleUtilitySelection(String utilityName, bool value) {
    final currentData = state.data;
    if (currentData == null) return;

    // Create a copy with the updated utility based on field name
    final updatedData = _updateFeatureInData(currentData, utilityName, value);

    emit(state.copyWith(data: updatedData, isClearAllActive: true));
  }

  RentalPreferencesData _updateFeatureInData(RentalPreferencesData data, String fieldName, bool value) {
    switch (fieldName) {
    // Parking & Transportation
      case "remoteGarage":
        return data.copyWith(remoteGarage: value);
      case "visitorParking":
        return data.copyWith(visitorParking: value);
      case "parkingGarage":
        return data.copyWith(parkingGarage: value);
      case "subwayAccess":
        return data.copyWith(subwayAccess: value);
      case "busTransit":
        return data.copyWith(busTransit: value);
      case "carWash":
        return data.copyWith(carWash: value);
      case "evChargingStation":
        return data.copyWith(evChargingStation: value);
      case "bikeStorage":
        return data.copyWith(bikeStorage: value);
      case "parkingSecurity":
        return data.copyWith(parkingSecurity: value);
      case "wheelchairAccess":
        return data.copyWith(wheelchairAccess: value);

    // Outdoor Amenities
      case "barbecueArea":
        return data.copyWith(barbecueArea: value);
      case "rooftopPatio":
        return data.copyWith(rooftopPatio: value);
      case "outdoorPool":
        return data.copyWith(outdoorPool: value);
      case "outdoorGames":
        return data.copyWith(outdoorGames: value);
      case "patio":
        return data.copyWith(patio: value);
      case "childPlayArea":
        return data.copyWith(childPlayArea: value);
      case "cabanas":
        return data.copyWith(cabanas: value);
      case "firePit":
        return data.copyWith(firePit: value);
      case "jacuzzi":
        return data.copyWith(jacuzzi: value);
      case "gardenLawn":
        return data.copyWith(gardenLawn: value);
      case "sportsFacility":
        return data.copyWith(sportsFacility: value);
      case "outdoorLight":
        return data.copyWith(outdoorLight: value);
      case "fencing":
        return data.copyWith(fencing: value);

    // Recreational Amenities
      case "meetingRoom":
        return data.copyWith(meetingRoom: value);
      case "gym":
        return data.copyWith(gym: value);
      case "gameRoom":
        return data.copyWith(gameRoom: value);
      // case "dataLibrary":
      //   return data.copyWith(dataLibrary: value);
      case "billiardsRoom":
        return data.copyWith(billiardsRoom: value);
      case "steamRoom":
        return data.copyWith(steamRoom: value);
      case "basketball":
        return data.copyWith(basketball: value);
      case "indoorPool":
        return data.copyWith(indoorPool: value);
      case "pianoLounge":
        return data.copyWith(pianoLounge: value);
      case "golfRange":
        return data.copyWith(golfRange: value);
      case "yogaPilatesRoom":
        return data.copyWith(yogaPilatesRoom: value);
      case "recRoom":
        return data.copyWith(recRoom: value);
      case "partyRoom":
        return data.copyWith(partyRoom: value);
      case "movieRoom":
        return data.copyWith(movieRoom: value);
      case "whirlpool":
        return data.copyWith(whirlpool: value);
      case "sauna":
        return data.copyWith(sauna: value);
      case "tennis":
        return data.copyWith(tennis: value);
      case "bowlingAlley":
        return data.copyWith(bowlingAlley: value);
      case "miniBar":
        return data.copyWith(miniBar: value);

    // Building Features
      case "keylessEntry":
        return data.copyWith(keylessEntry: value);
      case "buzzerSystem":
        return data.copyWith(buzzerSystem: value);
      case "onsiteStaff":
        return data.copyWith(onsiteStaff: value);
      case "elevator":
        return data.copyWith(elevator: value);
      case "securityOnsite":
        return data.copyWith(securityOnsite: value);
      case "conciergeService":
        return data.copyWith(conciergeService: value);
      case "bicycleStorage":
        return data.copyWith(bicycleStorage: value);
      case "guestSuite":
        return data.copyWith(guestSuite: value);
      case "laundryFacility":
        return data.copyWith(laundryFacility: value);
      case "lawnSnow":
        return data.copyWith(lawnSnow: value);
      case "petSpa":
        return data.copyWith(petSpa: value);

    // Utilities (these are the "not covered" fields)
      case "electricityNotCoveredByRent":
        return data.copyWith(electricityNotCoveredByRent: value);
      case "waterNotCoveredByRent":
        return data.copyWith(waterNotCoveredByRent: value);
      case "gasNotCoveredByRent":
        return data.copyWith(gasNotCoveredByRent: value);
      case "hotWaterTankNotCoveredByRent":
        return data.copyWith(hotWaterTankNotCoveredByRent: value);
      case "internetNotCoveredByRent":
        return data.copyWith(internetNotCoveredByRent: value);
      case "cableTvNotCoveredByRent":
        return data.copyWith(cableTvNotCoveredByRent: value);
      case "centralHVAC":
        return data.copyWith(centralHVAC: value);
      case "washerAndDryer":
        return data.copyWith(washerAndDryer: value);
      case "heatingAndAcUnit":
        return data.copyWith(heatingAndAcUnit: value);
      case "waterHeaterTank":
        return data.copyWith(waterHeaterTank: value);

      default:
      // If field name is not recognized, return the original data
        return data;
    }
  }

  // Toggle show all features for a category
  void toggleShowAllFeatures(String category) {
    Map<String, bool> updatedShowAll = Map.from(state.showAllFeatures);
    updatedShowAll[category] = !(updatedShowAll[category] ?? false);
    emit(state.copyWith(showAllFeatures: updatedShowAll));
  }

  // Toggle show all utilities for a category
  void toggleShowAllUtilities(String category) {
    Map<String, bool> updatedShowAll = Map.from(state.showAllUtilities);
    updatedShowAll[category] = !(updatedShowAll[category] ?? false);
    emit(state.copyWith(showAllUtilities: updatedShowAll));
  }

  // Clear all filters
  void clearAllFilters() {
    // Clear local storage
    TextFieldStorage.clearAllTexts();
    emit(RentalPreferencesState.initial());
  }

  // Update city search text
  void updateCitySearchText(String text) {
    emit(state.copyWith(citySearchText: text));
  }

  // Update localities search text
  void updateLocalitiesSearchText(String text) {
    emit(state.copyWith(localitiesSearchText: text));
  }

  // Clear text controllers (to be called from widgets)
  void clearTextControllers() {
    // This method can be used by widgets to clear their text controllers
    // when clear all is pressed
  }

  // Clear price range
  void clearPriceRange() {
    emit(state.copyWith(
      data: state.data?.copyWith(
        priceMin: 1500,
        priceMax: 9999,
      ),
    ));
    // Clear from local storage
    TextFieldStorage.saveMinPrice("");
    TextFieldStorage.saveMaxPrice("");
  }

  // Load initial data from API or other source
  void loadInitialData(RentalPreferencesData? data) {
    if (data != null) {
      emit(state.copyWith(data: data,isClearAllActive: true));
    } else {
      emit(state.copyWith(isClearAllActive: false));
    }
  }

  void activateClearAllButtonToggle(bool value) {
    emit(state.copyWith(isClearAllActive: value));
  }

  // Save all current values to persistent storage or parent state
  void saveAllValues() {
    emit(state);
  }

  // Update the entire data model
  void updateData(RentalPreferencesData data) {
    emit(state.copyWith(data: data));
  }

  // Update status and message
  void updateStatus(int? statusCode, bool? success, String? message) {
    emit(state.copyWith(
      statusCode: statusCode,
      success: success,
      message: message,
    ));
  }

  // Restore all values from saved state
  void restoreAllValues({
    required RentalPreferencesData data,
    required String citySearchText,
    required String localitiesSearchText,
    required bool showPropertyFeatures,
    required bool showIncludedUtilities,
    required Map<String, bool> showAllFeatures,
    required Map<String, bool> showAllUtilities,
  }) {
    emit(
      state.copyWith(
        data: data,
        citySearchText: citySearchText,
        localitiesSearchText: localitiesSearchText,
        showPropertyFeatures: showPropertyFeatures,
        showIncludedUtilities: showIncludedUtilities,
        showAllFeatures: showAllFeatures,
        showAllUtilities: showAllUtilities,
      ),
    );
  }
}