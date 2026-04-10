part of 'schedule_tour_view.dart';

class TaskDetailsView extends StatefulWidget {
  // final double latitude;
  // final double longitude;
  // final String? imagePath;
  // final String? propertyId;
  // final String? tourStatus;
  final String taskId;

  // final TaskData taskDetails;
  const TaskDetailsView({super.key, required this.taskId});

  @override
  State<TaskDetailsView> createState() => _TaskDetailsViewState();
}

class _TaskDetailsViewState extends State<TaskDetailsView> {
  GoogleMapController? _mapController;
  Set<Marker> markers = {};
  Set<Marker> markersBackup = {};

  bool showList = true;
  bool isMarkerSelected = false;

  String? selectedMarkerId;

  final Map<String, BitmapDescriptor> _markerIconCache = {};

  bool isFetchingSimilarProperties = false;

  // late ScheduleTourState state;
  bool isCompareActive = false;

  List<PropertiesListData> compareProperty = [];
  TaskData? taskDetails;

  @override
  void initState() {
    super.initState();
    // state = context.read<ScheduleTourCubit>().state;
    // _addMarkers();
    _loadTaskDetails();
  }

  _loadTaskDetails() async {
    taskDetails = await TourAndTaskServices.fetchTaskDetails(
      widget.taskId.toString(),
    );
    setState(() {});
    _addMarkers();
  }

  void _addMarkers() async {
    // state = context.read<ScheduleTourCubit>().state;
    Set<Marker> newMarkers = {};
    var icon = await Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.blackColor, width: 3.w),
        shape: BoxShape.circle,
      ),
      child: /*(widget.imagePath != null)
          ? Image.network(widget.imagePath!)
          : */ Image.asset(ImagePath.tempHomeIcon),
    ) /*Container(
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
    )*/ .toBitmapDescriptor(
      logicalSize: const Size(80, 80),
      imageSize: const Size(200, 200),
    );
    newMarkers.add(
      Marker(
        markerId: MarkerId('current_location'),
        position: LatLng(
          double.parse(taskDetails?.latitude ?? "0.0"),
          double.parse(taskDetails?.longitude ?? "0.0"),
        ),
        icon: icon,
      ),
    );
    setState(() {
      markers = newMarkers;
      markersBackup = Set<Marker>.from(markers);
    });
    if (mounted) {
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
    final List<dynamic> addressParts =
        [
          taskDetails?.streetAddress,
          taskDetails?.city,
          taskDetails?.province,
          taskDetails?.postalCode,
        ].where((e) => e != null && e.trim().isNotEmpty).toList();
    final address = addressParts.join(', ');
    return taskDetails == null
        ? Scaffold(body: AppLoader())
        : Scaffold(
          backgroundColor: AppColors.textWhiteColor,
          bottomNavigationBar: Container(
            // height: 80.h,
            padding: EdgeInsets.all(16),
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              color: AppColors.primaryColor.withOpacity(.5),
            ),
            child: _BottomTaskButton(taskDetails: taskDetails!),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Builder(
                  builder: (context) {
                    // if (isFetchingSimilarProperties) {
                    //   return Center(
                    //     child: CircularProgressIndicator(
                    //       color: AppColors.primaryText,
                    //     ),
                    //   );
                    // }
                    return Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: GoogleMap(
                            mapType: MapType.normal,
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                double.parse(
                                  taskDetails?.latitude ?? "62.393303",
                                ),
                                double.parse(
                                  taskDetails?.longitude ?? "-96.8181455",
                                ),
                              ),
                              zoom: 15, // Increased zoom for better visibility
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
                                    filter: ImageFilter.blur(
                                      sigmaX: 10,
                                      sigmaY: 10,
                                    ),
                                    child: SvgPicture.string(
                                      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<foreignObject x="-12" y="-12" width="72" height="72"><div xmlns="http://www.w3.org/1999/xhtml" style="backdrop-filter:blur(6px);clip-path:url(#bgblur_0_22180_300710_clip_path);height:100%;width:100%"></div></foreignObject><g data-figma-bg-blur-radius="12">
<path d="M0 24C0 10.7452 10.7452 0 24 0C37.2548 0 48 10.7452 48 24C48 37.2548 37.2548 48 24 48C10.7452 48 0 37.2548 0 24Z" fill="#001D3D" fill-opacity="0.3"/>
<path d="M24.6667 17.334L18 24.0007L24.6667 30.6673" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="bgblur_0_22180_300710_clip_path" transform="translate(12 12)"><path d="M0 24C0 10.7452 10.7452 0 24 0C37.2548 0 48 10.7452 48 24C48 37.2548 37.2548 48 24 48C10.7452 48 0 37.2548 0 24Z"/>
</clipPath></defs>
</svg>
''',
                                      height: 48.h,
                                      width: 48.w,
                                    ),
                                  ),
                                ),
                              ),
                              // if(widget.tourStatus == PropertyScheduleStatus.confirmed.name)
                              GestureDetector(
                                onTap: () {
                                  NavigationService.navigateTo(
                                    AppRoutes.safetyToolsView,
                                  );
                                },
                                child: ClipRRect(
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 12,
                                      sigmaY: 12,
                                    ),
                                    child: Container(
                                      height: 48.h,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor.withOpacity(
                                          .3,
                                        ),
                                        borderRadius: BorderRadius.circular(24.r),
                                      ),
                                      child: Row(
                                        children: [
                                          SvgIcon(
                                            assetPath: ImagePath.safetyIcon,
                                            height: 24.h,
                                            width: 24.w,
                                          ),
                                          4.horizontalSpace,
                                          Text(
                                            "Safety",
                                            style: AppTextStyleSU.semiBold16(
                                              AppColors.textWhiteColor,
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
                        DraggableScrollableSheet(
                          initialChildSize:
                              taskDetails?.status ==
                                      PropertyScheduleStatus.confirmed.name
                                  ? 0.27
                                  : 0.34,
                          minChildSize:
                              taskDetails?.status ==
                                      PropertyScheduleStatus.confirmed.name
                                  ? 0.27
                                  : 0.34,
                          maxChildSize: .7,
                          builder: (context, scrollController) {
                            return Container(
                              decoration: BoxDecoration(
                                color: AppColors.textWhiteColor,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(16.r),
                                ),
                              ),
                              child: Column(
                                children: [
                                  SingleChildScrollView(
                                    controller: scrollController,
                                    physics: BouncingScrollPhysics(),
                                    child: Column(
                                      children: [
                                        10.verticalSpace,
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
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16.0,
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                "Event Details",
                                                style:
                                                    AppTextStyleSU.semiBold20(
                                                      AppColors.primaryText,
                                                    ),
                                              ),
                                              Spacer(),
                                              AppCommonButtonContainer(
                                                height: 32.w,
                                                backgroundColor:
                                                    AppColors.backButtonBGColor,
                                                text: '+ Invite',
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 8,
                                                ),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                      Radius.circular(16),
                                                    ),
                                                fontStyle:
                                                    AppTextStyleSU.semiBold16(
                                                      AppColors.primaryColor,
                                                    ),
                                                onPressed: () {
                                                  NavigationService.navigateTo(
                                                    AppRoutes.inviteTenantView,
                                                    arguments: true,
                                                  );
                                                },
                                              ),
                                              if (address.isNotEmpty)
                                                12.horizontalSpace,
                                              if (address.isNotEmpty)
                                                GestureDetector(
                                                  onTap: () {
                                                    openGoogleMapsDirections(
                                                      "43.6480,43.6480",
                                                    );
                                                  },
                                                  child: SvgIcon(
                                                    assetPath:
                                                        ImagePath.googleMapIcon,
                                                    height: 32.h,
                                                    width: 32.w,
                                                  ),
                                                ),
                                              if (address.isNotEmpty)
                                                12.horizontalSpace,
                                              if (address.isNotEmpty)
                                                GestureDetector(
                                                  onTap: () {
                                                    openUber(
                                                      destLat: "43.6480",
                                                      destLng: "43.6480",
                                                    );
                                                  },
                                                  child: SvgIcon(
                                                    assetPath:
                                                        ImagePath.uberIcon,
                                                    height: 32.h,
                                                    width: 32.w,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      controller: scrollController,
                                      physics: BouncingScrollPhysics(),
                                      child: Column(
                                        children: [
                                          24.verticalSpace,
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            child: Row(
                                              children: [
                                                SvgIcon(
                                                  assetPath:
                                                      taskDetails!
                                                          .meetingTypeStatus
                                                          .iconPath,
                                                  // assetPath: taskDetails?.meetingType == MeetType.inPerson.name
                                                  //     ? ImagePath.personIcon
                                                  //     : ImagePath.virtualIcon,
                                                  width: 16.w,
                                                  height: 16.h,
                                                  color: AppColors.primaryColor,
                                                ),
                                                8.horizontalSpace,
                                                Text(
                                                  taskDetails
                                                          ?.meetingTypeStatus
                                                          .title ??
                                                      '',
                                                  // taskDetails?.meetingType == MeetType.inPerson.name
                                                  //     ? "In Person Tour"
                                                  //     : "Virtual Tour",
                                                  style:
                                                      AppTextStyleSU.regular18(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (address.isNotEmpty)
                                            16.verticalSpace,
                                          if (address.isNotEmpty)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16.0,
                                                  ),
                                              child: Row(
                                                children: [
                                                  SvgIcon(
                                                    assetPath:
                                                        ImagePath
                                                            .mapOutlinePinIcon,
                                                    width: 20.w,
                                                    height: 18.h,
                                                    fit: BoxFit.fitWidth,
                                                    color:
                                                        AppColors.primaryText,
                                                  ),
                                                  8.horizontalSpace,
                                                  Expanded(
                                                    child: Text(
                                                      address,
                                                      style:
                                                          AppTextStyleSU.regular18(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          16.verticalSpace,
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            child: Row(
                                              children: [
                                                SvgIcon(
                                                  assetPath:
                                                      ImagePath.calenderIcon,
                                                  width: 16.w,
                                                  height: 16.h,
                                                ),
                                                8.horizontalSpace,
                                                Text(
                                                  DateFormat(
                                                    "EEEE, MMMM d, y",
                                                  ).format(taskDetails!.date!),
                                                  style:
                                                      AppTextStyleSU.regular18(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          16.verticalSpace,
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            child: Row(
                                              children: [
                                                SvgIcon(
                                                  assetPath:
                                                      ImagePath.clockIcon,
                                                  width: 16.w,
                                                  height: 16.h,
                                                ),
                                                8.horizontalSpace,
                                                Text(
                                                  // "hiu",
                                                  DateFormat(
                                                    "h:mm a",
                                                  ).format(taskDetails!.date!),
                                                  style:
                                                      AppTextStyleSU.regular18(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          24.verticalSpace,
                                          Container(
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            padding: EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color:
                                                    AppColors.fieldBorderColor,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  child: Image.asset(
                                                    taskDetails!
                                                        .meetingTypeStatus
                                                        .imagePath,
                                                    height: 72.h,
                                                    width: 116.w,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                                Spacer(),

                                                Text(
                                                  taskDetails?.consultation ??
                                                      '',
                                                  style:
                                                      AppTextStyleSU.semiBold18(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          32.verticalSpace,
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Meet The Specialist",
                                                  style:
                                                      AppTextStyleSU.semiBold20(
                                                        AppColors.primaryColor,
                                                      ),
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
                                                                (context) =>
                                                                    OwnerProfileScreen(),
                                                          ),
                                                        );
                                                      },
                                                      child: Stack(
                                                        children: [
                                                          // CircleAvatar(
                                                          //   backgroundImage: AssetImage(ImagePath.profileImage1),
                                                          //   radius: 60,
                                                          // ),
                                                          Container(
                                                            height: 120.h,
                                                            width: 120.w,
                                                            decoration: BoxDecoration(
                                                              shape:
                                                                  BoxShape
                                                                      .circle,
                                                              image: DecorationImage(
                                                                image: AssetImage(
                                                                  ImagePath
                                                                      .profileImageRounded,
                                                                ),
                                                                fit:
                                                                    BoxFit
                                                                        .cover,
                                                              ),
                                                            ),
                                                          ),
                                                          Positioned(
                                                            bottom: 10,
                                                            right: 4,
                                                            child: SvgIcon(
                                                              assetPath:
                                                                  ImagePath
                                                                      .verifiedBlueIcon,
                                                              height: 24.h,
                                                              width: 24.w,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    16.horizontalSpace,
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        22.verticalSpace,
                                                        Text(
                                                          "Mark A",
                                                          style:
                                                              AppTextStyleSU.semiBold20(
                                                                AppColors
                                                                    .primaryColor,
                                                              ),
                                                        ),
                                                        8.verticalSpace,
                                                        Container(
                                                          padding:
                                                              EdgeInsets.symmetric(
                                                                horizontal:
                                                                    16.w,
                                                                vertical: 11.h,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color:
                                                                AppColors
                                                                    .backButtonBGColor,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  50.r,
                                                                ),
                                                          ),
                                                          child: Row(
                                                            children: [
                                                              SvgPicture.asset(
                                                                ImagePath
                                                                    .chatBottomIcon,
                                                                height: 21.h,
                                                                width: 21.w,
                                                                colorFilter:
                                                                    const ColorFilter.mode(
                                                                      AppColors
                                                                          .primaryColor,
                                                                      BlendMode
                                                                          .srcIn,
                                                                    ),
                                                              ),
                                                              11.horizontalSpace,
                                                              Text(
                                                                "Chat",
                                                                style: AppTextStyleSU.regular16(
                                                                  AppColors
                                                                      .primaryColor,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                                32.verticalSpace,
                                                IntrinsicHeight(
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: InkWell(
                                                          onTap: () {
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (
                                                                      context,
                                                                    ) => OwnerProfileScreen(
                                                                      isReviews:
                                                                          true,
                                                                    ),
                                                              ),
                                                            );
                                                          },
                                                          child: Column(
                                                            children: [
                                                              Text(
                                                                "4.7",
                                                                style: AppTextStyleSU.regular18(
                                                                  AppColors
                                                                      .primaryText,
                                                                ),
                                                              ),
                                                              8.verticalSpace,
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .center,
                                                                textBaseline:
                                                                    TextBaseline
                                                                        .ideographic,
                                                                children: [
                                                                  SvgPicture.asset(
                                                                    ImagePath
                                                                        .starOutLineIcon,
                                                                    height:
                                                                        14.h,
                                                                    width: 14.w,
                                                                  ),
                                                                  4.horizontalSpace,
                                                                  Padding(
                                                                    padding:
                                                                        const EdgeInsets.only(
                                                                          top:
                                                                              3.0,
                                                                        ),
                                                                    child: Text(
                                                                      "Rating",
                                                                      style: AppTextStyleSU.regular16(
                                                                        AppColors
                                                                            .lightText,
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
                                                        margin:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 12,
                                                            ),
                                                        width: 1,
                                                        color:
                                                            AppColors
                                                                .lightGrayBorderColor,
                                                      ),
                                                      Expanded(
                                                        child: Column(
                                                          children: [
                                                            Text(
                                                              "1358",
                                                              style: AppTextStyleSU.regular18(
                                                                AppColors
                                                                    .primaryText,
                                                              ),
                                                            ),
                                                            8.verticalSpace,
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .center,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .center,
                                                              children: [
                                                                SvgPicture.asset(
                                                                  ImagePath
                                                                      .pointIcon,
                                                                  height: 16,
                                                                  width: 16,
                                                                ),
                                                                4.horizontalSpace,
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets.only(
                                                                        top:
                                                                            3.0,
                                                                      ),
                                                                  child: Text(
                                                                    "Points",
                                                                    style: AppTextStyleSU.regular16(
                                                                      AppColors
                                                                          .lightText,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Container(
                                                        margin:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 12,
                                                            ),
                                                        width: 1,
                                                        color:
                                                            AppColors
                                                                .lightGrayBorderColor,
                                                      ),
                                                      Expanded(
                                                        child: Column(
                                                          children: [
                                                            Text(
                                                              "6",
                                                              style: AppTextStyleSU.regular18(
                                                                AppColors
                                                                    .primaryText,
                                                              ),
                                                            ),
                                                            8.verticalSpace,
                                                            Row(
                                                              children: [
                                                                SvgPicture.asset(
                                                                  ImagePath
                                                                      .homeBottomIcon,
                                                                  height: 16,
                                                                  width: 16,
                                                                  colorFilter:
                                                                      const ColorFilter.mode(
                                                                        Color(
                                                                          0xFF99A1AF,
                                                                        ),
                                                                        BlendMode
                                                                            .srcIn,
                                                                      ),
                                                                ),
                                                                4.horizontalSpace,
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets.only(
                                                                        top:
                                                                            3.0,
                                                                      ),
                                                                  child: Text(
                                                                    "Properties",
                                                                    style: AppTextStyleSU.regular16(
                                                                      AppColors
                                                                          .lightText,
                                                                    ),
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
                                                32.verticalSpace,
                                                Text(
                                                  "Timeline",
                                                  style:
                                                      AppTextStyleSU.semiBold20(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                                24.verticalSpace,
                                                TourStatusStepper(
                                                  currentStep: getTaskStatus,
                                                  time: DateFormat(
                                                    "h:mm a",
                                                  ).format(taskDetails!.date!),
                                                  date: DateFormat(
                                                    "dd/MM/yy",
                                                  ).format(taskDetails!.date!),
                                                ),
                                                // Container(
                                                //   padding: EdgeInsets.symmetric(horizontal: 12.w),
                                                //   decoration: BoxDecoration(
                                                //       borderRadius: BorderRadius.circular(16),
                                                //       border: Border.all(color: AppColors.fieldBorderColor)
                                                //   ),
                                                //   child: Column(
                                                //     children: [
                                                //       Row(
                                                //         crossAxisAlignment: CrossAxisAlignment.start,
                                                //         children: [
                                                //           // 12.horizontalSpace,
                                                //           Column(
                                                //             children: [
                                                //               if(taskDetails?.status == PropertyScheduleStatus.confirmed.name)
                                                //               Container(
                                                //                 height: 24,
                                                //                 width: 2,
                                                //                 color: AppColors.primaryColor,
                                                //               )
                                                //               else
                                                //                 12.verticalSpace,
                                                //               Container(
                                                //                 height: 44.h,
                                                //                 width: 44.w,
                                                //                 decoration: BoxDecoration(
                                                //                     color: AppColors.primaryColor,
                                                //                     borderRadius: BorderRadius.circular(50.r)
                                                //                 ),
                                                //                 child: Center(
                                                //                   child: SvgIcon(
                                                //                     assetPath: taskDetails?.status == PropertyScheduleStatus.confirmed.name ? ImagePath.checkIcon : ImagePath.scheduledIcon,
                                                //                     height: 24.h,
                                                //                     width: 24.w,
                                                //                     color: Colors.white,
                                                //                   ),
                                                //                 ),
                                                //               ),
                                                //               Container(
                                                //                 height: 24,
                                                //                 width: 2,
                                                //                 color: AppColors.primaryColor,
                                                //               ),
                                                //             ],
                                                //           ),
                                                //           8.horizontalSpace,
                                                //           Expanded(
                                                //             child: Column(
                                                //               crossAxisAlignment: CrossAxisAlignment.start,
                                                //               children: [
                                                //                 12.verticalSpace,
                                                //                 Row(
                                                //                   children: [
                                                //                     Text(taskDetails?.status == PropertyScheduleStatus.confirmed.name ? "Confirmed" : "Scheduled",style: AppTextStyleSU.semiBold16(AppColors.primaryText),),
                                                //                     Spacer(),
                                                //                     Row(
                                                //                       children: [
                                                //                         SvgIcon(assetPath: ImagePath.clockIcon,height: 16.h,width: 16.w,color: AppColors.subTextColor),
                                                //                         4.horizontalSpace,
                                                //                         Text(DateFormat("h:mm a").format(taskDetails!.date!),style: AppTextStyleSU.regular14(AppColors.subTextColor),),
                                                //                         2.horizontalSpace,
                                                //                       ],
                                                //                     ),
                                                //                   ],
                                                //                 ),
                                                //                 8.verticalSpace,
                                                //                 Row(
                                                //                   crossAxisAlignment: CrossAxisAlignment.start,
                                                //                   children: [
                                                //                     Expanded(child: Text(taskDetails?.status == PropertyScheduleStatus.confirmed.name ? "The agent has confirmed your tour details and timing." : "Your tour has been successfully scheduled with the agent.",style: AppTextStyleSU.regular14(AppColors.subTextColor,textHeight: 20/14),)),
                                                //                     Row(
                                                //                       children: [
                                                //                         SvgIcon(assetPath: ImagePath.calenderIcon,height: 16.h,width: 16.w,color: AppColors.subTextColor,),
                                                //                         4.horizontalSpace,
                                                //                         Text(DateFormat("dd/MM/yy").format(taskDetails!.date!),style: AppTextStyleSU.regular14(AppColors.subTextColor),),
                                                //                       ],
                                                //                     ),
                                                //                   ],
                                                //                 ),
                                                //               ],
                                                //             ),
                                                //           ),
                                                //           4.horizontalSpace,
                                                //         ],
                                                //       ),
                                                //       AppCommonTextButton(
                                                //         width: double.infinity,
                                                //         text: "Show more", onPressed: () {},),
                                                //     ],
                                                //   ),
                                                // )
                                              ],
                                            ),
                                          ),
                                          32.verticalSpace,
                                          // Padding(
                                          //   padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                          //   child: Align(alignment: AlignmentGeometry.centerLeft,child: Text("Similar units",style: AppTextStyleSU.semiBold20(AppColors.primaryText),)),
                                          // ),
                                          // 24.verticalSpace,
                                          // SizedBox(
                                          //   height: 338.h,
                                          //   child: ListView.separated(
                                          //     scrollDirection: Axis.horizontal,
                                          //     shrinkWrap: true,
                                          //     padding: EdgeInsets.symmetric(horizontal: 16.w),
                                          //     itemCount: state.similarPropertiesResponse?.data?.similarProperties?.length??0,
                                          //     physics: BouncingScrollPhysics(),
                                          //     separatorBuilder: (context, index) => 8.horizontalSpace,
                                          //     itemBuilder: (context, index) {
                                          //       final property = state.similarPropertiesResponse?.data?.similarProperties?[index];
                                          //       bool isLiked = false;
                                          //       return GestureDetector(
                                          //         onTap: () {
                                          //           if(isCompareActive) {
                                          //             setState(() {
                                          //               if (compareProperty.contains(property)) {
                                          //                 // compareProperty.remove(property);
                                          //               } else {
                                          //                 // compareProperty.add(property!);
                                          //               }
                                          //             });
                                          //           } else {
                                          //             NavigationService.navigateTo(
                                          //               AppRoutes.propertyDetailsView,
                                          //               arguments: {"id": property?.id},
                                          //             );
                                          //           }
                                          //         },
                                          //         child: SizedBox(
                                          //           width: 338.w,
                                          //           child: Stack(
                                          //             children: [
                                          //               ClipRRect(
                                          //                 borderRadius: BorderRadius.circular(12),
                                          //                 child: AppCacheImage(
                                          //                   url: property?.thumbnailUrl??'',
                                          //                   // tempImage[getRandomBedUpTo3()],
                                          //                   // ImagePath.homeImage,
                                          //                   fit: BoxFit.cover,
                                          //                   width: double.infinity,
                                          //                   height: double.infinity,
                                          //                 ),
                                          //               ),
                                          //               Positioned(
                                          //                 bottom: 0,
                                          //                 right: 0,
                                          //                 left: 0,
                                          //                 child: ClipRRect(
                                          //                   borderRadius: BorderRadius.vertical(
                                          //                     bottom: Radius.circular(12),
                                          //                   ),
                                          //                   child: BackdropFilter(
                                          //                     filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                                          //                     child: Container(
                                          //                       padding: EdgeInsets.symmetric(
                                          //                         horizontal: 10.h,
                                          //                         vertical: 10.h,
                                          //                       ),
                                          //                       width: MediaQuery.of(context).size.width * 0.8,
                                          //                       decoration: BoxDecoration(
                                          //                         color: AppColors.iconOverlayColor,
                                          //                       ),
                                          //                       child: Column(
                                          //                         crossAxisAlignment: CrossAxisAlignment.start,
                                          //                         mainAxisAlignment: MainAxisAlignment.center,
                                          //                         children: [
                                          //                           Row(
                                          //                             children: [
                                          //                               Expanded(
                                          //                                 child: Text(
                                          //                                   "\$${NumberFormat('#,###').format(property?.price??0)}",
                                          //                                   style: AppTextStyleSU.semiBold18(
                                          //                                     AppColors.textWhiteColor,
                                          //                                   ),
                                          //                                 ),
                                          //                               ),
                                          //                               SvgPicture.asset(
                                          //                                 ImagePath.propertyBadIcon,
                                          //                                 height: 24,
                                          //                                 width: 24,
                                          //                               ),
                                          //                               2.horizontalSpace,
                                          //                               Text(
                                          //                                 removeTrailingZeros(property?.bedrooms),
                                          //                                 style: AppTextStyleSU.regular13(
                                          //                                   AppColors.textWhiteColor,
                                          //                                 ),
                                          //                               ),
                                          //                               5.horizontalSpace,
                                          //                               SvgPicture.asset(
                                          //                                 ImagePath.propertyBathIcon,
                                          //                                 height: 24,
                                          //                                 width: 24,
                                          //                               ),
                                          //                               2.horizontalSpace,
                                          //                               Text(
                                          //                                 removeTrailingZeros(property?.bathrooms),
                                          //                                 style: AppTextStyleSU.regular13(
                                          //                                   AppColors.textWhiteColor,
                                          //                                 ),
                                          //                               ),
                                          //                             ],
                                          //                           ),
                                          //                           4.verticalSpace,
                                          //                           Row(
                                          //                             children: [
                                          //                               SvgPicture.asset(
                                          //                                 ImagePath.mapOutlinePinIcon,
                                          //                                 height: 16.h,
                                          //                                 width: 16.w,
                                          //                                 colorFilter: ColorFilter.mode(
                                          //                                   Colors.white,
                                          //                                   BlendMode.srcIn,
                                          //                                 ),
                                          //                               ),
                                          //                               4.horizontalSpace,
                                          //                               Expanded(
                                          //                                 child: Text(
                                          //                                   property?.address??'',
                                          //                                   // "Portland St. Mississauga, ON",
                                          //                                   style: AppTextStyleSU.regular16(
                                          //                                     AppColors.textWhiteColor,
                                          //                                   ),
                                          //                                   overflow: TextOverflow.ellipsis,
                                          //                                 ),
                                          //                               ),
                                          //                             ],
                                          //                           ),
                                          //                         ],
                                          //                       ),
                                          //                     ),
                                          //                   ),
                                          //                 ),
                                          //               ),
                                          //               Positioned(
                                          //                 right: 16,
                                          //                 top: 16,
                                          //                 child: ClipRRect(
                                          //                   child: BackdropFilter(
                                          //                     filter: ImageFilter.blur(
                                          //                       sigmaX: 15,
                                          //                       sigmaY: 15,
                                          //                     ),
                                          //                     child: CommonOverlayIcon(
                                          //                       padding: EdgeInsets.all(9),
                                          //                       iconPath: ImagePath.propertyShareIcon,
                                          //                       backgroundColor: AppColors.primaryText.withOpacity(.3),
                                          //                       size: 40,
                                          //                       onTap: () {
                                          //                         setState(() {
                                          //                           isCompareActive = !isCompareActive;
                                          //                           compareProperty.add( state.similarPropertiesResponse!.data!.referenceProperty!);
                                          //                           compareProperty.add(property!);
                                          //                         });
                                          //                       },
                                          //                     ),
                                          //                   ),
                                          //                 ),
                                          //               ),
                                          //               Visibility(
                                          //                 visible: isCompareActive,
                                          //                 child: Positioned(
                                          //                   left: 8.w,
                                          //                   top: 8.h,
                                          //                   child: Container(
                                          //                     padding: EdgeInsets.zero,
                                          //                     child: Transform.scale(
                                          //                       scale: 1.5,
                                          //                       child: Checkbox(
                                          //                         value: compareProperty.contains(property),
                                          //                         checkColor: Colors.white, // check mark color
                                          //                         fillColor: WidgetStateProperty.resolveWith<Color>((
                                          //                             Set<WidgetState> states,
                                          //                             ) {
                                          //                           if (states.contains(WidgetState.selected)) {
                                          //                             return AppColors.primaryColor; // filled when checked
                                          //                           }
                                          //                           return Colors.white; // white background before selected
                                          //                         }),
                                          //                         side: const BorderSide(
                                          //                           color: Colors.black,
                                          //                           width: 2,
                                          //                         ), // border for white box
                                          //                         onChanged: (value) {
                                          //                           setState(() {
                                          //                             if (value!) {
                                          //                               compareProperty.add(property!);
                                          //                             } else {
                                          //                               compareProperty.remove(property);
                                          //                             }
                                          //                           });
                                          //                         },
                                          //                       ),
                                          //                     ),
                                          //                   ),
                                          //                 ),
                                          //               ),
                                          //             ],
                                          //           ),
                                          //         ),
                                          //       );
                                          //     },
                                          //   ),
                                          // ),
                                          // 24.verticalSpace,
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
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
          ),
        );
  }

  TourStep get getTaskStatus {
    switch (taskDetails!.taskScheduleStatus) {
      case PropertyScheduleStatus.pending:
        return TourStep.scheduled;
      case PropertyScheduleStatus.completed:
        return TourStep.confirmed;
      case PropertyScheduleStatus.cancelled:
        return TourStep.cancelled;
      default:
        return TourStep.scheduled;
    }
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
}

class _BottomTaskButton extends StatelessWidget {
  final TaskData taskDetails;

  const _BottomTaskButton({super.key, required this.taskDetails});

  @override
  Widget build(BuildContext context) {
    final isTaskWithin24Hrs =
        taskDetails.taskScheduleStatus == PropertyScheduleStatus.pending &&
        taskDetails.date!.hour <= 24 &&
        taskDetails.date!.hour >= 4;
    if (isTaskWithin24Hrs) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Confirm Tour",
                style: AppTextStyleSU.semiBold24(AppColors.textWhiteColor),
              ),
              Text(
                "Auto Cancels:  ${formatRemainingTime(taskDetails.date!)}",
                style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
              ),
            ],
          ),
          16.verticalSpace,
          Row(
            children: [
              AppCommonOutlineButton(
                borderWidth: 1.5,
                borderRadius: BorderRadius.circular(16),
                borderColor: /*widget.tourStatus != PropertyScheduleStatus.confirmed.name ? AppColors.activeBorderColor :*/
                    AppColors.textWhiteColor,
                textColor: /*widget.tourStatus != PropertyScheduleStatus.confirmed.name ? AppColors.activeBorderColor : */
                    AppColors.textWhiteColor,
                text: "Cancel",
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              16.horizontalSpace,
              Expanded(
                child: AppCommonButton(
                  text: "Confirm",
                  onPressed: () {
                    NavigationService.navigateToReplacement(
                      AppRoutes.bottomNavigationBarView,
                    );
                    // if(isUserFaceVerified) {
                    //   showDialog(
                    //     context: context,
                    //     builder: (context) => TourConfirmDialogWidget(tour: widget.isShowReserveDetails,),
                    //   );
                    //   // NavigationService.navigateTo(AppRoutes.termsAndConditionView);
                    // } else {
                    //   showDialog(
                    //     context: NavigationService.context,
                    //     builder: (context) => ConfirmTourDialogWidget(isFromPropertyDetails: true,),
                    //   );
                    // }
                  },
                ),
              ),
            ],
          ),
          26.verticalSpace,
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (taskDetails.taskScheduleStatus == PropertyScheduleStatus.confirmed)
          Row(
            children: [
              SvgIcon(
                assetPath: ImagePath.arrivedIcon,
                height: 40.h,
                width: 40.w,
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Mark A. is on time",
                      style: AppTextStyleSU.semiBold20(
                        AppColors.textWhiteColor,
                      ),
                    ),
                    8.verticalSpace,
                    Text(
                      "Arriving at ${DateFormat("h:mm a").format(taskDetails!.date!)}",
                      style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                    ),
                  ],
                ),
              ),
              8.horizontalSpace,
              SvgIcon(
                assetPath: ImagePath.downArrowIcon,
                height: 8.h,
                width: 14.w,
                color: Colors.white,
              ),
            ],
          ),
        if (taskDetails.taskScheduleStatus == PropertyScheduleStatus.confirmed)
          24.verticalSpace,
        Row(
          children: [
            AppCommonOutlineButton(
              borderWidth: 1.5,
              borderRadius: BorderRadius.circular(16),
              borderColor: /*widget.tourStatus != PropertyScheduleStatus.confirmed.name ? AppColors.activeBorderColor :*/
                  AppColors.textWhiteColor,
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
                              tourId: taskDetails.id,
                              propertyId:
                                  taskDetails.propertyId ?? staticPropertyID!,
                            ),
                          );
                        },
                        cancelAnywayTap: () {
                          context.read<YourTourCubit>().cancelAnywayTap(
                            taskDetails.id!,
                            taskDetails.propertyId ?? staticPropertyID!,
                            context,
                          );
                        },
                      ),
                );
              },
            ),
            16.horizontalSpace,
            Expanded(
              child: AppCommonButton(
                text: "Reschedule",
                onPressed: () {
                  NavigationService.navigateToReplacement(
                    AppRoutes.bottomNavigationBarView,
                  );
                  // if(isUserFaceVerified) {
                  //   showDialog(
                  //     context: context,
                  //     builder: (context) => TourConfirmDialogWidget(tour: widget.isShowReserveDetails,),
                  //   );
                  //   // NavigationService.navigateTo(AppRoutes.termsAndConditionView);
                  // } else {
                  //   showDialog(
                  //     context: NavigationService.context,
                  //     builder: (context) => ConfirmTourDialogWidget(isFromPropertyDetails: true,),
                  //   );
                  // }
                },
              ),
            ),
          ],
        ),
        26.verticalSpace,
      ],
    );
  }
}
