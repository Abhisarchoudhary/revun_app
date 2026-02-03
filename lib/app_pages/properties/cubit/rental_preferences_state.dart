import 'package:rypm_app/models/rental_preferences_model.dart';

class RentalPreferencesState {
  // API response data
  final int? statusCode;
  final bool? success;
  final String? message;
  final RentalPreferencesData? data;
  final bool isClearAllActive;

  // UI state
  final String citySearchText;
  final String localitiesSearchText;
  // final bool isFurnished;
  final bool showPropertyFeatures;
  final bool showIncludedUtilities;
  final Map<String, bool> showAllFeatures;
  final Map<String, bool> showAllUtilities;

  const RentalPreferencesState({
    this.statusCode,
    this.success,
    this.isClearAllActive = false,
    this.message,
    this.data,
    // this.isFurnished = false,
    required this.citySearchText,
    required this.localitiesSearchText,
    required this.showPropertyFeatures,
    required this.showIncludedUtilities,
    required this.showAllFeatures,
    required this.showAllUtilities,
  });

  factory RentalPreferencesState.initial() {
    return RentalPreferencesState(
      statusCode: null,
      success: null,
      message: null,
      isClearAllActive: false,
      // isFurnished: false,
      data: RentalPreferencesData(
        id: null,
        tenantId: null,
        priceMin: 1500,
        priceMax: 9999,
        bedrooms: null,
        bathrooms: null,
        parking: null,
        propertyType: null,
        moveInDate: null,
        furnished: false,
        city: null,
        localities: [],
        remoteGarage: false,
        visitorParking: false,
        parkingGarage: false,
        subwayAccess: false,
        busTransit: false,
        carWash: false,
        evChargingStation: false,
        bikeStorage: false,
        parkingSecurity: false,
        wheelchairAccess: false,
        barbecueArea: false,
        rooftopPatio: false,
        outdoorPool: false,
        outdoorGames: false,
        patio: false,
        childPlayArea: false,
        cabanas: false,
        firePit: false,
        jacuzzi: false,
        gardenLawn: false,
        sportsFacility: false,
        outdoorLight: false,
        fencing: false,
        meetingRoom: false,
        gym: false,
        gameRoom: false,
        // dataLibrary: false,
        billiardsRoom: false,
        steamRoom: false,
        basketball: false,
        indoorPool: false,
        pianoLounge: false,
        golfRange: false,
        yogaPilatesRoom: false,
        recRoom: false,
        partyRoom: false,
        movieRoom: false,
        whirlpool: false,
        sauna: false,
        tennis: false,
        bowlingAlley: false,
        miniBar: false,
        keylessEntry: false,
        buzzerSystem: false,
        onsiteStaff: false,
        elevator: false,
        securityOnsite: false,
        conciergeService: false,
        bicycleStorage: false,
        guestSuite: false,
        laundryFacility: false,
        lawnSnow: false,
        petSpa: false,
        electricityNotCoveredByRent: false,
        waterNotCoveredByRent: false,
        gasNotCoveredByRent: false,
        hotWaterTankNotCoveredByRent: false,
        internetNotCoveredByRent: false,
        cableTvNotCoveredByRent: false,
        createdAt: null,
        updatedAt: null,
      ),
      citySearchText: "",
      localitiesSearchText: "",
      showPropertyFeatures: false,
      showIncludedUtilities: false,
      showAllFeatures: {},
      showAllUtilities: {},
    );
  }

  static const _unset = Object();

  RentalPreferencesState copyWith({
    int? statusCode,
    bool? success,
    bool? isClearAllActive,
    String? message,
    // Object? data = _unset,
    RentalPreferencesData? data,
    String? citySearchText,
    String? localitiesSearchText,
    bool? isFurnished,
    bool? showPropertyFeatures,
    bool? showIncludedUtilities,
    Map<String, bool>? showAllFeatures,
    Map<String, bool>? showAllUtilities,
  }) {
    return RentalPreferencesState(
      statusCode: statusCode ?? this.statusCode,
      success: success ?? this.success,
      isClearAllActive: isClearAllActive ?? this.isClearAllActive,
      message: message ?? this.message,
      // data: identical(data, _unset) ? this.data : data as RentalPreferencesData?,
      data: data ?? this.data,
      // isFurnished: isFurnished ?? this.isFurnished,
      citySearchText: citySearchText ?? this.citySearchText,
      localitiesSearchText: localitiesSearchText ?? this.localitiesSearchText,
      showPropertyFeatures: showPropertyFeatures ?? this.showPropertyFeatures,
      showIncludedUtilities: showIncludedUtilities ?? this.showIncludedUtilities,
      showAllFeatures: showAllFeatures ?? this.showAllFeatures,
      showAllUtilities: showAllUtilities ?? this.showAllUtilities,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is RentalPreferencesState &&
        other.statusCode == statusCode &&
        other.success == success &&
        other.isClearAllActive == isClearAllActive &&
        other.message == message &&
        other.data == data &&
        other.citySearchText == citySearchText &&
        other.localitiesSearchText == localitiesSearchText &&
        other.showPropertyFeatures == showPropertyFeatures &&
        other.showIncludedUtilities == showIncludedUtilities &&
        other.showAllFeatures == showAllFeatures &&
        other.showAllUtilities == showAllUtilities;
  }

  @override
  int get hashCode {
    return statusCode.hashCode ^
    success.hashCode ^
    isClearAllActive.hashCode ^
    message.hashCode ^
    data.hashCode ^
    citySearchText.hashCode ^
    localitiesSearchText.hashCode ^
    showPropertyFeatures.hashCode ^
    showIncludedUtilities.hashCode ^
    showAllFeatures.hashCode ^
    showAllUtilities.hashCode;
  }
}