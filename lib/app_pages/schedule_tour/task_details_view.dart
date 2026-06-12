part of 'schedule_tour_view.dart';

enum TaskType { maintenance, keysOrder }

class TaskDetailsView extends StatefulWidget {
  final String taskId;
  final TaskType taskType;

  const TaskDetailsView({
    super.key,
    required this.taskId,
    this.taskType = TaskType.keysOrder,
  });

  @override
  State<TaskDetailsView> createState() => _TaskDetailsViewState();
}

class _TaskDetailsViewState extends State<TaskDetailsView> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  TaskData? taskDetails;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final ValueNotifier<double> _sheetSizeNotifier = ValueNotifier(0.45);

  @override
  void initState() {
    super.initState();
    _sheetController.addListener(_onSheetChanged);
    _loadTaskDetails();
  }

  void _onSheetChanged() {
    if (_sheetController.isAttached) {
      _sheetSizeNotifier.value = _sheetController.size;
    }
  }

  Future<void> _loadTaskDetails() async {
    taskDetails = await TourAndTaskServices.fetchTaskDetails(widget.taskId);
    if (!mounted) return;
    setState(() {});
    _addMarkers();
  }

  Future<void> _addMarkers() async {
    final lat = double.tryParse(taskDetails?.latitude ?? '') ?? 43.6480;
    final lng = double.tryParse(taskDetails?.longitude ?? '') ?? -79.3850;

    final icon = await Container(
      decoration: BoxDecoration(
        border: Border.all(color: _getStatusBorderColor(), width: 3.w),
        shape: BoxShape.circle,
      ),
      child: Image.asset(ImagePath.tempHomeIcon),
    ).toBitmapDescriptor(
      logicalSize: const Size(80, 80),
      imageSize: const Size(200, 200),
    );

    if (!mounted) return;
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('task_location'),
          position: LatLng(lat, lng),
          icon: icon,
        ),
      };
    });
  }

  @override
  void dispose() {
    _sheetController.removeListener(_onSheetChanged);
    _sheetController.dispose();
    _sheetSizeNotifier.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  String get _address {
    final parts =
        [
          taskDetails?.streetAddress,
          taskDetails?.city,
          taskDetails?.province,
          taskDetails?.postalCode,
        ].where((e) => e != null && e.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  Color _getStatusBorderColor() {
    switch (taskDetails?.status) {
      case "PENDING":
        return AppColors.newSurfaceColor.withValues(alpha: 0.3);
      case "CONFIRMED":
        return AppColors.verifyColor.withValues(alpha: 0.64);
      case "CANCELLED":
        return AppColors.errorColor.withValues(alpha: 0.64);
      case "COMPLETED":
        return AppColors.textWhiteColor;
      default:
        return AppColors.newSurfaceColor.withValues(alpha: 0.3);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (taskDetails == null) {
      return Scaffold(body: AppLoader());
    }
    return Scaffold(
      backgroundColor: AppColors.textWhiteColor,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    ValueListenableBuilder<double>(
                      valueListenable: _sheetSizeNotifier,
                      builder: (context, sheetSize, _) {
                        final mapHeight =
                            (1 - (sheetSize - 0.15)) * getScreenHeight();
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeIn,
                          height: mapHeight,
                          child: GoogleMap(
                            mapType: MapType.normal,
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                double.tryParse(taskDetails?.latitude ?? '') ??
                                    43.6480,
                                double.tryParse(taskDetails?.longitude ?? '') ??
                                    -79.3850,
                              ),
                              zoom: 15,
                            ),
                            onMapCreated: (controller) {
                              _mapController = controller;
                            },
                            markers: _markers,
                            compassEnabled: true,
                            myLocationEnabled: true,
                            zoomControlsEnabled: true,
                            mapToolbarEnabled: false,
                            myLocationButtonEnabled: true,
                          ),
                        );
                      },
                    ),
                    _backButton(),
                    _shareLocationPill(),
                    DraggableScrollableSheet(
                      initialChildSize: 0.45,
                      minChildSize: 0.45,
                      maxChildSize: 0.85,
                      snap: true,
                      snapSizes: const [0.45, 0.85],
                      controller: _sheetController,
                      builder: (context, scrollController) {
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.textWhiteColor,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16.r),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              12.verticalSpace,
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
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: _directionsRow(),
                              ),
                              24.verticalSpace,
                              Expanded(
                                child: SingleChildScrollView(
                                  controller: scrollController,
                                  physics: const BouncingScrollPhysics(),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                        ),
                                        child: _serviceDetails(),
                                      ),
                                      24.verticalSpace,
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                        ),
                                        child:
                                            widget.taskType ==
                                                    TaskType.keysOrder
                                                ? _physicalKeyCard()
                                                : _maintenanceDetailsCard(),
                                      ),
                                      if (widget.taskType ==
                                          TaskType.keysOrder) ...[
                                        24.verticalSpace,
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                          ),
                                          child: _keysLocationNotice(),
                                        ),
                                      ],
                                      32.verticalSpace,
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                        ),
                                        child:
                                            widget.taskType ==
                                                    TaskType.keysOrder
                                                ? _meetTheHandyWorker()
                                                : _meetTheTechnician(),
                                      ),
                                      160.verticalSpace,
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
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  width: getScreenWidth(),
                  padding: EdgeInsets.only(left: 16.w, top: 16.h, right: 16.w),
                  decoration: BoxDecoration(
                    color: AppColors.newSurfaceColor.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      topRight: Radius.circular(16.r),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: _BottomTaskButton(
                      taskDetails: taskDetails!,
                      taskType: widget.taskType,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _backButton() {
    return Positioned(
      top: 60.h,
      left: 16.w,
      child: InkWell(
        onTap: () => Navigator.pop(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(240.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Container(
              height: 48.w,
              width: 48.w,
              decoration: BoxDecoration(
                color: const Color(0xFF3D6195).withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.textWhiteColor,
                size: 18.w,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _shareLocationPill() {
    return ValueListenableBuilder<double>(
      valueListenable: _sheetSizeNotifier,
      builder: (context, sheetSize, _) {
        final mapHeight = (1 - (sheetSize - 0.15)) * getScreenHeight();
        return Positioned(
          top: mapHeight - 56.h,
          right: 16.w,
          child: GestureDetector(
            onTap: () => _shareLocation(),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50.r),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  height: 40.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3D6195).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        color: AppColors.textWhiteColor,
                        size: 20.w,
                      ),
                      4.horizontalSpace,
                      Text(
                        AppLocalizations.of(context).scheduleTourShareLocation,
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
        );
      },
    );
  }

  void _shareLocation() {
    final lat = taskDetails?.latitude ?? '';
    final lng = taskDetails?.longitude ?? '';
    if (lat.isEmpty || lng.isEmpty) return;
    openGoogleMapsDirections('$lat,$lng');
  }

  Widget _directionsRow() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              final lat = taskDetails?.latitude ?? '';
              final lng = taskDetails?.longitude ?? '';
              if (lat.isEmpty || lng.isEmpty) return;
              openGoogleMapsDirections('$lat,$lng');
            },
            child: Container(
              height: 42.h,
              decoration: BoxDecoration(
                color: const Color(0xFFF6F7F8),
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.string(
                    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.89209 14.6743C7.48014 15.408 8.07906 16.3306 8.39248 16.8878C8.77418 17.6122 8.93244 18.1014 9.21638 18.9775C9.3824 19.4573 9.54066 19.6028 9.8727 19.6028C10.2358 19.6028 10.4018 19.3583 10.529 18.9775C10.7944 18.1555 10.9992 17.5302 11.3234 16.9342C12.574 14.5814 14.6128 12.9097 15.761 10.6188C15.761 10.6188 16.5166 9.21951 16.5166 7.25987C16.5166 5.43334 15.7719 4.16406 15.7719 4.16406L6.89674 14.6898L6.89209 14.6743Z" fill="#34A853"/>
<path d="M3.88293 10.3701C4.59822 11.9954 5.96207 13.4195 6.89303 14.6733L11.8271 8.83767C11.8271 8.83767 11.1304 9.74784 9.87209 9.74784C8.46945 9.74784 7.32747 8.63335 7.32747 7.22476C7.32747 6.25577 7.90622 5.58398 7.90622 5.58398C4.27549 6.12265 4.47719 7.00031 3.87207 10.367L3.88293 10.3701Z" fill="#FBBC04"/>
<path d="M11.8883 0.892578C13.533 1.42041 14.9295 2.53335 15.7673 4.15865L11.8263 8.84879C11.8263 8.84879 12.405 8.17391 12.405 7.20802C12.405 5.77002 11.1886 4.68494 9.87591 4.68494C8.62998 4.68494 7.9209 5.58427 7.9209 5.58427C8.22346 4.897 11.3499 1.12631 11.893 0.894126L11.8883 0.892578Z" fill="#4285F4"/>
<path d="M4.78223 2.95618C5.76283 1.79216 7.482 0.587891 9.85594 0.587891C11.0026 0.587891 11.873 0.891279 11.873 0.891279L7.91645 5.58142C7.64957 5.437 5.046 3.41436 4.78223 2.94999V2.95618Z" fill="#1A73E8"/>
<path d="M3.88237 10.3716C3.88237 10.3716 3.23535 9.08996 3.23535 7.24486C3.23535 5.49574 3.92116 3.96331 4.78695 2.97266L7.92117 5.60409L3.88702 10.3716H3.88237Z" fill="#EA4335"/>
</svg>
''',
                    height: 20.w,
                    width: 20.w,
                  ),
                  6.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).scheduleTourDirections,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ],
              ),
            ),
          ),
        ),
        8.horizontalSpace,
        Expanded(
          child: GestureDetector(
            onTap: () {
              final lat = taskDetails?.latitude ?? '';
              final lng = taskDetails?.longitude ?? '';
              if (lat.isEmpty || lng.isEmpty) return;
              openUber(destLat: lat, destLng: lng);
            },
            child: Image.asset(
              "assets/image_icons/uber_logo_wide.png",
              height: 42.h,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }

  Widget _serviceDetails() {
    final date = taskDetails?.date;
    final time = taskDetails?.time ?? taskDetails?.date;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourServiceDetails,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        16.verticalSpace,
        _serviceRow(
          icon: Icons.person_outline,
          //text: "${taskDetails?.consultation} Work Order",
          text: AppLocalizations.of(context).scheduleTourInPersonWorkOrder,
        ),
        16.verticalSpace,
        _serviceRow(
          icon: Icons.location_on_outlined,
          text:
              _address.isNotEmpty
                  ? _address
                  : AppLocalizations.of(context).scheduleTourAddressUnavailable,
        ),
        16.verticalSpace,
        _serviceRow(
          icon: Icons.calendar_today_outlined,
          text:
              date != null
                  ? DateFormat("EEEE, MMMM d, y").format(date)
                  : AppLocalizations.of(context).scheduleTourDateUnavailable,
        ),
        16.verticalSpace,
        _serviceRow(
          icon: Icons.access_time,
          text:
              time != null
                  ? "${DateFormat("h:mm a").format(time)} (Local Time)"
                  : AppLocalizations.of(context).scheduleTourTimeUnavailable,
        ),
      ],
    );
  }

  Widget _serviceRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryText, size: 18.w),
        8.horizontalSpace,
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _maintenanceDetailsCard() {
    return InkWell(
      onTap: () {
        // Navigate to maintenance details when wired up.
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 88.h,
        padding: EdgeInsets.fromLTRB(8.w, 6.h, 16.w, 6.h),
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.asset(
                ImagePath.maintenance,
                height: 72.h,
                width: 120.w,
                fit: BoxFit.cover,
              ),
            ),
            25.horizontalSpace,
            Expanded(
              child: Text(
                AppLocalizations.of(context).scheduleTourMaintenanceDetails,
                style: AppTextStyleSU.semiBold18(
                  AppColors.primaryText,
                ).copyWith(height: 24 / 18),
              ),
            ),
            Icon(Icons.chevron_right, size: 20.w, color: AppColors.primaryText),
          ],
        ),
      ),
    );
  }

  Widget _physicalKeyCard() {
    return Container(
      height: 88.h,
      padding: EdgeInsets.fromLTRB(8.w, 6.h, 16.w, 6.h),
      decoration: BoxDecoration(
        color: AppColors.textWhiteColor,
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Image.asset(
              "assets/images/event_scheduled_keys.png",
              height: 72.h,
              width: 80.w,
              fit: BoxFit.cover,
            ),
          ),
          16.horizontalSpace,
          Expanded(
            child: Text(
              AppLocalizations.of(context).scheduleTourPhysicalKeyConciergeService,
              style: AppTextStyleSU.semiBold18(
                AppColors.primaryText,
              ).copyWith(height: 24 / 18),
            ),
          ),
          Icon(Icons.chevron_right, size: 24.w, color: AppColors.primaryText),
        ],
      ),
    );
  }

  Widget _keysLocationNotice() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF176FEB).withValues(alpha: 0.4),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).scheduleTourLeaveKeysNotice,
            style: AppTextStyleSU.semiBold14(
              const Color(0xFF176FEB),
            ).copyWith(height: 1.2),
          ),
          16.verticalSpace,
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).scheduleTourKeysLocation,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
              ),
              Text(
                AppLocalizations.of(context).scheduleTourLockbox,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
                textAlign: TextAlign.right,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _meetTheHandyWorker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourMeetTheHandyWorker,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        24.verticalSpace,
        Row(
          children: [
            Stack(
              children: [
                Container(
                  height: 108.h,
                  width: 108.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage(ImagePath.profileImageRounded),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 6,
                  right: 4,
                  child: SvgIcon(
                    assetPath: ImagePath.verifiedBlueIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
              ],
            ),
            16.horizontalSpace,
            Text(
              "Anthony M",
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            ),
          ],
        ),
        16.verticalSpace,
        IntrinsicHeight(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _statBlock(
                  value: "4.7",
                  label: AppLocalizations.of(context).scheduleTourMetricRating,
                  iconPath: ImagePath.starOutLineIcon,
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                width: 1,
                color: AppColors.lightGrayBorderColor,
              ),
              Expanded(
                child: _statBlock(
                  value: "1,358",
                  label: AppLocalizations.of(context).scheduleTourMetricTours,
                  iconPath: ImagePath.pointIcon,
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                width: 1,
                color: AppColors.lightGrayBorderColor,
              ),
              Expanded(
                child: _statBlock(
                  value: "6",
                  label: AppLocalizations.of(context).scheduleTourMetricJobs,
                  iconPath: ImagePath.jobIcon,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _meetTheTechnician() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourMeetTheTechnician,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        24.verticalSpace,
        Row(
          children: [
            Stack(
              children: [
                Container(
                  height: 120.h,
                  width: 120.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage(ImagePath.profileImageRounded),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 6,
                  right: 4,
                  child: SvgIcon(
                    assetPath: ImagePath.verifiedBlueIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
              ],
            ),
            16.horizontalSpace,
            Text(
              "Mark A",
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
          ],
        ),
        16.verticalSpace,
        IntrinsicHeight(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _statBlock(
                  value: "4.7",
                  label: AppLocalizations.of(context).scheduleTourMetricRating,
                  iconPath: ImagePath.starOutLineIcon,
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                width: 1,
                color: AppColors.lightGrayBorderColor,
              ),
              Expanded(
                child: _statBlock(
                  value: "1358",
                  label: AppLocalizations.of(context).scheduleTourMetricPoints,
                  iconPath: ImagePath.pointIcon,
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                width: 1,
                color: AppColors.lightGrayBorderColor,
              ),
              Expanded(
                child: _statBlock(
                  value: "28",
                  label: AppLocalizations.of(context).scheduleTourMetricJobs,
                  iconPath: ImagePath.maintenanceToolIcon,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statBlock({
    required String value,
    required String label,
    required String iconPath,
  }) {
    return Column(
      children: [
        Text(value, style: AppTextStyleSU.regular18(AppColors.primaryText)),
        8.verticalSpace,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(iconPath, height: 16.h, width: 16.w),
            4.horizontalSpace,
            Padding(
              padding: EdgeInsets.only(top: 3.h),
              child: Text(
                label,
                style: AppTextStyleSU.regular16(AppColors.lightText),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BottomTaskButton extends StatelessWidget {
  final TaskData taskDetails;
  final TaskType taskType;

  const _BottomTaskButton({required this.taskDetails, required this.taskType});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _cancelButton(context),
            16.horizontalSpace,
            Expanded(child: _primaryButton(context)),
          ],
        ),
        26.verticalSpace,
      ],
    );
  }

  Widget _cancelButton(BuildContext context) => AppCommonOutlineButton(
    borderWidth: 1.5,
    borderRadius: BorderRadius.circular(16),
    borderColor: Colors.transparent,
    textColor: AppColors.textWhiteColor,
    text: AppLocalizations.of(context).scheduleTourCancel,
    onPressed: () {
      showDialog(
        context: NavigationService.context,
        builder:
            (_) => CancelShowingDialog(
              rescheduleTap: () {
                NavigationService.navigateTo(
                  AppRoutes.scheduleTourView,
                  arguments: ScheduleTourArguments(
                    useThreeStep: true,
                    tourId: taskDetails.id,
                    propertyId: taskDetails.propertyId ?? staticPropertyID!,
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
  );

  Widget _primaryButton(BuildContext context) {
    return AppCommonButton(
      borderColor: AppColors.textWhiteColor,
      text: AppLocalizations.of(context).scheduleTourReschedule,
      backgroundColor: Colors.transparent,
      onPressed: () {
        NavigationService.navigateTo(
          AppRoutes.scheduleTourView,
          arguments: ScheduleTourArguments(
            useThreeStep: true,
            propertyId: taskDetails.propertyId ?? staticPropertyID!,
            tourId: taskDetails.id,
          ),
        );
      },
    );
  }
}
