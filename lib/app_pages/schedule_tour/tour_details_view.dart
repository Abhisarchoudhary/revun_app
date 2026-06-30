part of 'schedule_tour_view.dart';

class TourDetailsView extends StatefulWidget {
  // final double latitude;
  // final double longitude;
  final String? imagePath;
  final String? propertyId;
  final String? tourStatus;
  final String tourId;

  const TourDetailsView({
    super.key,
    this.imagePath,
    this.propertyId,
    this.tourStatus,
    required this.tourId,
  });

  @override
  State<TourDetailsView> createState() => _TourDetailsViewState();
}

class _TourDetailsViewState extends State<TourDetailsView> {
  GoogleMapController? _mapController;

  final ValueNotifier<Set<Marker>> _markersNotifier = ValueNotifier(<Marker>{});

  Set<Marker> get markers => _markersNotifier.value;
  Set<Marker> markersBackup = {};

  bool showList = true;
  bool isMarkerSelected = false;

  String? selectedMarkerId;

  final Map<String, BitmapDescriptor> _markerIconCache = {};

  final ValueNotifier<bool> _isFetchingNotifier = ValueNotifier(false);

  bool get isFetchingSimilarProperties => _isFetchingNotifier.value;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final ValueNotifier<double> _sheetSizeNotifier = ValueNotifier(0.34);

  final ValueNotifier<bool> _isCompareActiveNotifier = ValueNotifier(false);

  bool get isCompareActive => _isCompareActiveNotifier.value;

  final ValueNotifier<List<PropertiesListData>> _comparePropertyNotifier =
      ValueNotifier(<PropertiesListData>[]);

  List<PropertiesListData> get compareProperty =>
      _comparePropertyNotifier.value;

  final ValueNotifier<TourDetailsData?> _tourDetailsNotifier = ValueNotifier(
    null,
  );

  TourDetailsData? get tourDetailsData => _tourDetailsNotifier.value;

  // Share-location button hides once permission is granted.
  final ValueNotifier<bool> _showShareLocationNotifier = ValueNotifier(false);

  // The tenant's actual shared location, captured from the device once location
  // permission is granted. Drives the user marker on the map; null until shared.
  LatLng? _userLatLng;

  @override
  void initState() {
    super.initState();
    _sheetController.addListener(_onSheetChanged);
    fetchSimilarProperties();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshShareLocationVisibility();
    });
  }

  // Check-only: decides whether to show the Share location button. The actual
  // permission request happens on tap (_onShareLocationTap).
  Future<void> _refreshShareLocationVisibility() async {
    final permission = await Geolocator.checkPermission();
    final granted =
        permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
    _showShareLocationNotifier.value = !granted;
    // Already shared → capture the real position so the user marker shows at the
    // actual location on load (no need to wait for a tap).
    if (granted) {
      _captureUserLocation();
    }
  }

  /// Read the device's current position and redraw the markers so the user
  /// marker sits at the tenant's actual location. Best-effort — keeps the
  /// fallback offset if the fix fails. Assumes permission is already granted.
  Future<void> _captureUserLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      _userLatLng = LatLng(position.latitude, position.longitude);
      if (!mounted) return;
      _addMarkers();
    } catch (_) {
      // Keep whatever marker position we already had.
    }
  }

  Future<void> _onShareLocationTap() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ShowAppMessage.showToast(
          AppLocalizations.of(context).scheduleTourLocationPermissionDenied,
          type: ToastType.error,
        );
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      showDialog(
        context: NavigationService.context,
        builder: (_) => LocationPermissionWidget(),
      );
      return;
    }
    // Permission granted — hide the button and capture the real location so the
    // user marker jumps to the tenant's actual position.
    _showShareLocationNotifier.value = false;
    await _captureUserLocation();
    // TODO: send shared location to backend.
  }

  void _onSheetChanged() {
    if (_sheetController.isAttached) {
      _sheetSizeNotifier.value = _sheetController.size;
    }
  }

  _loadTourDetails() async {
    _tourDetailsNotifier.value = await TourAndTaskServices.fetchTourDetails(
      widget.tourId,
    );
  }

  Future<void> _openChatWithAgent() async {
    final chatState = context.read<ChatCubit>().state;
    if (!chatState.isConnected || chatState.client == null) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).scheduleTourChatNotConnected,
        type: ToastType.error,
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const AppLoader(),
    );

    try {
      final channelResponse = await ChatService.getOrCreateOneToOneChannel(
        otherUserId: tourDetailsData?.agent?.id ?? '',
        otherUserType: 'user',
      );

      if (channelResponse == null || channelResponse.data == null) {
        if (mounted) Navigator.of(context, rootNavigator: true).pop();
        ShowAppMessage.showToast(
          AppLocalizations.of(context).scheduleTourFailedToOpenChat,
          type: ToastType.error,
        );
        return;
      }

      final channelData = channelResponse.data!;
      final client = chatState.client!;
      final channel = client.channel(
        channelData.streamChannelType,
        id: channelData.channelId,
      );
      await channel.watch();

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => StreamChat(
                client: client,
                child: StreamChannel(
                  channel: channel,
                  child: const ChannelPage(),
                ),
              ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to open chat: $e');
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
      ShowAppMessage.showToast(
        AppLocalizations.of(context).scheduleTourFailedToOpenChat,
        type: ToastType.error,
      );
    }
  }

  Future<void> fetchSimilarProperties() async {
    _isFetchingNotifier.value = true;
    _loadTourDetails();
    await context.read<ScheduleTourCubit>().fetchSimilarProperties(
      widget.propertyId,
    );
    _isFetchingNotifier.value = false;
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

  Color _getStatusBorderColor() {
    switch (tourDetailsData?.propertyScheduleStatus) {
      case PropertyScheduleStatus.pending:
        return AppColors.newSurfaceColor.withValues(alpha: 0.3);
      case PropertyScheduleStatus.confirmed:
        return AppColors.verifyColor.withValues(alpha: 0.64);
      case PropertyScheduleStatus.cancelled:
        return AppColors.errorColor.withValues(alpha: 0.64);
      case PropertyScheduleStatus.completed:
        return AppColors.textWhiteColor;
      default:
        return AppColors.newSurfaceColor.withValues(alpha: 0.3);
    }
  }

  void _addMarkers() async {
    Set<Marker> newMarkers = {};

    final isCompleted =
        tourDetailsData?.propertyScheduleStatus ==
        PropertyScheduleStatus.completed;

    final tourDate = tourDetailsData?.date;
    final timeDifference = tourDate?.difference(DateTime.now());
    final showPeopleMarkers =
        timeDifference != null &&
        !timeDifference.isNegative &&
        timeDifference.inHours < 24;

    final ImageProvider propertyImage =
        (tourDetailsData?.property?.thumbnailUrl != null)
            ? NetworkImage(tourDetailsData?.property?.thumbnailUrl!)
            : AssetImage(ImagePath.tempHomeIcon) as ImageProvider;
    final ImageProvider agentImage = AssetImage(
      tourDetailsData?.agent?.profilePhoto ?? ImagePath.person3,
    );
    final tenantPhoto = tourDetailsData?.tenant?.profilePhoto;
    final ImageProvider tenantImage =
        (tenantPhoto != null && tenantPhoto is String && tenantPhoto.isNotEmpty)
            ? NetworkImage(tenantPhoto)
            : AssetImage(ImagePath.person1) as ImageProvider;

    if (mounted) {
      // Pre-decode avatars, but NEVER let a failed/slow network image abort the
      // whole marker build — that was dropping the user (and property) markers.
      try {
        await Future.wait([
          precacheImage(propertyImage, context),
          if (showPeopleMarkers) precacheImage(agentImage, context),
          // Tenant avatar pre-decode mirrors the user-marker condition (shared +
          // in_person), independent of the 24h window.
          if (tourDetailsData?.typeOfTour == "in_person" && _userLatLng != null)
            precacheImage(tenantImage, context),
        ]);
      } catch (_) {
        // Ignore — markers fall back to a default icon below.
      }
    }
    if (!mounted) return;

    // Property marker with status-based border color
    var propertyIcon = await Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _getStatusBorderColor(), width: 3.w),
        image: DecorationImage(
          image: propertyImage,
          fit: BoxFit.cover,
          colorFilter:
              isCompleted
                  ? const ColorFilter.mode(Color(0x99000000), BlendMode.darken)
                  : null,
        ),
      ),
      child:
          isCompleted
              ? Center(
                child: SvgIcon(
                  assetPath: ImagePath.whiteCheckIcon,
                  height: 16.h,
                  width: 16.w,
                  color: Colors.white,
                ),
              )
              : null,
    ).toBitmapDescriptor(
      logicalSize: const Size(80, 80),
      imageSize: const Size(200, 200),
    );

    newMarkers.add(
      Marker(
        markerId: MarkerId('property_location'),
        position: LatLng(
          double.parse(tourDetailsData?.property?.latitude ?? "0.0"),
          double.parse(tourDetailsData?.property?.longitude ?? "0.0"),
        ),
        icon: propertyIcon,
      ),
    );

    // Agent marker (only if tour within 24 hours)
    if (showPeopleMarkers) {
      ///to be shown after revun agent is done
      // var agentIcon = await Container(
      //   clipBehavior: Clip.hardEdge,
      //   height: 32.h,
      //   width: 32.w,
      //   decoration: BoxDecoration(
      //     shape: BoxShape.circle,
      //     border: Border.all(color: AppColors.primaryColor, width: 2.w),
      //     color: AppColors.primaryColor,
      //     image: DecorationImage(image: agentImage, fit: BoxFit.cover),
      //   ),
      // ).toBitmapDescriptor(
      //   logicalSize: const Size(50, 50),
      //   imageSize: const Size(150, 150),
      // );
      //
      // newMarkers.add(
      //   Marker(
      //     markerId: MarkerId('agent_location'),
      //     position: LatLng(propertyLat - 0.0015, propertyLng - 0.002),
      //     icon: agentIcon,
      //   ),
      // );
    }

    /// User/Tenant marker — in_person tours only, once the tenant has shared
    /// their location. Kept OUTSIDE the 24h people-marker window so it ALWAYS
    /// shows after the user shares, regardless of how far off the tour is.
    if (tourDetailsData?.typeOfTour == "in_person" && _userLatLng != null) {
      // Build the avatar marker, but ALWAYS add a user marker — if rendering
      // the avatar fails (network image not ready), fall back to a default pin
      // so the user marker is never missing.
      BitmapDescriptor userIcon;
      try {
        userIcon = await Container(
          clipBehavior: Clip.hardEdge,
          height: 32.h,
          width: 32.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primaryColor, width: 2.w),
            color: AppColors.primaryColor,
            image: DecorationImage(image: tenantImage, fit: BoxFit.cover),
          ),
        ).toBitmapDescriptor(
          logicalSize: const Size(50, 50),
          imageSize: const Size(150, 150),
        );
      } catch (_) {
        userIcon = BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueAzure,
        );
      }

      newMarkers.add(
        Marker(
          markerId: MarkerId('user_location'),
          position: _userLatLng!,
          icon: userIcon,
        ),
      );
    }

    _markersNotifier.value = newMarkers;
    markersBackup = Set<Marker>.from(newMarkers);

    // Once the tenant shares their location, zoom out so BOTH the property and
    // the user markers fit in view.
    if (_userLatLng != null) {
      _fitPropertyAndUserBounds();
    }
  }

  /// Animate the camera to a bounds that contains both the property and the
  /// shared user location, with padding so neither marker sits on the edge.
  void _fitPropertyAndUserBounds() {
    final controller = _mapController;
    final userLatLng = _userLatLng;
    if (controller == null || userLatLng == null) return;

    final propertyLatLng = LatLng(
      double.parse(tourDetailsData?.property?.latitude ?? "0.0"),
      double.parse(tourDetailsData?.property?.longitude ?? "0.0"),
    );

    final bounds = LatLngBounds(
      southwest: LatLng(
        propertyLatLng.latitude < userLatLng.latitude
            ? propertyLatLng.latitude
            : userLatLng.latitude,
        propertyLatLng.longitude < userLatLng.longitude
            ? propertyLatLng.longitude
            : userLatLng.longitude,
      ),
      northeast: LatLng(
        propertyLatLng.latitude > userLatLng.latitude
            ? propertyLatLng.latitude
            : userLatLng.latitude,
        propertyLatLng.longitude > userLatLng.longitude
            ? propertyLatLng.longitude
            : userLatLng.longitude,
      ),
    );

    // Generous padding so neither marker hugs the edge (extra zoom-out).
    controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 180));
  }

  @override
  void dispose() {
    _sheetController.removeListener(_onSheetChanged);
    _sheetController.dispose();
    _sheetSizeNotifier.dispose();
    _markersNotifier.dispose();
    _isFetchingNotifier.dispose();
    _isCompareActiveNotifier.dispose();
    _comparePropertyNotifier.dispose();
    _tourDetailsNotifier.dispose();
    _showShareLocationNotifier.dispose();
    _mapController?.dispose();
    _markerIconCache.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TourDetailsData?>(
      valueListenable: _tourDetailsNotifier,
      builder: (context, _, __) {
        return tourDetailsData == null
            ? Scaffold(body: AppLoader())
            : Scaffold(
              backgroundColor: AppColors.textWhiteColor,
              appBar:
                  (tourDetailsData!.hasAgentArrived == true ||
                          tourDetailsData!.propertyScheduleStatus ==
                              PropertyScheduleStatus.started ||
                          tourDetailsData!.propertyScheduleStatus ==
                              PropertyScheduleStatus.cancelled ||
                          tourDetailsData!.propertyScheduleStatus ==
                              PropertyScheduleStatus.completed)
                      ? AppBar(
                        title: Text(
                          AppLocalizations.of(context).scheduleTourEventTitle,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        centerTitle: true,
                        elevation: 0,
                        scrolledUnderElevation: 0.0,
                        backgroundColor: Colors.transparent,
                        leading: IconButton(
                          icon: Padding(
                            padding: EdgeInsets.only(left: 4.0, bottom: 4.0),
                            child: SvgPicture.asset(
                              ImagePath.backThemeIcon,
                              height: 40.h,
                              width: 40.w,
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        actions:
                            tourDetailsData!.propertyScheduleStatus ==
                                    PropertyScheduleStatus.cancelled
                                ? []
                                : [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      NavigationService.navigateTo(
                                        AppRoutes.safetyToolsView,
                                        arguments: {
                                          'tourId': tourDetailsData?.id,
                                          'agentId': tourDetailsData?.agent?.id,
                                        },
                                      );
                                    },
                                    child: Row(
                                      children: [
                                        SvgPicture.string(
                                          '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.0275 21.9801C11.9275 21.9801 11.8075 21.9801 11.7075 21.9201C2.82955 18.9801 2.94955 12.2401 3.01155 7.34012V5.98012C3.01155 5.42012 3.45155 4.98012 4.01155 4.98012C4.05155 4.98012 8.64155 4.94012 11.2855 2.28012C11.6655 1.90012 12.3275 1.90012 12.7075 2.28012C15.3735 4.94012 19.9415 4.98012 19.9815 4.98012C20.5415 4.98012 20.9815 5.42012 20.9815 5.98012V7.34012C21.0635 12.2401 21.1835 18.9601 12.3075 21.9401C12.2075 21.9801 12.1075 22.0001 11.9875 22.0001L12.0275 21.9801ZM5.03355 6.94012V7.38012C4.95355 12.0801 4.85355 17.3801 12.0275 19.9401C19.1995 17.4001 19.0995 12.0801 19.0195 7.38012V6.94012C17.4775 6.80012 14.4115 6.26012 12.0275 4.34012C9.64355 6.26012 6.59755 6.80012 5.03355 6.94012Z" fill="#001D3D"/>
</svg>
''',
                                        ),
                                        4.horizontalSpace,
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).scheduleTourSafety,
                                          style: AppTextStyleSU.regular16(
                                            AppColors.primaryColor,
                                          ),
                                        ),
                                        28.horizontalSpace,
                                      ],
                                    ),
                                  ),
                                ],
                      )
                      : null,
              body: Stack(
                children: [
                  _getBody(),
                  Positioned(
                    bottom: 0,
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          width: getScreenWidth(),
                          padding: EdgeInsets.only(
                            left: 16,
                            top: 16,
                            right: 16,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.newSurfaceColor.withValues(
                              alpha: .5,
                            ),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: BottomTourButton(
                            tourDetails: tourDetailsData!,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
      },
    );
  }

  Widget _getBody() {
    if (tourDetailsData!.hasAgentArrived == true ||
        tourDetailsData!.propertyScheduleStatus ==
            PropertyScheduleStatus.cancelled ||
        tourDetailsData!.propertyScheduleStatus ==
            PropertyScheduleStatus.started ||
        tourDetailsData!.propertyScheduleStatus ==
            PropertyScheduleStatus.completed) {
      return _startedCancelledCompletedView();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ValueListenableBuilder<bool>(
            valueListenable: _isFetchingNotifier,
            builder: (context, isFetching, _) {
              if (isFetchingSimilarProperties) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryText,
                  ),
                );
              }
              return Stack(
                children: [
                  ValueListenableBuilder<double>(
                    valueListenable: _sheetSizeNotifier,
                    child: ValueListenableBuilder<Set<Marker>>(
                      valueListenable: _markersNotifier,
                      builder:
                          (context, markerSet, _) => GoogleMap(
                            mapType: MapType.normal,
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                double.parse(
                                  tourDetailsData?.property?.latitude ?? "0.0",
                                ),
                                double.parse(
                                  tourDetailsData?.property?.longitude ?? "0.0",
                                ),
                              ),
                              zoom: 15,
                            ),
                            onMapCreated: (controller) {
                              _mapController = controller;
                              // If the location was already shared before the
                              // map existed, the earlier fit was a no-op (null
                              // controller). Retry now that the map is ready.
                              if (_userLatLng != null) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  _fitPropertyAndUserBounds();
                                });
                              }
                            },
                            markers: markers,
                            compassEnabled: false,
                            myLocationEnabled: true,
                            // Static map — no pan / zoom / tilt / rotate.
                            zoomControlsEnabled: false,
                            scrollGesturesEnabled: false,
                            zoomGesturesEnabled: false,
                            tiltGesturesEnabled: false,
                            rotateGesturesEnabled: false,
                            mapToolbarEnabled: false,
                            myLocationButtonEnabled: false,
                          ),
                    ),
                    builder: (context, sheetSize, child) {
                      final mapHeight =
                          (1 - (sheetSize - 0.15)) * getScreenHeight();
                      return SizedBox(height: mapHeight, child: child);
                    },
                  ),
                  Positioned(
                    top: 60.h,
                    left: 16.w,
                    right: 16.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(240.r),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                              child: SvgPicture.string(
                                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<foreignObject x="-4" y="-4" width="56" height="56"><div xmlns="http://www.w3.org/1999/xhtml" style="backdrop-filter:blur(2px);clip-path:url(#bgblur_0_31180_88366_clip_path);height:100%;width:100%"></div></foreignObject><g filter="url(#filter0_ii_31180_88366)" data-figma-bg-blur-radius="4">
<path d="M0 24C0 10.7452 10.7452 0 24 0C37.2548 0 48 10.7452 48 24C48 37.2548 37.2548 48 24 48C10.7452 48 0 37.2548 0 24Z" fill="#3D6195" fill-opacity="0.3"/>
<path d="M24.6667 17.3335L18 24.0002L24.6667 30.6668" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<filter id="filter0_ii_31180_88366" x="-4" y="-4" width="56" height="56" filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB">
<feFlood flood-opacity="0" result="BackgroundImageFix"/>
<feBlend mode="normal" in="SourceGraphic" in2="BackgroundImageFix" result="shape"/>
<feColorMatrix in="SourceAlpha" type="matrix" values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 127 0" result="hardAlpha"/>
<feOffset/>
<feGaussianBlur stdDeviation="4"/>
<feComposite in2="hardAlpha" operator="arithmetic" k2="-1" k3="1"/>
<feColorMatrix type="matrix" values="0 0 0 0 0.239216 0 0 0 0 0.380392 0 0 0 0 0.584314 0 0 0 0.48 0"/>
<feBlend mode="normal" in2="shape" result="effect1_innerShadow_31180_88366"/>
<feColorMatrix in="SourceAlpha" type="matrix" values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 127 0" result="hardAlpha"/>
<feOffset/>
<feGaussianBlur stdDeviation="1"/>
<feComposite in2="hardAlpha" operator="arithmetic" k2="-1" k3="1"/>
<feColorMatrix type="matrix" values="0 0 0 0 1 0 0 0 0 1 0 0 0 0 1 0 0 0 0.4 0"/>
<feBlend mode="normal" in2="effect1_innerShadow_31180_88366" result="effect2_innerShadow_31180_88366"/>
</filter>
<clipPath id="bgblur_0_31180_88366_clip_path" transform="translate(4 4)"><path d="M0 24C0 10.7452 10.7452 0 24 0C37.2548 0 48 10.7452 48 24C48 37.2548 37.2548 48 24 48C10.7452 48 0 37.2548 0 24Z"/>
</clipPath></defs>
</svg>
''',
                                height: 48.h,
                                width: 48.w,
                              ),
                            ),
                          ),
                        ),
                        if (widget.tourStatus ==
                                PropertyScheduleStatus.confirmed.name &&
                            tourDetailsData?.date != null &&
                            tourDetailsData!.date!
                                    .difference(DateTime.now())
                                    .inMinutes <=
                                30)
                          GestureDetector(
                            onTap: () {
                              NavigationService.navigateTo(
                                AppRoutes.safetyToolsView,
                                arguments: {
                                  'tourId': tourDetailsData?.id,
                                  'agentId': tourDetailsData?.agent?.id,
                                },
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24.r),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                                child: SvgPicture.string(
                                  '''<svg width="98" height="48" viewBox="0 0 98 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<foreignObject x="-4" y="-4" width="106" height="56"><div xmlns="http://www.w3.org/1999/xhtml" style="backdrop-filter:blur(2px);clip-path:url(#bgblur_0_31361_96064_clip_path);height:100%;width:100%"></div></foreignObject><g filter="url(#filter0_ii_31361_96064)" data-figma-bg-blur-radius="4">
<rect width="98" height="48" rx="24" fill="#3D6195" fill-opacity="0.3"/>
<path d="M24.0275 33.9801C23.9275 33.9801 23.8075 33.9801 23.7075 33.9201C14.8295 30.9801 14.9495 24.2401 15.0115 19.3401V17.9801C15.0115 17.4201 15.4515 16.9801 16.0115 16.9801C16.0515 16.9801 20.6415 16.9401 23.2855 14.2801C23.6655 13.9001 24.3275 13.9001 24.7075 14.2801C27.3735 16.9401 31.9415 16.9801 31.9815 16.9801C32.5415 16.9801 32.9815 17.4201 32.9815 17.9801V19.3401C33.0635 24.2401 33.1835 30.9601 24.3075 33.9401C24.2075 33.9801 24.1075 34.0001 23.9875 34.0001L24.0275 33.9801ZM17.0335 18.9401V19.3801C16.9535 24.0801 16.8535 29.3801 24.0275 31.9401C31.1995 29.4001 31.0995 24.0801 31.0195 19.3801V18.9401C29.4775 18.8001 26.4115 18.2601 24.0275 16.3401C21.6435 18.2601 18.5975 18.8001 17.0335 18.9401Z" fill="white"/>
<path d="M42.2344 26.2969C42.2708 26.9479 42.4245 27.4766 42.6953 27.8828C43.2109 28.6432 44.1198 29.0234 45.4219 29.0234C46.0052 29.0234 46.5365 28.9401 47.0156 28.7734C47.9427 28.4505 48.4062 27.8724 48.4062 27.0391C48.4062 26.4141 48.2109 25.9688 47.8203 25.7031C47.4245 25.4427 46.8047 25.2161 45.9609 25.0234L44.4062 24.6719C43.3906 24.4427 42.6719 24.1901 42.25 23.9141C41.5208 23.4349 41.1562 22.7188 41.1562 21.7656C41.1562 20.7344 41.513 19.888 42.2266 19.2266C42.9401 18.5651 43.9505 18.2344 45.2578 18.2344C46.4609 18.2344 47.4818 18.526 48.3203 19.1094C49.1641 19.6875 49.5859 20.6146 49.5859 21.8906H48.125C48.0469 21.276 47.8802 20.8047 47.625 20.4766C47.151 19.8776 46.3464 19.5781 45.2109 19.5781C44.2943 19.5781 43.6354 19.7708 43.2344 20.1562C42.8333 20.5417 42.6328 20.9896 42.6328 21.5C42.6328 22.0625 42.8672 22.474 43.3359 22.7344C43.6432 22.901 44.3385 23.1094 45.4219 23.3594L47.0312 23.7266C47.8073 23.9036 48.4062 24.1458 48.8281 24.4531C49.5573 24.9896 49.9219 25.7682 49.9219 26.7891C49.9219 28.0599 49.4583 28.9688 48.5312 29.5156C47.6094 30.0625 46.5365 30.3359 45.3125 30.3359C43.8854 30.3359 42.7682 29.9714 41.9609 29.2422C41.1536 28.5182 40.7578 27.5365 40.7734 26.2969H42.2344ZM52.7812 27.7734C52.7812 28.1797 52.9297 28.5 53.2266 28.7344C53.5234 28.9688 53.875 29.0859 54.2812 29.0859C54.776 29.0859 55.2552 28.9714 55.7188 28.7422C56.5 28.362 56.8906 27.7396 56.8906 26.875V25.7422C56.7188 25.8516 56.4974 25.9427 56.2266 26.0156C55.9557 26.0885 55.6901 26.1406 55.4297 26.1719L54.5781 26.2812C54.0677 26.349 53.6849 26.4557 53.4297 26.6016C52.9974 26.8464 52.7812 27.237 52.7812 27.7734ZM56.1875 24.9297C56.5104 24.888 56.7266 24.7526 56.8359 24.5234C56.8984 24.3984 56.9297 24.2188 56.9297 23.9844C56.9297 23.5052 56.7578 23.1589 56.4141 22.9453C56.0755 22.7266 55.5885 22.6172 54.9531 22.6172C54.2188 22.6172 53.6979 22.8151 53.3906 23.2109C53.2188 23.4297 53.1068 23.7552 53.0547 24.1875H51.7422C51.7682 23.1562 52.1016 22.4401 52.7422 22.0391C53.388 21.6328 54.1354 21.4297 54.9844 21.4297C55.9688 21.4297 56.7682 21.6172 57.3828 21.9922C57.9922 22.3672 58.2969 22.9505 58.2969 23.7422V28.5625C58.2969 28.7083 58.3255 28.8255 58.3828 28.9141C58.4453 29.0026 58.5729 29.0469 58.7656 29.0469C58.8281 29.0469 58.8984 29.0443 58.9766 29.0391C59.0547 29.0286 59.138 29.0156 59.2266 29V30.0391C59.0078 30.1016 58.8411 30.1406 58.7266 30.1562C58.612 30.1719 58.4557 30.1797 58.2578 30.1797C57.7734 30.1797 57.4219 30.0078 57.2031 29.6641C57.0885 29.4818 57.0078 29.224 56.9609 28.8906C56.6745 29.2656 56.263 29.5911 55.7266 29.8672C55.1901 30.1432 54.599 30.2812 53.9531 30.2812C53.1771 30.2812 52.5417 30.0469 52.0469 29.5781C51.5573 29.1042 51.3125 28.513 51.3125 27.8047C51.3125 27.0286 51.5547 26.4271 52.0391 26C52.5234 25.5729 53.1589 25.3099 53.9453 25.2109L56.1875 24.9297ZM60.9609 20.3594C60.9818 19.776 61.0833 19.349 61.2656 19.0781C61.5938 18.599 62.2266 18.3594 63.1641 18.3594C63.2526 18.3594 63.3438 18.362 63.4375 18.3672C63.5312 18.3724 63.638 18.3802 63.7578 18.3906V19.6719C63.612 19.6615 63.5052 19.6562 63.4375 19.6562C63.375 19.651 63.3151 19.6484 63.2578 19.6484C62.8307 19.6484 62.5755 19.7604 62.4922 19.9844C62.4089 20.2031 62.3672 20.7656 62.3672 21.6719H63.7578V22.7812H62.3516V30H60.9609V22.7812H59.7969V21.6719H60.9609V20.3594ZM68.5469 21.4453C69.1406 21.4453 69.7161 21.5859 70.2734 21.8672C70.8307 22.1432 71.2552 22.5026 71.5469 22.9453C71.8281 23.3672 72.0156 23.8594 72.1094 24.4219C72.1927 24.8073 72.2344 25.4219 72.2344 26.2656H66.1016C66.1276 27.1146 66.3281 27.7969 66.7031 28.3125C67.0781 28.8229 67.6589 29.0781 68.4453 29.0781C69.1797 29.0781 69.7656 28.8359 70.2031 28.3516C70.4531 28.0703 70.6302 27.7448 70.7344 27.375H72.1172C72.0807 27.6823 71.9583 28.026 71.75 28.4062C71.5469 28.7812 71.3177 29.0885 71.0625 29.3281C70.6354 29.7448 70.1068 30.026 69.4766 30.1719C69.138 30.2552 68.7552 30.2969 68.3281 30.2969C67.2865 30.2969 66.4036 29.9193 65.6797 29.1641C64.9557 28.4036 64.5938 27.3411 64.5938 25.9766C64.5938 24.6328 64.9583 23.5417 65.6875 22.7031C66.4167 21.8646 67.3698 21.4453 68.5469 21.4453ZM70.7891 25.1484C70.7318 24.5391 70.599 24.0521 70.3906 23.6875C70.0052 23.0104 69.362 22.6719 68.4609 22.6719C67.8151 22.6719 67.2734 22.9062 66.8359 23.375C66.3984 23.8385 66.1667 24.4297 66.1406 25.1484H70.7891ZM74.25 19.2969H75.6719V21.6328H77.0078V22.7812H75.6719V28.2422C75.6719 28.5339 75.7708 28.7292 75.9688 28.8281C76.0781 28.8854 76.2604 28.9141 76.5156 28.9141C76.5833 28.9141 76.6562 28.9141 76.7344 28.9141C76.8125 28.9089 76.9036 28.901 77.0078 28.8906V30C76.8464 30.0469 76.6771 30.0807 76.5 30.1016C76.3281 30.1224 76.1406 30.1328 75.9375 30.1328C75.2812 30.1328 74.8359 29.9661 74.6016 29.6328C74.3672 29.2943 74.25 28.8568 74.25 28.3203V22.7812H73.1172V21.6328H74.25V19.2969ZM83.6484 21.6328H85.2031C85.0052 22.1693 84.5651 23.3932 83.8828 25.3047C83.3724 26.7422 82.9453 27.9141 82.6016 28.8203C81.7891 30.9557 81.2161 32.2578 80.8828 32.7266C80.5495 33.1953 79.9766 33.4297 79.1641 33.4297C78.9661 33.4297 78.8125 33.4219 78.7031 33.4062C78.599 33.3906 78.4688 33.362 78.3125 33.3203V32.0391C78.5573 32.1068 78.7344 32.1484 78.8438 32.1641C78.9531 32.1797 79.0495 32.1875 79.1328 32.1875C79.3932 32.1875 79.5833 32.1432 79.7031 32.0547C79.8281 31.9714 79.9323 31.8672 80.0156 31.7422C80.0417 31.7005 80.1354 31.487 80.2969 31.1016C80.4583 30.7161 80.5755 30.4297 80.6484 30.2422L77.5547 21.6328H79.1484L81.3906 28.4453L83.6484 21.6328Z" fill="white"/>
</g>
<defs>
<filter id="filter0_ii_31361_96064" x="-4" y="-4" width="106" height="56" filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB">
<feFlood flood-opacity="0" result="BackgroundImageFix"/>
<feBlend mode="normal" in="SourceGraphic" in2="BackgroundImageFix" result="shape"/>
<feColorMatrix in="SourceAlpha" type="matrix" values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 127 0" result="hardAlpha"/>
<feOffset/>
<feGaussianBlur stdDeviation="4"/>
<feComposite in2="hardAlpha" operator="arithmetic" k2="-1" k3="1"/>
<feColorMatrix type="matrix" values="0 0 0 0 0.239216 0 0 0 0 0.380392 0 0 0 0 0.584314 0 0 0 0.48 0"/>
<feBlend mode="normal" in2="shape" result="effect1_innerShadow_31361_96064"/>
<feColorMatrix in="SourceAlpha" type="matrix" values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 127 0" result="hardAlpha"/>
<feOffset/>
<feGaussianBlur stdDeviation="1"/>
<feComposite in2="hardAlpha" operator="arithmetic" k2="-1" k3="1"/>
<feColorMatrix type="matrix" values="0 0 0 0 1 0 0 0 0 1 0 0 0 0 1 0 0 0 0.4 0"/>
<feBlend mode="normal" in2="effect1_innerShadow_31361_96064" result="effect2_innerShadow_31361_96064"/>
</filter>
<clipPath id="bgblur_0_31361_96064_clip_path" transform="translate(4 4)"><rect width="98" height="48" rx="24"/>
</clipPath></defs>
</svg>
''',
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 500.h,
                    right: 16.w,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _showShareLocationNotifier,
                      builder: (context, showShareLocation, _) {
                        if (!showShareLocation) {
                          return const SizedBox.shrink();
                        }
                        return GestureDetector(
                          onTap: _onShareLocationTap,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24.r),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                              child: SvgPicture.string(
                                '''<svg width="159" height="40" viewBox="0 0 159 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<foreignObject x="-4" y="-4" width="167" height="48"><div xmlns="http://www.w3.org/1999/xhtml" style="backdrop-filter:blur(2px);clip-path:url(#bgblur_0_22220_102010_clip_path);height:100%;width:100%"></div></foreignObject><g filter="url(#filter0_ii_22220_102010)" data-figma-bg-blur-radius="4">
<path d="M0 20C0 8.95431 8.95431 0 20 0H139C150.046 0 159 8.95431 159 20C159 31.0457 150.046 40 139 40H20C8.95431 40 0 31.0457 0 20Z" fill="#3D6195" fill-opacity="0.3"/>
<path d="M21.9997 15.3333C21.0767 15.3333 20.1744 15.6069 19.407 16.1197C18.6396 16.6325 18.0414 17.3613 17.6882 18.2141C17.335 19.0668 17.2426 20.0051 17.4227 20.9103C17.6027 21.8156 18.0472 22.6471 18.6998 23.2998C19.3525 23.9524 20.184 24.3969 21.0893 24.5769C21.9945 24.757 22.9328 24.6646 23.7855 24.3114C24.6383 23.9581 25.3671 23.36 25.8799 22.5926C26.3926 21.8252 26.6663 20.9229 26.6663 19.9999C26.6649 18.7627 26.1727 17.5766 25.2979 16.7017C24.423 15.8269 23.2369 15.3347 21.9997 15.3333Z" fill="white"/>
<path d="M31.3333 19.3333H30.6329C30.4717 17.2742 29.5807 15.3403 28.1202 13.8799C26.6597 12.4194 24.7258 11.5284 22.6667 11.3672V10.6667C22.6667 10.4899 22.5964 10.3203 22.4714 10.1953C22.3464 10.0702 22.1768 10 22 10C21.8232 10 21.6536 10.0702 21.5286 10.1953C21.4036 10.3203 21.3333 10.4899 21.3333 10.6667V11.3672C19.2742 11.5284 17.3403 12.4194 15.8798 13.8799C14.4193 15.3403 13.5283 17.2742 13.3671 19.3333H12.6667C12.4899 19.3333 12.3203 19.4036 12.1953 19.5286C12.0702 19.6536 12 19.8232 12 20C12 20.1768 12.0702 20.3464 12.1953 20.4714C12.3203 20.5964 12.4899 20.6667 12.6667 20.6667H13.3671C13.5283 22.7258 14.4193 24.6597 15.8798 26.1201C17.3403 27.5806 19.2742 28.4716 21.3333 28.6328V29.3333C21.3333 29.5101 21.4036 29.6797 21.5286 29.8047C21.6536 29.9298 21.8232 30 22 30C22.1768 30 22.3464 29.9298 22.4714 29.8047C22.5964 29.6797 22.6667 29.5101 22.6667 29.3333V28.6328C24.7258 28.4716 26.6597 27.5806 28.1202 26.1201C29.5807 24.6597 30.4717 22.7258 30.6329 20.6667H31.3333C31.5101 20.6667 31.6797 20.5964 31.8047 20.4714C31.9298 20.3464 32 20.1768 32 20C32 19.8232 31.9298 19.6536 31.8047 19.5286C31.6797 19.4036 31.5101 19.3333 31.3333 19.3333ZM22 27.3333C20.5496 27.3333 19.1318 26.9032 17.9258 26.0974C16.7199 25.2916 15.7799 24.1463 15.2249 22.8063C14.6698 21.4664 14.5246 19.9919 14.8076 18.5693C15.0905 17.1468 15.789 15.8401 16.8146 14.8146C17.8401 13.789 19.1468 13.0905 20.5693 12.8076C21.9919 12.5246 23.4664 12.6698 24.8063 13.2249C26.1463 13.7799 27.2916 14.7199 28.0974 15.9258C28.9032 17.1318 29.3333 18.5496 29.3333 20C29.331 21.9442 28.5576 23.8081 27.1829 25.1829C25.8081 26.5576 23.9442 27.331 22 27.3333Z" fill="white"/>
<path d="M41.3984 24.3359C41.9661 24.3359 42.4271 24.2734 42.7812 24.1484C43.4531 23.9089 43.7891 23.4635 43.7891 22.8125C43.7891 22.4323 43.6224 22.138 43.2891 21.9297C42.9557 21.7266 42.4323 21.5469 41.7188 21.3906L40.5 21.1172C39.3021 20.8464 38.474 20.5521 38.0156 20.2344C37.2396 19.7031 36.8516 18.8724 36.8516 17.7422C36.8516 16.7109 37.2266 15.8542 37.9766 15.1719C38.7266 14.4896 39.8281 14.1484 41.2812 14.1484C42.4948 14.1484 43.5286 14.4714 44.3828 15.1172C45.2422 15.7578 45.6927 16.6901 45.7344 17.9141H43.4219C43.3802 17.2214 43.0781 16.7292 42.5156 16.4375C42.1406 16.2448 41.6745 16.1484 41.1172 16.1484C40.4974 16.1484 40.0026 16.2734 39.6328 16.5234C39.263 16.7734 39.0781 17.1224 39.0781 17.5703C39.0781 17.9818 39.2604 18.2891 39.625 18.4922C39.8594 18.6276 40.3594 18.7865 41.125 18.9688L43.1094 19.4453C43.9792 19.6536 44.6354 19.9323 45.0781 20.2812C45.7656 20.8229 46.1094 21.6068 46.1094 22.6328C46.1094 23.6849 45.7057 24.5599 44.8984 25.2578C44.0964 25.9505 42.9609 26.2969 41.4922 26.2969C39.9922 26.2969 38.8125 25.9557 37.9531 25.2734C37.0938 24.5859 36.6641 23.6432 36.6641 22.4453H38.9609C39.0339 22.9714 39.1771 23.3646 39.3906 23.625C39.7812 24.099 40.4505 24.3359 41.3984 24.3359ZM55.4062 21V26H53.1328V20.8203C53.1328 20.362 53.0547 19.9922 52.8984 19.7109C52.6953 19.3151 52.3099 19.1172 51.7422 19.1172C51.1536 19.1172 50.7057 19.3151 50.3984 19.7109C50.0964 20.1016 49.9453 20.6615 49.9453 21.3906V26H47.7266V14.5234H49.9453V18.5938C50.2682 18.099 50.6406 17.7552 51.0625 17.5625C51.4896 17.3646 51.9375 17.2656 52.4062 17.2656C52.9323 17.2656 53.4089 17.3568 53.8359 17.5391C54.2682 17.7214 54.6224 18 54.8984 18.375C55.1328 18.6927 55.276 19.0208 55.3281 19.3594C55.3802 19.6927 55.4062 20.2396 55.4062 21ZM57.8125 18.4062C58.401 17.6562 59.4115 17.2812 60.8438 17.2812C61.776 17.2812 62.6042 17.4661 63.3281 17.8359C64.0521 18.2057 64.4141 18.9036 64.4141 19.9297V23.8359C64.4141 24.1068 64.4193 24.4349 64.4297 24.8203C64.4453 25.112 64.4896 25.3099 64.5625 25.4141C64.6354 25.5182 64.7448 25.6042 64.8906 25.6719V26H62.4688C62.401 25.8281 62.3542 25.6667 62.3281 25.5156C62.3021 25.3646 62.2812 25.1927 62.2656 25C61.9583 25.3333 61.6042 25.6172 61.2031 25.8516C60.724 26.1276 60.1823 26.2656 59.5781 26.2656C58.8073 26.2656 58.1693 26.0469 57.6641 25.6094C57.1641 25.1667 56.9141 24.5417 56.9141 23.7344C56.9141 22.6875 57.3177 21.9297 58.125 21.4609C58.5677 21.2057 59.2188 21.0234 60.0781 20.9141L60.8359 20.8203C61.2474 20.7682 61.5417 20.7031 61.7188 20.625C62.0365 20.4896 62.1953 20.2786 62.1953 19.9922C62.1953 19.6432 62.0729 19.4036 61.8281 19.2734C61.5885 19.138 61.2344 19.0703 60.7656 19.0703C60.2396 19.0703 59.8672 19.2005 59.6484 19.4609C59.4922 19.6536 59.388 19.9141 59.3359 20.2422H57.1875C57.2344 19.4974 57.4427 18.8854 57.8125 18.4062ZM59.4688 24.3906C59.6771 24.5625 59.9323 24.6484 60.2344 24.6484C60.7135 24.6484 61.1536 24.5078 61.5547 24.2266C61.9609 23.9453 62.1719 23.4323 62.1875 22.6875V21.8594C62.0469 21.9479 61.9036 22.0208 61.7578 22.0781C61.6172 22.1302 61.4219 22.1797 61.1719 22.2266L60.6719 22.3203C60.2031 22.4036 59.8672 22.5052 59.6641 22.625C59.3203 22.8281 59.1484 23.1432 59.1484 23.5703C59.1484 23.9505 59.2552 24.224 59.4688 24.3906ZM70.6797 19.5391C69.7839 19.5391 69.1823 19.8307 68.875 20.4141C68.7031 20.7422 68.6172 21.2474 68.6172 21.9297V26H66.375V17.4844H68.5V18.9688C68.8438 18.401 69.1432 18.013 69.3984 17.8047C69.8151 17.4557 70.3568 17.2812 71.0234 17.2812C71.0651 17.2812 71.099 17.2839 71.125 17.2891C71.1562 17.2891 71.2214 17.2917 71.3203 17.2969V19.5781C71.1797 19.5625 71.0547 19.5521 70.9453 19.5469C70.8359 19.5417 70.7474 19.5391 70.6797 19.5391ZM79.9219 23.5C79.8646 24.0052 79.6016 24.5182 79.1328 25.0391C78.4036 25.8672 77.3828 26.2812 76.0703 26.2812C74.987 26.2812 74.0312 25.9323 73.2031 25.2344C72.375 24.5365 71.9609 23.401 71.9609 21.8281C71.9609 20.3542 72.3333 19.224 73.0781 18.4375C73.8281 17.651 74.7995 17.2578 75.9922 17.2578C76.7005 17.2578 77.3385 17.3906 77.9062 17.6562C78.474 17.9219 78.9427 18.3411 79.3125 18.9141C79.6458 19.4193 79.862 20.0052 79.9609 20.6719C80.0182 21.0625 80.0417 21.625 80.0312 22.3594H74.2031C74.2344 23.2135 74.5026 23.8125 75.0078 24.1562C75.3151 24.3698 75.6849 24.4766 76.1172 24.4766C76.5755 24.4766 76.9479 24.3464 77.2344 24.0859C77.3906 23.9453 77.5286 23.75 77.6484 23.5H79.9219ZM77.7188 20.8906C77.6823 20.3021 77.5026 19.8568 77.1797 19.5547C76.862 19.2474 76.4661 19.0938 75.9922 19.0938C75.4766 19.0938 75.0755 19.2552 74.7891 19.5781C74.5078 19.901 74.3307 20.3385 74.2578 20.8906H77.7188ZM86.0391 14.4844H88.2656V26H86.0391V14.4844ZM97.5469 18.5625C98.2656 19.4635 98.625 20.5286 98.625 21.7578C98.625 23.0078 98.2656 24.0781 97.5469 24.9688C96.8281 25.8542 95.737 26.2969 94.2734 26.2969C92.8099 26.2969 91.7188 25.8542 91 24.9688C90.2812 24.0781 89.9219 23.0078 89.9219 21.7578C89.9219 20.5286 90.2812 19.4635 91 18.5625C91.7188 17.6615 92.8099 17.2109 94.2734 17.2109C95.737 17.2109 96.8281 17.6615 97.5469 18.5625ZM94.2656 19.0938C93.6146 19.0938 93.112 19.3255 92.7578 19.7891C92.4089 20.2474 92.2344 20.9036 92.2344 21.7578C92.2344 22.612 92.4089 23.2708 92.7578 23.7344C93.112 24.1979 93.6146 24.4297 94.2656 24.4297C94.9167 24.4297 95.4167 24.1979 95.7656 23.7344C96.1146 23.2708 96.2891 22.612 96.2891 21.7578C96.2891 20.9036 96.1146 20.2474 95.7656 19.7891C95.4167 19.3255 94.9167 19.0938 94.2656 19.0938ZM107.594 20.5391H105.312C105.271 20.2214 105.164 19.9349 104.992 19.6797C104.742 19.3359 104.354 19.1641 103.828 19.1641C103.078 19.1641 102.565 19.5365 102.289 20.2812C102.143 20.6771 102.07 21.2031 102.07 21.8594C102.07 22.4844 102.143 22.987 102.289 23.3672C102.555 24.0755 103.055 24.4297 103.789 24.4297C104.31 24.4297 104.68 24.2891 104.898 24.0078C105.117 23.7266 105.25 23.362 105.297 22.9141H107.57C107.518 23.5911 107.273 24.2318 106.836 24.8359C106.138 25.8099 105.104 26.2969 103.734 26.2969C102.365 26.2969 101.357 25.8906 100.711 25.0781C100.065 24.2656 99.7422 23.2109 99.7422 21.9141C99.7422 20.4505 100.099 19.3125 100.812 18.5C101.526 17.6875 102.51 17.2812 103.766 17.2812C104.833 17.2812 105.706 17.5208 106.383 18C107.065 18.4792 107.469 19.3255 107.594 20.5391ZM109.453 18.4062C110.042 17.6562 111.052 17.2812 112.484 17.2812C113.417 17.2812 114.245 17.4661 114.969 17.8359C115.693 18.2057 116.055 18.9036 116.055 19.9297V23.8359C116.055 24.1068 116.06 24.4349 116.07 24.8203C116.086 25.112 116.13 25.3099 116.203 25.4141C116.276 25.5182 116.385 25.6042 116.531 25.6719V26H114.109C114.042 25.8281 113.995 25.6667 113.969 25.5156C113.943 25.3646 113.922 25.1927 113.906 25C113.599 25.3333 113.245 25.6172 112.844 25.8516C112.365 26.1276 111.823 26.2656 111.219 26.2656C110.448 26.2656 109.81 26.0469 109.305 25.6094C108.805 25.1667 108.555 24.5417 108.555 23.7344C108.555 22.6875 108.958 21.9297 109.766 21.4609C110.208 21.2057 110.859 21.0234 111.719 20.9141L112.477 20.8203C112.888 20.7682 113.182 20.7031 113.359 20.625C113.677 20.4896 113.836 20.2786 113.836 19.9922C113.836 19.6432 113.714 19.4036 113.469 19.2734C113.229 19.138 112.875 19.0703 112.406 19.0703C111.88 19.0703 111.508 19.2005 111.289 19.4609C111.133 19.6536 111.029 19.9141 110.977 20.2422H108.828C108.875 19.4974 109.083 18.8854 109.453 18.4062ZM111.109 24.3906C111.318 24.5625 111.573 24.6484 111.875 24.6484C112.354 24.6484 112.794 24.5078 113.195 24.2266C113.602 23.9453 113.812 23.4323 113.828 22.6875V21.8594C113.688 21.9479 113.544 22.0208 113.398 22.0781C113.258 22.1302 113.062 22.1797 112.812 22.2266L112.312 22.3203C111.844 22.4036 111.508 22.5052 111.305 22.625C110.961 22.8281 110.789 23.1432 110.789 23.5703C110.789 23.9505 110.896 24.224 111.109 24.3906ZM121.938 24.4141V26.0781L120.883 26.1172C119.831 26.1536 119.112 25.9714 118.727 25.5703C118.477 25.3151 118.352 24.9219 118.352 24.3906V19.1484H117.164V17.5625H118.352V15.1875H120.555V17.5625H121.938V19.1484H120.555V23.6484C120.555 23.9974 120.599 24.2161 120.688 24.3047C120.776 24.388 121.047 24.4297 121.5 24.4297C121.568 24.4297 121.638 24.4297 121.711 24.4297C121.789 24.4245 121.865 24.4193 121.938 24.4141ZM125.656 17.4844V26H123.398V17.4844H125.656ZM125.656 14.4141V16.4688H123.398V14.4141H125.656ZM134.922 18.5625C135.641 19.4635 136 20.5286 136 21.7578C136 23.0078 135.641 24.0781 134.922 24.9688C134.203 25.8542 133.112 26.2969 131.648 26.2969C130.185 26.2969 129.094 25.8542 128.375 24.9688C127.656 24.0781 127.297 23.0078 127.297 21.7578C127.297 20.5286 127.656 19.4635 128.375 18.5625C129.094 17.6615 130.185 17.2109 131.648 17.2109C133.112 17.2109 134.203 17.6615 134.922 18.5625ZM131.641 19.0938C130.99 19.0938 130.487 19.3255 130.133 19.7891C129.784 20.2474 129.609 20.9036 129.609 21.7578C129.609 22.612 129.784 23.2708 130.133 23.7344C130.487 24.1979 130.99 24.4297 131.641 24.4297C132.292 24.4297 132.792 24.1979 133.141 23.7344C133.49 23.2708 133.664 22.612 133.664 21.7578C133.664 20.9036 133.49 20.2474 133.141 19.7891C132.792 19.3255 132.292 19.0938 131.641 19.0938ZM141.609 19.1328C140.854 19.1328 140.336 19.4531 140.055 20.0938C139.909 20.4323 139.836 20.8646 139.836 21.3906V26H137.617V17.5H139.766V18.7422C140.052 18.3047 140.323 17.9896 140.578 17.7969C141.036 17.4531 141.617 17.2812 142.32 17.2812C143.201 17.2812 143.919 17.513 144.477 17.9766C145.039 18.4349 145.32 19.1979 145.32 20.2656V26H143.039V20.8203C143.039 20.3724 142.979 20.0286 142.859 19.7891C142.641 19.3516 142.224 19.1328 141.609 19.1328Z" fill="white"/>
</g>
<defs>
<filter id="filter0_ii_22220_102010" x="-4" y="-4" width="167" height="48" filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB">
<feFlood flood-opacity="0" result="BackgroundImageFix"/>
<feBlend mode="normal" in="SourceGraphic" in2="BackgroundImageFix" result="shape"/>
<feColorMatrix in="SourceAlpha" type="matrix" values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 127 0" result="hardAlpha"/>
<feOffset/>
<feGaussianBlur stdDeviation="4"/>
<feComposite in2="hardAlpha" operator="arithmetic" k2="-1" k3="1"/>
<feColorMatrix type="matrix" values="0 0 0 0 0.239216 0 0 0 0 0.380392 0 0 0 0 0.584314 0 0 0 0.48 0"/>
<feBlend mode="normal" in2="shape" result="effect1_innerShadow_22220_102010"/>
<feColorMatrix in="SourceAlpha" type="matrix" values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 127 0" result="hardAlpha"/>
<feOffset/>
<feGaussianBlur stdDeviation="1"/>
<feComposite in2="hardAlpha" operator="arithmetic" k2="-1" k3="1"/>
<feColorMatrix type="matrix" values="0 0 0 0 1 0 0 0 0 1 0 0 0 0 1 0 0 0 0.4 0"/>
<feBlend mode="normal" in2="effect1_innerShadow_22220_102010" result="effect2_innerShadow_22220_102010"/>
</filter>
<clipPath id="bgblur_0_22220_102010_clip_path" transform="translate(4 4)"><path d="M0 20C0 8.95431 8.95431 0 20 0H139C150.046 0 159 8.95431 159 20C159 31.0457 150.046 40 139 40H20C8.95431 40 0 31.0457 0 20Z"/>
</clipPath></defs>
</svg>
''',
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  DraggableScrollableSheet(
                    initialChildSize: 0.34,
                    minChildSize: 0.34,
                    maxChildSize: 0.85,
                    snap: true,
                    snapSizes: [0.34, 0.6, 0.85],
                    controller: _sheetController,
                    builder: (context, scrollController) {
                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.textWhiteColor,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16.r),
                          ),
                        ),
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              10.verticalSpace,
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
                              24.verticalSpace,
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                ),
                                child: _actionItems(),
                              ),
                              24.verticalSpace,
                              _commonDetailView(),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _actionItems() =>
      tourDetailsData?.typeOfTour == "in_person"
          ? Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InviteGuestView(tourId: widget.tourId),
                      ),
                    );
                  },
                  child: SvgPicture.string(
                    '''<svg width="129" height="42" viewBox="0 0 129 42" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="129" height="42" rx="12" fill="#F6F7F8"/>
<path d="M20.4993 15.167V26.8337M14.666 21.0003H26.3327" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M34.0703 15.5234H35.6406V27H34.0703V15.5234ZM37.9844 18.6328H39.3203V19.8203C39.7161 19.3307 40.1354 18.9792 40.5781 18.7656C41.0208 18.5521 41.513 18.4453 42.0547 18.4453C43.2422 18.4453 44.0443 18.8594 44.4609 19.6875C44.6901 20.1406 44.8047 20.7891 44.8047 21.6328V27H43.375V21.7266C43.375 21.2161 43.2995 20.8047 43.1484 20.4922C42.8984 19.9714 42.4453 19.7109 41.7891 19.7109C41.4557 19.7109 41.1823 19.7448 40.9688 19.8125C40.5833 19.9271 40.2448 20.1562 39.9531 20.5C39.7188 20.776 39.5651 21.0625 39.4922 21.3594C39.4245 21.651 39.3906 22.0703 39.3906 22.6172V27H37.9844V18.6328ZM47.5781 18.6328L49.8125 25.4453L52.1484 18.6328H53.6875L50.5312 27H49.0312L45.9453 18.6328H47.5781ZM54.8906 18.6719H56.3203V27H54.8906V18.6719ZM54.8906 15.5234H56.3203V17.1172H54.8906V15.5234ZM58.7344 16.2969H60.1562V18.6328H61.4922V19.7812H60.1562V25.2422C60.1562 25.5339 60.2552 25.7292 60.4531 25.8281C60.5625 25.8854 60.7448 25.9141 61 25.9141C61.0677 25.9141 61.1406 25.9141 61.2188 25.9141C61.2969 25.9089 61.388 25.901 61.4922 25.8906V27C61.3307 27.0469 61.1615 27.0807 60.9844 27.1016C60.8125 27.1224 60.625 27.1328 60.4219 27.1328C59.7656 27.1328 59.3203 26.9661 59.0859 26.6328C58.8516 26.2943 58.7344 25.8568 58.7344 25.3203V19.7812H57.6016V18.6328H58.7344V16.2969ZM66.3906 18.4453C66.9844 18.4453 67.5599 18.5859 68.1172 18.8672C68.6745 19.1432 69.099 19.5026 69.3906 19.9453C69.6719 20.3672 69.8594 20.8594 69.9531 21.4219C70.0365 21.8073 70.0781 22.4219 70.0781 23.2656H63.9453C63.9714 24.1146 64.1719 24.7969 64.5469 25.3125C64.9219 25.8229 65.5026 26.0781 66.2891 26.0781C67.0234 26.0781 67.6094 25.8359 68.0469 25.3516C68.2969 25.0703 68.474 24.7448 68.5781 24.375H69.9609C69.9245 24.6823 69.8021 25.026 69.5938 25.4062C69.3906 25.7812 69.1615 26.0885 68.9062 26.3281C68.4792 26.7448 67.9505 27.026 67.3203 27.1719C66.9818 27.2552 66.599 27.2969 66.1719 27.2969C65.1302 27.2969 64.2474 26.9193 63.5234 26.1641C62.7995 25.4036 62.4375 24.3411 62.4375 22.9766C62.4375 21.6328 62.8021 20.5417 63.5312 19.7031C64.2604 18.8646 65.2135 18.4453 66.3906 18.4453ZM68.6328 22.1484C68.5755 21.5391 68.4427 21.0521 68.2344 20.6875C67.849 20.0104 67.2057 19.6719 66.3047 19.6719C65.6589 19.6719 65.1172 19.9062 64.6797 20.375C64.2422 20.8385 64.0104 21.4297 63.9844 22.1484H68.6328ZM81.4141 15.2266C82.4922 15.2266 83.4245 15.4349 84.2109 15.8516C85.3516 16.4505 86.0495 17.5 86.3047 19H84.7656C84.5781 18.1615 84.1901 17.5521 83.6016 17.1719C83.013 16.7865 82.2708 16.5938 81.375 16.5938C80.3125 16.5938 79.4167 16.9922 78.6875 17.7891C77.9635 18.5859 77.6016 19.7734 77.6016 21.3516C77.6016 22.7161 77.901 23.8281 78.5 24.6875C79.099 25.5417 80.0755 25.9688 81.4297 25.9688C82.4661 25.9688 83.3229 25.6693 84 25.0703C84.6823 24.4661 85.0312 23.4922 85.0469 22.1484H81.4531V20.8594H86.4922V27H85.4922L85.1172 25.5234C84.5911 26.1016 84.125 26.5026 83.7188 26.7266C83.0365 27.112 82.1693 27.3047 81.1172 27.3047C79.7578 27.3047 78.5885 26.8646 77.6094 25.9844C76.5417 24.8802 76.0078 23.3646 76.0078 21.4375C76.0078 19.5156 76.5286 17.987 77.5703 16.8516C78.5599 15.7682 79.8411 15.2266 81.4141 15.2266ZM90.125 18.6328V24.1875C90.125 24.6146 90.1927 24.9635 90.3281 25.2344C90.5781 25.7344 91.0443 25.9844 91.7266 25.9844C92.7057 25.9844 93.3724 25.5469 93.7266 24.6719C93.9193 24.2031 94.0156 23.5599 94.0156 22.7422V18.6328H95.4219V27H94.0938L94.1094 25.7656C93.9271 26.0833 93.7005 26.3516 93.4297 26.5703C92.8932 27.0078 92.2422 27.2266 91.4766 27.2266C90.2839 27.2266 89.4714 26.8281 89.0391 26.0312C88.8047 25.6042 88.6875 25.0339 88.6875 24.3203V18.6328H90.125ZM101.109 18.4453C101.703 18.4453 102.279 18.5859 102.836 18.8672C103.393 19.1432 103.818 19.5026 104.109 19.9453C104.391 20.3672 104.578 20.8594 104.672 21.4219C104.755 21.8073 104.797 22.4219 104.797 23.2656H98.6641C98.6901 24.1146 98.8906 24.7969 99.2656 25.3125C99.6406 25.8229 100.221 26.0781 101.008 26.0781C101.742 26.0781 102.328 25.8359 102.766 25.3516C103.016 25.0703 103.193 24.7448 103.297 24.375H104.68C104.643 24.6823 104.521 25.026 104.312 25.4062C104.109 25.7812 103.88 26.0885 103.625 26.3281C103.198 26.7448 102.669 27.026 102.039 27.1719C101.701 27.2552 101.318 27.2969 100.891 27.2969C99.849 27.2969 98.9661 26.9193 98.2422 26.1641C97.5182 25.4036 97.1562 24.3411 97.1562 22.9766C97.1562 21.6328 97.5208 20.5417 98.25 19.7031C98.9792 18.8646 99.9323 18.4453 101.109 18.4453ZM103.352 22.1484C103.294 21.5391 103.161 21.0521 102.953 20.6875C102.568 20.0104 101.924 19.6719 101.023 19.6719C100.378 19.6719 99.8359 19.9062 99.3984 20.375C98.9609 20.8385 98.7292 21.4297 98.7031 22.1484H103.352ZM107.367 24.375C107.409 24.8438 107.526 25.2031 107.719 25.4531C108.073 25.9062 108.688 26.1328 109.562 26.1328C110.083 26.1328 110.542 26.0208 110.938 25.7969C111.333 25.5677 111.531 25.2161 111.531 24.7422C111.531 24.3828 111.372 24.1094 111.055 23.9219C110.852 23.8073 110.451 23.6745 109.852 23.5234L108.734 23.2422C108.021 23.0651 107.495 22.8672 107.156 22.6484C106.552 22.2682 106.25 21.7422 106.25 21.0703C106.25 20.2786 106.534 19.638 107.102 19.1484C107.674 18.6589 108.443 18.4141 109.406 18.4141C110.667 18.4141 111.576 18.7839 112.133 19.5234C112.482 19.9922 112.651 20.4974 112.641 21.0391H111.312C111.286 20.7214 111.174 20.4323 110.977 20.1719C110.654 19.8021 110.094 19.6172 109.297 19.6172C108.766 19.6172 108.362 19.7188 108.086 19.9219C107.815 20.125 107.68 20.3932 107.68 20.7266C107.68 21.0911 107.859 21.3828 108.219 21.6016C108.427 21.7318 108.734 21.8464 109.141 21.9453L110.07 22.1719C111.081 22.4167 111.758 22.6536 112.102 22.8828C112.648 23.2422 112.922 23.8073 112.922 24.5781C112.922 25.3229 112.638 25.9661 112.07 26.5078C111.508 27.0495 110.648 27.3203 109.492 27.3203C108.247 27.3203 107.365 27.0391 106.844 26.4766C106.328 25.9089 106.052 25.2083 106.016 24.375H107.367ZM114.812 16.2969H116.234V18.6328H117.57V19.7812H116.234V25.2422C116.234 25.5339 116.333 25.7292 116.531 25.8281C116.641 25.8854 116.823 25.9141 117.078 25.9141C117.146 25.9141 117.219 25.9141 117.297 25.9141C117.375 25.9089 117.466 25.901 117.57 25.8906V27C117.409 27.0469 117.24 27.0807 117.062 27.1016C116.891 27.1224 116.703 27.1328 116.5 27.1328C115.844 27.1328 115.398 26.9661 115.164 26.6328C114.93 26.2943 114.812 25.8568 114.812 25.3203V19.7812H113.68V18.6328H114.812V16.2969Z" fill="#001D3D"/>
</svg>
''',
                    height: 42.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    openGoogleMapsDirections(
                      [
                        (tourDetailsData?.property?.latitude ?? 0.0).toString(),
                        (tourDetailsData?.property?.longitude ?? 0.0)
                            .toString(),
                      ].join(','),
                    );
                  },
                  child: SvgPicture.string(
                    '''<svg width="108" height="42" viewBox="0 0 108 42" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="108" height="42" rx="12" fill="#F6F7F8"/>
<path d="M13.8906 25.6733C14.4787 26.407 15.0776 27.3296 15.391 27.8868C15.7727 28.6113 15.931 29.1004 16.2149 29.9765C16.3809 30.4564 16.5392 30.6019 16.8712 30.6019C17.2343 30.6019 17.4003 30.3573 17.5276 29.9765C17.7929 29.1546 17.9977 28.5292 18.322 27.9333C19.5726 25.5805 21.6114 23.9087 22.7595 21.6178C22.7595 21.6178 23.5152 20.2185 23.5152 18.2589C23.5152 16.4324 22.7704 15.1631 22.7704 15.1631L13.8953 25.6888L13.8906 25.6733Z" fill="#34A853"/>
<path d="M10.882 21.3711C11.5972 22.9964 12.9611 24.4204 13.892 25.6742L18.8261 19.8386C18.8261 19.8386 18.1295 20.7488 16.8711 20.7488C15.4685 20.7488 14.3265 19.6343 14.3265 18.2257C14.3265 17.2568 14.9052 16.585 14.9052 16.585C11.2745 17.1236 11.4762 18.0013 10.8711 21.368L10.882 21.3711Z" fill="#FBBC04"/>
<path d="M18.8874 11.8926C20.532 12.4204 21.9285 13.5334 22.7663 15.1587L18.8253 19.8488C18.8253 19.8488 19.404 19.1739 19.404 18.208C19.404 16.77 18.1876 15.6849 16.8749 15.6849C15.629 15.6849 14.9199 16.5843 14.9199 16.5843C15.2225 15.897 18.3489 12.1263 18.892 11.8941L18.8874 11.8926Z" fill="#4285F4"/>
<path d="M11.7812 13.9562C12.7619 12.7922 14.481 11.5879 16.855 11.5879C18.0016 11.5879 18.872 11.8913 18.872 11.8913L14.9155 16.5814C14.6486 16.437 12.045 14.4144 11.7812 13.95V13.9562Z" fill="#1A73E8"/>
<path d="M10.8814 21.3707C10.8814 21.3707 10.2344 20.089 10.2344 18.2439C10.2344 16.4948 10.9202 14.9623 11.786 13.9717L14.9202 16.6031L10.886 21.3707H10.8814Z" fill="#EA4335"/>
<path d="M34.625 25.6719C35.151 25.6719 35.5833 25.6172 35.9219 25.5078C36.526 25.3047 37.0208 24.9141 37.4062 24.3359C37.7135 23.8724 37.9349 23.2786 38.0703 22.5547C38.1484 22.1224 38.1875 21.7214 38.1875 21.3516C38.1875 19.9297 37.9036 18.8255 37.3359 18.0391C36.7734 17.2526 35.8646 16.8594 34.6094 16.8594H31.8516V25.6719H34.625ZM30.2891 15.5234H34.9375C36.5156 15.5234 37.7396 16.0833 38.6094 17.2031C39.3854 18.2135 39.7734 19.5078 39.7734 21.0859C39.7734 22.3047 39.5443 23.4062 39.0859 24.3906C38.2786 26.1302 36.8906 27 34.9219 27H30.2891V15.5234ZM41.5938 18.6719H43.0234V27H41.5938V18.6719ZM41.5938 15.5234H43.0234V17.1172H41.5938V15.5234ZM45.1953 18.6328H46.5312V20.0781C46.6406 19.7969 46.9089 19.4557 47.3359 19.0547C47.763 18.6484 48.2552 18.4453 48.8125 18.4453C48.8385 18.4453 48.8828 18.4479 48.9453 18.4531C49.0078 18.4583 49.1146 18.4688 49.2656 18.4844V19.9688C49.1823 19.9531 49.1042 19.9427 49.0312 19.9375C48.9635 19.9323 48.888 19.9297 48.8047 19.9297C48.0964 19.9297 47.5521 20.1589 47.1719 20.6172C46.7917 21.0703 46.6016 21.5938 46.6016 22.1875V27H45.1953V18.6328ZM53.9688 18.4453C54.5625 18.4453 55.138 18.5859 55.6953 18.8672C56.2526 19.1432 56.6771 19.5026 56.9688 19.9453C57.25 20.3672 57.4375 20.8594 57.5312 21.4219C57.6146 21.8073 57.6562 22.4219 57.6562 23.2656H51.5234C51.5495 24.1146 51.75 24.7969 52.125 25.3125C52.5 25.8229 53.0807 26.0781 53.8672 26.0781C54.6016 26.0781 55.1875 25.8359 55.625 25.3516C55.875 25.0703 56.0521 24.7448 56.1562 24.375H57.5391C57.5026 24.6823 57.3802 25.026 57.1719 25.4062C56.9688 25.7812 56.7396 26.0885 56.4844 26.3281C56.0573 26.7448 55.5286 27.026 54.8984 27.1719C54.5599 27.2552 54.1771 27.2969 53.75 27.2969C52.7083 27.2969 51.8255 26.9193 51.1016 26.1641C50.3776 25.4036 50.0156 24.3411 50.0156 22.9766C50.0156 21.6328 50.3802 20.5417 51.1094 19.7031C51.8385 18.8646 52.7917 18.4453 53.9688 18.4453ZM56.2109 22.1484C56.1536 21.5391 56.0208 21.0521 55.8125 20.6875C55.4271 20.0104 54.7839 19.6719 53.8828 19.6719C53.237 19.6719 52.6953 19.9062 52.2578 20.375C51.8203 20.8385 51.5885 21.4297 51.5625 22.1484H56.2109ZM62.6172 18.3906C63.5599 18.3906 64.3255 18.6198 64.9141 19.0781C65.5078 19.5365 65.8646 20.3255 65.9844 21.4453H64.6172C64.5339 20.9297 64.3438 20.5026 64.0469 20.1641C63.75 19.8203 63.2734 19.6484 62.6172 19.6484C61.7214 19.6484 61.0807 20.0859 60.6953 20.9609C60.4453 21.5286 60.3203 22.2292 60.3203 23.0625C60.3203 23.901 60.4974 24.6068 60.8516 25.1797C61.2057 25.7526 61.763 26.0391 62.5234 26.0391C63.1068 26.0391 63.5677 25.862 63.9062 25.5078C64.25 25.1484 64.487 24.6589 64.6172 24.0391H65.9844C65.8281 25.1484 65.4375 25.9609 64.8125 26.4766C64.1875 26.987 63.388 27.2422 62.4141 27.2422C61.3203 27.2422 60.4479 26.8438 59.7969 26.0469C59.1458 25.2448 58.8203 24.2448 58.8203 23.0469C58.8203 21.5781 59.1771 20.4349 59.8906 19.6172C60.6042 18.7995 61.513 18.3906 62.6172 18.3906ZM67.6719 16.2969H69.0938V18.6328H70.4297V19.7812H69.0938V25.2422C69.0938 25.5339 69.1927 25.7292 69.3906 25.8281C69.5 25.8854 69.6823 25.9141 69.9375 25.9141C70.0052 25.9141 70.0781 25.9141 70.1562 25.9141C70.2344 25.9089 70.3255 25.901 70.4297 25.8906V27C70.2682 27.0469 70.099 27.0807 69.9219 27.1016C69.75 27.1224 69.5625 27.1328 69.3594 27.1328C68.7031 27.1328 68.2578 26.9661 68.0234 26.6328C67.7891 26.2943 67.6719 25.8568 67.6719 25.3203V19.7812H66.5391V18.6328H67.6719V16.2969ZM71.8438 18.6719H73.2734V27H71.8438V18.6719ZM71.8438 15.5234H73.2734V17.1172H71.8438V15.5234ZM78.7266 26.0938C79.6589 26.0938 80.2969 25.7422 80.6406 25.0391C80.9896 24.3307 81.1641 23.5443 81.1641 22.6797C81.1641 21.8984 81.0391 21.263 80.7891 20.7734C80.3932 20.0026 79.7109 19.6172 78.7422 19.6172C77.8828 19.6172 77.2578 19.9453 76.8672 20.6016C76.4766 21.2578 76.2812 22.0495 76.2812 22.9766C76.2812 23.8672 76.4766 24.6094 76.8672 25.2031C77.2578 25.7969 77.8776 26.0938 78.7266 26.0938ZM78.7812 18.3906C79.8594 18.3906 80.7708 18.75 81.5156 19.4688C82.2604 20.1875 82.6328 21.2448 82.6328 22.6406C82.6328 23.9896 82.3047 25.1042 81.6484 25.9844C80.9922 26.8646 79.974 27.3047 78.5938 27.3047C77.4427 27.3047 76.5286 26.9167 75.8516 26.1406C75.1745 25.3594 74.8359 24.3125 74.8359 23C74.8359 21.5938 75.1927 20.474 75.9062 19.6406C76.6198 18.8073 77.5781 18.3906 78.7812 18.3906ZM84.3125 18.6328H85.6484V19.8203C86.0443 19.3307 86.4635 18.9792 86.9062 18.7656C87.349 18.5521 87.8411 18.4453 88.3828 18.4453C89.5703 18.4453 90.3724 18.8594 90.7891 19.6875C91.0182 20.1406 91.1328 20.7891 91.1328 21.6328V27H89.7031V21.7266C89.7031 21.2161 89.6276 20.8047 89.4766 20.4922C89.2266 19.9714 88.7734 19.7109 88.1172 19.7109C87.7839 19.7109 87.5104 19.7448 87.2969 19.8125C86.9115 19.9271 86.5729 20.1562 86.2812 20.5C86.0469 20.776 85.8932 21.0625 85.8203 21.3594C85.7526 21.651 85.7188 22.0703 85.7188 22.6172V27H84.3125V18.6328ZM94.0547 24.375C94.0964 24.8438 94.2135 25.2031 94.4062 25.4531C94.7604 25.9062 95.375 26.1328 96.25 26.1328C96.7708 26.1328 97.2292 26.0208 97.625 25.7969C98.0208 25.5677 98.2188 25.2161 98.2188 24.7422C98.2188 24.3828 98.0599 24.1094 97.7422 23.9219C97.5391 23.8073 97.138 23.6745 96.5391 23.5234L95.4219 23.2422C94.7083 23.0651 94.1823 22.8672 93.8438 22.6484C93.2396 22.2682 92.9375 21.7422 92.9375 21.0703C92.9375 20.2786 93.2214 19.638 93.7891 19.1484C94.362 18.6589 95.1302 18.4141 96.0938 18.4141C97.3542 18.4141 98.263 18.7839 98.8203 19.5234C99.1693 19.9922 99.3385 20.4974 99.3281 21.0391H98C97.974 20.7214 97.862 20.4323 97.6641 20.1719C97.3411 19.8021 96.7812 19.6172 95.9844 19.6172C95.4531 19.6172 95.0495 19.7188 94.7734 19.9219C94.5026 20.125 94.3672 20.3932 94.3672 20.7266C94.3672 21.0911 94.5469 21.3828 94.9062 21.6016C95.1146 21.7318 95.4219 21.8464 95.8281 21.9453L96.7578 22.1719C97.7682 22.4167 98.4453 22.6536 98.7891 22.8828C99.3359 23.2422 99.6094 23.8073 99.6094 24.5781C99.6094 25.3229 99.3255 25.9661 98.7578 26.5078C98.1953 27.0495 97.3359 27.3203 96.1797 27.3203C94.9349 27.3203 94.0521 27.0391 93.5312 26.4766C93.0156 25.9089 92.7396 25.2083 92.7031 24.375H94.0547Z" fill="#001D3D"/>
</svg>
''',
                    height: 42.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    openUber(
                      destLat:
                          (tourDetailsData?.property?.latitude ?? 0.0)
                              .toString(),
                      destLng:
                          (tourDetailsData?.property?.longitude ?? 0.0)
                              .toString(),
                    );
                  },
                  child: Image.asset(
                    "assets/image_icons/uber_icon.png",
                    height: 42.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          )
          : GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InviteGuestView(tourId: widget.tourId),
                ),
              );
            },
            child: SvgPicture.string(
              '''<svg width="361" height="42" viewBox="0 0 361 42" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="361" height="42" rx="12" fill="#F6F7F8"/>
<path d="M136.5 15.1667V26.8334M130.667 21.0001H142.333" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M150.07 15.5234H151.641V27H150.07V15.5234ZM153.984 18.6328H155.32V19.8203C155.716 19.3307 156.135 18.9792 156.578 18.7656C157.021 18.5521 157.513 18.4453 158.055 18.4453C159.242 18.4453 160.044 18.8594 160.461 19.6875C160.69 20.1406 160.805 20.7891 160.805 21.6328V27H159.375V21.7266C159.375 21.2161 159.299 20.8047 159.148 20.4922C158.898 19.9714 158.445 19.7109 157.789 19.7109C157.456 19.7109 157.182 19.7448 156.969 19.8125C156.583 19.9271 156.245 20.1562 155.953 20.5C155.719 20.776 155.565 21.0625 155.492 21.3594C155.424 21.651 155.391 22.0703 155.391 22.6172V27H153.984V18.6328ZM163.578 18.6328L165.812 25.4453L168.148 18.6328H169.688L166.531 27H165.031L161.945 18.6328H163.578ZM170.891 18.6719H172.32V27H170.891V18.6719ZM170.891 15.5234H172.32V17.1172H170.891V15.5234ZM174.734 16.2969H176.156V18.6328H177.492V19.7812H176.156V25.2422C176.156 25.5339 176.255 25.7292 176.453 25.8281C176.562 25.8854 176.745 25.9141 177 25.9141C177.068 25.9141 177.141 25.9141 177.219 25.9141C177.297 25.9089 177.388 25.901 177.492 25.8906V27C177.331 27.0469 177.161 27.0807 176.984 27.1016C176.812 27.1224 176.625 27.1328 176.422 27.1328C175.766 27.1328 175.32 26.9661 175.086 26.6328C174.852 26.2943 174.734 25.8568 174.734 25.3203V19.7812H173.602V18.6328H174.734V16.2969ZM182.391 18.4453C182.984 18.4453 183.56 18.5859 184.117 18.8672C184.674 19.1432 185.099 19.5026 185.391 19.9453C185.672 20.3672 185.859 20.8594 185.953 21.4219C186.036 21.8073 186.078 22.4219 186.078 23.2656H179.945C179.971 24.1146 180.172 24.7969 180.547 25.3125C180.922 25.8229 181.503 26.0781 182.289 26.0781C183.023 26.0781 183.609 25.8359 184.047 25.3516C184.297 25.0703 184.474 24.7448 184.578 24.375H185.961C185.924 24.6823 185.802 25.026 185.594 25.4062C185.391 25.7812 185.161 26.0885 184.906 26.3281C184.479 26.7448 183.951 27.026 183.32 27.1719C182.982 27.2552 182.599 27.2969 182.172 27.2969C181.13 27.2969 180.247 26.9193 179.523 26.1641C178.799 25.4036 178.438 24.3411 178.438 22.9766C178.438 21.6328 178.802 20.5417 179.531 19.7031C180.26 18.8646 181.214 18.4453 182.391 18.4453ZM184.633 22.1484C184.576 21.5391 184.443 21.0521 184.234 20.6875C183.849 20.0104 183.206 19.6719 182.305 19.6719C181.659 19.6719 181.117 19.9062 180.68 20.375C180.242 20.8385 180.01 21.4297 179.984 22.1484H184.633ZM197.414 15.2266C198.492 15.2266 199.424 15.4349 200.211 15.8516C201.352 16.4505 202.049 17.5 202.305 19H200.766C200.578 18.1615 200.19 17.5521 199.602 17.1719C199.013 16.7865 198.271 16.5938 197.375 16.5938C196.312 16.5938 195.417 16.9922 194.688 17.7891C193.964 18.5859 193.602 19.7734 193.602 21.3516C193.602 22.7161 193.901 23.8281 194.5 24.6875C195.099 25.5417 196.076 25.9688 197.43 25.9688C198.466 25.9688 199.323 25.6693 200 25.0703C200.682 24.4661 201.031 23.4922 201.047 22.1484H197.453V20.8594H202.492V27H201.492L201.117 25.5234C200.591 26.1016 200.125 26.5026 199.719 26.7266C199.036 27.112 198.169 27.3047 197.117 27.3047C195.758 27.3047 194.589 26.8646 193.609 25.9844C192.542 24.8802 192.008 23.3646 192.008 21.4375C192.008 19.5156 192.529 17.987 193.57 16.8516C194.56 15.7682 195.841 15.2266 197.414 15.2266ZM206.125 18.6328V24.1875C206.125 24.6146 206.193 24.9635 206.328 25.2344C206.578 25.7344 207.044 25.9844 207.727 25.9844C208.706 25.9844 209.372 25.5469 209.727 24.6719C209.919 24.2031 210.016 23.5599 210.016 22.7422V18.6328H211.422V27H210.094L210.109 25.7656C209.927 26.0833 209.701 26.3516 209.43 26.5703C208.893 27.0078 208.242 27.2266 207.477 27.2266C206.284 27.2266 205.471 26.8281 205.039 26.0312C204.805 25.6042 204.688 25.0339 204.688 24.3203V18.6328H206.125ZM217.109 18.4453C217.703 18.4453 218.279 18.5859 218.836 18.8672C219.393 19.1432 219.818 19.5026 220.109 19.9453C220.391 20.3672 220.578 20.8594 220.672 21.4219C220.755 21.8073 220.797 22.4219 220.797 23.2656H214.664C214.69 24.1146 214.891 24.7969 215.266 25.3125C215.641 25.8229 216.221 26.0781 217.008 26.0781C217.742 26.0781 218.328 25.8359 218.766 25.3516C219.016 25.0703 219.193 24.7448 219.297 24.375H220.68C220.643 24.6823 220.521 25.026 220.312 25.4062C220.109 25.7812 219.88 26.0885 219.625 26.3281C219.198 26.7448 218.669 27.026 218.039 27.1719C217.701 27.2552 217.318 27.2969 216.891 27.2969C215.849 27.2969 214.966 26.9193 214.242 26.1641C213.518 25.4036 213.156 24.3411 213.156 22.9766C213.156 21.6328 213.521 20.5417 214.25 19.7031C214.979 18.8646 215.932 18.4453 217.109 18.4453ZM219.352 22.1484C219.294 21.5391 219.161 21.0521 218.953 20.6875C218.568 20.0104 217.924 19.6719 217.023 19.6719C216.378 19.6719 215.836 19.9062 215.398 20.375C214.961 20.8385 214.729 21.4297 214.703 22.1484H219.352ZM223.367 24.375C223.409 24.8438 223.526 25.2031 223.719 25.4531C224.073 25.9062 224.688 26.1328 225.562 26.1328C226.083 26.1328 226.542 26.0208 226.938 25.7969C227.333 25.5677 227.531 25.2161 227.531 24.7422C227.531 24.3828 227.372 24.1094 227.055 23.9219C226.852 23.8073 226.451 23.6745 225.852 23.5234L224.734 23.2422C224.021 23.0651 223.495 22.8672 223.156 22.6484C222.552 22.2682 222.25 21.7422 222.25 21.0703C222.25 20.2786 222.534 19.638 223.102 19.1484C223.674 18.6589 224.443 18.4141 225.406 18.4141C226.667 18.4141 227.576 18.7839 228.133 19.5234C228.482 19.9922 228.651 20.4974 228.641 21.0391H227.312C227.286 20.7214 227.174 20.4323 226.977 20.1719C226.654 19.8021 226.094 19.6172 225.297 19.6172C224.766 19.6172 224.362 19.7188 224.086 19.9219C223.815 20.125 223.68 20.3932 223.68 20.7266C223.68 21.0911 223.859 21.3828 224.219 21.6016C224.427 21.7318 224.734 21.8464 225.141 21.9453L226.07 22.1719C227.081 22.4167 227.758 22.6536 228.102 22.8828C228.648 23.2422 228.922 23.8073 228.922 24.5781C228.922 25.3229 228.638 25.9661 228.07 26.5078C227.508 27.0495 226.648 27.3203 225.492 27.3203C224.247 27.3203 223.365 27.0391 222.844 26.4766C222.328 25.9089 222.052 25.2083 222.016 24.375H223.367ZM230.812 16.2969H232.234V18.6328H233.57V19.7812H232.234V25.2422C232.234 25.5339 232.333 25.7292 232.531 25.8281C232.641 25.8854 232.823 25.9141 233.078 25.9141C233.146 25.9141 233.219 25.9141 233.297 25.9141C233.375 25.9089 233.466 25.901 233.57 25.8906V27C233.409 27.0469 233.24 27.0807 233.062 27.1016C232.891 27.1224 232.703 27.1328 232.5 27.1328C231.844 27.1328 231.398 26.9661 231.164 26.6328C230.93 26.2943 230.812 25.8568 230.812 25.3203V19.7812H229.68V18.6328H230.812V16.2969Z" fill="#001D3D"/>
</svg>
''',
              height: 42.h,
              fit: BoxFit.contain,
            ),
          );

  Widget _startedCancelledCompletedView() => SingleChildScrollView(
    child: Column(
      children: [
        if (tourDetailsData?.hasAgentArrived == true &&
            tourDetailsData?.propertyScheduleStatus !=
                PropertyScheduleStatus.completed &&
            tourDetailsData?.propertyScheduleStatus !=
                PropertyScheduleStatus.started &&
            tourDetailsData?.propertyScheduleStatus !=
                PropertyScheduleStatus.cancelled) ...[
          24.verticalSpace,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _arrivalPinView(),
          ),
          32.verticalSpace,
        ] else
          24.verticalSpace,
        if (tourDetailsData?.propertyScheduleStatus ==
                PropertyScheduleStatus.started ||
            tourDetailsData?.propertyScheduleStatus ==
                PropertyScheduleStatus.completed)
          Padding(
            padding: const EdgeInsets.only(bottom: 40.0),
            child: _howWasYourTour(),
          ),
        if (tourDetailsData?.propertyScheduleStatus ==
            PropertyScheduleStatus.completed)
          Padding(
            padding: const EdgeInsets.only(bottom: 32.0),
            child: _ratingView(),
          ),
        _commonDetailView(),
      ],
    ),
  );

  Widget _arrivalPinView() => Column(
    children: [
      Text(
        AppLocalizations.of(context).scheduleTourStartPropertyTourSafely,
        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
      ),
      20.verticalSpace,
      Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child:
                tourDetailsData?.property?.thumbnailUrl == null
                    ? Image.asset(
                      ImagePath.propertyTempImage,
                      height: 132.h,
                      width: 144.w,
                      fit: BoxFit.cover,
                    )
                    : AppCacheImage(
                      url: tourDetailsData?.property?.thumbnailUrl!,
                      height: 132.h,
                      width: 144.w,
                      fit: BoxFit.cover,
                    ),
          ),
          24.horizontalSpace,
          Expanded(
            child: Column(
              children: [
                Text(
                  AppLocalizations.of(context).scheduleTourPinSecurityNote,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                    textHeight: 25 / 16,
                  ),
                ),
                20.verticalSpace,
                AppCommonButton(
                  backgroundColor: Color(0xFFEAF2FF),
                  borderColor: Colors.transparent,
                  height: 40.h,
                  width: double.infinity,
                  fontStyle: AppTextStyleSU.semiBold20(AppColors.primaryText),
                  text: "PIN: ${tourDetailsData?.verificationCode ?? ''}",
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  Widget _commonDetailView() {
    final List<dynamic> addressParts =
        [
          tourDetailsData?.property?.address,
          tourDetailsData?.property?.city,
        ].where((e) => e != null && e.trim().isNotEmpty).toList();
    final address = addressParts.join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            AppLocalizations.of(context).scheduleTourDetailsTitle,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        24.verticalSpace,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              SvgPicture.string(
                tourDetailsData?.typeOfTour == "in_person"
                    ? '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.00038 11.25C6.62282 11.25 4.50847 12.398 3.16237 14.1795C2.87265 14.5629 2.7278 14.7546 2.73253 15.0137C2.7362 15.2139 2.8619 15.4664 3.0194 15.59C3.22327 15.75 3.50578 15.75 4.0708 15.75H13.93C14.495 15.75 14.7775 15.75 14.9814 15.59C15.1389 15.4664 15.2646 15.2139 15.2682 15.0137C15.273 14.7546 15.1281 14.5629 14.8384 14.1795C13.4923 12.398 11.3779 11.25 9.00038 11.25Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.00038 9C10.8643 9 12.3754 7.48896 12.3754 5.625C12.3754 3.76104 10.8643 2.25 9.00038 2.25C7.13642 2.25 5.62538 3.76104 5.62538 5.625C5.62538 7.48896 7.13642 9 9.00038 9Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''
                    : '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_35098_162451)">
<path d="M17 9C17 13.4183 13.4183 17 9 17C7.93587 17 6.92027 16.7922 5.99155 16.4151C5.8138 16.3429 5.72493 16.3068 5.65308 16.2907C5.58281 16.2749 5.5308 16.2692 5.45878 16.2691C5.38516 16.2691 5.30497 16.2825 5.14458 16.3092L1.98201 16.8363C1.65083 16.8915 1.48524 16.9191 1.3655 16.8678C1.2607 16.8228 1.17718 16.7393 1.13223 16.6345C1.08087 16.5148 1.10847 16.3492 1.16367 16.018L1.69076 12.8554C1.71749 12.695 1.73086 12.6148 1.73085 12.5412C1.73084 12.4692 1.72508 12.4172 1.70933 12.3469C1.69323 12.2751 1.65713 12.1862 1.58494 12.0085C1.20777 11.0797 1 10.0641 1 9C1 4.58172 4.58172 1 9 1C13.4183 1 17 4.58172 17 9Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11 9.5L12.445 10.463C13.13 10.92 13.472 11.148 13.735 11.007C14 10.865 14 10.454 14 9.631V8.37C14 7.547 14 7.136 13.736 6.994C13.472 6.854 13.13 7.081 12.446 7.537L11 8.5M11 9.5V8.5M11 9.5C11 10.435 11 10.902 10.799 11.25C10.6674 11.478 10.478 11.6674 10.25 11.799C9.902 12 9.435 12 8.5 12H8C6.586 12 5.879 12 5.44 11.56C5 11.122 5 10.415 5 9C5 7.585 5 6.879 5.44 6.44C5.878 6 6.585 6 8 6H8.5C9.435 6 9.902 6 10.25 6.201C10.478 6.33265 10.6674 6.52199 10.799 6.75C11 7.098 11 7.565 11 8.5" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_35098_162451">
<rect width="18" height="18" fill="white"/>
</clipPath>
</defs>
</svg>
''',
              ),
              8.horizontalSpace,
              Text(
                tourDetailsData?.typeOfTour == "in_person"
                    ? AppLocalizations.of(context).scheduleTourInPersonTour
                    : AppLocalizations.of(context).scheduleTourVirtualTour,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
            ],
          ),
        ),
        16.verticalSpace,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SvgPicture.string(
                '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9 1.6875C6.20508 1.6875 3.9375 3.84574 3.9375 6.50391C3.9375 9.5625 7.3125 14.4095 8.55176 16.0836C8.6032 16.1543 8.67062 16.2118 8.74852 16.2515C8.82642 16.2911 8.91259 16.3118 9 16.3118C9.08741 16.3118 9.17358 16.2911 9.25148 16.2515C9.32938 16.2118 9.3968 16.1543 9.44824 16.0836C10.6875 14.4102 14.0625 9.56496 14.0625 6.50391C14.0625 3.84574 11.7949 1.6875 9 1.6875Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9 8.4375C9.93198 8.4375 10.6875 7.68198 10.6875 6.75C10.6875 5.81802 9.93198 5.0625 9 5.0625C8.06802 5.0625 7.3125 5.81802 7.3125 6.75C7.3125 7.68198 8.06802 8.4375 9 8.4375Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                fit: BoxFit.fitWidth,
                color: AppColors.primaryText,
              ),
              8.horizontalSpace,
              Expanded(
                child: Text(
                  address,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        16.verticalSpace,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              SvgPicture.string(
                '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.75 6.6H2.25M15.75 6.6V12.9C15.75 14.1601 15.75 14.7902 15.5048 15.2715C15.289 15.6948 14.9448 16.039 14.5215 16.2548C14.0402 16.5 13.4101 16.5 12.15 16.5H5.85C4.58988 16.5 3.95982 16.5 3.47852 16.2548C3.05516 16.039 2.71095 15.6948 2.49524 15.2715C2.25 14.7902 2.25 14.1601 2.25 12.9V6.6M15.75 6.6C15.75 5.33988 15.75 4.70982 15.5048 4.22852C15.289 3.80516 14.9448 3.46095 14.5215 3.24524C14.0402 3 13.4101 3 12.15 3H5.85C4.58988 3 3.95982 3 3.47852 3.24524C3.05516 3.46095 2.71095 3.80516 2.49524 4.22852C2.25 4.70982 2.25 5.33988 2.25 6.6M12 1.5V3M6 1.5V3" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.25 9.33301C5.37681 9.33301 5.46969 9.37268 5.5498 9.45215C5.62859 9.53039 5.66788 9.62191 5.66699 9.74805C5.66599 9.87731 5.62535 9.97117 5.54688 10.0508C5.47105 10.1277 5.3807 10.1675 5.25195 10.167H5.25C5.12168 10.167 5.03 10.1269 4.95215 10.0488C4.87362 9.97002 4.83331 9.87728 4.83301 9.74902C4.83275 9.62215 4.87243 9.53066 4.95117 9.45215C5.03067 9.37292 5.12309 9.33301 5.25 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
<path d="M9 9.33301C9.12681 9.33301 9.21969 9.37268 9.2998 9.45215C9.37859 9.53039 9.41788 9.62191 9.41699 9.74805C9.41599 9.87731 9.37535 9.97117 9.29688 10.0508C9.22105 10.1277 9.1307 10.1675 9.00195 10.167H9C8.87168 10.167 8.78 10.1269 8.70215 10.0488C8.62362 9.97002 8.58331 9.87728 8.58301 9.74902C8.58275 9.62215 8.62243 9.53066 8.70117 9.45215C8.78067 9.37292 8.87309 9.33301 9 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
<path d="M12.75 9.33301C12.8768 9.33301 12.9697 9.37268 13.0498 9.45215C13.1286 9.53039 13.1679 9.62191 13.167 9.74805C13.166 9.87731 13.1254 9.97117 13.0469 10.0508C12.971 10.1277 12.8807 10.1675 12.752 10.167H12.75C12.6217 10.167 12.53 10.1269 12.4521 10.0488C12.3736 9.97002 12.3333 9.87728 12.333 9.74902C12.3327 9.62215 12.3724 9.53066 12.4512 9.45215C12.5307 9.37292 12.6231 9.33301 12.75 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
</svg>
''',
              ),
              8.horizontalSpace,
              Text(
                DateFormat("EEEE, MMMM d, y").format(tourDetailsData!.date!),
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
            ],
          ),
        ),
        16.verticalSpace,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              SvgPicture.string(
                '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_35098_162468)">
<path d="M9 4.5V9L12 10.5M16.5 9C16.5 13.1421 13.1421 16.5 9 16.5C4.85786 16.5 1.5 13.1421 1.5 9C1.5 4.85786 4.85786 1.5 9 1.5C13.1421 1.5 16.5 4.85786 16.5 9Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_35098_162468">
<rect width="18" height="18" fill="white"/>
</clipPath>
</defs>
</svg>
''',
              ),
              8.horizontalSpace,
              Text(
                "${DateFormat("h:mm a").format(tourDetailsData!.date!)} (Local Time)",
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
            ],
          ),
        ),
        24.verticalSpace,
        GestureDetector(
          onTap:
              () => NavigationService.navigateTo(
                AppRoutes.propertyDetailsView,
                arguments: {'id': widget.propertyId},
              ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16.0),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.fieldBorderColor),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child:
                      tourDetailsData?.property?.thumbnailUrl == null
                          ? Image.asset(
                            ImagePath.propertyTempImage,
                            height: 72.h,
                            width: 116.w,
                            fit: BoxFit.cover,
                          )
                          : AppCacheImage(
                            url: tourDetailsData?.property?.thumbnailUrl!,
                            height: 72.h,
                            width: 116.w,
                            fit: BoxFit.cover,
                          ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context).scheduleTourPropertyDetails,
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    ),
                  ),
                ),
                SvgIcon(
                  assetPath: ImagePath.arrowRightIcon,
                  height: 12.h,
                  width: 7.w,
                ),
                8.horizontalSpace,
              ],
            ),
          ),
        ),
        32.verticalSpace,
        _meetTheAgent(),
        32.verticalSpace,
        BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
          builder: (context, state) {
            return Column(
              children: [
                if (state
                        .similarPropertiesResponse
                        ?.data
                        ?.similarProperties
                        ?.isNotEmpty ==
                    true)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Align(
                      alignment: AlignmentGeometry.centerLeft,
                      child: Text(
                        AppLocalizations.of(context).scheduleTourSimilarUnits,
                        style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      ),
                    ),
                  ),
                if (state
                        .similarPropertiesResponse
                        ?.data
                        ?.similarProperties
                        ?.isNotEmpty ==
                    true)
                  24.verticalSpace,
                if (state
                        .similarPropertiesResponse
                        ?.data
                        ?.similarProperties
                        ?.isNotEmpty ==
                    true)
                  _similarUnits(state),
                140.verticalSpace,
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _meetTheAgent() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourMeetTheAgent,
          style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
        ),
        24.verticalSpace,
        Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => ProfileScreen(
                          userId: tourDetailsData?.agent?.id,
                          userName: tourDetailsData?.agent?.name,
                        ),
                  ),
                );
              },
              child: Stack(
                children: [
                  Container(
                    height: 120.h,
                    width: 120.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // Load the agent avatar from the API `image`; fall back to
                      // the placeholder asset when it's missing.
                      image: DecorationImage(
                        image:
                            (tourDetailsData?.agent?.image?.isNotEmpty == true)
                                ? NetworkImage(tourDetailsData!.agent!.image!)
                                : AssetImage(ImagePath.profileImage1)
                                    as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // Blue verified tick only when the agent is verified.
                  if (tourDetailsData?.agent?.isVerified == true)
                    Positioned(
                      bottom: 10,
                      right: 4,
                      child: SvgIcon(
                        assetPath: ImagePath.verifiedBlueIcon,
                        height: 24.h,
                        width: 24.w,
                      ),
                    ),
                ],
              ),
            ),
            16.horizontalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                22.verticalSpace,
                Text(
                  tourDetailsData?.agent?.name ?? '',
                  style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
                ),
                8.verticalSpace,
                GestureDetector(
                  onTap: _openChatWithAgent,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 11.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backButtonBGColor,
                      borderRadius: BorderRadius.circular(50.r),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          ImagePath.chatBottomIcon,
                          height: 21.h,
                          width: 21.w,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primaryColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        11.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).scheduleTourChat,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        32.verticalSpace,
        IntrinsicHeight(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => ProfileScreen(
                              isReviews: true,
                              userId: tourDetailsData?.agent?.id,
                              userName: tourDetailsData?.agent?.name,
                            ),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Text(
                        "4.7",
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                      8.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        textBaseline: TextBaseline.ideographic,
                        children: [
                          SvgPicture.string(
                            '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.35742 0.987305C7.61541 0.404412 8.38459 0.404412 8.64258 0.987305L10.0498 4.16797C10.3085 4.75291 10.8466 5.1684 11.4824 5.24707L14.8174 5.65918C15.3937 5.73044 15.6939 6.52581 15.2119 6.99121L12.7461 9.36914C12.287 9.81193 12.0868 10.4642 12.2061 11.0908L12.8613 14.5264C12.9939 15.2225 12.3061 15.6348 11.8242 15.3535L8.89355 13.6436C8.33923 13.3199 7.66077 13.3199 7.10645 13.6436L4.17578 15.3535C3.69395 15.6348 3.00606 15.2225 3.13867 14.5264L3.79395 11.0908C3.91315 10.4642 3.71298 9.81193 3.25391 9.36914L0.788086 6.99121C0.306062 6.5258 0.606334 5.73044 1.18262 5.65918L4.51758 5.24707C5.15338 5.1684 5.6915 4.75291 5.9502 4.16797L7.35742 0.987305Z" stroke="#6A7282" stroke-width="1.1"/>
</svg>
''',
                          ),
                          4.horizontalSpace,
                          Padding(
                            padding: const EdgeInsets.only(top: 3.0),
                            child: Text(
                              AppLocalizations.of(context).scheduleTourRating,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12),
                width: 1,
                color: AppColors.lightGrayBorderColor,
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => ProfileScreen(
                              isTours: true,
                              userId: tourDetailsData?.agent?.id,
                              userName: tourDetailsData?.agent?.name,
                            ),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Text(
                        "1358",
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                      8.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgPicture.string(
                            '''<svg width="15" height="16" viewBox="0 0 15 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2 15.5V5C2 2.879 2 1.81775 2.65925 1.15925C3.31775 0.5 4.379 0.5 6.5 0.5H8C10.121 0.5 11.1823 0.5 11.8408 1.15925C12.5 1.81775 12.5 2.879 12.5 5V15.5H2Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M0.5 15.5H14M7.25 2.75V8.75M10.25 5.75H4.25M4.25 7.25V4.25C4.25 3.00875 4.50875 2.75 5.75 2.75H8.75C9.99125 2.75 10.25 3.00875 10.25 4.25V7.25C10.25 8.49125 9.99125 8.75 8.75 8.75H5.75C4.50875 8.75 4.25 8.49125 4.25 7.25Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M4.25502 11.75H4.24902" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          ),
                          4.horizontalSpace,
                          Padding(
                            padding: const EdgeInsets.only(top: 3.0),
                            child: Text(
                              AppLocalizations.of(context).scheduleTourTours,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12),
                width: 1,
                color: AppColors.lightGrayBorderColor,
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OwnerPropertiesPage(),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Text(
                        "6",
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                      8.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgPicture.string(
                            '''<svg width="15" height="15" viewBox="0 0 15 15" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8.12432 0.716651L14.1407 5.46553C14.2947 5.58686 14.407 5.75316 14.4621 5.94131C14.5171 6.12945 14.5121 6.33007 14.4479 6.51526C14.3836 6.70044 14.2631 6.86098 14.1033 6.97453C13.9436 7.08808 13.7523 7.149 13.5563 7.14881H13.0993V9.59849C13.0993 11.5778 13.0993 12.5682 12.4841 13.1827C11.8695 13.7979 10.8792 13.7979 8.89982 13.7979H6.10019C4.12084 13.7979 3.13047 13.7979 2.51595 13.1827C1.90073 12.5682 1.90073 11.5778 1.90073 9.59849V7.14881H1.44369C1.24766 7.149 1.05645 7.08808 0.896659 6.97453C0.736869 6.86098 0.616448 6.70044 0.552153 6.51526C0.487858 6.33007 0.482886 6.12945 0.537931 5.94131C0.592975 5.75316 0.705298 5.58686 0.859268 5.46553L6.87568 0.716651C7.05353 0.576322 7.27346 0.5 7.5 0.5C7.72654 0.5 7.94648 0.576322 8.12432 0.716651Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.24954 13.7978V10.6482C9.24954 9.99379 9.24954 9.66694 9.10886 9.42337C9.01672 9.26378 8.8842 9.13126 8.72461 9.03912C8.48104 8.89844 8.15419 8.89844 7.49977 8.89844C6.84536 8.89844 6.5185 8.89844 6.27493 9.03912C6.11535 9.13126 5.98282 9.26378 5.89068 9.42337C5.75 9.66694 5.75 9.99379 5.75 10.6482V13.7978" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          ),
                          4.horizontalSpace,
                          Padding(
                            padding: const EdgeInsets.only(top: 3.0),
                            child: Text(
                              AppLocalizations.of(context).scheduleTourListings,
                              style: AppTextStyleSU.regular16(
                                AppColors.lightText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _similarUnits(ScheduleTourState state) => SizedBox(
    height: 338.h,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount:
          state.similarPropertiesResponse?.data?.similarProperties?.length ?? 0,
      physics: BouncingScrollPhysics(),
      separatorBuilder: (context, index) => 8.horizontalSpace,
      itemBuilder: (context, index) {
        final property =
            state.similarPropertiesResponse?.data?.similarProperties?[index];
        return GestureDetector(
          onTap: () {
            if (isCompareActive) {
              if (compareProperty.contains(property)) {
                // compareProperty.remove(property);
              } else {
                // compareProperty.add(property!);
              }
            } else {
              NavigationService.navigateTo(
                AppRoutes.propertyDetailsView,
                arguments: {"id": property?.id},
              );
            }
          },
          child: SizedBox(
            width: 338.w,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AppCacheImage(
                    url: property?.thumbnailUrl ?? '',
                    // tempImage[getRandomBedUpTo3()],
                    // ImagePath.homeImage,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  left: 0,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(12),
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.h,
                          vertical: 10.h,
                        ),
                        width: MediaQuery.of(context).size.width * 0.8,
                        decoration: BoxDecoration(
                          color: AppColors.iconOverlayColor,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      text:
                                          "\$${NumberFormat('#,###').format(property?.price ?? 0)}",
                                      style: AppTextStyleSU.semiBold18(
                                        AppColors.textWhiteColor,
                                      ),
                                      children: [
                                        TextSpan(
                                          text:
                                              AppLocalizations.of(
                                                context,
                                              ).scheduleTourPerMonthSuffix,
                                          style: AppTextStyleSU.regular14(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SvgPicture.asset(
                                  ImagePath.propertyBadIcon,
                                  height: 24,
                                  width: 24,
                                ),
                                2.horizontalSpace,
                                Text(
                                  removeTrailingZeros(property?.bedrooms),
                                  style: AppTextStyleSU.regular13(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                                5.horizontalSpace,
                                SvgPicture.asset(
                                  ImagePath.propertyBathIcon,
                                  height: 24,
                                  width: 24,
                                ),
                                2.horizontalSpace,
                                Text(
                                  removeTrailingZeros(property?.bathrooms),
                                  style: AppTextStyleSU.regular13(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              ],
                            ),
                            4.verticalSpace,
                            Row(
                              children: [
                                SvgPicture.asset(
                                  ImagePath.mapOutlinePinIcon,
                                  height: 16.h,
                                  width: 16.w,
                                  colorFilter: ColorFilter.mode(
                                    Colors.white,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                4.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    property?.address ?? '',
                                    // "Portland St. Mississauga, ON",
                                    style: AppTextStyleSU.regular16(
                                      AppColors.textWhiteColor,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 16,
                  child: ClipRRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: CommonOverlayIcon(
                        padding: EdgeInsets.all(9),
                        iconPath: ImagePath.propertyShareIcon,
                        backgroundColor: AppColors.primaryText.withValues(
                          alpha: .3,
                        ),
                        size: 40,
                        onTap: () {
                          _isCompareActiveNotifier.value = !isCompareActive;
                          _comparePropertyNotifier.value = [
                            ...compareProperty,
                            state
                                .similarPropertiesResponse!
                                .data!
                                .referenceProperty!,
                            property!,
                          ];
                        },
                      ),
                    ),
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: _isCompareActiveNotifier,
                  builder:
                      (context, compareActive, _) => Visibility(
                        visible: isCompareActive,
                        child: Positioned(
                          left: 8.w,
                          top: 8.h,
                          child: Container(
                            padding: EdgeInsets.zero,
                            child: Transform.scale(
                              scale: 1.5,
                              child: ValueListenableBuilder<
                                List<PropertiesListData>
                              >(
                                valueListenable: _comparePropertyNotifier,
                                builder:
                                    (context, compareList, _) => Checkbox(
                                      value: compareProperty.contains(property),
                                      checkColor: Colors.white,
                                      // check mark color
                                      fillColor: WidgetStateProperty.resolveWith<
                                        Color
                                      >((Set<WidgetState> states) {
                                        if (states.contains(
                                          WidgetState.selected,
                                        )) {
                                          return AppColors
                                              .primaryColor; // filled when checked
                                        }
                                        return Colors
                                            .white; // white background before selected
                                      }),
                                      side: const BorderSide(
                                        color: Colors.black,
                                        width: 2,
                                      ),
                                      // border for white box
                                      onChanged: (value) {
                                        if (value!) {
                                          _comparePropertyNotifier.value = [
                                            ...compareProperty,
                                            property!,
                                          ];
                                        } else {
                                          _comparePropertyNotifier.value =
                                              compareProperty
                                                  .where((p) => p != property)
                                                  .toList();
                                        }
                                      },
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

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
    _markersNotifier.value =
        markers.where((marker) => marker.markerId.value != id).toSet()
          ..add(newMarker);
  }

  Widget _howWasYourTour() => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourHowWasTheTour,
          style: AppTextStyleSU.bold24(AppColors.primaryColor),
        ),
        16.verticalSpace,
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  // TODO: Handle not interested
                },
                child: Container(
                  height: 50.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F9FE),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    AppLocalizations.of(context).scheduleTourNotInterested,
                    style: AppTextStyleSU.regular18(AppColors.newPrimaryColor),
                  ),
                ),
              ),
            ),
            15.horizontalSpace,
            Expanded(
              child: GestureDetector(
                onTap: () {
                  ///user is already logged in and verified at this point
                  NavigationService.navigateTo(
                    AppRoutes.reserveRoleSelectionView,
                  );
                },
                child: Container(
                  height: 50.h,
                  decoration: BoxDecoration(
                    color: AppColors.newPrimaryColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    AppLocalizations.of(context).scheduleTourReserve,
                    style: AppTextStyleSU.bold18(Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  void onMarkerClicked({required String id}) async {
    // If we previously had a selected marker, we need to update that one and the newly selected one
    String? previousSelectedId = selectedMarkerId;

    // Update UI state
    showList = false;
    isMarkerSelected = true;
    selectedMarkerId = id;

    // Instead of rebuilding all markers, only update the ones that changed
    if (previousSelectedId != null && previousSelectedId != id) {
      // Update previously selected marker
      await _updateSingleMarker(previousSelectedId);
    }

    // Update newly selected marker
    await _updateSingleMarker(id);

    // Backup the current state
    markersBackup = Set<Marker>.from(markers);
  }

  Widget _ratingView() => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourThanksForAttending,
          style: AppTextStyleSU.bold20(AppColors.primaryText),
        ),
        12.verticalSpace,
        Text(
          AppLocalizations.of(context).scheduleTourHowWasYourExperience,
          style: AppTextStyleSU.regular18(AppColors.primaryText),
        ),
        24.verticalSpace,
        GestureDetector(
          onTap: () {
            if (tourDetailsData != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => RateTheTourView(tourDetails: tourDetailsData!),
                ),
              );
            }
          },
          child: Row(
            children: List.generate(5, (index) {
              return Padding(
                padding: EdgeInsets.only(right: 16),
                child: SvgPicture.string(
                  '''<svg width="46" height="44" viewBox="0 0 46 44" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.6338 2.09863C22.1362 0.900779 23.8638 0.900779 24.3662 2.09863L24.3682 2.10254L29.4482 14.1006L29.7305 14.7666L30.4512 14.8281L43.4336 15.9307L43.4404 15.9316C44.7358 16.035 45.284 17.6673 44.2812 18.5361V18.5371L34.417 27.0918L33.8701 27.5654L34.0342 28.2705L36.9912 40.9678C37.2897 42.2546 35.9037 43.2572 34.7764 42.5742L23.6211 35.8223L23.001 35.4463L22.3809 35.8213L11.2256 42.5469L11.2236 42.5479C10.1314 43.2095 8.79712 42.2888 8.98633 41.0605L9.00879 40.9404L11.9658 28.2432L12.1299 27.5381L11.583 27.0645L1.71875 18.5098C0.715941 17.6409 1.26415 16.0077 2.55957 15.9043H2.56641L15.5488 14.8008L16.2695 14.7402L16.5518 14.0742L21.6318 2.10352L21.6338 2.09863Z" stroke="#99A1AF" stroke-width="2.4"/>
</svg>
''',
                ),
              );
            }),
          ),
        ),
      ],
    ),
  );
}

class BottomTourButton extends StatelessWidget {
  final TourDetailsData tourDetails;

  BottomTourButton({super.key, required this.tourDetails});

  final ValueNotifier<bool> _isExpandedNotifier = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    final status = tourDetails.propertyScheduleStatus;
    if (status == PropertyScheduleStatus.cancelled ||
        status == PropertyScheduleStatus.completed) {
      return Column(children: [_bookAgainButton(context), 42.verticalSpace]);
    }

    if (status == PropertyScheduleStatus.pending) {
      final isTaskWithin24Hrs =
          status == PropertyScheduleStatus.pending &&
          tourDetails.date!.hour <= 24 &&
          tourDetails.date!.hour >= 4;
      return isTaskWithin24Hrs
          ? _confirmationView(context)
          : Column(
            children: [
              Row(
                children: [
                  _cancelButton(),
                  16.horizontalSpace,
                  Expanded(child: _reserveButton(context)),
                ],
              ),
              42.verticalSpace,
            ],
          );
    }

    if (status == PropertyScheduleStatus.confirmed) {
      return tourDetails.hasAgentArrived == true
          ? _hasArrivedView()
          : _onTimeView();
    }

    if (status == PropertyScheduleStatus.started) {
      return _tourStartedView();
    }

    ///cancel and reschedule
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _cancelButton(),
            16.horizontalSpace,
            Expanded(child: _rescheduleButton(context)),
          ],
        ),
        26.verticalSpace,
      ],
    );
  }

  Widget _hasArrivedView() => ValueListenableBuilder<bool>(
    valueListenable: _isExpandedNotifier,
    builder:
        (context, isShowBottomButton, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SvgPicture.string(
                  '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M29.9994 26.6934C32.0744 27.575 33.3327 28.7317 33.3327 30C33.3327 32.7617 27.3627 35 19.9993 35C12.636 35 6.66602 32.7617 6.66602 30C6.66602 28.7334 7.92435 27.5734 9.99935 26.6934" stroke="white" stroke-width="2.66667" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M28.3327 14.0733C28.3327 19.2283 19.9993 28.3333 19.9993 28.3333C19.9993 28.3333 11.666 19.2283 11.666 14.0733C11.666 8.91833 15.3977 5 19.9993 5C24.601 5 28.3327 8.92 28.3327 14.0733Z" stroke="white" stroke-width="2.66667" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M19.9987 14.9996C20.9192 14.9996 21.6654 14.2534 21.6654 13.3329C21.6654 12.4125 20.9192 11.6663 19.9987 11.6663C19.0782 11.6663 18.332 12.4125 18.332 13.3329C18.332 14.2534 19.0782 14.9996 19.9987 14.9996Z" stroke="white" stroke-width="2.66667" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  height: 40.h,
                  width: 40.w,
                ),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${tourDetails.agent?.name} has arrived",
                        style: AppTextStyleSU.semiBold20(
                          AppColors.textWhiteColor,
                        ),
                      ),
                      8.verticalSpace,
                      Text(
                        "Arrived at ${DateFormat("h:mm a").format(tourDetails.date!)}",
                        style: AppTextStyleSU.regular16(
                          AppColors.textWhiteColor,
                        ),
                      ),
                    ],
                  ),
                ),
                16.horizontalSpace,
                CommonOverlayIcon(
                  padding: EdgeInsets.all(9),
                  iconPath:
                      isShowBottomButton
                          ? ImagePath.downArrowIcon
                          : ImagePath.upArrowIcon,
                  backgroundColor: Colors.transparent,
                  iconColor: Colors.white,
                  size: 36,
                  onTap: () {
                    _isExpandedNotifier.value = !isShowBottomButton;
                  },
                ),
              ],
            ),
            if (isShowBottomButton) 16.verticalSpace,
            if (isShowBottomButton)
              tourDetails.typeOfTour == "in_person"
                  ? Row(
                    children: [
                      Expanded(
                        child: AppCommonOutlineButton(
                          borderWidth: 1.5,
                          borderRadius: BorderRadius.circular(16),
                          borderColor: Colors.white,
                          textColor: AppColors.textWhiteColor,
                          text:
                              AppLocalizations.of(context).scheduleTourOnTheWay,
                          onPressed: () {
                            // on the way
                          },
                        ),
                      ),
                      16.horizontalSpace,
                      AppCommonButton(
                        text:
                            AppLocalizations.of(
                              context,
                            ).scheduleTourRunningLate,
                        textColor: AppColors.textWhiteColor,
                        backgroundColor: Colors.transparent,
                        borderColor: Colors.transparent,
                        onPressed: () {
                          final tour = Tour(
                            id: tourDetails.id,
                            propertyId:
                                tourDetails.propertyId ?? staticPropertyID!,
                            date: tourDetails.date,
                            property: Property(
                              thumbnailImage:
                                  tourDetails.property?.thumbnailUrl,
                              id: tourDetails.property?.id,
                              latitude: tourDetails.property?.latitude,
                              longitude: tourDetails.property?.longitude,
                              address: tourDetails.property?.address,
                            ),
                            // propertyScheduleStatus: PropertyScheduleStatus.confirmed,
                          );
                          NavigationService.navigateTo(
                            AppRoutes.runningLateView,
                            arguments: tour,
                          );
                        },
                      ),
                    ],
                  )
                  : Row(
                    children: [
                      AppCommonOutlineButton(
                        borderWidth: 1.5,
                        borderRadius: BorderRadius.circular(16),
                        borderColor: Colors.transparent,
                        textColor: AppColors.textWhiteColor,
                        text:
                            AppLocalizations.of(
                              context,
                            ).scheduleTourRunningLateLower,
                        onPressed: () {
                          final tour = Tour(
                            id: tourDetails.id,
                            propertyId:
                                tourDetails.propertyId ?? staticPropertyID!,
                            date: tourDetails.date,
                            property: Property(
                              thumbnailImage:
                                  tourDetails.property?.thumbnailUrl,
                              id: tourDetails.property?.id,
                              latitude: tourDetails.property?.latitude,
                              longitude: tourDetails.property?.longitude,
                              address: tourDetails.property?.address,
                            ),
                            // propertyScheduleStatus: PropertyScheduleStatus.confirmed,
                          );
                          NavigationService.navigateTo(
                            AppRoutes.runningLateView,
                            arguments: tour,
                          );
                        },
                      ),
                      16.horizontalSpace,
                      Expanded(
                        child: AppCommonButton(
                          text:
                              AppLocalizations.of(
                                context,
                              ).scheduleTourJoinMeeting,
                          textColor: AppColors.newPrimaryColor,
                          backgroundColor: AppColors.textWhiteColor,
                          borderColor: Colors.transparent,
                          onPressed: () {
                            _joinMeeting();
                          },
                        ),
                      ),
                    ],
                  ),
            42.verticalSpace,
          ],
        ),
  );

  Widget _tourStartedView() => ValueListenableBuilder<bool>(
    valueListenable: _isExpandedNotifier,
    builder:
        (context, isShowBottomButton, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SvgPicture.string(
                  '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M29.9994 26.6934C32.0744 27.575 33.3327 28.7317 33.3327 30C33.3327 32.7617 27.3627 35 19.9993 35C12.636 35 6.66602 32.7617 6.66602 30C6.66602 28.7334 7.92435 27.5734 9.99935 26.6934" stroke="white" stroke-width="2.66667" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M28.3327 14.0733C28.3327 19.2283 19.9993 28.3333 19.9993 28.3333C19.9993 28.3333 11.666 19.2283 11.666 14.0733C11.666 8.91833 15.3977 5 19.9993 5C24.601 5 28.3327 8.92 28.3327 14.0733Z" stroke="white" stroke-width="2.66667" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M19.9987 14.9996C20.9192 14.9996 21.6654 14.2534 21.6654 13.3329C21.6654 12.4125 20.9192 11.6663 19.9987 11.6663C19.0782 11.6663 18.332 12.4125 18.332 13.3329C18.332 14.2534 19.0782 14.9996 19.9987 14.9996Z" stroke="white" stroke-width="2.66667" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  height: 40.h,
                  width: 40.w,
                ),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(
                          context,
                        ).scheduleTourYourTourStarted,
                        style: AppTextStyleSU.semiBold20(
                          AppColors.textWhiteColor,
                        ),
                      ),
                      8.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).scheduleTourHopeAmazingTour,
                        style: AppTextStyleSU.regular16(
                          AppColors.textWhiteColor,
                        ),
                      ),
                    ],
                  ),
                ),
                16.horizontalSpace,
                CommonOverlayIcon(
                  padding: EdgeInsets.all(9),
                  iconPath:
                      isShowBottomButton
                          ? ImagePath.downArrowIcon
                          : ImagePath.upArrowIcon,
                  backgroundColor: Colors.transparent,
                  iconColor: Colors.white,
                  size: 36,
                  onTap: () {
                    _isExpandedNotifier.value = !isShowBottomButton;
                  },
                ),
              ],
            ),
            if (isShowBottomButton) 16.verticalSpace,
            if (isShowBottomButton)
              tourDetails.typeOfTour == "in_person"
                  ? Row(
                    children: [
                      Expanded(
                        child: AppCommonOutlineButton(
                          borderWidth: 1.5,
                          borderRadius: BorderRadius.circular(16),
                          borderColor: Colors.white,
                          textColor: AppColors.textWhiteColor,
                          text:
                              AppLocalizations.of(context).scheduleTourOnTheWay,
                          onPressed: () {
                            // on the way
                          },
                        ),
                      ),
                      16.horizontalSpace,
                      AppCommonButton(
                        text:
                            AppLocalizations.of(
                              context,
                            ).scheduleTourRunningLate,
                        textColor: AppColors.textWhiteColor,
                        backgroundColor: Colors.transparent,
                        borderColor: Colors.transparent,
                        onPressed: () {
                          final tour = Tour(
                            id: tourDetails.id,
                            propertyId:
                                tourDetails.propertyId ?? staticPropertyID!,
                            date: tourDetails.date,
                            property: Property(
                              thumbnailImage:
                                  tourDetails.property?.thumbnailUrl,
                              id: tourDetails.property?.id,
                              latitude: tourDetails.property?.latitude,
                              longitude: tourDetails.property?.longitude,
                              address: tourDetails.property?.address,
                            ),
                            // propertyScheduleStatus: PropertyScheduleStatus.confirmed,
                          );
                          NavigationService.navigateTo(
                            AppRoutes.runningLateView,
                            arguments: tour,
                          );
                        },
                      ),
                    ],
                  )
                  : Row(
                    children: [
                      AppCommonOutlineButton(
                        borderWidth: 1.5,
                        borderRadius: BorderRadius.circular(16),
                        borderColor: Colors.transparent,
                        textColor: AppColors.textWhiteColor,
                        text:
                            AppLocalizations.of(
                              context,
                            ).scheduleTourRunningLateLower,
                        onPressed: () {
                          final tour = Tour(
                            id: tourDetails.id,
                            propertyId:
                                tourDetails.propertyId ?? staticPropertyID!,
                            date: tourDetails.date,
                            property: Property(
                              thumbnailImage:
                                  tourDetails.property?.thumbnailUrl,
                              id: tourDetails.property?.id,
                              latitude: tourDetails.property?.latitude,
                              longitude: tourDetails.property?.longitude,
                              address: tourDetails.property?.address,
                            ),
                            // propertyScheduleStatus: PropertyScheduleStatus.confirmed,
                          );
                          NavigationService.navigateTo(
                            AppRoutes.runningLateView,
                            arguments: tour,
                          );
                        },
                      ),
                      16.horizontalSpace,
                      Expanded(
                        child: AppCommonButton(
                          text:
                              AppLocalizations.of(
                                context,
                              ).scheduleTourJoinMeeting,
                          textColor: AppColors.newPrimaryColor,
                          backgroundColor: AppColors.textWhiteColor,
                          borderColor: Colors.transparent,
                          onPressed: () {
                            _joinMeeting();
                          },
                        ),
                      ),
                    ],
                  ),
            42.verticalSpace,
          ],
        ),
  );

  Future<void> _joinMeeting() async {
    final participantImages = <String>[ImagePath.person1, ImagePath.person3];

    Navigator.push(
      NavigationService.context,
      MaterialPageRoute(
        builder:
            (_) => JoinMeetingChat(
              userName: tourDetails.agent?.name ?? 'Agent',
              userImagePath: tourDetails.agent?.profilePhoto?.toString(),
              description: 'Property Tour',
              format:
                  tourDetails.typeOfTour == 'in_person'
                      ? 'In Person'
                      : 'Video call',
              date:
                  tourDetails.date != null
                      ? DateFormat('MM/dd/yyyy').format(tourDetails.date!)
                      : '--',
              time:
                  tourDetails.date != null
                      ? DateFormat('hh:mm a').format(tourDetails.date!)
                      : '--',
              participantImages: participantImages,
              onJoinTour: () {
                Navigator.push(
                  NavigationService.context,
                  MaterialPageRoute(
                    builder: (_) => const MeetingPreparationScreen(),
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _onTimeView() => ValueListenableBuilder<bool>(
    valueListenable: _isExpandedNotifier,
    builder:
        (context, isShowBottomButton, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  ImagePath.arrivedIcon,
                  height: 40.h,
                  width: 40.w,
                ),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${tourDetails.agent?.name} is on time",
                        style: AppTextStyleSU.semiBold20(
                          AppColors.textWhiteColor,
                        ),
                      ),
                      8.verticalSpace,
                      Text(
                        "Arriving at ${DateFormat("h:mm a").format(tourDetails.date!)}",
                        style: AppTextStyleSU.regular16(
                          AppColors.textWhiteColor,
                        ),
                      ),
                    ],
                  ),
                ),
                16.horizontalSpace,
                CommonOverlayIcon(
                  padding: EdgeInsets.all(9),
                  iconPath:
                      isShowBottomButton
                          ? ImagePath.downArrowIcon
                          : ImagePath.upArrowIcon,
                  backgroundColor: Colors.transparent,
                  iconColor: Colors.white,
                  size: 36,
                  onTap: () {
                    _isExpandedNotifier.value = !isShowBottomButton;
                  },
                ),
              ],
            ),
            if (isShowBottomButton) 16.verticalSpace,
            if (isShowBottomButton)
              Row(
                children: [
                  _cancelButton(),
                  16.horizontalSpace,
                  Expanded(
                    child: AppCommonButton(
                      text: AppLocalizations.of(context).scheduleTourReserve,
                      backgroundColor: Colors.transparent,
                      borderColor: Colors.white,
                      onPressed: () async {
                        final timeDifference = tourDetails.date?.difference(
                          DateTime.now(),
                        );

                        ///not needed here because verification was done earlier during confirm
                        if (timeDifference!.inHours >= 24 ||
                            timeDifference.inHours <= 4) {
                          showDialog(
                            context: NavigationService.context,
                            builder:
                                (context) => DonnotMissTourWidget(
                                  date: tourDetails.date,
                                ),
                          );
                          return;
                        }
                        PropertyActionHelper.reserve(
                          context,
                          propertyId:
                              tourDetails.propertyId ?? staticPropertyID!,
                        );
                      },
                    ),
                  ),
                ],
              ),
            26.verticalSpace,
          ],
        ),
  );

  Widget _confirmationView(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppLocalizations.of(context).scheduleTourConfirmTourButton,
            style: AppTextStyleSU.semiBold24(AppColors.textWhiteColor),
          ),
          CountdownText(
            target: tourDetails.date!,
            prefix: "${AppLocalizations.of(context).scheduleTourAutoCancels}  ",
            style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
          ),
        ],
      ),
      16.verticalSpace,
      Row(
        children: [
          _cancelButton(),
          16.horizontalSpace,
          Expanded(
            child: AppCommonButton(
              text: "Confirm",
              textColor: AppColors.newPrimaryColor,
              backgroundColor: AppColors.textWhiteColor,
              borderColor: Colors.transparent,
              onPressed: () async {
                final timeDifference = tourDetails.date?.difference(
                  DateTime.now(),
                );
                // Always refresh from the API before gating on verification so a
                // user verified elsewhere isn't wrongly shown the dialog.
                await AccountDetailsService.syncFaceVerificationStatus();
                if (!isUserFaceVerified) {
                  await showDialog(
                    context: NavigationService.context,
                    builder: (context) => VerifyIdentityDialogWidget(),
                  );
                }
                if (timeDifference!.inHours >= 24 ||
                    timeDifference.inHours <= 4) {
                  showDialog(
                    context: NavigationService.context,
                    builder:
                        (context) =>
                            DonnotMissTourWidget(date: tourDetails.date),
                  );
                  return;
                }
                final tour = Tour(
                  id: tourDetails.id,
                  propertyId: tourDetails.propertyId ?? staticPropertyID!,
                  date: tourDetails.date,
                  property: Property(
                    thumbnailImage: tourDetails.property?.thumbnailUrl,
                    id: tourDetails.property?.id,
                    latitude: tourDetails.property?.latitude,
                    longitude: tourDetails.property?.longitude,
                    address: tourDetails.property?.address,
                  ),
                  // propertyScheduleStatus: PropertyScheduleStatus.confirmed,
                );
                (NavigationService.context as BuildContext)
                    .read<YourTourCubit>()
                    .confirmTour(tour, NavigationService.context);
              },
            ),
          ),
        ],
      ),
      26.verticalSpace,
    ],
  );

  Widget _cancelButton() => AppCommonOutlineButton(
    borderWidth: 1.5,
    borderRadius: BorderRadius.circular(16),
    borderColor: /*widget.tourStatus != PropertyScheduleStatus.confirmed.name ? AppColors.activeBorderColor :*/
        Colors.transparent,
    textColor: /*widget.tourStatus != PropertyScheduleStatus.confirmed.name ? AppColors.activeBorderColor : */
        AppColors.textWhiteColor,
    text: "Cancel",
    onPressed: () {
      showDialog(
        context: NavigationService.context,
        builder:
            (context) => CancelShowingDialog(
              rescheduleTap: () {
                NavigationService.navigateTo(
                  AppRoutes.scheduleTourView,
                  arguments: ScheduleTourArguments(
                    useThreeStep: true,
                    tourId: tourDetails.id,
                    propertyId: tourDetails.propertyId ?? staticPropertyID!,
                  ),
                );
              },
              cancelAnywayTap: () {
                context.read<YourTourCubit>().cancelAnywayTap(
                  tourDetails.id!,
                  tourDetails.propertyId ?? staticPropertyID!,
                  context,
                );
              },
            ),
      );
    },
  );

  Widget _rescheduleButton(BuildContext context) => AppCommonButton(
    borderColor: AppColors.textWhiteColor,
    text: AppLocalizations.of(context).tourReschedule,
    backgroundColor: Colors.transparent,
    onPressed: () {
      NavigationService.navigateTo(
        AppRoutes.scheduleTourView,
        arguments: ScheduleTourArguments(
          useThreeStep: true,
          propertyId: tourDetails.propertyId ?? staticPropertyID!,
          tourId: tourDetails.id,
        ),
      );
    },
  );

  Widget _reserveButton(BuildContext context) => AppCommonButton(
    text: AppLocalizations.of(context).tourReserve,
    backgroundColor: Colors.transparent,
    borderColor: Colors.white,
    onPressed: () async {
      await PropertyActionHelper.reserve(
        NavigationService.context as BuildContext,
        propertyId: tourDetails.propertyId ?? staticPropertyID!,
        openingPage: AppRoutes.tourDetailsView,
      );
    },
  );

  Widget _bookAgainButton(BuildContext context) => AppCommonButton(
    width: getScreenWidth() - 32,
    text: AppLocalizations.of(context).tourBookAgain,
    backgroundColor: Colors.transparent,
    borderColor: Colors.white,
    onPressed: () async {
      NavigationService.navigateTo(
        AppRoutes.scheduleTourView,
        arguments: ScheduleTourArguments(
          useThreeStep: true,
          propertyId: tourDetails.propertyId ?? staticPropertyID!,
          tourId: tourDetails.id,
        ),
      );
    },
  );
}
