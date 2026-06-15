import 'dart:developer' as dev;
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_cluster_manager_2/google_maps_cluster_manager_2.dart'
    as cluster;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:public_ip_address/public_ip_address.dart';
import 'package:revun/api/api_service/property_services.dart';
import 'package:revun/app_pages/properties/cubit/map_state.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/properties/widgets/info_store_details_widget.dart';
import 'package:revun/app_pages/properties/widgets/location_permission_widget.dart';
import 'package:revun/app_pages/properties/widgets/property_details_widget.dart';
import 'package:revun/app_pages/properties/widgets/review_sheet_widget.dart';
import 'package:revun/common_widget/custom_cluster.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/config/json_helper.dart';
import 'package:revun/models/google_place_detail_model.dart';
import 'package:revun/models/google_review_model.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/debouncer.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class PlaceClusterItem with cluster.ClusterItem {
  final LatLng latLng;
  final void Function() onTap;
  final String id;
  final String? price;
  final String? iconPath;

  final bool isNew;

  PlaceClusterItem({
    required this.latLng,
    required this.id,
    required this.onTap,
    this.price,
    this.iconPath,
    this.isNew = false,
  });

  @override
  LatLng get location => latLng;
}

/// A circular area already fetched from the API, used to skip redundant
/// network calls when the visible region is already covered.
class _FetchedArea {
  final LatLng center;
  final double radiusKm;
  const _FetchedArea(this.center, this.radiusKm);
}

class MapCubit extends Cubit<MapState> {
  MapCubit() : super(MapState.initial());
  GoogleMapController? mapController;

  int? _lastX, _lastY;
  int currentListPage = 1;
  String? searchText;
  bool _isLoadingMore = false;
  cluster.ClusterManager? clusterManager;
  final Debouncer _debouncer = Debouncer(milliseconds: 800);
  Set<Marker> _clusterMarkers = {};

  // Viewport property cache: accumulate fetched properties and remember which
  // areas were already fetched so revisiting a cached area skips the API.
  final Map<String, PropertiesListData> _cachedProperties = {};
  final List<_FetchedArea> _fetchedAreas = [];

  void updateCenteredIndex(int index) {
    emit(state.copyWith(centeredIndex: index));
  }

  Future<void> loadPropertiesList({
    String? search,
    String? bedroom,
    String? bathroom,
    RangeValues? currentRangeValues,
    String? parking,
    List<String>? selectedPropertyTypes,
    String? moveInDate,
    String? latitude,
    String? longitude,
    String? radius,
  }) async {
    // Keep the existing [propertiesModel] so the "Show N Homes" button retains
    // its last count; flag loading separately for the list UI.
    emit(state.copyWith(isPropertiesLoading: true));
    searchText = search;
    currentListPage = 1;
    PropertiesListModel? property = await PropertyServices.getPropertiesList(
      pageNumber: currentListPage,
      searchText: search,
      bedroom: bedroom,
      bathroom: bathroom,
      currentRangeValues: currentRangeValues,
      propertyType:
          selectedPropertyTypes?.isNotEmpty == true
              ? selectedPropertyTypes
              : null,
      parking: parking,
      moveInDate: moveInDate,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
    );
    if (property != null) {
      emit(state.copyWith(propertiesModel: property, isPropertiesLoading: false));
    } else {
      emit(state.copyWith(isPropertiesLoading: false));
    }
  }

  changeEnableCompareSelection(bool value) {
    if (value == false) {
      emit(
        state.copyWith(enableCompareSelection: value, selectedProperties: []),
      );
      return;
    }
    emit(state.copyWith(enableCompareSelection: value));
  }

  manageSelectedProperties(PropertiesListData property) {
    if (state.selectedProperties.contains(property)) {
      state.selectedProperties.remove(property);
    } else {
      state.selectedProperties.add(property);
    }
    emit(state.copyWith(selectedProperties: state.selectedProperties));
  }

  Future<void> loadMapPropertiesList({
    String? latitude,
    String? longitude,
    String? radius,
  }) async {
    PropertiesListModel? property = await PropertyServices.getPropertiesList(
      pageNumber: 1,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      pageSize: 200,
    );
    if (property != null) {
      // Map-only dataset (viewport). Keeps the list's [propertiesModel] intact.
      emit(state.copyWith(mapPropertiesModel: property));
      setMarkersInsidePolygon(isFilter: false);
    }
  }

  /// Load properties for the map's current visible area, draw markers, and
  /// cache the result. Called on camera idle — after the current-location
  /// landing and on every pan/zoom. If the visible area was already fetched it
  /// reuses the cache (no API call); otherwise it fetches (debounced) and
  /// merges into the cache so panning back is instant.
  Future<void> loadPropertiesInView(GoogleMapController controller) async {
    // Don't override Local Info / polygon-draw flows.
    if (state.drawPolygonEnabled || state.mapOptionSelection == 'Local Info') {
      return;
    }
    // getVisibleRegion can momentarily return a zero/degenerate box right after
    // the camera settles. Retry a few times until the real corners come back.
    LatLngBounds? region;
    for (var i = 0; i < 3; i++) {
      final r = await controller.getVisibleRegion();
      final sw = r.southwest;
      final ne = r.northeast;
      final isZero =
          sw.latitude == 0 &&
          sw.longitude == 0 &&
          ne.latitude == 0 &&
          ne.longitude == 0;
      final isEmpty = sw.latitude == ne.latitude && sw.longitude == ne.longitude;
      if (!isZero && !isEmpty) {
        region = r;
        break;
      }
      await Future.delayed(const Duration(milliseconds: 150));
    }
    if (region == null) return;

    final sw = region.southwest;
    final ne = region.northeast;
    final centerLat = (ne.latitude + sw.latitude) / 2;
    final centerLng = (ne.longitude + sw.longitude) / 2;
    // Radius = centre → NE corner, in km (rounded up), so it covers the view.
    final radiusKm =
        (Geolocator.distanceBetween(
                  centerLat,
                  centerLng,
                  ne.latitude,
                  ne.longitude,
                ) /
                1000)
            .ceilToDouble();

    // Already cached: the visible circle fits inside an area fetched before.
    // The cluster manager (re-rendered on idle) already shows the visible
    // subset from the cached items, so just skip the network call.
    final covered = _fetchedAreas.any(
      (a) =>
          Geolocator.distanceBetween(
                    centerLat,
                    centerLng,
                    a.center.latitude,
                    a.center.longitude,
                  ) /
                  1000 +
              radiusKm <=
          a.radiusKm,
    );
    if (covered) return;

    _debouncer.run(() async {
      final property = await PropertyServices.getPropertiesList(
        pageNumber: 1,
        latitude: centerLat.toString(),
        longitude: centerLng.toString(),
        radius: radiusKm.toInt().toString(),
        pageSize: 200,
      );
      if (property == null) return;
      _fetchedAreas.add(_FetchedArea(LatLng(centerLat, centerLng), radiusKm));
      for (final p in property.data ?? <PropertiesListData>[]) {
        final id = (p.id ?? '').trim();
        if (id.isNotEmpty) _cachedProperties[id] = p;
      }
      // Show every cached property; the cluster manager renders only those in
      // the visible region, so on-screen load stays bounded.
      property.data = _cachedProperties.values.toList();
      emit(state.copyWith(mapPropertiesModel: property));
      setMarkersInsidePolygon(isFilter: false);
    });
  }

  void loadMoreProperties() async {
    if (_isLoadingMore) return;
    _isLoadingMore = true;
    emit(state.copyWith(isLoadingMore: true));

    PropertiesListModel? property = await PropertyServices.getPropertiesList(
      pageNumber: currentListPage + 1,
      searchText: searchText,
      currentRangeValues: state.currentRangeValues,
      bathroom: state.bathroom,
      bedroom: state.bedroom,
      moveInDate: state.moveInDate,
      parking: state.parking,
      propertyType: state.selectedPropertyTypes,
    );
    currentListPage++;

    final List<PropertiesListData> fullPropertyList = [];
    fullPropertyList.addAll(state.propertiesModel?.data ?? []);
    fullPropertyList.addAll(property?.data ?? []);
    property?.data = fullPropertyList;
    emit(state.copyWith(propertiesModel: property, isLoadingMore: false));

    _isLoadingMore = false;
  }

  Future<void> loadCurrentFilter() async {
    if (token != null) {
      final preferenceData = await PropertyServices.getRentalPreferences();
      if (preferenceData != null) {
        emit(
          state.copyWith(
            bedroom: preferenceData.data?.bedrooms,
            bathroom: preferenceData.data?.bathrooms,
            currentRangeValues: RangeValues(
              (preferenceData.data?.priceMin ?? 1500).toDouble(),
              (preferenceData.data?.priceMax ?? 9999).toDouble(),
            ),
            parking: preferenceData.data?.parking,
            selectedPropertyTypes:
                preferenceData.data?.propertyType != null
                    ? [preferenceData.data!.propertyType!]
                    : [],
            moveInDate: preferenceData.data?.moveInDate,
          ),
        );
      }
    }
  }

  Future<void> updateFilterValues({
    bool isClearFilter = false,
    String? bedroom,
    String? bathroom,
    String? parking,
    List<String>? selectedPropertyTypes,
    String? moveInDate,
    RangeValues? currentRangeValues,
  }) async {
    try {
      // StackDialogLoader.show();
      emit(
        state.copyWith(
          bedroom: bedroom,
          bathroom: bathroom,
          currentRangeValues: currentRangeValues,
          parking: parking,
          selectedPropertyTypes: selectedPropertyTypes,
          moveInDate: moveInDate,
        ),
      );
      if (token != null) {
        await setFilterSelection(isClearFilter, NavigationService.context);
        await loadPropertiesList(
          bedroom: bedroom,
          bathroom: bathroom,
          currentRangeValues: currentRangeValues,
          moveInDate: moveInDate,
          parking: parking,
          selectedPropertyTypes: selectedPropertyTypes,
        );
      } else {
        loadPropertiesList(
          bedroom: bedroom,
          bathroom: bathroom,
          currentRangeValues: currentRangeValues,
          moveInDate: moveInDate,
          parking: parking,
          selectedPropertyTypes: selectedPropertyTypes,
        );
      }
    } catch (error) {
      dev.log("Error in updateFilterValues: $error");
    } finally {
      // StackDialogLoader.hide();
    }
  }

  void removeFromLiked(int index) {
    PropertiesListModel? property = state.propertiesModel;
    property?.data?[index].liked = false;
    emit(state.copyWith(propertiesModel: property));
  }

  void addToLiked(int index) {
    PropertiesListModel? property = state.propertiesModel;
    property?.data?[index].liked = true;
    emit(state.copyWith(propertiesModel: property));
  }

  // Future<void> setFilterSelection(bool isClearFilter) async {
  //   // Create bodyData with only non-null and non-empty values
  //   var bodyData = <String, dynamic>{};
  //
  //   // Helper function to add value only if it's not null and not empty
  //   void addIfValid(String key, dynamic value) {
  //     if (value != null && value.toString().isNotEmpty) {
  //       bodyData[key] = value;
  //     }
  //   }
  //
  //   // Add values only if they have valid data
  //   addIfValid("price_min", state.currentRangeValues?.start);
  //   addIfValid("price_max", state.currentRangeValues?.end);
  //   addIfValid("bedrooms", state.bedroom);
  //   addIfValid("bathrooms", state.bathroom);
  //   addIfValid("parking", state.parking);
  //   addIfValid("move_in_date", state.moveInDate);
  //
  //   // Add property_type only if there are selected types
  //   if (state.selectedPropertyTypes != null) {
  //     bodyData["property_type"] = state.selectedPropertyTypes;
  //   }
  //
  //   // Always add clear filter flag
  //   bodyData["clear"] = isClearFilter;
  //
  //   await PropertyServices.setRentalPreferences(bodyData: bodyData);
  // }

  Future<void> setFilterSelection(
    bool isClearFilter,
    BuildContext context,
  ) async {
    try {
      // StackDialogLoader.show();
      // Create bodyData with only non-null and non-empty values
      var bodyData = <String, dynamic>{};

      // Helper function to add value only if it's not null and not empty
      void addIfValid(String key, dynamic value) {
        if (value != null && value.toString().isNotEmpty) {
          bodyData[key] = value;
        }
      }

      // Helper function to add boolean value only if it's not null
      void addBoolIfValid(String key, bool? value) {
        if (value != null) {
          bodyData[key] = value;
        }
      }

      final preferenceState = context.read<RentalPreferencesCubit>().state.data;
      // Basic filter values
      addIfValid("price_min", preferenceState?.priceMin);
      addIfValid("price_max", preferenceState?.priceMax);
      addIfValid("bedrooms", preferenceState?.bedrooms);
      addIfValid("bathrooms", preferenceState?.bathrooms);
      addIfValid("parking", preferenceState?.parking);
      addIfValid("move_in_date", preferenceState?.moveInDate);
      addIfValid("city", preferenceState?.city);

      // Add localities if not empty
      if (preferenceState?.localities != null &&
          preferenceState!.localities!.isNotEmpty) {
        bodyData["localities"] = preferenceState!.localities;
      }

      // Add property_type only if there are selected types
      if (preferenceState?.propertyType != null &&
          preferenceState!.propertyType!.isNotEmpty) {
        bodyData["property_type"] = preferenceState.propertyType;
      } else if (preferenceState?.propertyType != null) {
        bodyData["property_type"] = preferenceState!.propertyType;
      }

      // Add furnished status
      addBoolIfValid("furnished", preferenceState?.furnished);

      // Parking & Transportation features
      addBoolIfValid("remote_garage", preferenceState?.remoteGarage);
      addBoolIfValid("visitor_parking", preferenceState?.visitorParking);
      addBoolIfValid("parking_garage", preferenceState?.parkingGarage);
      addBoolIfValid("subway_access", preferenceState?.subwayAccess);
      addBoolIfValid("bus_transit", preferenceState?.busTransit);
      addBoolIfValid("car_wash", preferenceState?.carWash);
      addBoolIfValid("ev_charging_station", preferenceState?.evChargingStation);
      addBoolIfValid("bike_storage", preferenceState?.bikeStorage);
      addBoolIfValid("parking_security", preferenceState?.parkingSecurity);
      addBoolIfValid("wheelchair_access", preferenceState?.wheelchairAccess);

      // Outdoor Amenities
      addBoolIfValid("barbecue_area", preferenceState?.barbecueArea);
      addBoolIfValid("rooftop_patio", preferenceState?.rooftopPatio);
      addBoolIfValid("outdoor_pool", preferenceState?.outdoorPool);
      addBoolIfValid("outdoor_games", preferenceState?.outdoorGames);
      addBoolIfValid("patio", preferenceState?.patio);
      addBoolIfValid("child_play_area", preferenceState?.childPlayArea);
      addBoolIfValid("cabanas", preferenceState?.cabanas);
      addBoolIfValid("fire_pit", preferenceState?.firePit);
      addBoolIfValid("jacuzzi", preferenceState?.jacuzzi);
      addBoolIfValid("garden_lawn", preferenceState?.gardenLawn);
      addBoolIfValid("sports_facility", preferenceState?.sportsFacility);
      addBoolIfValid("outdoor_light", preferenceState?.outdoorLight);
      addBoolIfValid("fencing", preferenceState?.fencing);

      // Recreational Amenities
      addBoolIfValid("meeting_room", preferenceState?.meetingRoom);
      addBoolIfValid("gym", preferenceState?.gym);
      addBoolIfValid("game_room", preferenceState?.gameRoom);
      // addBoolIfValid("library", preferenceState?.dataLibrary); // Note: mapping to "library" in API
      addBoolIfValid("billiards_room", preferenceState?.billiardsRoom);
      addBoolIfValid("steam_room", preferenceState?.steamRoom);
      addBoolIfValid("basketball", preferenceState?.basketball);
      addBoolIfValid("indoor_pool", preferenceState?.indoorPool);
      addBoolIfValid("piano_lounge", preferenceState?.pianoLounge);
      addBoolIfValid("golf_range", preferenceState?.golfRange);
      addBoolIfValid("yoga_pilates_room", preferenceState?.yogaPilatesRoom);
      addBoolIfValid("rec_room", preferenceState?.recRoom);
      addBoolIfValid("party_room", preferenceState?.partyRoom);
      addBoolIfValid("movie_room", preferenceState?.movieRoom);
      addBoolIfValid("whirlpool", preferenceState?.whirlpool);
      addBoolIfValid("sauna", preferenceState?.sauna);
      addBoolIfValid("tennis", preferenceState?.tennis);
      addBoolIfValid("bowling_alley", preferenceState?.bowlingAlley);
      addBoolIfValid("mini_bar", preferenceState?.miniBar);

      // Building Features
      addBoolIfValid("keyless_entry", preferenceState?.keylessEntry);
      addBoolIfValid("buzzer_system", preferenceState?.buzzerSystem);
      addBoolIfValid("onsite_staff", preferenceState?.onsiteStaff);
      addBoolIfValid("elevator", preferenceState?.elevator);
      addBoolIfValid("security_onsite", preferenceState?.securityOnsite);
      addBoolIfValid("concierge_service", preferenceState?.conciergeService);
      addBoolIfValid("bicycle_storage", preferenceState?.bicycleStorage);
      addBoolIfValid("guest_suite", preferenceState?.guestSuite);
      addBoolIfValid("laundry_facility", preferenceState?.laundryFacility);
      addBoolIfValid("lawn_snow", preferenceState?.lawnSnow);
      addBoolIfValid("pet_spa", preferenceState?.petSpa);

      // Utilities (Note: these are "not covered" fields in your model)
      addBoolIfValid(
        "electricity_not_covered_by_rent",
        preferenceState?.electricityNotCoveredByRent,
      );
      addBoolIfValid(
        "water_not_covered_by_rent",
        preferenceState?.waterNotCoveredByRent,
      );
      addBoolIfValid(
        "gas_not_covered_by_rent",
        preferenceState?.gasNotCoveredByRent,
      );
      addBoolIfValid(
        "hot_water_tank_not_covered_by_rent",
        preferenceState?.hotWaterTankNotCoveredByRent,
      );
      addBoolIfValid(
        "internet_not_covered_by_rent",
        preferenceState?.internetNotCoveredByRent,
      );
      addBoolIfValid(
        "cable_tv_not_covered_by_rent",
        preferenceState?.cableTvNotCoveredByRent,
      );

      // Always add clear filter flag
      bodyData["clear"] = isClearFilter;

      // // Add tenant_id if available
      // if (state.data?.tenantId != null) {
      //   bodyData["tenant_id"] = state.data!.tenantId;
      // }
      //
      // // Add id if available (for update operations)
      // if (state.data?.id != null) {
      //   bodyData["id"] = state.data!.id;
      // }

      // print("Sending rental preferences data: $bodyData");
      await PropertyServices.setRentalPreferences(bodyData: bodyData);
    } finally {
      // StackDialogLoader.hide();
    }
  }

  void initClusterManager(Set<Marker> markers, GoogleMapController controller) {
    emit(state.copyWith(selectedMarkerId: null));
    final items =
        markers
            .map(
              (e) => PlaceClusterItem(
                latLng: e.position,
                id: e.toString(),
                onTap: e.onTap ?? () {},
              ),
            )
            .toList();

    clusterManager = cluster.ClusterManager<PlaceClusterItem>(
      items,
      _updateMarkers,
      markerBuilder: _markerBuilder,
      // initialZoom: 14.0,
      stopClusteringZoom: 11.0,
    );

    clusterManager!.setMapId(controller.mapId);
  }

  void initClusterManagerFromItems(
    List<PlaceClusterItem> items,
    GoogleMapController controller,
  ) {
    emit(state.copyWith(selectedMarkerId: null));

    clusterManager = cluster.ClusterManager<PlaceClusterItem>(
      items,
      _updateMarkers,
      markerBuilder: _markerBuilder,
      stopClusteringZoom: 11.0,
    );

    clusterManager!.setMapId(controller.mapId);
  }

  Future<Marker> _markerBuilder(
    cluster.Cluster<PlaceClusterItem> cluster,
  ) async {
    final isCluster = cluster.isMultiple;
    final isSelected =
        !isCluster && cluster.items.first.id == state.selectedMarkerId;

    Uint8List? iconBytes;
    if (isCluster) {
      // Use different icon if it's a cluster
      // iconBytes = await getResizedMarkerIcon(ImagePath.propertyMapImage, 150);
      if (state.mapOptionSelection == 'Local Info') {
        iconBytes = await getMarkerWithTextOverlay(
          assetPath: ImagePath.localInfoForNumberImage,
          text: cluster.count.toString(),
          targetWidth: 120,
          fontSize: 32,
        );
      } else {
        // iconBytes = await getMarkerWithTextOverlay(
        //     assetPath: ImagePath.propertyMapImage,
        //     text: "${cluster.count.toString()} Units",
        //     targetWidth: 150,
        //     fontSize: 32
        // );
        iconBytes = null;
      }
    } else {
      String iconPath =
          isSelected
              ? ImagePath.selectedPropertyMapImage
              : ImagePath.propertyMapImage;
      if (state.mapOptionSelection == 'Local Info') {
        iconPath =
            isSelected
                ? localInfoList[state.localInfoSelectedIndex]['selectedImage']
                : localInfoList[state.localInfoSelectedIndex]['mapPinIcon'];
        iconBytes = await getResizedMarkerIcon(
          cluster.items.first.iconPath ?? iconPath,
          80,
          80,
        );
      } else {
        final item = cluster.items.first;
        // final price = item.price;
        // print("item.price ===> ${item.price.runtimeType} siu ${item.price}");
        // final price = intl.NumberFormat('#,###').format(num.tryParse(item.price??"0.0") )?? '1000';
        final price = formatPrice(item.price);
        iconBytes = await getMarkerWithTextOverlay(
          assetPath: iconPath,
          // assetPath: "${iconPath.replaceAll('.png', '$colorVariant.png')}",
          text: "${price ?? 0.0}",
          targetWidth: 200,
          targetHeight: 150,
          fontSize: 48,
          textColor:
              cluster.items.first.id == state.selectedMarkerId
                  ? AppColors.textWhiteColor
                  : AppColors.primaryText,
        );
      }
    }
    final pixelRatio =
        MediaQuery.of(NavigationService.context).devicePixelRatio;
    return Marker(
      markerId: MarkerId(cluster.getId()),
      position: cluster.location,
      icon:
          iconBytes == null
              ? await CustomClusterWidget(
                count: cluster.count,
                isNew: cluster.items.any((item) => item.isNew),
              ).toBitmapDescriptor(
                logicalSize: const Size(100, 110),
                imageSize: Size(90 * pixelRatio, 110 * pixelRatio),
              )
              : BitmapDescriptor.fromBytes(iconBytes),
      onTap: () {
        if (!isCluster) {
          final item = cluster.items.first;
          print("state.selectedMarkerId ==> ${state.selectedMarkerId}");
          print("state.selectedMarkerId ==> ${item.id}");
          emit(
            state.copyWith(
              selectedMarkerId:
                  state.selectedMarkerId == item.id ? null : item.id,
            ),
          );
          item.onTap();
        } else {
          mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(cluster.location, 11),
          );
        }
      },
    );
  }

  void _updateMarkers(Set<Marker> markers) {
    _clusterMarkers = markers;
    emit(state.copyWith(displayMarkers: markers));
  }

  Future<void> handlePanUpdate(
    DragUpdateDetails details,
    GoogleMapController controller,
    bool isAndroid,
  ) async {
    double x = details.globalPosition.dx;
    double y = details.globalPosition.dy;

    if (isAndroid) {
      x *= 3;
      y *= 3;
    }

    final xInt = x.round();
    final yInt = y.round();

    if (_lastX != null && _lastY != null) {
      final distance = sqrt(pow(xInt - _lastX!, 2) + pow(yInt - _lastY!, 2));
      if (distance > 380.0) return;
    }

    _lastX = xInt;
    _lastY = yInt;

    final latLng = await controller.getLatLng(
      ScreenCoordinate(x: xInt, y: yInt),
    );
    final updatedList = List<LatLng>.from(state.userPolyLineLatLngList)
      ..add(latLng);

    final polyline = Polyline(
      polylineId: const PolylineId('user_polyline'),
      points: updatedList,
      width: 5,
      color: AppColors.primaryColor,
    );

    emit(
      state.copyWith(
        userPolyLineLatLngList: updatedList,
        userPolyLines: {polyline},
      ),
    );
  }

  void resetPanDrawing() {
    _lastX = null;
    _lastY = null;
  }

  void clearDrawings() {
    emit(
      state.copyWith(
        circlePolygons: {},
        userPolyLines: {},
        displayMarkers: {},
        userPolyLineLatLngList: [],
      ),
    );
  }

  void finalizePolygonFromPan() {
    final list = state.userPolyLineLatLngList;
    if (list.length < 3) return;

    // Build an outer ring as a bounding box around the drawn shape expanded
    // with a generous padding. This guarantees the hole (user drawing) is
    // geometrically inside the outer ring regardless of hemisphere, so the
    // polygon renders correctly and dims everything outside the drawing.
    double minLat = list.first.latitude;
    double maxLat = list.first.latitude;
    double minLng = list.first.longitude;
    double maxLng = list.first.longitude;
    for (final p in list) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    const double pad = 30.0; // degrees of padding around drawn shape
    final double outerMinLat = (minLat - pad).clamp(-89.0, 89.0);
    final double outerMaxLat = (maxLat + pad).clamp(-89.0, 89.0);
    final double outerMinLng = (minLng - pad).clamp(-179.9, 179.9);
    final double outerMaxLng = (maxLng + pad).clamp(-179.9, 179.9);

    // Outer masking polygon: large rect around the drawn shape with the
    // user's drawing as a hole. Dims the area outside the drawn shape
    // (matches the Figma design where everything outside the boundary is
    // washed out with a translucent overlay).
    // NOTE: its stroke renders around the outer (off-screen) rect, so we
    // cannot rely on it to outline the drawn shape.
    final maskPolygon = Polygon(
      polygonId: const PolygonId('user_polygon'),
      points: [
        LatLng(outerMinLat, outerMinLng),
        LatLng(outerMaxLat, outerMinLng),
        LatLng(outerMaxLat, outerMaxLng),
        LatLng(outerMinLat, outerMaxLng),
      ],
      visible: true,
      holes: [list],
      strokeWidth: 0,
      strokeColor: Colors.transparent,
      fillColor: AppColors.newPrimaryColor.withValues(alpha: 0.15),
    );

    // Outline polygon: renders a dark navy stroke around the user's drawn
    // shape so the boundary stays on screen after drawing completes.
    final outlinePolygon = Polygon(
      polygonId: const PolygonId('user_polygon_outline'),
      points: list,
      visible: true,
      strokeWidth: 4,
      strokeColor: AppColors.primaryColor,
      fillColor: Colors.transparent,
    );

    emit(
      state.copyWith(
        circlePolygons: {maskPolygon, outlinePolygon},
        userPolyLines: {},
        userPolyLineLatLngList: [],
        drawPolygonEnabled: false,
      ),
    );
  }

  // Add markers to state
  void setMarkers(List<LatLng> markers) {
    emit(state.copyWith(allMarkers: markers));
  }

  void toggleDrawing() {
    emit(
      state.copyWith(
        drawPolygonEnabled: !state.drawPolygonEnabled,
        // drawPolygonEnabled: true,
        userPolyLines: {},
        userPolyLineLatLngList: [],
      ),
    );
    print("state.drawPolygonEnabled ==> ${state.drawPolygonEnabled}");
  }

  disableDrawing() {
    emit(
      state.copyWith(
        drawPolygonEnabled: false,
        userPolyLines: {},
        userPolyLineLatLngList: [],
      ),
    );
  }

  Future<void> setMarkersInsidePolygon({bool isFilter = true}) async {
    final List<PlaceClusterItem> clusterItems = [];

    if (state.circlePolygons.isNotEmpty || isFilter) {
      final userPolygon = state.circlePolygons.firstWhere(
        (p) => p.polygonId.value == 'user_polygon',
        orElse: () => Polygon(polygonId: PolygonId('')),
      );
      // The user-drawn shape is stored as a hole inside a world-covering
      // rectangle (visual dimming trick in finalizePolygonFromPan). Use the
      // hole for containment checks, not `.points` which is the outer mask.
      final polygonPoints =
          userPolygon.holes.isNotEmpty
              ? userPolygon.holes.first
              : const <LatLng>[];

      for (var latLng in (state.mapPropertiesModel?.data ?? <PropertiesListData>[])) {
        if (_isPointInsidePolygon(
          LatLng(
            JsonHelper.toDouble(latLng.latitude) ?? 0.0,
            JsonHelper.toDouble(latLng.longitude) ?? 0.0,
          ),
          polygonPoints,
        )) {
          clusterItems.add(
            PlaceClusterItem(
              latLng: LatLng(
                JsonHelper.toDouble(latLng.latitude) ?? 0.0,
                JsonHelper.toDouble(latLng.longitude) ?? 0.0,
              ),
              id: latLng.id.toString(),
              price: latLng.price.toString(),
              isNew: latLng.isNewProperty ?? false,
              onTap: () {
                emit(state.copyWith(selectedMarkerId: latLng.id));
                showDialog(
                  barrierColor: Colors.transparent,
                  context: NavigationService.context,
                  builder:
                      (context) => PropertyDetailsWidget(propertyData: latLng),
                );
              },
            ),
          );
        }
      }
    } else {
      for (var latLng in (state.mapPropertiesModel?.data ?? <PropertiesListData>[])) {
        clusterItems.add(
          PlaceClusterItem(
            latLng: LatLng(
              JsonHelper.toDouble(latLng.latitude) ?? 0.0,
              JsonHelper.toDouble(latLng.longitude) ?? 0.0,
            ),
            id: latLng.id.toString(),
            price: latLng.price.toString(),
            isNew: latLng.isNewProperty ?? false,
            onTap: () {
              // emit(state.copyWith(selectedMarkerId: latLng.id));
              showDialog(
                barrierColor: Colors.transparent,
                context: NavigationService.context,
                builder:
                    (context) => PropertyDetailsWidget(propertyData: latLng),
              );
            },
          ),
        );
      }
    }

    // Hand items to the cluster manager and render clustered markers straight
    // away. Don't emit raw per-property markers first — that caused a flash
    // where individual pins appeared and then collapsed into a cluster.
    initClusterManagerFromItems(clusterItems, mapController!);
    clusterManager?.updateMap();
  }

  Future<Uint8List> getMarkerWithTextOverlay({
    required String assetPath,
    required String text,
    double targetWidth = 100,
    double targetHeight = 100,
    double fontSize = 16,
    Color textColor = AppColors.primaryText,
  }) async {
    // Load PNG image
    final ByteData imageData = await rootBundle.load(assetPath);
    final ui.Codec codec = await ui.instantiateImageCodec(
      imageData.buffer.asUint8List(),
      targetWidth: targetWidth.toInt(),
      // targetHeight: targetHeight.toInt(),
    );
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    final ui.Image image = frameInfo.image;

    final double width = image.width.toDouble();
    final double height = image.height.toDouble();

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    // Draw the original image
    canvas.drawImage(image, Offset.zero, Paint());

    // Draw text on top
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: "Helvetica",
          fontWeight:
              textColor == AppColors.textWhiteColor
                  ? FontWeight.w700
                  : FontWeight.w400,
          fontSize: fontSize,
          height: 1,
          color: textColor,
        ) /*AppTextStyle.semiBold16(AppColors.primaryText)*/,
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout(minWidth: 0, maxWidth: width);

    final double textX = (width - textPainter.width) / 2;
    final double textY = (height - textPainter.height) / 2 - 5;

    textPainter.paint(canvas, Offset(textX, textY));

    // Finalize the image
    final ui.Image finalImage = await recorder.endRecording().toImage(
      width.toInt(),
      height.toInt(),
    );
    final ByteData? finalByteData = await finalImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    return finalByteData!.buffer.asUint8List();
  }

  bool _isPointInsidePolygon(LatLng point, List<LatLng> polygonPoints) {
    // Basic ray-casting algorithm
    int i, j = polygonPoints.length - 1;
    bool oddNodes = false;

    for (i = 0; i < polygonPoints.length; i++) {
      if ((polygonPoints[i].latitude < point.latitude &&
                  polygonPoints[j].latitude >= point.latitude ||
              polygonPoints[j].latitude < point.latitude &&
                  polygonPoints[i].latitude >= point.latitude) &&
          (polygonPoints[i].longitude <= point.longitude ||
              polygonPoints[j].longitude <= point.longitude)) {
        if (polygonPoints[i].longitude +
                (point.latitude - polygonPoints[i].latitude) /
                    (polygonPoints[j].latitude - polygonPoints[i].latitude) *
                    (polygonPoints[j].longitude - polygonPoints[i].longitude) <
            point.longitude) {
          oddNodes = !oddNodes;
        }
      }
      j = i;
    }

    return oddNodes;
  }

  onLocalInfoSelected(
    int index,
    context,
    mapType, {
    required String mapPinPath,
    required GoogleMapController googleMapController,
    bool isGoOnFirstMarker = false,
  }) {
    emit(state.copyWith(localInfoSelectedIndex: index));
    // context.read<MapCubit>().fetchNearbyStores(mapType);
    fetchNearbyStores(
      mapType: mapType,
      mapPinPath: mapPinPath,
      googleMapController: googleMapController,
      isGoOnFirstMarker: isGoOnFirstMarker,
    );
  }

  Future<void> fetchNearbyStores({
    required String mapType,
    required String mapPinPath,
    required GoogleMapController googleMapController,
    bool showNearBySheet = true,
    bool isGoOnFirstMarker = false,
    String? pagetoken,
  }) async {
    // clearDrawing();
    const int radius = 8; // 8 kilometers
    // Bail early if the user left Local Info mode while this request was queued.
    if (state.mapOptionSelection != 'Local Info' ||
        state.mapOptionSelection == "") {
      return;
    }
    // Google Places Nearby Search accepts only ONE `type` per request. The
    // category searchText is pipe-joined (e.g. bus_station|train_station|
    // subway_station|...), so previously only the first type matched and the
    // rest (bus stops, train stations) never showed. Fetch each type
    // separately and merge so all transit kinds appear everywhere.
    final List<String> types = mapType
        .toLowerCase()
        .split('|')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    try {
      final Dio dio = Dio();
      final List data = [];
      final Set<String> seenPlaceIds = {};
      for (final type in types) {
        final String url =
            'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
            '?location=${state.currentLocation?.latitude},${state.currentLocation?.longitude}'
            '&radius=${radius * 1000}'
            '&type=$type'
            '&key=$googleApiKey';
        final response = await dio.get(url);
        if (response.statusCode != 200) continue;
        for (final result in (response.data['results'] as List? ?? [])) {
          final String? placeId = result['place_id'];
          if (placeId != null && !seenPlaceIds.add(placeId)) continue;
          data.add(result);
        }
      }
      {

        Set<Marker> markers = {};
        if (pagetoken != null) {
          markers.addAll(state.displayMarkers);
        }
        final Uint8List localInfoIcon = await getResizedMarkerIcon(
          mapPinPath,
          Platform.isIOS ? 40 : 50,
          Platform.isIOS ? 40 : 50,
        );
        for (var result in data) {
          final latLng = LatLng(
            JsonHelper.toDouble(result['geometry']['location']['lat']) ?? 0.0,
            JsonHelper.toDouble(result['geometry']['location']['lng']) ?? 0.0,
          );
          markers.add(
            Marker(
              markerId: MarkerId(latLng.toString()),
              position: latLng,
              icon: BitmapDescriptor.bytes(localInfoIcon),
              onTap: () {
                showStepDialog(
                  NavigationService.context,
                  GooglePlaceDetailsModel.fromJson(result),
                  isCloseDial: true,
                );
              },
            ),
          );
        }
        initClusterManager(markers, mapController!);
        // }

        if (pagetoken != null) {
          emit(
            state.copyWith(
              places: [
                ...state.places,
                ...data.map((e) => GooglePlaceDetailsModel.fromJson(e)),
              ],
              displayMarkers: <Marker>{...markers, ...state.displayMarkers},
              showNearBySheet: state.showNearBySheet,
            ),
          );
        } else {
          if (isGoOnFirstMarker) {
            if (markers.isNotEmpty) {
              changeLocation(googleMapController, markers.first.position);
            }
          }
          emit(
            state.copyWith(
              places:
                  data.map((e) => GooglePlaceDetailsModel.fromJson(e)).toList(),
              displayMarkers: markers,
              showNearBySheet: showNearBySheet,
            ),
          );
        }
      }
    } catch (e, st) {
      print("fetchNearbyStores error: $e\n$st");
    }
  }

  toggleBottomSheet(bool status) {
    emit(state.copyWith(showNearBySheet: status));
  }

  changeMapTypeSelection(bool status) {
    emit(state.copyWith(showMapTypeSelection: status));
  }

  Future<Uint8List> getResizedMarkerIcon(
    String assetPath,
    double width,
    double height,
  ) async {
    final ByteData byteData = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(
      byteData.buffer.asUint8List(),
      targetWidth: width.toInt(),
      targetHeight: height.toInt(),
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;

    final byteDataResized = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final resizedBytes = byteDataResized!.buffer.asUint8List();

    return resizedBytes;
  }

  onMapOptionSelected(String? option) {
    if (state.mapOptionSelection == option) {
      emit(state.copyWith(mapOptionSelection: ''));
      if (option == 'Local Info') {
        resetAll();
      }
    } else {
      emit(state.copyWith(mapOptionSelection: option));
      if (option == 'Local Info') {
        onLocalInfoSelected(
          0,
          NavigationService.context,
          localInfoList[0]['searchText'],
          mapPinPath: localInfoList[0]['mapPinIcon'],
          googleMapController: mapController!,
        );
      }
    }
  }

  void resetCurrentLocation(CameraPosition position) {
    if (state.currentLocation != null &&
        state.currentLocation!.latitude.toStringAsFixed(5) ==
            position.target.latitude.toStringAsFixed(5) &&
        state.currentLocation!.longitude.toStringAsFixed(5) ==
            position.target.longitude.toStringAsFixed(5)) {
      emit(state.copyWith(locationEnable: true));
      return;
    }
    emit(state.copyWith(locationEnable: false));
  }

  Future<void> onCurrentLocationSelected(
    GoogleMapController googleMapController,
  ) async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      // return null;
    }

    // Check location permission
    permission = await Geolocator.checkPermission();
    print("permission ==> ${permission}");
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ShowAppMessage.showToast(
          "Location permission is denied",
          type: ToastType.error,
        );
        loadInitialLocation(googleMapController);
        return; // Permission denied
      }
    } else if (permission == LocationPermission.deniedForever) {
      showDialog(
        context: NavigationService.context,
        builder: (context) => LocationPermissionWidget(),
      ).then((value) async {
        LocationPermission newPermission = await Geolocator.checkPermission();
        if (newPermission == LocationPermission.whileInUse ||
            newPermission == LocationPermission.always) {
          onCurrentLocationSelected(googleMapController);
        }
      });
      loadInitialLocation(googleMapController);
      return; // Permission permanently denied
    }
    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    googleMapController.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        16,
      ),
    );
    emit(
      state.copyWith(
        currentLocation: LatLng(position.latitude, position.longitude),
        locationEnable: true,
      ),
    );
  }

  onMapTypeChanged(MapType mapType) {
    emit(state.copyWith(mapType: mapType));
  }

  Future<GoogleReviewModel> getPlaceReviews(String placeId) async {
    final url = 'https://maps.googleapis.com/maps/api/place/details/json';

    try {
      Dio dio = Dio();
      final response = await dio.get(
        url,
        queryParameters: {
          'place_id': placeId,
          'fields':
              'review,rating,user_ratings_total,formatted_phone_number,geometry,editorial_summary,website',
          //geometry
          'key': googleApiKey,
        },
      );
      if (response.statusCode == 200) {
        final data = response.data;
        // final reviews = data['result']['reviews'] as List<dynamic>?;

        // return reviews?.map((e) => e as Map<String, dynamic>).toList() ?? [];
        return GoogleReviewModel.fromJson(data);
      } else {
        throw Exception('Failed to load reviews');
      }
    } catch (e) {
      rethrow;
    }
  }

  changeSearchSuggestion(bool value) {
    if (value == false) {
      emit(state.copyWith(citySuggestions: [], showSearchSuggestion: value));
    } else {
      emit(state.copyWith(showSearchSuggestion: value));
    }
  }

  updateCurrentLocation(LatLng latLng) {
    emit(state.copyWith(currentLocation: latLng));
  }

  loadInitialLocation(GoogleMapController? mapController) async {
    double latitude = await IpAddress().getLatitude();
    double longitude = await IpAddress().getLongitude();
    final cameraUpdate = CameraUpdate.newCameraPosition(
      CameraPosition(target: LatLng(latitude, longitude), zoom: 16),
    );
    mapController?.moveCamera(cameraUpdate);
    emit(state.copyWith(currentLocation: LatLng(latitude, longitude)));
  }

  Future<LatLng?> getCenterLatLng(
    GoogleMapController mapController,
    bool showNearBySheet,
  ) async {
    try {
      final visibleRegion = await mapController.getVisibleRegion();

      final double centerLat =
          (visibleRegion.northeast.latitude +
              visibleRegion.southwest.latitude) /
          2;
      final double centerLng =
          (visibleRegion.northeast.longitude +
              visibleRegion.southwest.longitude) /
          2;
      if (state.mapOptionSelection == 'Local Info') {
        updateCurrentLocation(LatLng(centerLat, centerLng));
        fetchNearbyStores(
          mapType: localInfoList[state.localInfoSelectedIndex]['searchText'],
          mapPinPath: localInfoList[state.localInfoSelectedIndex]['mapPinIcon'],
          googleMapController: mapController,
          showNearBySheet: showNearBySheet,
        );
      } else {
        updateCurrentLocation(LatLng(centerLat, centerLng));
      }
      return LatLng(centerLat, centerLng);
    } catch (e) {
      debugPrint('Error getting center LatLng: $e');
      return null;
    }
  }

  Future<void> fetchCitySuggestions(
    String query, {
    bool isNavigateOnFirst = false,
  }) async {
    if (query.isEmpty) {
      emit(state.copyWith(citySuggestions: []));
      return;
    }

    try {
      Dio dio = Dio();
      final response = await dio.get(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json',
        queryParameters: {
          'input': query,
          'types': '(cities)',
          'key': googleApiKey,
        },
      );
      dev.log("response ==> $response");
      final predictions = response.data['predictions'] as List<dynamic>;
      // final cities = predictions.map((e) => e['description'] as String).toList();
      if (isNavigateOnFirst) {
        LatLng? cityLatLng = await getLatLngFromPlaceId(
          predictions[0]['place_id'],
        );
        if (cityLatLng != null) {
          print("cityLatLng ==> $cityLatLng");
          final cameraUpdate = CameraUpdate.newCameraPosition(
            CameraPosition(target: cityLatLng, zoom: 16),
          );
          mapController?.moveCamera(cameraUpdate);
        }
      }
      emit(state.copyWith(citySuggestions: predictions));
      // emit(state.copyWith(citySuggestions: cities));
    } catch (e) {
      emit(state.copyWith(citySuggestions: []));
    }
  }

  Future<LatLng?> getLatLngFromPlaceId(String placeId) async {
    try {
      Dio dio = Dio();
      final res = await dio.get(
        'https://maps.googleapis.com/maps/api/place/details/json',
        queryParameters: {'place_id': placeId, 'key': googleApiKey},
      );

      final location = res.data['result']['geometry']['location'];
      return LatLng(location['lat'], location['lng']);
    } catch (e) {
      return null;
    }
  }

  // Inside your Marker onTap or UI trigger
  void handleMarkerTap(BuildContext context) {
    showStepOneBottomSheet();
  }

  void showStepOneBottomSheet() async {
    toggleBottomSheet(true);
    // final result = await showModalBottomSheet(
    //   context: context,
    //   isScrollControlled: true,
    //   backgroundColor: Colors.transparent,
    //   builder: (_) => NearbyListWidget(
    //     googlePlaceDetailsList: state.places,
    //     title: localInfoList[state.localInfoSelectedIndex]['title'],
    //   )
    // );
    //
    // if (result != null) {
    //   await showStepDialog(context,result);
    // }
  }

  Future<void> showStepDialog(
    BuildContext context,
    GooglePlaceDetailsModel googlePlaceDetailsModel, {
    bool isCloseDial = false,
  }) async {
    Future.microtask(() => toggleBottomSheet(false));
    final result = await showDialog(
      barrierColor: Colors.transparent,
      context: context,
      builder:
          (context) => InfoStoreDetailsWidget(
            googlePlaceDetailsModel: googlePlaceDetailsModel,
            isCloseDial: isCloseDial,
          ),
    );
    if (result == 'next') {
      showStepTwoBottomSheet(googlePlaceDetailsModel, 'dialog');
    } else if (result == 'Previous') {
      showStepOneBottomSheet();
    }
  }

  Future<void> showStepTwoBottomSheet(
    GooglePlaceDetailsModel googlePlaceDetailsModel,
    String openOnClose, {
    String? title,
  }) async {
    if (openOnClose == 'sheet') {
      toggleBottomSheet(false);
    }
    final reviews = await getPlaceReviews(
      googlePlaceDetailsModel.placeId ?? '',
    );
    final result = await showModalBottomSheet(
      context: NavigationService.context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder:
          (c) => ReviewSheetWidget(
            reviews: reviews.result!,
            title:
                title ?? localInfoList[state.localInfoSelectedIndex]['title'],
            place: googlePlaceDetailsModel,
            openOnClose: openOnClose,
          ),
    );
    if (result == "dialog") {
      await showStepDialog(NavigationService.context, googlePlaceDetailsModel);
    } else if (result == "sheet") {
      showStepOneBottomSheet();
    }
  }

  resetAll({bool resetMap = true}) {
    emit(
      state.copyWith(
        places: [],
        showNearBySheet: false,
        // showMapTypeSelection: false,
        // mapOptionSelection: '',
        localInfoSelectedIndex: 0,
        mapType: resetMap ? MapType.normal : state.mapType,
        // currentLocation: null,
        // locationEnable: false,
        citySuggestions: [],
        showSearchSuggestion: false,
        drawPolygonEnabled: false,
      ),
    );
    // clearDrawings();
    // setMarkersInsidePolygon(isFilter: false);
  }

  // addToWishlist(int index) {
  //   final wishlist = state.wishListedProperty;
  //   if (wishlist.contains(index)) {
  //     wishlist.remove(index);
  //   } else {
  //     wishlist.add(index);
  //   }
  //   emit(state.copyWith(wishListedProperty: wishlist));
  // }

  void changeLocation(GoogleMapController googleMapController, LatLng latLng) {
    googleMapController.animateCamera(CameraUpdate.newLatLng(latLng));
  }
}
