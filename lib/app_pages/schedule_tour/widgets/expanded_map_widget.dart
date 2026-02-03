import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rypm_app/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:rypm_app/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:rypm_app/models/property/similar_property_response.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class MarkerData {
  final String id;
  final LatLng position;
  final String title;

  MarkerData({required this.id, required this.position, required this.title});
}

List<MarkerData> markerDataList = [
  MarkerData(
    id: 'property2',
    position: LatLng(43.6550, -79.3800),
    title: "\$1,500",
  ),
  MarkerData(
    id: 'property3',
    position: LatLng(43.6510, -79.3870),
    title: "\$1,800",
  ),
  MarkerData(
    id: 'property4',
    position: LatLng(43.6500, -79.3860),
    title: "\$2,200",
  ),
  MarkerData(
    id: 'property5',
    position: LatLng(43.6490, -79.3850),
    title: "\$2,500",
  ),
  MarkerData(
    id: 'property6',
    position: LatLng(43.6480, -79.3840),
    title: "\$2,600",
  ),
];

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

class ExpandedMapWidget extends StatefulWidget {
  const ExpandedMapWidget({
    super.key,
    this.args,
    this.similarPropertiesResponse,
  });
  final ScheduledTourArguments? args;
  final SimilarPropertiesResponse? similarPropertiesResponse;

  @override
  State<ExpandedMapWidget> createState() => _ExpandedMapWidgetState();
}

class _ExpandedMapWidgetState extends State<ExpandedMapWidget> {
  late GoogleMapController _mapController;
  Set<Marker> markers = {};
  Set<Marker> markersBackup = {};

  bool showList = true;
  bool isMarkerSelected = false;

  String? selectedMarkerId;

  final Map<String, BitmapDescriptor> _markerIconCache = {};

  bool isFetchingSimilarProperties = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _addMarkers();
  }

  void updateMarkerDataList() {
    markerDataList =
        context
            .read<ScheduleTourCubit>()
            .state
            .similarPropertiesResponse
            ?.data
            ?.similarProperties
            ?.map((e) {
              return MarkerData(
                id: e.id.toString(),
                title: "\$${e.price ?? 0}",
                position: LatLng(
                  double.tryParse(e.latitude ?? '43.6480') ?? 43.6480,
                  double.tryParse(e.longitude ?? '-79.3850') ?? -79.3850,
                ),
              );
            })
            .toList() ??
        [];
  }

  // Preload marker icons for better performance
  Future<void> _preloadMarkerIcons() async {
    updateMarkerDataList();
    for (var markerData in markerDataList) {
      final cacheKey = '${markerData.id}_${selectedMarkerId == markerData.id}';
      if (!_markerIconCache.containsKey(cacheKey)) {
        _markerIconCache[cacheKey] = await _createMarkerIcon(markerData);
      }
    }
  }

  Future<BitmapDescriptor> _createMarkerIcon(MarkerData markerData) async {
    bool isSelected = selectedMarkerId == markerData.id;
    return await CustomMarker(
      title: markerData.title,
      color: isSelected ? AppColors.textWhiteColor : AppColors.primaryColor,
      imagePath: isSelected ? ImagePath.markerBlue : ImagePath.marker,
    ).toBitmapDescriptor(
      logicalSize: const Size(75, 48.5),
      imageSize: const Size(225, 150),
    );
    // }
  }

  Future<Set<Marker>> getMarkersFromData() async {
    Set<Marker> result = {};

    // Preload icons for better performance
    await _preloadMarkerIcons();

    for (var markerData in markerDataList) {
      final cacheKey = '${markerData.id}_${selectedMarkerId == markerData.id}';
      BitmapDescriptor icon;

      if (_markerIconCache.containsKey(cacheKey)) {
        icon = _markerIconCache[cacheKey]!;
      } else {
        icon = await _createMarkerIcon(markerData);
        _markerIconCache[cacheKey] = icon;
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
    Set<Marker> newMarkers = await getMarkersFromData();
    var icon = await Container(
      clipBehavior: Clip.hardEdge,
      height: 96.h,
      width: 96.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.textWhiteColor, width: 1.5.w),
        color: AppColors.primaryColor.withAlpha(51),
      ),
      child: Center(
        child: Container(
          clipBehavior: Clip.hardEdge,
          height: 50.h,
          width: 50.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image:
                  (widget.args?.propertyImage != null)
                      ? NetworkImage(widget.args!.propertyImage!)
                      : AssetImage(ImagePath.tourTempImage1) as ImageProvider,
              fit: BoxFit.cover,
            ),
            border: Border.all(color: AppColors.textWhiteColor, width: 1.5.w),
          ),
        ),
      ),
    ).toBitmapDescriptor(
      logicalSize: const Size(100, 100),
      imageSize: const Size(300, 300),
    );
    newMarkers.add(
      Marker(
        markerId: MarkerId('current_location'),
        position: LatLng(
          double.parse(
            widget.args?.latitude?.passNullIfEmpty ??
                widget
                    .similarPropertiesResponse
                    ?.data
                    ?.referenceProperty
                    ?.latitude
                    ?.passNullIfEmpty ??
                '43.6480',
          ),
          double.parse(
            widget.args?.longitude?.passNullIfEmpty ??
                widget
                    .similarPropertiesResponse
                    ?.data
                    ?.referenceProperty
                    ?.longitude
                    ?.passNullIfEmpty ??
                '-79.3850',
          ),
        ),
        icon: icon,
      ),
    );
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
                  widget.args?.latitude?.passNullIfEmpty ??
                      widget
                          .similarPropertiesResponse
                          ?.data
                          ?.referenceProperty
                          ?.latitude
                          ?.passNullIfEmpty ??
                      '43.6480',
                ),
                double.parse(
                  widget.args?.longitude?.passNullIfEmpty ??
                      widget
                          .similarPropertiesResponse
                          ?.data
                          ?.referenceProperty
                          ?.longitude
                          ?.passNullIfEmpty ??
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
              child: SvgIcon(
                assetPath: ImagePath.closeGreyIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
          ),
          Visibility(
            visible: showList && !isMarkerSelected,
            child: DraggableScrollableSheet(
              initialChildSize: 0.2,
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
                      5.verticalSpace,
                      Center(
                        child: Container(
                          height: 3.h,
                          width: 70.w,
                          decoration: BoxDecoration(
                            color: AppColors.textClayColor,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                      ),
                      16.verticalSpace,
                      ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: PropertyWidget(
                              borderColor: AppColors.lightText,
                              property:
                                  widget
                                      .similarPropertiesResponse
                                      ?.data
                                      ?.similarProperties?[index],
                            ),
                          );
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
                    child: PropertyWidget(
                      borderColor: AppColors.lightText,
                      property:
                          selectedMarkerId == null
                              ? null
                              : widget
                                  .similarPropertiesResponse
                                  ?.data
                                  ?.similarProperties
                                  ?.where((prop) => prop.id == selectedMarkerId)
                                  .first,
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

extension on String? {
  get passNullIfEmpty => (this == null || this!.isEmpty) ? null : this;
}
