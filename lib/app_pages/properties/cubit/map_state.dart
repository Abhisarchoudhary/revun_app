import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/models/google_place_detail_model.dart';
import 'package:revun/models/properties_list_model.dart';

class MapState {
  static const _unset = Object();

  final int centeredIndex;
  final Set<Polygon> circlePolygons;
  final Set<Marker> displayMarkers;
  final List<LatLng> allMarkers;
  final LatLng? currentLocation;
  final int localInfoSelectedIndex;
  final String? mapOptionSelection;
  final List<GooglePlaceDetailsModel> places;
  final Set<Polyline> userPolyLines;
  final List<LatLng> userPolyLineLatLngList;
  final bool drawPolygonEnabled;
  final bool showSearchSuggestion;
  final bool locationEnable;
  final bool showNearBySheet;
  final bool showMapTypeSelection;
  final bool isLoadingMore;
  // True while the list is being (re)fetched. Kept separate from
  // [propertiesModel] so the bottom "Show N Homes" button can keep showing the
  // last known count during a reload instead of flashing 0.
  final bool isPropertiesLoading;
  final MapType mapType;
  final List<dynamic> citySuggestions;
  final String? selectedMarkerId;
  final String? bedroom;
  final String? bathroom;
  final String? parking;
  final List<String>? selectedPropertyTypes;
  final String? moveInDate;
  final RangeValues? currentRangeValues;
  // final String? price;
  final List<int> wishListedProperty;
  final PropertiesListModel? propertiesModel;
  // Map-only dataset: properties for the current map viewport. Kept separate
  // from [propertiesModel] (the list) so viewport loading doesn't shrink the
  // list's results.
  final PropertiesListModel? mapPropertiesModel;
  final bool enableCompareSelection;
  final List<PropertiesListData> selectedProperties;
  // final bool isMapLoading;
  // final Set<Marker> currentMarkers;

  const MapState({
    this.centeredIndex = 0,
    required this.circlePolygons,
    required this.displayMarkers,
    required this.allMarkers,
    // this.currentLocation = const LatLng(62.393303, -96.8181455), // canada
    this.currentLocation,
    this.mapOptionSelection,
    this.localInfoSelectedIndex = 0,
    this.places = const [],
    this.userPolyLines = const {},
    this.userPolyLineLatLngList = const [],
    this.drawPolygonEnabled = false,
    this.showSearchSuggestion = false,
    this.locationEnable = false,
    this.showNearBySheet = false,
    this.isLoadingMore = false,
    this.isPropertiesLoading = false,
    this.mapType = MapType.hybrid,
    this.showMapTypeSelection = false,
    this.citySuggestions = const [],
    this.selectedMarkerId,
    this.bedroom,
    this.bathroom,
    this.parking,
    this.selectedPropertyTypes,
    this.moveInDate,
    this.currentRangeValues,
    // this.price,
    this.wishListedProperty = const [],
    this.propertiesModel,
    this.mapPropertiesModel,
    this.enableCompareSelection = false,
    this.selectedProperties = const [],
    // this.isMapLoading = false,
    // this.currentMarkers = const {},
  });

  factory MapState.initial() {
    return MapState(
      centeredIndex: 0,
      circlePolygons: {},
      displayMarkers: {},
      allMarkers: generateNearbyPoints(const LatLng(43.6532, -79.3832), 100, 1.3),
      localInfoSelectedIndex: 0,
      currentLocation: const LatLng(43.6532, -79.3832),
      mapOptionSelection: null,
      places: [],
      userPolyLines: {},
      userPolyLineLatLngList: [],
      drawPolygonEnabled: false,
      showSearchSuggestion: false,
      locationEnable: false,
      showNearBySheet: false,
      isLoadingMore: false,
      isPropertiesLoading: false,
      mapType: MapType.normal,
      showMapTypeSelection: false,
      citySuggestions: const [],
      selectedMarkerId: null,
      bedroom: null,
      bathroom: null,
      parking: null,
      selectedPropertyTypes: null,
      moveInDate: null,
      currentRangeValues: null,
      // price: null,
      wishListedProperty: [],
      propertiesModel: null,
      mapPropertiesModel: null,
      enableCompareSelection: false,
      selectedProperties: [],
      // isMapLoading: false,
      // currentMarkers: {},
    );
  }

  MapState copyWith({
    int? centeredIndex,
    Set<Polygon>? circlePolygons,
    Set<Marker>? displayMarkers,
    List<LatLng>? allMarkers,
    LatLng? currentLocation,
    String? mapOptionSelection,
    int? localInfoSelectedIndex,
    List<GooglePlaceDetailsModel>? places,
    Set<Polyline>? userPolyLines,
    List<LatLng>? userPolyLineLatLngList,
    bool? drawPolygonEnabled,
    bool? showSearchSuggestion,
    bool? locationEnable,
    bool? showNearBySheet,
    bool? isLoadingMore,
    bool? isPropertiesLoading,
    bool? showMapTypeSelection,
    // Set<Marker>? currentMarkers,
    bool? isMapLoading,
    MapType? mapType,
    List<dynamic>? citySuggestions,
    Object? selectedMarkerId = _unset,
    Object? bedroom = _unset,
    Object? bathroom = _unset,
    Object? parking = _unset,
    Object? selectedPropertyTypes = _unset,
    Object? moveInDate = _unset,
    Object? currentRangeValues = _unset,
    // String? price,
    List<int>? wishListedProperty,
    Object? propertiesModel = _unset,
    Object? mapPropertiesModel = _unset,
    bool? enableCompareSelection,
    List<PropertiesListData>? selectedProperties,
    // bool? isMapLoading,
  }) {
    return MapState(
      centeredIndex: centeredIndex ?? this.centeredIndex,
      circlePolygons: circlePolygons ?? this.circlePolygons,
      displayMarkers: displayMarkers ?? this.displayMarkers,
      allMarkers: allMarkers ?? this.allMarkers,
      currentLocation: currentLocation ?? this.currentLocation,
      mapOptionSelection: mapOptionSelection ?? this.mapOptionSelection,
      localInfoSelectedIndex: localInfoSelectedIndex ?? this.localInfoSelectedIndex,
      places: places ?? this.places,
      userPolyLines: userPolyLines ?? this.userPolyLines,
      userPolyLineLatLngList: userPolyLineLatLngList ?? this.userPolyLineLatLngList,
      drawPolygonEnabled: drawPolygonEnabled ?? this.drawPolygonEnabled,
      showSearchSuggestion: showSearchSuggestion ?? this.showSearchSuggestion,
      locationEnable: locationEnable ?? this.locationEnable,
      showNearBySheet: showNearBySheet ?? this.showNearBySheet,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isPropertiesLoading: isPropertiesLoading ?? this.isPropertiesLoading,
      showMapTypeSelection: showMapTypeSelection ?? this.showMapTypeSelection,
      mapType: mapType ?? this.mapType,
      citySuggestions: citySuggestions ?? this.citySuggestions,
      // selectedMarkerId: selectedMarkerId ?? this.selectedMarkerId,
      selectedMarkerId: identical(selectedMarkerId, _unset) ? this.selectedMarkerId : selectedMarkerId as String?,
      bathroom: identical(bathroom, _unset) ? this.bathroom : bathroom as String?,
      bedroom: identical(bedroom, _unset) ? this.bedroom : bedroom as String?,
      parking: identical(parking, _unset) ? this.parking : parking as String?,
      selectedPropertyTypes: identical(selectedPropertyTypes, _unset) ? this.selectedPropertyTypes : selectedPropertyTypes as List<String>?,
      moveInDate: identical(moveInDate, _unset) ? this.moveInDate : moveInDate as String?,
      currentRangeValues: identical(currentRangeValues, _unset)
          ? this.currentRangeValues
          : currentRangeValues as RangeValues?,
      // price: price ?? this.price,
      wishListedProperty: wishListedProperty ?? this.wishListedProperty,
      propertiesModel: identical(propertiesModel, _unset)
          ? this.propertiesModel
          : propertiesModel as PropertiesListModel?,
      mapPropertiesModel: identical(mapPropertiesModel, _unset)
          ? this.mapPropertiesModel
          : mapPropertiesModel as PropertiesListModel?,
      enableCompareSelection: enableCompareSelection ?? this.enableCompareSelection,
      selectedProperties: selectedProperties ?? this.selectedProperties,
      // isMapLoading: isMapLoading ?? this.isMapLoading,
      // currentMarkers: currentMarkers ?? this.currentMarkers
    );
  }
}

List<LatLng> generateNearbyPoints(LatLng base, int count, double offset) {
  final List<LatLng> points = [
    LatLng(43.7532, -79.4832),
    LatLng(43.7426, -79.2871),
    LatLng(43.5671, -79.4947),
    LatLng(43.7761, -79.2105),
    LatLng(43.5305, -79.5967),
    LatLng(43.7629, -79.1217),
    LatLng(43.5777, -79.7248),
    LatLng(43.4890, -79.8441),
    LatLng(43.9564, -79.3087),
    LatLng(43.8735, -79.7019),
    LatLng(43.6959, -79.8406),
    LatLng(43.7896, -79.1272),
    LatLng(43.8001, -79.6163),
    LatLng(43.5487, -79.5854),
    LatLng(43.7516, -79.1672),
    LatLng(43.7396, -79.5745),
    LatLng(43.8452, -79.2801),
    LatLng(43.5498, -79.6915),
    LatLng(43.7553, -79.5012),
    LatLng(43.7601, -79.1908),
    LatLng(43.5654, -79.4802),
    LatLng(43.7702, -79.2698),
    LatLng(43.5750, -79.5594),
    LatLng(43.7798, -79.2490),
    LatLng(43.5846, -79.5386),
    LatLng(43.7894, -79.2282),
    LatLng(43.5942, -79.5178),
    LatLng(43.7990, -79.2074),
    LatLng(43.6038, -79.4970),
    LatLng(43.8086, -79.1866),
    LatLng(43.6134, -79.4762),
    LatLng(43.8182, -79.1658),
    LatLng(43.6230, -79.4554),
    LatLng(43.8278, -79.1450),
    LatLng(43.6326, -79.4346),
    LatLng(43.8374, -79.1242),
    LatLng(43.6422, -79.4138),
    LatLng(43.8470, -79.1034),
    LatLng(43.6518, -79.3930),
    LatLng(43.8566, -79.0826),
    LatLng(43.6614, -79.3722),
    LatLng(43.8662, -79.0618),
    LatLng(43.6710, -79.3514),
    LatLng(43.8758, -79.0410),
    LatLng(43.6806, -79.3306),
    LatLng(43.8854, -79.0202),
    LatLng(43.6902, -79.3098),
    LatLng(43.8950, -78.9994),
    LatLng(43.6998, -79.2890),
    LatLng(43.9046, -78.9786),
    LatLng(43.7094, -79.2682),
    LatLng(43.9142, -78.9578),
    LatLng(43.7190, -79.2474),
    LatLng(43.9238, -78.9370),
    LatLng(43.7286, -79.2266),
    LatLng(43.9334, -78.9162),
    LatLng(43.7382, -79.2058),
    LatLng(43.9430, -78.8954),
    LatLng(43.7478, -79.1850),
    LatLng(43.9526, -78.8746),
    LatLng(43.7574, -79.1642),
    LatLng(43.9622, -78.8538),
    LatLng(43.7670, -79.1434),
    LatLng(43.9718, -78.8330),
    LatLng(43.7766, -79.1226),
    LatLng(43.9814, -78.8122),
    LatLng(43.7862, -79.1018),
    LatLng(43.9910, -78.7914),
    LatLng(43.7958, -79.0810),
    LatLng(44.0006, -78.7706),
    LatLng(43.8054, -79.0602),
    LatLng(44.0102, -78.7498),
    LatLng(43.8150, -79.0394),
    LatLng(44.0198, -78.7290),
    LatLng(43.8246, -79.0186),
    LatLng(44.0294, -78.7082),
    LatLng(43.8342, -78.9978),
    LatLng(44.0390, -78.6874),
    LatLng(43.8438, -78.9770),
    LatLng(44.0486, -78.6666),
    LatLng(43.8534, -78.9562),
    LatLng(44.0582, -78.6458),
    LatLng(43.8630, -78.9354),
    LatLng(44.0678, -78.6250),
    LatLng(43.8726, -78.9146),
    LatLng(44.0774, -78.6042),
    LatLng(43.8822, -78.8938),
    LatLng(44.0870, -78.5834),
    LatLng(43.8918, -78.8730),
    LatLng(44.0966, -78.5626),
    LatLng(43.9014, -78.8522),
    LatLng(44.1062, -78.5418),
    LatLng(43.9110, -78.8314),
    LatLng(44.1158, -78.5210),
    LatLng(43.9206, -78.8106),
    LatLng(44.1254, -78.5002),
    LatLng(43.9302, -78.7898),
    LatLng(44.1350, -78.4794),
    LatLng(43.9398, -78.7690),
    LatLng(44.1446, -78.4586),
    LatLng(43.9494, -78.7482),
    LatLng(44.1542, -78.4378),
    LatLng(43.9590, -78.7274),
    LatLng(44.1638, -78.4170),
    LatLng(43.9686, -78.7066),
    LatLng(44.1734, -78.3962),
    LatLng(43.9782, -78.6858),
    LatLng(44.1830, -78.3754),
    LatLng(43.9878, -78.6650),
    LatLng(44.1926, -78.3546),
    LatLng(43.9974, -78.6442),
    LatLng(44.2022, -78.3338),
    LatLng(44.0070, -78.6234),
    LatLng(44.2118, -78.3130),
    LatLng(44.0166, -78.6026),
  ];


  return points;
}

