import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_cluster_manager_2/google_maps_cluster_manager_2.dart'
    as cluster;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/app_pages/properties/widgets/info_store_details_widget.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_state.dart';
import 'package:revun/config/json_helper.dart';
import 'package:revun/models/property_details_model.dart';
import 'package:revun/models/similar_properties_model.dart';
import 'package:revun/models/tour_details_model.dart';
import 'package:revun/utils/image_path.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

import '../../../api/api_service/my_stays_service.dart';
import '../../../api/api_service/property_services.dart';
import '../../../api/api_service/tour_and_task_services.dart';
import '../../../common_widget/show_app_message.dart';
import '../../../models/google_place_detail_model.dart';
import '../../../models/google_review_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation.dart';
import '../../properties/widgets/location_permission_widget.dart';
import '../../properties/widgets/review_sheet_widget.dart';

class PlaceClusterItem with cluster.ClusterItem {
  final LatLng latLng;
  final void Function() onTap;
  final String id;

  PlaceClusterItem({
    required this.latLng,
    required this.id,
    required this.onTap,
  });

  @override
  LatLng get location => latLng;
}

class PropertyDetailCubit extends Cubit<PropertyDetailState> {
  PropertyDetailCubit() : super(PropertyDetailState.initial());
  cluster.ClusterManager? clusterManager;
  Set<Marker> _clusterMarkers = {};
  GoogleMapController? mapController;
  String baseMapStyle = '''
[
  {
    "featureType": "poi",
    "stylers": [{ "visibility": "off" }]
  }
]
''';

  onInfoSelected(
    int index,
    context,
    mapType, {
    required String mapPinPath,
    required GoogleMapController googleMapController,
  }) async {
    emit(state.copyWith(selectedIndex: index));
    // final style = buildCategoryStyle(localInfoList[index]['searchText']);
    // baseMapStyle = style;
    // log("style ==> ${style}");
    // googleMapController.setMapStyle(style);
    // if (state.selectedId.isNotEmpty) {
    //   toggleBottomSheet(false);
    //   print('state.selectedId before-- ${state.selectedId}');
    //   final reviews = await getPlaceReviews(state.selectedId ?? '');
    //   emit(state.copyWith(selectedId: ''));
    //   print('state.selectedId after-- ${state.selectedId}');
    //   String result = await showModalBottomSheet(
    //     context: context,
    //     isScrollControlled: true,
    //     backgroundColor: Colors.transparent,
    //     barrierColor: Colors.transparent,
    //     builder:
    //         (c) => ReviewSheetWidget(
    //           reviews: reviews.result!,
    //           title: state.places[state.selectedPlaceIndex].name,
    //           place: state.places[state.selectedPlaceIndex],
    //           isFromDetails: true,
    //           openOnClose: "sheet",
    //         ),
    //   );
    //   if (result == "sheet") {
    //     toggleBottomSheet(true);
    //   }
    // }

    fetchNearbyStores(
      mapType: mapType,
      mapPinPath: mapPinPath,
      googleMapController: googleMapController,
    );
  }

  toggleLiked() {
    final currentLiked = state.propertyDetailsModel?.data?.liked ?? false;
    emit(
      state.copyWith(
        propertyDetailsModel: state.propertyDetailsModel?.copyWith(
          data: state.propertyDetailsModel?.data?.copyWith(
            liked: !currentLiked,
          ),
        ),
      ),
    );
  }

  String buildCategoryStyle(String searchText) {
    final categories = searchText.split('|');
    final buffer = StringBuffer('[');

    // base hide all POIs
    buffer.write('{"featureType": "poi", "stylers": [{"visibility": "off"}]},');

    for (var cat in categories) {
      if (featureTypeMap.containsKey(cat)) {
        buffer.write(
          '{"featureType": "${featureTypeMap[cat]}", "stylers": [{"visibility": "on"}]},',
        );
      }
    }

    final json = buffer.toString();
    return '${json.substring(0, json.length - 1)}]';
  }

  Future<void> loadProperty(String propertyId) async {
    try {
      emit(state.copyWith(propertyDetailsModel: null));
      PropertyDetailsModel? property =
          await PropertyServices.getPropertyDetails(propertyId: propertyId);
      if (property != null) {
        emit(state.copyWith(propertyDetailsModel: property));
        if (property.data?.latitude != null &&
            property.data?.longitude != null) {
          emit(
            state.copyWith(
              propertyLocation: LatLng(
                JsonHelper.toDouble(property.data?.latitude) ?? 0.0,
                JsonHelper.toDouble(property.data?.longitude) ?? 0.0,
              ),
            ),
          );
        }
        await addPropertyMarker();
        await _loadScheduledTour(property.data?.tourScheduled);
      }
    } catch (e) {
      print("error on details ==> ${e.toString()}");
    }
  }

  /// When a tour is scheduled the property payload carries its id under
  /// `tour_scheduled`. Use that id to fetch full tour details (which include
  /// the assigned agent), so the "Meet The Agent" section can render real data.
  Future<void> _loadScheduledTour(dynamic tourScheduled) async {
    final String? tourId = _scheduledTourId(tourScheduled);
    if (tourId == null) {
      emit(state.copyWith(scheduledTour: null));
      return;
    }
    try {
      final TourDetailsData? tour =
          await TourAndTaskServices.fetchTourDetails(tourId);
      emit(state.copyWith(scheduledTour: tour));
    } catch (e) {
      print("error on scheduled tour ==> ${e.toString()}");
      emit(state.copyWith(scheduledTour: null));
    }
  }

  String? _scheduledTourId(dynamic tourScheduled) {
    if (tourScheduled is Map) {
      final id = tourScheduled["id"] ?? tourScheduled["tour_id"];
      if (id != null && id.toString().isNotEmpty) return id.toString();
    } else if (tourScheduled is String && tourScheduled.isNotEmpty) {
      return tourScheduled;
    }
    return null;
  }

  /// Check whether the logged-in user has already reserved [propertyId] (as
  /// primary tenant or occupant) and flip `alreadyReserved` so the Reserve
  /// button can be hidden. No-op for guests.
  Future<void> checkAlreadyReserved({
    required String propertyId,
    String? tenantId,
  }) async {
    // Guests can't have reservations — resolve immediately so their buttons show.
    if (token == null || propertyId.isEmpty) {
      emit(state.copyWith(alreadyReserved: false));
      return;
    }
    try {
      final ids = await MyStaysService.getReservedPropertyIds(
        tenantId: tenantId,
      );
      emit(state.copyWith(alreadyReserved: ids.contains(propertyId)));
    } catch (e) {
      print("error checking reserved ==> ${e.toString()}");
      // On failure, fall back to showing the buttons rather than hiding forever.
      emit(state.copyWith(alreadyReserved: false));
    }
  }

  Future<void> loadSimilarProperties(String propertyId) async {
    try {
      emit(state.copyWith(propertyDetailsModel: null));
      SimilarPropertiesModel? property =
          await PropertyServices.getSimilarProperties(propertyId: propertyId);
      emit(state.copyWith(similarPropertiesModel: property));
    } catch (e) {
      print("error on details ==> ${e.toString()}");
    }
  }

  Future<void> setSinglePropertyIcon() async {
    Set<Marker> markers = {};
    markers.add(
      Marker(
        markerId: MarkerId(state.propertyLocation.toString()),
        position: state.propertyLocation,
        icon: await Image.asset(
          ImagePath.tempHomeIcon,
          height: 50.h,
          width: 60.w,
        ).toBitmapDescriptor(
          logicalSize: const Size(50, 50),
          imageSize: const Size(150, 150),
        ),
      ),
    );

    print("markers length ${markers.length}");

    emit(state.copyWith(markers: markers));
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
      print('Error fetching reviews: $e');
      rethrow;
    }
  }

  toggleBottomSheet(bool status) {
    emit(state.copyWith(showNearBySheet: status));
  }

  getSelectedItems(
    String selectedId,
    List<GooglePlaceDetailsModel> places,
    int selectedPlaceIndex,
  ) {
    emit(
      state.copyWith(
        selectedId: selectedId,
        places: places,
        selectedPlaceIndex: selectedPlaceIndex,
      ),
    );
  }

  //
  // Future<Marker> _markerBuilder(
  //   cluster.Cluster<PlaceClusterItem> cluster,
  // ) async {
  //   final isCluster = cluster.isMultiple;
  //   final isSelected =
  //       !isCluster && cluster.items.first.id == state.selectedMarkerId;
  //
  //   Uint8List iconBytes;
  //   if (isCluster) {
  //     // Use different icon if it's a cluster
  //     // iconBytes = await getResizedMarkerIcon(ImagePath.propertyMapImage, 150);
  //     iconBytes = await getMarkerWithTextOverlay(
  //       assetPath: ImagePath.localInfoForNumberImage,
  //       text: cluster.count.toString(),
  //       targetWidth: 120,
  //       fontSize: 32,
  //     );
  //   } else {
  //     String iconPath =
  //         isSelected
  //             ? localInfoList[state.selectedIndex]['selectedImage']
  //             : localInfoList[state.selectedIndex]['mapPinIcon'];
  //     iconBytes = await getResizedMarkerIcon(iconPath, 200, 200);
  //   }
  //   return Marker(
  //     markerId: MarkerId(cluster.getId()),
  //     position: cluster.location,
  //     icon: BitmapDescriptor.fromBytes(iconBytes),
  //     onTap: () {
  //       if (!isCluster) {
  //         final item = cluster.items.first;
  //         emit(
  //           state.copyWith(
  //             selectedMarkerId:
  //                 state.selectedMarkerId == item.id ? null : item.id,
  //           ),
  //         );
  //         item.onTap();
  //         // showDialog(
  //         //   context: NavigationService.context,
  //         //   builder: (context) => PropertyDetailsWidget(),
  //         // );
  //       } else {
  //         mapController?.animateCamera(
  //           CameraUpdate.newLatLngZoom(
  //             LatLng(cluster.location.latitude, cluster.location.longitude),
  //             12,
  //           ),
  //         );
  //       }
  //     },
  //   );
  // }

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
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ShowAppMessage.showToast(
          "Location permission is denied",
          type: ToastType.error,
        );
        return; // Permission denied
      }
    }

    if (permission == LocationPermission.deniedForever) {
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
      return; // Permission permanently denied
    }
    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    googleMapController.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        14,
      ),
    );
    emit(
      state.copyWith(
        currentLocation: LatLng(position.latitude, position.longitude),
        locationEnable: true,
      ),
    );
  }

  Future<Uint8List> getMarkerImage({
    required String assetPath,
    double targetWidth = 90,
    double targetHeight = 90,
  }) async {
    // Load PNG image
    final ByteData imageData = await rootBundle.load(assetPath);
    final ui.Codec codec = await ui.instantiateImageCodec(
      imageData.buffer.asUint8List(),
      targetWidth: targetWidth.toInt(),
    );
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    final ui.Image image = frameInfo.image;

    // Create a canvas to draw the image
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    // Draw the image onto the canvas
    canvas.drawImage(image, Offset.zero, Paint());

    // Finalize the image
    final ui.Image finalImage = await recorder.endRecording().toImage(
      image.width,
      image.height,
    );

    final ByteData? byteData = await finalImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    return byteData!.buffer.asUint8List();
  }

  void _updateMarkers(Set<Marker> markers) {
    _clusterMarkers = markers;
    emit(state.copyWith(markers: markers));
  }

  //
  // void initClusterManager(Set<Marker> markers, GoogleMapController controller) {
  //   final items =
  //       markers
  //           .map(
  //             (e) => PlaceClusterItem(
  //               latLng: e.position,
  //               id: e.toString(),
  //               onTap: e.onTap ?? () {},
  //             ),
  //           )
  //           .toList();
  //
  //   clusterManager = cluster.ClusterManager<PlaceClusterItem>(
  //     items,
  //     _updateMarkers,
  //     markerBuilder: _markerBuilder,
  //     // initialZoom: 14.0,
  //     stopClusteringZoom: 12.0,
  //   );
  //
  //   clusterManager!.setMapId(controller.mapId);
  // }

  /// Seed a freshly-created cubit (the full-screen map route builds its own)
  /// with the property's actual location + details passed via navigation
  /// arguments, so the map centers on the real address and the marker uses the
  /// property thumbnail — instead of the default placeholder location.
  void seedFromArgs({LatLng? location, PropertyDetailsModel? model}) {
    emit(
      state.copyWith(
        propertyLocation: location ?? state.propertyLocation,
        propertyDetailsModel: model ?? state.propertyDetailsModel,
      ),
    );
  }

  Future<void> addPropertyMarker() async {
    Uint8List? markerBytes;

    final thumbUrl = state.propertyDetailsModel?.data?.thumbnailUrl?.toString();

    if (thumbUrl != null && thumbUrl.isNotEmpty) {
      try {
        final response = await Dio().get<List<int>>(
          thumbUrl,
          options: Options(responseType: ResponseType.bytes),
        );
        final bytes = Uint8List.fromList(response.data ?? const []);
        if (bytes.isNotEmpty) {
          const int size = 60;
          final codec = await ui.instantiateImageCodec(
            bytes,
            targetWidth: size,
            targetHeight: size,
          );
          final frame = await codec.getNextFrame();
          final image = frame.image;

          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          final rect = Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());
          final center = rect.center;
          final radius = size / 2;

          canvas.clipPath(Path()..addOval(rect));
          canvas.drawImageRect(
            image,
            Rect.fromLTWH(
              0,
              0,
              image.width.toDouble(),
              image.height.toDouble(),
            ),
            rect,
            Paint()..filterQuality = FilterQuality.high,
          );

          final picture = recorder.endRecording();
          final circular = await picture.toImage(size, size);
          final byteData = await circular.toByteData(
            format: ui.ImageByteFormat.png,
          );
          markerBytes = byteData?.buffer.asUint8List();
        }
      } catch (e) {
        markerBytes = null;
      }
    }

    markerBytes ??= await getMarkerImage(
      assetPath: ImagePath.tempHomeIcon,
      targetWidth: 60,
      targetHeight: 50,
    );

    final marker = Marker(
      markerId: const MarkerId('property_marker'),
      position: state.propertyLocation,
      icon: BitmapDescriptor.bytes(markerBytes),
    );
    emit(state.copyWith(markers: {marker}));
  }

  Future<LatLng?> getCenterLatLng({
    required String mapType,
    required String mapPinPath,
    required GoogleMapController googleMapController,
    bool showNearBySheet = true,
  }) async {
    final visibleRegion = await googleMapController.getVisibleRegion();
    final double centerLat =
        (visibleRegion.northeast.latitude + visibleRegion.southwest.latitude) /
        2;
    final double centerLng =
        (visibleRegion.northeast.longitude +
            visibleRegion.southwest.longitude) /
        2;
    fetchNearbyStores(
      mapType: mapType,
      mapPinPath: mapPinPath,
      googleMapController: googleMapController,
      latitude: centerLat,
      longitude: centerLng,
      showNearBySheet: showNearBySheet,
    );
    return null;
  }

  Future<void> fetchNearbyStores({
    required String mapType,
    required String mapPinPath,
    required GoogleMapController googleMapController,
    bool showNearBySheet = true,
    double? latitude,
    double? longitude,
    String? pagetoken,
  }) async {
    const int radius = 8000; // 8 kilometers
    final double lat = latitude ?? state.propertyLocation.latitude;
    final double lng = longitude ?? state.propertyLocation.longitude;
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
        String url =
            'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
            '?location=$lat,$lng'
            '&radius=$radius'
            '&type=$type'
            '&key=$googleApiKey';
        if (pagetoken != null) url = '$url&pagetoken=$pagetoken';
        final response = await dio.get(url);
        if (response.statusCode != 200) continue;
        for (final result in (response.data['results'] as List? ?? [])) {
          final String? placeId = result['place_id'];
          if (placeId != null && !seenPlaceIds.add(placeId)) continue;
          data.add(result);
        }
      }
      {
        log("data--$data");

        Set<Marker> markers = {};
        for (var result in data) {
          final latLng = LatLng(
            result['geometry']['location']['lat'],
            result['geometry']['location']['lng'],
          );
          final List types = result['types'] ?? [];
          // final String iconPath = getIconFromPlaceTypes(types);
          // print('iconPath---$iconPath');
          Uint8List iconBytes;
          // if (iconCache.containsKey(iconPath)) {
          //   iconBytes = iconCache[iconPath]!;
          // } else {
          iconBytes = await getMarkerImage(
            assetPath: mapPinPath,
            targetWidth: Platform.isIOS ? 90 : 80,
            targetHeight: Platform.isIOS ? 90 : 80,
          );
          // }
          markers.add(
            Marker(
              onTap: () async {
                showStepDialog(
                  NavigationService.context,
                  GooglePlaceDetailsModel.fromJson(result),
                  isCloseDial: false,
                );
              },
              markerId: MarkerId(latLng.toString()),
              position: latLng,
              icon: BitmapDescriptor.fromBytes(iconBytes),
            ),
          );
        }
        final Uint8List propertyLocationIcon = await getMarkerImage(
          assetPath: ImagePath.tempHomeIcon,
          targetHeight: Platform.isIOS ? 160 : 160,
          targetWidth: Platform.isIOS ? 160 : 160,
        );
        if (pagetoken != null) {
          markers.addAll(state.markers);
        }
        markers.add(
          Marker(
            onTap: () {
              // showStepTwoBottomSheet(GooglePlaceDetailsModel.fromJson(result), 'sheet');
            },
            markerId: MarkerId(state.propertyLocation.toString()),
            position: state.propertyLocation,
            icon: BitmapDescriptor.fromBytes(propertyLocationIcon),
          ),
        );
        if (pagetoken != null) {
          emit(
            state.copyWith(
              places: [
                ...state.places,
                ...data
                    .map((e) => GooglePlaceDetailsModel.fromJson(e))
                    .toList(),
              ],
              markers: markers,
              showNearBySheet: showNearBySheet,
            ),
          );
        } else {
          emit(
            state.copyWith(
              places:
                  data.map((e) => GooglePlaceDetailsModel.fromJson(e)).toList(),
              markers: markers,
              showNearBySheet: showNearBySheet,
            ),
          );
        }
        // if (pagetoken == null && data.isNotEmpty) {
        //   await Future.delayed(Duration(seconds: 2));
        //   fetchNearbyStores(
        //     mapType: mapType,
        //     mapPinPath: mapPinPath,
        //     googleMapController: googleMapController,
        //     pagetoken: nextPageToken,
        //     showNearBySheet: state.showNearBySheet,
        //     latitude: latitude,
        //     longitude: longitude
        //   );
        // }
      }
    } catch (e) {
      print('Error fetching nearby stores: $e');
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
            title: title ?? googlePlaceDetailsModel.name,
            place: googlePlaceDetailsModel,
            openOnClose: openOnClose,
          ),
    );
    print("result ===> ${result}");
    // if (result == "dialog") {
    // await showStepDialog(NavigationService.context, googlePlaceDetailsModel);
    // } else if (result == "sheet") {
    toggleBottomSheet(true);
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
      toggleBottomSheet(true);
    }
  }
}
