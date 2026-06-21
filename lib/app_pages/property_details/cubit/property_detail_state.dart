
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/models/google_place_detail_model.dart';
import 'package:revun/models/property_details_model.dart';
import 'package:revun/models/similar_properties_model.dart';
import 'package:revun/models/tour_details_model.dart';

class PropertyDetailState {
  static const _unset = Object();


  final LatLng propertyLocation;
  final LatLng currentLocation;
  final int selectedIndex;
  final String selectedId;
  final int selectedPlaceIndex;
  final String selectedMarkerId;
  final bool showNearBySheet;
  final Set<Marker> displayMarkers;
  final Set<Marker> markers;
  final List<GooglePlaceDetailsModel> places;
  final bool locationEnable;
  final PropertyDetailsModel? propertyDetailsModel;
  final SimilarPropertiesModel? similarPropertiesModel;
  final TourDetailsData? scheduledTour;

  /// Whether the logged-in user has already reserved this property (found in
  /// `GET /my-stays/my-occupants`). Used to hide the Reserve button.
  ///
  /// `null` means the check hasn't resolved yet — while unknown, the bottom-bar
  /// buttons stay hidden so we never flash a Reserve button we may need to hide.
  final bool? alreadyReserved;
  const PropertyDetailState({
    this.propertyLocation = const LatLng(43.6643, -79.4992),
    this.currentLocation = const LatLng(43.6532, -79.3832),
    this.selectedIndex = 0,
    this.selectedPlaceIndex = 0,
    this.selectedId = '',
    this.places = const [],
    required this.displayMarkers,
    required this.markers,
     this.selectedMarkerId ='' ,
    this.locationEnable = false,
    this.showNearBySheet = true,
    this.propertyDetailsModel,
    this.similarPropertiesModel,
    this.scheduledTour,
    this.alreadyReserved,
  });

  factory PropertyDetailState.initial() {
    return PropertyDetailState(
      selectedIndex: 0,
        selectedPlaceIndex: 0,
        selectedId: '',
        displayMarkers: {},
        propertyLocation: const LatLng(43.6643, -79.4992),
        currentLocation: const LatLng(43.6532, -79.3832),
        places: [],
        showNearBySheet: false,
        selectedMarkerId: '',
        locationEnable: false,
        markers: {},
        propertyDetailsModel: null,
        similarPropertiesModel: null,
        scheduledTour: null,
        alreadyReserved: null
    );
  }

  PropertyDetailState copyWith({
    LatLng? propertyLocation,
    LatLng? currentLocation,
    int? selectedIndex,
    int? selectedPlaceIndex,
    String? selectedId,
    Set<Marker>? displayMarkers,
    String? selectedMarkerId,
    bool? showNearBySheet,
    bool? locationEnable,
    List<GooglePlaceDetailsModel>? places,
    Set<Marker>? markers,
    Object? propertyDetailsModel = _unset,
    // PropertyDetailsModel? propertyDetailsModel,
    SimilarPropertiesModel? similarPropertiesModel,
    Object? scheduledTour = _unset,
    Object? alreadyReserved = _unset,
  }) {
    return PropertyDetailState(
      displayMarkers: displayMarkers ?? this.displayMarkers,
      propertyLocation: propertyLocation ?? this.propertyLocation,
      currentLocation: currentLocation ?? this.currentLocation,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      selectedPlaceIndex: selectedPlaceIndex ?? this.selectedPlaceIndex,
      selectedId: selectedId ?? this.selectedId,
      markers: markers ?? this.markers,
      places: places ?? this.places,
      locationEnable: locationEnable ?? this.locationEnable,
      showNearBySheet: showNearBySheet ?? this.showNearBySheet,
      selectedMarkerId: selectedMarkerId ?? this.selectedMarkerId,
      // propertyDetailsModel: propertyDetailsModel ?? this.propertyDetailsModel,
      propertyDetailsModel: identical(propertyDetailsModel, _unset)
          ? this.propertyDetailsModel
          : propertyDetailsModel as PropertyDetailsModel?,
      similarPropertiesModel: similarPropertiesModel ?? this.similarPropertiesModel,
      scheduledTour: identical(scheduledTour, _unset)
          ? this.scheduledTour
          : scheduledTour as TourDetailsData?,
      alreadyReserved: identical(alreadyReserved, _unset)
          ? this.alreadyReserved
          : alreadyReserved as bool?,
    );
  }
}
