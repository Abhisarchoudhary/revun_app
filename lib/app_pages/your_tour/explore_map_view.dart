import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class MarkerData {
  final String id;
  final LatLng position;
  final String title;

  MarkerData({required this.id, required this.position, required this.title});
}

class CustomMarker extends StatelessWidget {
  const CustomMarker({
    super.key,
    this.title,
    this.color,
    this.titleWidget,
    required this.imagePath,
    this.width = 0,
    this.height = 0,
  }) : assert(
  titleWidget == null || title == null,
  'Either provide a title or a titleWidget, not both.',
  );
  final String? title;
  final Color? color;
  final Widget? titleWidget;
  final String imagePath;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width == 0 ? 75.w : width,
      height: height == 0 ? 48.5.h : height,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Image.asset(imagePath, height: 38.5.h),
          Positioned(
            top: 20.h,
            width: width == 0 ? 75.w : width,
            child:
            titleWidget ??
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold14(
                    color ?? AppColors.primaryText,
                  ),
                ),
          ),
          Positioned(
            top: 0,
            right: 12.w,
            child: Image.asset(ImagePath.newTag, height: 17.h),
          ),
        ],
      ),
    );
  }
}

class ExploreMapView extends StatefulWidget {
  const ExploreMapView({super.key});

  @override
  State<ExploreMapView> createState() => _ExploreMapViewState();
}

class _ExploreMapViewState extends State<ExploreMapView> {
  late GoogleMapController _mapController;
  Set<Marker> markers = {};
  Set<Marker> markersBackup = {};

  bool showList = true;
  bool isMarkerSelected = false;

  String? selectedMarkerId;

  final Map<String, BitmapDescriptor> _markerIconCache = {};
  final Map<String, BitmapDescriptor> _markerSelectedIconCache = {};
  bool _markersLoaded = false;

  bool isFetchingSimilarProperties = false;

  List<MarkerData> markerDataList = [];

  @override
  void initState() {
    super.initState();
    markerDataList =
        context.read<MapCubit>().state.propertiesModel?.data?.map((e) {
          return MarkerData(
            id: e.id.toString(),
            title: "\$${e.price ?? 0}",
            position: LatLng(
              double.tryParse(e.latitude ?? '43.6480') ?? 43.6480,
              double.tryParse(e.longitude ?? '-79.3850') ?? -79.3850,
            ),
          );
        }).toList() ??
            [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _addMarkers();
  }

  void updateMarkerDataList() {
    markerDataList =
        context.read<MapCubit>().state.propertiesModel?.data?.map((e) {
          return MarkerData(
            id: e.id.toString(),
            title: "\$${e.price ?? 0}",
            position: LatLng(
              double.tryParse(e.latitude ?? '43.6480') ?? 43.6480,
              double.tryParse(e.longitude ?? '-79.3850') ?? -79.3850,
            ),
          );
        }).toList() ??
            [];
  }

  // Preload marker icons for better performance
  Future<void> _preloadMarkerIcons() async {
    updateMarkerDataList();
    // Preload only the unselected (normal) icons in parallel to avoid
    // regenerating all icons when selection changes.
    List<Future<void>> futures = [];
    for (var markerData in markerDataList) {
      final idKey = markerData.id;
      if (!_markerIconCache.containsKey(idKey)) {
        futures.add(
          _createMarkerIcon(markerData, false).then((icon) {
            _markerIconCache[idKey] = icon;
          }),
        );
      }
    }
    if (futures.isNotEmpty) await Future.wait(futures);
  }

  // Create a marker icon for a given marker. `isSelected` controls the
  // appearance. This returns the BitmapDescriptor but does NOT mutate the
  // caches; callers should store results into the appropriate cache.
  Future<BitmapDescriptor> _createMarkerIcon(
      MarkerData markerData,
      bool isSelected,
      ) async {
    return await CustomMarker(
      title: markerData.title,
      color: isSelected ? AppColors.textWhiteColor : AppColors.primaryColor,
      imagePath: isSelected ? ImagePath.markerBlue : ImagePath.marker,
    ).toBitmapDescriptor(
      logicalSize: const Size(75, 48.5),
      imageSize: const Size(225, 150),
    );
  }

  Future<Set<Marker>> getMarkersFromData() async {
    Set<Marker> result = {};

    // Preload icons for better performance
    await _preloadMarkerIcons();

    for (var markerData in markerDataList) {
      final idKey = markerData.id;
      final isSelected = selectedMarkerId == markerData.id;
      BitmapDescriptor icon;

      if (isSelected) {
        if (_markerSelectedIconCache.containsKey(idKey)) {
          icon = _markerSelectedIconCache[idKey]!;
        } else {
          icon = await _createMarkerIcon(markerData, true);
          _markerSelectedIconCache[idKey] = icon;
        }
      } else {
        if (_markerIconCache.containsKey(idKey)) {
          icon = _markerIconCache[idKey]!;
        } else {
          icon = await _createMarkerIcon(markerData, false);
          _markerIconCache[idKey] = icon;
        }
      }

      result.add(
        Marker(
          onTap: () {
            onMarkerClicked(id: markerData.id);
          },
          markerId: MarkerId(markerData.id),
          position: markerData.position,
          icon: icon,
        ),
      );
    }
    return result;
  }

  void _addMarkers() async {
    // Avoid repeatedly regenerating markers if dependencies fire multiple times
    // (didChangeDependencies can be called multiple times). Only load once
    // unless markerDataList changes externally.
    if (_markersLoaded) return;
    _markersLoaded = true;

    Set<Marker> newMarkers = await getMarkersFromData();
    setState(() {
      markers = newMarkers;
      markersBackup = Set<Marker>.from(markers);
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    _markerIconCache.clear(); // Clear the icon cache
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                double.parse(
                  context
                      .read<YourTourCubit>()
                      .state
                      .currentLocation
                      ?.latitude
                      .toString() ??
                      '43.6480',
                ),
                double.parse(
                  context
                      .read<YourTourCubit>()
                      .state
                      .currentLocation
                      ?.longitude
                      .toString() ??
                      '-79.3850',
                ),
              ),
              zoom: 15, // Increased zoom for better visibility
            ),
            onMapCreated: (controller) async {
              debugPrint("GoogleMap.onMapCreated called");

              setState(() {
                _mapController = controller;
              });
            },
            markers: markers,
            compassEnabled: true,
            myLocationEnabled: true,
            zoomControlsEnabled: true,
            mapToolbarEnabled: false,
            myLocationButtonEnabled: false,
          ),
          Positioned(
            top: 16.h + kToolbarHeight,
            right: 16.w,
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: SizedBox(height: 40.h, width: 40.w).blurred(
                blur: 4,
                blurColor: AppColors.primaryColor,
                colorOpacity: 0.5,
                borderRadius: BorderRadius.circular(50),
                overlay: Center(
                  child: SvgIcon(
                    assetPath: ImagePath.closeIcon,
                    height: 12.h,
                    width: 12.w,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 27.h + kToolbarHeight,
            child: Text(
              AppLocalizations.of(context).exploreMapExploreMoreUnits,
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
            ),
          ),
          Visibility(
            visible: showList && !isMarkerSelected,
            child: DraggableScrollableSheet(
              initialChildSize: 200 / 852,
              minChildSize: 0.2,
              maxChildSize: 0.6,
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.textWhiteColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16.r),
                    ),
                  ),
                  child: ListView(
                    padding:
                    EdgeInsets.zero +
                        EdgeInsets.symmetric(horizontal: 16.w),
                    controller: scrollController,
                    children: [
                      10.verticalSpace,
                      Center(
                        child: Container(
                          height: 4.h,
                          width: 70.w,
                          decoration: BoxDecoration(
                            color: AppColors.textClayColor,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                      ),
                      24.verticalSpace,
                      ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          var property =
                          context
                              .read<MapCubit>()
                              .state
                              .propertiesModel
                              ?.data?[index];
                          return _Tile(property: property);
                        },
                        separatorBuilder: (context, index) => 16.verticalSpace,
                        itemCount: 10,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Visibility(
            visible: isMarkerSelected && !showList,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  16.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () async {
                          // Store previously selected marker ID before resetting state
                          String? previousSelectedId = selectedMarkerId;

                          // Reset state
                          setState(() {
                            isMarkerSelected = false;
                            showList = true;
                            selectedMarkerId = null;
                          });

                          // Only update the previously selected marker
                          if (previousSelectedId != null) {
                            await _updateSingleMarker(previousSelectedId);

                            // Backup the current state
                            setState(() {
                              markersBackup = Set<Marker>.from(markers);
                            });
                          }
                        },
                        child: SvgIcon(
                          assetPath: ImagePath.closeGreyIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                      ),
                      16.horizontalSpace,
                    ],
                  ),
                  8.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Builder(
                      builder: (context) {
                        var property = context
                            .read<MapCubit>()
                            .state
                            .propertiesModel
                            ?.data
                            ?.firstWhere(
                              (prop) => prop.id.toString() == selectedMarkerId,
                          orElse: () => PropertiesListData(),
                        );
                        return _Tile(property: property);
                      },
                    ),
                  ),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to update a single marker
  Future<void> _updateSingleMarker(String id) async {
    // Find the marker data matching the given id
    MarkerData? markerData = markerDataList.firstWhere(
          (marker) => marker.id == id,
      orElse: () => throw Exception('Marker data not found for id: $id'),
    );

    bool isSelected = selectedMarkerId == id;
    BitmapDescriptor icon;
    icon = await CustomMarker(
      title: markerData.title,
      color: isSelected ? AppColors.textWhiteColor : AppColors.primaryColor,
      imagePath: isSelected ? ImagePath.markerBlue : ImagePath.marker,
    ).toBitmapDescriptor(
      logicalSize: const Size(75, 48.5),
      imageSize: const Size(225, 150),
    );
    final newMarker = Marker(
      onTap: () {
        onMarkerClicked(id: markerData.id);
      },
      markerId: MarkerId(markerData.id),
      position: markerData.position,
      icon: icon,
    );

    // Update the marker in the set
    setState(() {
      markers.removeWhere((marker) => marker.markerId.value == id);
      markers.add(newMarker);
    });
  }

  void onMarkerClicked({required String id}) async {
    debugPrint("Marker clicked: $id");

    // If we previously had a selected marker, we need to update that one and the newly selected one
    String? previousSelectedId = selectedMarkerId;

    // Update UI state
    setState(() {
      showList = false;
      isMarkerSelected = true;
      selectedMarkerId = id;
    });

    // Instead of rebuilding all markers, only update the ones that changed
    if (previousSelectedId != null && previousSelectedId != id) {
      // Update previously selected marker
      await _updateSingleMarker(previousSelectedId);
    }

    // Update newly selected marker
    await _updateSingleMarker(id);

    // Backup the current state
    setState(() {
      markersBackup = Set<Marker>.from(markers);
    });
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.property});

  final PropertiesListData? property;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128.h,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.backButtonBorderColor,
          width: 1.5.w,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child:
              property?.thumbnailUrl == null
                  ? Image.asset(
                getShuffledImages().first,
                height: 112.h,
                width: 138.w,
                fit: BoxFit.cover,
              )
                  : Image.network(
                property!.thumbnailUrl!,
                height: 128.h,
                width: 128.w,
                fit: BoxFit.cover,
              ),
            ),
          ),
          7.horizontalSpace,
          Expanded(
            child: Column(
              children: [
                16.verticalSpace,
                Row(
                  children: [
                    Text(
                      '\$${property?.price?.addCommas ?? "0"}',
                      style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
                    ),
                    Spacer(),
                    SvgIcon(
                      assetPath: ImagePath.newBedIcon,
                      color: AppColors.primaryColor,
                      height: 24.h,
                      width: 24.w,
                    ),
                    3.horizontalSpace,
                    Text(
                      property?.bedrooms ?? "2",
                      style: AppTextStyleSU.regular14(AppColors.primaryColor),
                    ),
                    5.horizontalSpace,
                    SvgIcon(
                      assetPath: ImagePath.newBathIcon,
                      color: AppColors.primaryColor,
                      height: 24.h,
                      width: 24.w,
                    ),
                    3.horizontalSpace,
                    Text(
                      property?.bathrooms ?? "2",
                      style: AppTextStyleSU.regular14(AppColors.primaryColor),
                    ),
                    16.horizontalSpace,
                  ],
                ),
                16.verticalSpace,
                Row(
                  children: [
                    SvgIcon(
                      assetPath: ImagePath.mapOutlinePinIcon,
                      height: 16.h,
                      width: 16.w,
                      color: AppColors.primaryColor,
                    ),
                    4.horizontalSpace,
                    Expanded(
                      child: Text(
                        property?.address ??
                            AppLocalizations.of(context).exploreMapPropertyLocation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyleSU.regular16(AppColors.primaryColor),
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                InkWell(
                  onTap: () {
                    NavigationService.navigateTo(
                      AppRoutes.propertyDetailsView,
                      arguments: {"id": property?.id},
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppLocalizations.of(context).exploreMapViewDetails,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                        ),
                      ),
                      4.horizontalSpace,
                      SizedBox(
                        height: 24.h,
                        width: 24.w,
                        child: Center(
                          child: SvgIcon(
                            assetPath: ImagePath.rightArrow,
                            color: AppColors.primaryColor,
                            height: 10.h,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension on num? {
  String? get addCommas {
    if (this == null) return null;
    return NumberFormat('#,##0', 'en_US').format(this!);
  }
}

extension on String? {
  get passNullIfEmpty => (this == null || this!.isEmpty) ? null : this;
}