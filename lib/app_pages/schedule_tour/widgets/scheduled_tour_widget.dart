part of '../schedule_tour_view.dart';

class ScheduledTourArguments {
  final String? propertyId;
  final String? tourStatus;
  final String? tourId;
  final DateTime? selectedDateTimeSlot;
  final String? propertyImage;
  final String? propertyAddress;
  final String? latitude;
  final String? longitude;

  ScheduledTourArguments({
    this.propertyId,
    this.tourStatus,
    this.tourId,
    this.selectedDateTimeSlot,
    this.propertyImage,
    this.propertyAddress,
    this.latitude,
    this.longitude,
  });

  @override
  String toString() {
    return 'ScheduledTourArguments(propertyId: $propertyId, tourStatus: $tourStatus, tourId: $tourId, selectedDateTimeSlot: $selectedDateTimeSlot, propertyImage: $propertyImage, propertyAddress: $propertyAddress, latitude: $latitude, longitude: $longitude)';
  }
}

class ScheduledTourWidget extends StatefulWidget {
  final ScheduledTourArguments? args;
  ScheduledTourWidget({super.key, this.args}) {
    debugPrint("ScheduledTourWidget args: $args");
  }

  @override
  State<ScheduledTourWidget> createState() => _ScheduledTourWidgetState();
}

class _ScheduledTourWidgetState extends State<ScheduledTourWidget> {
  GoogleMapController? _mapController;
  Set<Marker> markers = {};
  Set<Marker> markersBackup = {};

  bool showList = true;
  bool isMarkerSelected = false;
  bool isShowMoreTourPop = true;

  String? selectedMarkerId;

  final Map<String, BitmapDescriptor> _markerIconCache = {};

  bool isFetchingSimilarProperties = false;
  late ScheduleTourState state;

  late bool isLiked;

  @override
  void initState() {
    super.initState();
    fetchSimilarProperties();
    isLiked = false;
    Future.delayed(const Duration(seconds: 5), () {
      setState(() {
        isShowMoreTourPop = false;
      });
    });
  }

  void openDialog() {
    WidgetsBinding.instance.addPostFrameCallback(
          (_) =>
          showDialog(
            context: context, builder: (context) {
            return justListedWidget();
          },
          ),
    );
  }

  Future<void> fetchSimilarProperties() async {
    isFetchingSimilarProperties = true;
    setState(() {});
    await context.read<ScheduleTourCubit>().fetchSimilarProperties(widget.args?.propertyId);
    isFetchingSimilarProperties = false;
    setState(() {});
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
                title: formatPrice((e.price ?? 0).toString()),//"\$${e.price ?? 0}",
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
    state = context.read<ScheduleTourCubit>().state;
    Set<Marker> newMarkers = await getMarkersFromData();
    var icon = await Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.blackColor, width: 3.w),
        shape: BoxShape.circle,
      ),
      child: (widget.args?.propertyImage != null)
          ? Image.network(widget.args!.propertyImage!)
          : Image.asset(ImagePath.tempHomeIcon),
    )/*Container(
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
                      : AssetImage(ImagePath.tempHomeIcon) as ImageProvider,
              fit: BoxFit.cover,
            ),
            border: Border.all(color: AppColors.textWhiteColor, width: 1.5.w),
          ),
        ),
      ),
    )*/.toBitmapDescriptor(
      logicalSize: const Size(80, 80),
      imageSize: const Size(200, 200),
    );
    newMarkers.add(
      Marker(
        markerId: MarkerId('current_location'),
        position: LatLng(
          double.parse(
            widget.args?.latitude?.passNullIfEmpty ??
                state
                    .similarPropertiesResponse
                    ?.data
                    ?.referenceProperty
                    ?.latitude
                    ?.passNullIfEmpty ??
                '43.6480',
          ),
          double.parse(
            widget.args?.longitude?.passNullIfEmpty ??
                state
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
    if(mounted) {
      // openDialog();
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _markerIconCache.clear(); // Clear the icon cache
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textWhiteColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Builder(
              builder: (context) {
                if (isFetchingSimilarProperties) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryText,
                    ),
                  );
                }
                return Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: GoogleMap(
                        onTap: (argument) async {
                          if(isMarkerSelected) {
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
                          }
                        },
                        mapType: MapType.normal,
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            double.parse(widget.args?.latitude?.passNullIfEmpty ?? state.similarPropertiesResponse?.data?.referenceProperty?.latitude?.passNullIfEmpty ?? '43.6480'),
                            double.parse(widget.args?.longitude?.passNullIfEmpty ?? state.similarPropertiesResponse?.data?.referenceProperty?.longitude?.passNullIfEmpty ?? '-79.3850'),
                          ),
                          zoom:
                              15, // Increased zoom for better visibility
                        ),
                        onMapCreated: (controller) async {
                          setState(() {
                            _mapController = controller;
                          });
                        },
                        markers: markers,
                        compassEnabled: true,
                        myLocationEnabled: true,
                        zoomControlsEnabled: true,
                        mapToolbarEnabled: false,
                        myLocationButtonEnabled: true,
                      ),
                    ),
                    Positioned(
                      top: 60.h,
                      right: 16.w,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () async {
                            // Navigator.pop(context);
                            // Navigator.push(context, MaterialPageRoute(builder: (context) => TourDetailsView(
                            //   longitude: double.parse(widget.args?.longitude?.passNullIfEmpty ?? state.similarPropertiesResponse?.data?.referenceProperty?.longitude?.passNullIfEmpty ?? '-79.3850'),
                            //   latitude: double.parse(widget.args?.latitude?.passNullIfEmpty ?? state.similarPropertiesResponse?.data?.referenceProperty?.latitude?.passNullIfEmpty ?? '43.6480'),
                            //   imagePath: widget.args?.propertyImage,),));
                            await NavigationService.navigateTo(AppRoutes.tourDetailsView,arguments: {
                              // "longitude": double.parse(widget.args?.longitude?.passNullIfEmpty ?? state.similarPropertiesResponse?.data?.referenceProperty?.longitude?.passNullIfEmpty ?? '-79.3850'),
                              //     "latitude":double.parse(widget.args?.latitude?.passNullIfEmpty ?? state.similarPropertiesResponse?.data?.referenceProperty?.latitude?.passNullIfEmpty ?? '43.6480'),
                                  "imagePath":widget.args?.propertyImage,
                                  "propertyId":widget.args?.propertyId,
                                  "tourStatus":widget.args?.tourStatus,
                                  "id": widget.args?.tourId ?? '',
                                  "isCancelButtonActive": true,
                            },);
                            Navigator.pop(context);
                          },
                          child: SvgIcon(
                            assetPath: ImagePath.closeSVGIcon,
                            height: 40.h,
                            width: 40.w,
                          ),
                        ),
                      ),
                    ),
                    if(isShowMoreTourPop)
                    Positioned(
                      top: 134.h,
                      right: 19.w,
                      left: 19.w,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            padding: EdgeInsets.all(18.h),
                            decoration: ShapeDecoration(
                              color: AppColors.primaryColor.withOpacity(.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            alignment: Alignment.centerRight,
                            child: Column(
                              children: [
                                Text("Schedule More Tours",style: AppTextStyleSU.semiBold20(AppColors.textWhiteColor,textHeight: 24/20),),
                                24.verticalSpace,
                                RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    text: "Don’t miss out - these similar listings ",
                                    style: AppTextStyleSU.semiBold17(AppColors.textWhiteColor,textHeight: 24/20),
                                    children: [
                                      TextSpan(
                                        text: "could be your perfect fit. Check them out before they’re gone!",
                                        style: AppTextStyleSU.regular18(AppColors.textWhiteColor,textHeight: 24/20),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Positioned(
                    //   top: 16.h,
                    //   right: 16.w,
                    //   child: InkWell(
                    //     onTap: () {
                    //       Navigator.push(
                    //         context,
                    //         MaterialPageRoute(
                    //           builder: (context) {
                    //             return ExpandedMapWidget(
                    //               args: widget.args,
                    //               similarPropertiesResponse:
                    //                   state.similarPropertiesResponse,
                    //             );
                    //           },
                    //         ),
                    //       );
                    //     },
                    //     child: SvgIcon(
                    //       assetPath: ImagePath.expansionIcon,
                    //       height: 30.h,
                    //       width: 30.w,
                    //     ),
                    //   ),
                    // ),
                    Visibility(
                      visible: showList && !isMarkerSelected,
                      child: DraggableScrollableSheet(
                        initialChildSize: 0.25,
                        minChildSize: 0.25,
                        maxChildSize: .87,
                        builder: (context, scrollController) {
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(.5),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(16.r),
                              ),
                            ),
                            child: Column(
                              // controller: scrollController,
                              // padding: EdgeInsets.zero,
                              children: [
                                // 10.verticalSpace,
                                SingleChildScrollView(
                                  controller: scrollController,
                                  padding: EdgeInsets.only(top: 10.h,bottom: 24.h),
                                  physics: const ClampingScrollPhysics(),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Center(
                                        child: Container(
                                          height: 3.h,
                                          width: 70.w,
                                          decoration: BoxDecoration(
                                            color: AppColors.textClayColor,
                                            borderRadius:
                                            BorderRadius.circular(8.r),
                                          ),
                                        ),
                                      ),
                                      24.verticalSpace,
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                        child: Text("Similar Properties",style: AppTextStyleSU.semiBold20(AppColors.textWhiteColor),),
                                      )
                                    ],
                                  ),
                                ),
                                // 16.verticalSpace,
                                Expanded(
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    // physics: NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    controller: scrollController,
                                    itemBuilder: (context, index) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                        child: PropertyWidget(
                                          property:
                                              state
                                                  .similarPropertiesResponse
                                                  ?.data
                                                  ?.similarProperties?[index],
                                        ),
                                      );
                                    },
                                    separatorBuilder:
                                        (context, index) =>
                                            8.verticalSpace,
                                    itemCount:
                                        state
                                            .similarPropertiesResponse
                                            ?.data
                                            ?.similarProperties
                                            ?.length ??
                                        0,
                                  ),
                                ),
                                24.verticalSpace,
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Visibility(
                      visible: isMarkerSelected && !showList,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 16),
                        child: Stack(
                          children: [
                            PropertyWidget(
                              imageHeight: 282,
                              borderColor: AppColors.lightText,
                              property:
                                  selectedMarkerId == null
                                      ? null
                                      : state
                                          .similarPropertiesResponse
                                          ?.data
                                          ?.similarProperties
                                          ?.firstWhere(
                                            (prop) =>
                                                prop.id ==
                                                selectedMarkerId,
                                          ),
                            ),
                            Positioned(
                              right: 68,
                              top: 16,
                              child: GestureDetector(
                                onTap: () async {
                                  if (token == null) {
                                    WishlistAuthenticationBottomSheet.show(context);
                                    return;
                                  }
                                  if (!isLiked) {
                                    isLiked = true;
                                    await context.read<WishListCubit>().addToLikedApiCall(state.similarPropertiesResponse?.data?.similarProperties?.firstWhere((prop) => prop.id == selectedMarkerId,).id ?? '');
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      barrierColor: Colors.transparent,
                                      builder:
                                          (c) =>
                                          WishlistBottomSheet(propertyId: state.similarPropertiesResponse?.data?.similarProperties?.firstWhere((prop) => prop.id == selectedMarkerId,).id ?? ''),
                                    );
                                    // isPropertyLiked = true;
                                  } else {
                                    isLiked = false;
                                    await context.read<WishListCubit>().removeLikedApiCall([state.similarPropertiesResponse?.data?.similarProperties?.firstWhere((prop) => prop.id == selectedMarkerId,).id ?? '']);
                                    print("Hellooooooo");
                                    // isPropertyLiked = false;
                                  }

                                  // context.read<MapCubit>().addToWishlist(index);
                                  setState(() {});
                                },
                                child: overlayIcon(
                                  iconPath:
                                  isLiked
                                      ? ImagePath.propertyFilledHeartIcon
                                      : ImagePath.propertyHeartIcon,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 16,
                              top: 16,
                              child: GestureDetector(
                                onTap: () async {
                                  // Store previously selected marker ID before resetting state
                                  String? previousSelectedId =
                                      selectedMarkerId;

                                  // Reset state
                                  setState(() {
                                    isMarkerSelected = false;
                                    showList = true;
                                    selectedMarkerId = null;
                                  });

                                  // Only update the previously selected marker
                                  if (previousSelectedId != null) {
                                    await _updateSingleMarker(
                                    previousSelectedId,
                                    );

                                    // Backup the current state
                                    setState(() {
                                      markersBackup =
                                      Set<Marker>.from(markers);
                                    });
                                  }
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(100),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                                    child: Container(
                                      height: 40,
                                      width: 40,
                                      padding: EdgeInsets.all(13),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor.withAlpha(76),
                                        borderRadius: BorderRadius.circular(100),
                                      ),
                                      child: SvgPicture.asset(ImagePath.closeIcon),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget overlayIcon({required String iconPath}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          height: 40,
          width: 40,
          padding: EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withAlpha(76),
            borderRadius: BorderRadius.circular(100),
          ),
          child: SvgPicture.asset(iconPath),
        ),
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
    // }

    // Create the new marker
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

  Widget justListedWidget() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r)
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              16.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(),
                  Center(
                    child: Text(
                      "Just Listed!",
                      style: AppTextStyleSU.semiBold24(
                        AppColors.primaryText,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => NavigationService.goBack,
                    child: Container(
                      padding: EdgeInsets.all(8.h),
                      decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(.3),
                          shape: BoxShape.circle
                      ),
                      child: SvgIcon(
                        assetPath: ImagePath.closeIcon,
                        height: 8.h,
                        width: 8.w,
                      ),
                    ),
                  ),
                ],
              ),
              16.verticalSpace,
              Text("5 similar listings just hit the market in the same neighborhood you booked a tour.",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 1.25),textAlign: TextAlign.center,),
              16.verticalSpace,
              SizedBox(
                height: 286.h,
                width: 336.w,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: GoogleMap(
                        mapType: MapType.normal,
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            double.parse(
                              "43.6532", // Default to Toronto
                            ),
                            double.parse(
                              "-79.3832", // Default to Toronto
                            ),
                          ),
                          zoom:
                          15, // Increased zoom for better visibility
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
                        myLocationButtonEnabled: true,
                      ),
                    ),
                    Positioned(
                      top: 16.h,
                      right: 16.w,
                      child: GestureDetector(
                        onTap: () {
                          NavigationService.goBack;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return ExpandedMapWidget(
                                  args: widget.args,
                                  similarPropertiesResponse:
                                  state.similarPropertiesResponse,
                                );
                              },
                            ),
                          );
                        },
                        child: SvgIcon(
                          assetPath: ImagePath.expansionIcon,
                          height: 30.h,
                          width: 30.w,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              16.verticalSpace,
              Center(child: Text(" Don’t miss your chance to see them.",style: AppTextStyleSU.semiBold16(AppColors.primaryText,textHeight: 1.25),)),
              16.verticalSpace,
            ],
          ),
        ),
      ],
    );

  }
}

extension on String? {
  get passNullIfEmpty => (this == null || this!.isEmpty) ? null : this;
}

class PropertyWidget extends StatelessWidget {
  final Color? borderColor;
  final PropertiesListData? property;
  final double imageHeight;

  const PropertyWidget({super.key, this.borderColor, this.property, this.imageHeight = 220});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => NavigationService.navigateTo(AppRoutes.propertyDetailsView,arguments: {'id': property!.id!}),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: imageHeight.h,
          width: double.infinity,
          // color: Colors.white70,
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image(
                  image:
                  property?.thumbnailUrl != null
                      ? NetworkImage(property!.thumbnailUrl!)
                      : AssetImage(ImagePath.tourTempImage1)
                  as ImageProvider,
                  height: imageHeight.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                bottom: 0,
                child: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                    child: Container(
                      height: 72.h,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      width: MediaQuery.of(context).size.width * .92,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(.3),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 4.0),
                                        child: Text(
                                          "\$${NumberFormat('#,###').format(property?.price ?? 0)}",
                                          style: AppTextStyleSU.semiBold18(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          ImagePath.propertyBadIcon,
                                          height: 32,
                                          width: 32,
                                        ),
                                        4.horizontalSpace,
                                        Text(
                                          removeTrailingZeros(property?.bedrooms ?? 0),
                                          // "2",
                                          style: AppTextStyleSU.regular14(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                        16.horizontalSpace,
                                        SvgPicture.asset(
                                          ImagePath.propertyBathIcon,
                                          height: 32,
                                          width: 32,
                                          color: AppColors.textWhiteColor,
                                        ),
                                        4.horizontalSpace,
                                        Text(
                                          removeTrailingZeros(property?.bathrooms ?? 0),
                                          // "2",
                                          style: AppTextStyleSU.regular14(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                // 5.verticalSpace,
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SvgPicture.asset(
                                      ImagePath.mapOutlinePinIcon,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                      height: 16.h,
                                      width: 16.w,
                                    ),
                                    4.horizontalSpace,
                                    Expanded(
                                      child: Text(
                                        property?.address ?? "1241-123 Main Street Niagara falls, ON.",
                                        // "Portland St. Mississauga, ON",
                                        style: AppTextStyleSU.regular16(
                                          AppColors.textWhiteColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      )
      /*Container(
        padding: EdgeInsets.all(8.h),
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: borderColor ?? AppColors.fieldBorderColor,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image(
                    image:
                        property?.thumbnailUrl != null
                            ? NetworkImage(property!.thumbnailUrl!)
                            : AssetImage(ImagePath.tourTempImage1)
                                as ImageProvider,
                    height: 112.h,
                    width: 129.w,
                    fit: BoxFit.cover,
                  ),
                ),
                // Positioned(
                //   bottom: 8.h,
                //   child: ClipRRect(
                //     borderRadius: BorderRadius.circular(8.r),
                //     child: BackdropFilter(
                //       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                //       child: Container(
                //         height: 18.h,
                //         padding: EdgeInsets.symmetric(horizontal: 6.w),
                //         decoration: BoxDecoration(
                //           color: Colors.white.withAlpha((0.3 * 255).toInt()),
                //           borderRadius: BorderRadius.circular(8.r),
                //         ),
                //         child: Center(
                //           child: Text(
                //             "${property?.similarityScore ?? 0}% Match",
                //             style: AppTextStyleSU.semiBold10(
                //               AppColors.textWhiteColor,
                //             ),
                //           ),
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
            8.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      8.verticalSpace,
                      Row(
                        children: [
                          Text(
                            "\$${NumberFormat("#,###").format(property?.price ?? 0)}",
                            style: AppTextStyleSU.semiBold20(
                              AppColors.primaryText,
                            )
                          ),
                          Spacer(),
                          Row(
                            children: [
                              SvgPicture.asset(
                                ImagePath.propertyBadIcon,
                                width: 24.w,
                                height: 24.h,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.primaryColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                              3.horizontalSpace,
                              Text(
                                "${property?.bedrooms ?? 0}",
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          12.horizontalSpace,
                          Row(
                            children: [
                              SvgPicture.asset(
                                ImagePath.propertyBathIcon,
                                width: 24.w,
                                height: 24.h,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.primaryColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                              4.horizontalSpace,
                              Text(
                                "${property?.bathrooms ?? 0}",
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Row(
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.mapOutlinePinIcon,
                            color: AppColors.primaryText,
                            height: 16.h,
                            width: 16.w,
                          ),
                          3.horizontalSpace,
                          Expanded(
                            child: Text(
                              property?.address ??
                                  "1241-123 Main Street Niagara falls, ON.",
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      // 12.verticalSpace,
                      // Row(
                      //   children: [
                      //     SvgIcon(
                      //       assetPath: ImagePath.byCar,
                      //       color: AppColors.lightText,
                      //       height: 14.h,
                      //     ),
                      //     4.horizontalSpace,
                      //     Text(
                      //       "5 min",
                      //       style: AppTextStyleSU.regular14(AppColors.lightText),
                      //     ),
                      //     12.horizontalSpace,
                      //     SvgIcon(
                      //       assetPath: ImagePath.byWalk,
                      //       color: AppColors.lightText,
                      //       height: 14.h,
                      //     ),
                      //     4.horizontalSpace,
                      //     Text(
                      //       "15 min",
                      //       style: AppTextStyleSU.regular14(AppColors.lightText),
                      //     ),
                      //     12.horizontalSpace,
                      //     SvgIcon(
                      //       assetPath: ImagePath.byTransit,
                      //       color: AppColors.lightText,
                      //       height: 14.h,
                      //     ),
                      //     4.horizontalSpace,
                      //     Text(
                      //       "10 min",
                      //       style: AppTextStyleSU.regular14(AppColors.lightText),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                  AppCommonTextButton(
                      text: "", onPressed: () {
                    NavigationService.navigateTo(AppRoutes.propertyDetailsView,arguments: {'id': property!.id!});
                    },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "View Details",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                          12.horizontalSpace,
                          SvgIcon(
                            assetPath: ImagePath.rightArrow,
                            color: AppColors.primaryText,
                            height: 14.h,
                            width: 14.w,
                          ),
                        ],
                      ),

                    ),
                ],
              ),
            ),
          ],
        ),
      )*/,
    );
  }
}
