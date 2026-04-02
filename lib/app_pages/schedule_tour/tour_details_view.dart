part of 'schedule_tour_view.dart';

class TourDetailsView extends StatefulWidget {
  // final double latitude;
  // final double longitude;
  final String? imagePath;
  final String? propertyId;
  final String? tourStatus;
  final String tourId;
  final bool? isCancelButtonActive;

  const TourDetailsView({
    super.key,
    this.isCancelButtonActive = true,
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

  TourDetailsData? tourDetailsData;

  @override
  void initState() {
    super.initState();
    // state = context.read<ScheduleTourCubit>().state;
    fetchSimilarProperties();
  }

  _loadTourDetails() async {
    tourDetailsData = await TourAndTaskServices.fetchTourDetails(widget.tourId);
    setState(() {});
  }

  Future<void> fetchSimilarProperties() async {
    isFetchingSimilarProperties = true;
    setState(() {});
    _loadTourDetails();
    await context.read<ScheduleTourCubit>().fetchSimilarProperties(
      widget.propertyId,
    );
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

  void _addMarkers() async {
    // state = context.read<ScheduleTourCubit>().state;
    Set<Marker> newMarkers = {};
    var icon = await Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.newSurfaceColor.withValues(alpha: 0.64),
          width: 3.w,
        ),
        shape: BoxShape.circle,
      ),
      child:
          (widget.imagePath != null)
              ? Image.network(widget.imagePath!)
              : Image.asset(ImagePath.tempHomeIcon),
    ).toBitmapDescriptor(
      logicalSize: const Size(80, 80),
      imageSize: const Size(200, 200),
    );
    newMarkers.add(
      Marker(
        markerId: MarkerId('current_location'),
        position: LatLng(
          double.parse(tourDetailsData?.property?.latitude ?? "0.0"),
          double.parse(tourDetailsData?.property?.longitude ?? "0.0"),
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
    print("isCancelButtonActive ==> ${widget.isCancelButtonActive}");
    print("tourStatus ==> ${widget.tourStatus}");
    final List<dynamic> addressParts =
        [
          tourDetailsData?.property?.address,
          tourDetailsData?.property?.city,
        ].where((e) => e != null && e.trim().isNotEmpty).toList();
    final address = addressParts.join(', ');
    return tourDetailsData == null
        ? Scaffold(body: AppLoader())
        : Scaffold(
          backgroundColor: AppColors.textWhiteColor,
          body: Stack(
            children: [
              Column(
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
                                mapType: MapType.normal,
                                initialCameraPosition: CameraPosition(
                                  target: LatLng(
                                    double.parse(
                                      tourDetailsData?.property?.latitude ??
                                          "0.0",
                                    ),
                                    double.parse(
                                      tourDetailsData?.property?.longitude ??
                                          "0.0",
                                    ),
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
                              left: 16.w,
                              right: 16.w,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        240.r,
                                      ),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(
                                          sigmaX: 10,
                                          sigmaY: 10,
                                        ),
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
                                      PropertyScheduleStatus.confirmed.name)
                                    ClipRRect(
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
                                            color: AppColors.newSurfaceColor
                                                .withValues(alpha: .3),
                                            borderRadius: BorderRadius.circular(
                                              24.r,
                                            ),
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
                                                style:
                                                    AppTextStyleSU.semiBold16(
                                                      AppColors.textWhiteColor,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 485.h,
                              right: 16.w,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24.r),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 4,
                                    sigmaY: 4,
                                  ),
                                  child: Container(
                                    height: 40.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.newSurfaceColor
                                          .withValues(alpha: .3),
                                      borderRadius: BorderRadius.circular(24.r),
                                    ),
                                    child: Row(
                                      children: [
                                        SvgIcon(
                                          assetPath:
                                              ImagePath.currentLocationIcon,
                                          height: 24.h,
                                          width: 24.w,
                                          color: Colors.white,
                                        ),
                                        4.horizontalSpace,
                                        Text(
                                          "Share location",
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
                            DraggableScrollableSheet(
                              initialChildSize: 0.34,
                              minChildSize: 0.34,
                              maxChildSize: .8,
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
                                      Expanded(
                                        child: SingleChildScrollView(
                                          controller: scrollController,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              10.verticalSpace,
                                              Center(
                                                child: Container(
                                                  height: 3.h,
                                                  width: 70.w,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        AppColors.textClayColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8.r,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              24.verticalSpace,
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16.0,
                                                    ),
                                                child: Row(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        NavigationService.navigateTo(
                                                          AppRoutes
                                                              .inviteTenantView,
                                                          arguments: true,
                                                        );
                                                      },
                                                      child: SvgPicture.string(
                                                        '''<svg width="129" height="42" viewBox="0 0 129 42" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="129" height="42" rx="12" fill="#F6F7F8"/>
<path d="M20.4993 15.167V26.8337M14.666 21.0003H26.3327" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M34.0703 15.5234H35.6406V27H34.0703V15.5234ZM37.9844 18.6328H39.3203V19.8203C39.7161 19.3307 40.1354 18.9792 40.5781 18.7656C41.0208 18.5521 41.513 18.4453 42.0547 18.4453C43.2422 18.4453 44.0443 18.8594 44.4609 19.6875C44.6901 20.1406 44.8047 20.7891 44.8047 21.6328V27H43.375V21.7266C43.375 21.2161 43.2995 20.8047 43.1484 20.4922C42.8984 19.9714 42.4453 19.7109 41.7891 19.7109C41.4557 19.7109 41.1823 19.7448 40.9688 19.8125C40.5833 19.9271 40.2448 20.1562 39.9531 20.5C39.7188 20.776 39.5651 21.0625 39.4922 21.3594C39.4245 21.651 39.3906 22.0703 39.3906 22.6172V27H37.9844V18.6328ZM47.5781 18.6328L49.8125 25.4453L52.1484 18.6328H53.6875L50.5312 27H49.0312L45.9453 18.6328H47.5781ZM54.8906 18.6719H56.3203V27H54.8906V18.6719ZM54.8906 15.5234H56.3203V17.1172H54.8906V15.5234ZM58.7344 16.2969H60.1562V18.6328H61.4922V19.7812H60.1562V25.2422C60.1562 25.5339 60.2552 25.7292 60.4531 25.8281C60.5625 25.8854 60.7448 25.9141 61 25.9141C61.0677 25.9141 61.1406 25.9141 61.2188 25.9141C61.2969 25.9089 61.388 25.901 61.4922 25.8906V27C61.3307 27.0469 61.1615 27.0807 60.9844 27.1016C60.8125 27.1224 60.625 27.1328 60.4219 27.1328C59.7656 27.1328 59.3203 26.9661 59.0859 26.6328C58.8516 26.2943 58.7344 25.8568 58.7344 25.3203V19.7812H57.6016V18.6328H58.7344V16.2969ZM66.3906 18.4453C66.9844 18.4453 67.5599 18.5859 68.1172 18.8672C68.6745 19.1432 69.099 19.5026 69.3906 19.9453C69.6719 20.3672 69.8594 20.8594 69.9531 21.4219C70.0365 21.8073 70.0781 22.4219 70.0781 23.2656H63.9453C63.9714 24.1146 64.1719 24.7969 64.5469 25.3125C64.9219 25.8229 65.5026 26.0781 66.2891 26.0781C67.0234 26.0781 67.6094 25.8359 68.0469 25.3516C68.2969 25.0703 68.474 24.7448 68.5781 24.375H69.9609C69.9245 24.6823 69.8021 25.026 69.5938 25.4062C69.3906 25.7812 69.1615 26.0885 68.9062 26.3281C68.4792 26.7448 67.9505 27.026 67.3203 27.1719C66.9818 27.2552 66.599 27.2969 66.1719 27.2969C65.1302 27.2969 64.2474 26.9193 63.5234 26.1641C62.7995 25.4036 62.4375 24.3411 62.4375 22.9766C62.4375 21.6328 62.8021 20.5417 63.5312 19.7031C64.2604 18.8646 65.2135 18.4453 66.3906 18.4453ZM68.6328 22.1484C68.5755 21.5391 68.4427 21.0521 68.2344 20.6875C67.849 20.0104 67.2057 19.6719 66.3047 19.6719C65.6589 19.6719 65.1172 19.9062 64.6797 20.375C64.2422 20.8385 64.0104 21.4297 63.9844 22.1484H68.6328ZM81.4141 15.2266C82.4922 15.2266 83.4245 15.4349 84.2109 15.8516C85.3516 16.4505 86.0495 17.5 86.3047 19H84.7656C84.5781 18.1615 84.1901 17.5521 83.6016 17.1719C83.013 16.7865 82.2708 16.5938 81.375 16.5938C80.3125 16.5938 79.4167 16.9922 78.6875 17.7891C77.9635 18.5859 77.6016 19.7734 77.6016 21.3516C77.6016 22.7161 77.901 23.8281 78.5 24.6875C79.099 25.5417 80.0755 25.9688 81.4297 25.9688C82.4661 25.9688 83.3229 25.6693 84 25.0703C84.6823 24.4661 85.0312 23.4922 85.0469 22.1484H81.4531V20.8594H86.4922V27H85.4922L85.1172 25.5234C84.5911 26.1016 84.125 26.5026 83.7188 26.7266C83.0365 27.112 82.1693 27.3047 81.1172 27.3047C79.7578 27.3047 78.5885 26.8646 77.6094 25.9844C76.5417 24.8802 76.0078 23.3646 76.0078 21.4375C76.0078 19.5156 76.5286 17.987 77.5703 16.8516C78.5599 15.7682 79.8411 15.2266 81.4141 15.2266ZM90.125 18.6328V24.1875C90.125 24.6146 90.1927 24.9635 90.3281 25.2344C90.5781 25.7344 91.0443 25.9844 91.7266 25.9844C92.7057 25.9844 93.3724 25.5469 93.7266 24.6719C93.9193 24.2031 94.0156 23.5599 94.0156 22.7422V18.6328H95.4219V27H94.0938L94.1094 25.7656C93.9271 26.0833 93.7005 26.3516 93.4297 26.5703C92.8932 27.0078 92.2422 27.2266 91.4766 27.2266C90.2839 27.2266 89.4714 26.8281 89.0391 26.0312C88.8047 25.6042 88.6875 25.0339 88.6875 24.3203V18.6328H90.125ZM101.109 18.4453C101.703 18.4453 102.279 18.5859 102.836 18.8672C103.393 19.1432 103.818 19.5026 104.109 19.9453C104.391 20.3672 104.578 20.8594 104.672 21.4219C104.755 21.8073 104.797 22.4219 104.797 23.2656H98.6641C98.6901 24.1146 98.8906 24.7969 99.2656 25.3125C99.6406 25.8229 100.221 26.0781 101.008 26.0781C101.742 26.0781 102.328 25.8359 102.766 25.3516C103.016 25.0703 103.193 24.7448 103.297 24.375H104.68C104.643 24.6823 104.521 25.026 104.312 25.4062C104.109 25.7812 103.88 26.0885 103.625 26.3281C103.198 26.7448 102.669 27.026 102.039 27.1719C101.701 27.2552 101.318 27.2969 100.891 27.2969C99.849 27.2969 98.9661 26.9193 98.2422 26.1641C97.5182 25.4036 97.1562 24.3411 97.1562 22.9766C97.1562 21.6328 97.5208 20.5417 98.25 19.7031C98.9792 18.8646 99.9323 18.4453 101.109 18.4453ZM103.352 22.1484C103.294 21.5391 103.161 21.0521 102.953 20.6875C102.568 20.0104 101.924 19.6719 101.023 19.6719C100.378 19.6719 99.8359 19.9062 99.3984 20.375C98.9609 20.8385 98.7292 21.4297 98.7031 22.1484H103.352ZM107.367 24.375C107.409 24.8438 107.526 25.2031 107.719 25.4531C108.073 25.9062 108.688 26.1328 109.562 26.1328C110.083 26.1328 110.542 26.0208 110.938 25.7969C111.333 25.5677 111.531 25.2161 111.531 24.7422C111.531 24.3828 111.372 24.1094 111.055 23.9219C110.852 23.8073 110.451 23.6745 109.852 23.5234L108.734 23.2422C108.021 23.0651 107.495 22.8672 107.156 22.6484C106.552 22.2682 106.25 21.7422 106.25 21.0703C106.25 20.2786 106.534 19.638 107.102 19.1484C107.674 18.6589 108.443 18.4141 109.406 18.4141C110.667 18.4141 111.576 18.7839 112.133 19.5234C112.482 19.9922 112.651 20.4974 112.641 21.0391H111.312C111.286 20.7214 111.174 20.4323 110.977 20.1719C110.654 19.8021 110.094 19.6172 109.297 19.6172C108.766 19.6172 108.362 19.7188 108.086 19.9219C107.815 20.125 107.68 20.3932 107.68 20.7266C107.68 21.0911 107.859 21.3828 108.219 21.6016C108.427 21.7318 108.734 21.8464 109.141 21.9453L110.07 22.1719C111.081 22.4167 111.758 22.6536 112.102 22.8828C112.648 23.2422 112.922 23.8073 112.922 24.5781C112.922 25.3229 112.638 25.9661 112.07 26.5078C111.508 27.0495 110.648 27.3203 109.492 27.3203C108.247 27.3203 107.365 27.0391 106.844 26.4766C106.328 25.9089 106.052 25.2083 106.016 24.375H107.367ZM114.812 16.2969H116.234V18.6328H117.57V19.7812H116.234V25.2422C116.234 25.5339 116.333 25.7292 116.531 25.8281C116.641 25.8854 116.823 25.9141 117.078 25.9141C117.146 25.9141 117.219 25.9141 117.297 25.9141C117.375 25.9089 117.466 25.901 117.57 25.8906V27C117.409 27.0469 117.24 27.0807 117.062 27.1016C116.891 27.1224 116.703 27.1328 116.5 27.1328C115.844 27.1328 115.398 26.9661 115.164 26.6328C114.93 26.2943 114.812 25.8568 114.812 25.3203V19.7812H113.68V18.6328H114.812V16.2969Z" fill="#001D3D"/>
</svg>
''',
                                                      ),
                                                    ),
                                                    12.horizontalSpace,
                                                    GestureDetector(
                                                      onTap: () {
                                                        openGoogleMapsDirections(
                                                          [
                                                            (tourDetailsData
                                                                        ?.property
                                                                        ?.latitude ??
                                                                    0.0)
                                                                .toString(),
                                                            (tourDetailsData
                                                                        ?.property
                                                                        ?.longitude ??
                                                                    0.0)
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
                                                        height: 42,
                                                        width: 108,
                                                      ),
                                                    ),
                                                    12.horizontalSpace,
                                                    GestureDetector(
                                                      onTap: () {
                                                        openUber(
                                                          destLat:
                                                              (tourDetailsData
                                                                          ?.property
                                                                          ?.latitude ??
                                                                      0.0)
                                                                  .toString(),
                                                          destLng:
                                                              (tourDetailsData
                                                                          ?.property
                                                                          ?.longitude ??
                                                                      0.0)
                                                                  .toString(),
                                                        );
                                                      },
                                                      child: Image.asset(
                                                        "assets/image_icons/uber_icon.png",
                                                        width: 108,
                                                        height: 42,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              24.verticalSpace,
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16.0,
                                                    ),
                                                child: Text(
                                                  "Tour Details",
                                                  style:
                                                      AppTextStyleSU.semiBold20(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ),
                                              24.verticalSpace,
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16.0,
                                                    ),
                                                child: Row(
                                                  children: [
                                                    SvgIcon(
                                                      assetPath:
                                                          tourDetailsData
                                                                      ?.status ==
                                                                  TourType
                                                                      .inPerson
                                                                      .name
                                                              ? ImagePath
                                                                  .personIcon
                                                              : ImagePath
                                                                  .virtualIcon,
                                                      width: 16.w,
                                                      height: 16.h,
                                                    ),
                                                    8.horizontalSpace,
                                                    Text(
                                                      tourDetailsData?.status ==
                                                              TourType
                                                                  .inPerson
                                                                  .name
                                                          ? "In Person Tour"
                                                          : "Virtual Tour",
                                                      style:
                                                          AppTextStyleSU.regular18(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              16.verticalSpace,
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16.0,
                                                    ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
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
                                                            TextOverflow
                                                                .ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              16.verticalSpace,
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
                                                              .calenderIcon,
                                                      width: 16.w,
                                                      height: 16.h,
                                                    ),
                                                    8.horizontalSpace,
                                                    Text(
                                                      DateFormat(
                                                        "EEEE, MMMM d, y",
                                                      ).format(
                                                        tourDetailsData!.date!,
                                                      ),
                                                      style:
                                                          AppTextStyleSU.regular18(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              16.verticalSpace,
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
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
                                                      ).format(
                                                        tourDetailsData!.date!,
                                                      ),
                                                      style:
                                                          AppTextStyleSU.regular18(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              24.verticalSpace,
                                              GestureDetector(
                                                onTap:
                                                    () => NavigationService.navigateTo(
                                                      AppRoutes
                                                          .propertyDetailsView,
                                                      arguments: {
                                                        'id': widget.propertyId,
                                                      },
                                                    ),
                                                child: Container(
                                                  margin:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16.0,
                                                      ),
                                                  padding: EdgeInsets.all(8),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          AppColors
                                                              .fieldBorderColor,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                        child: Image.asset(
                                                          ImagePath
                                                              .propertyTempImage,
                                                          height: 72.h,
                                                          width: 116.w,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Center(
                                                          child: Text(
                                                            "Property details",
                                                            style: AppTextStyleSU.semiBold18(
                                                              AppColors
                                                                  .primaryText,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SvgIcon(
                                                        assetPath:
                                                            ImagePath
                                                                .arrowRightIcon,
                                                        height: 12.h,
                                                        width: 7.w,
                                                      ),
                                                      8.horizontalSpace,
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              32.verticalSpace,
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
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
                                                            AppColors
                                                                .primaryColor,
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
                                                                          .profileImage1,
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
                                                              style: AppTextStyleSU.semiBold20(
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
                                                                    vertical:
                                                                        11.h,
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
                                                                    height:
                                                                        21.h,
                                                                    width: 21.w,
                                                                    colorFilter: const ColorFilter.mode(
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
                                                                        width:
                                                                            14.w,
                                                                      ),
                                                                      4.horizontalSpace,
                                                                      Padding(
                                                                        padding: const EdgeInsets.only(
                                                                          top:
                                                                              3.0,
                                                                        ),
                                                                        child: Text(
                                                                          "Rating",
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
                                                          Container(
                                                            margin:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      12,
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
                                                                      height:
                                                                          16,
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
                                                                  horizontal:
                                                                      12,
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
                                                                      height:
                                                                          16,
                                                                      width: 16,
                                                                      colorFilter: const ColorFilter.mode(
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
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                    24.verticalSpace,
                                                    TourStatusStepper(
                                                      currentStep:
                                                          getTourStatus,
                                                      time: DateFormat(
                                                        "h:mm a",
                                                      ).format(
                                                        tourDetailsData!.date!,
                                                      ),
                                                      date: DateFormat(
                                                        "dd/MM/yy",
                                                      ).format(
                                                        tourDetailsData!.date!,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              32.verticalSpace,
                                              BlocBuilder<
                                                ScheduleTourCubit,
                                                ScheduleTourState
                                              >(
                                                builder: (context, state) {
                                                  return Column(
                                                    children: [
                                                      if (state
                                                              .similarPropertiesResponse
                                                              ?.data
                                                              ?.similarProperties
                                                              ?.length !=
                                                          0)
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal:
                                                                    16.0,
                                                              ),
                                                          child: Align(
                                                            alignment:
                                                                AlignmentGeometry
                                                                    .centerLeft,
                                                            child: Text(
                                                              "Similar units",
                                                              style: AppTextStyleSU.semiBold20(
                                                                AppColors
                                                                    .primaryText,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      if (state
                                                              .similarPropertiesResponse
                                                              ?.data
                                                              ?.similarProperties
                                                              ?.length !=
                                                          0)
                                                        24.verticalSpace,
                                                      if (state
                                                              .similarPropertiesResponse
                                                              ?.data
                                                              ?.similarProperties
                                                              ?.length !=
                                                          0)
                                                        SizedBox(
                                                          height: 338.h,
                                                          child: ListView.separated(
                                                            scrollDirection:
                                                                Axis.horizontal,
                                                            shrinkWrap: true,
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      16.w,
                                                                ),
                                                            itemCount:
                                                                state
                                                                    .similarPropertiesResponse
                                                                    ?.data
                                                                    ?.similarProperties
                                                                    ?.length ??
                                                                0,
                                                            physics:
                                                                BouncingScrollPhysics(),
                                                            separatorBuilder:
                                                                (
                                                                  context,
                                                                  index,
                                                                ) =>
                                                                    8.horizontalSpace,
                                                            itemBuilder: (
                                                              context,
                                                              index,
                                                            ) {
                                                              final property =
                                                                  state
                                                                      .similarPropertiesResponse
                                                                      ?.data
                                                                      ?.similarProperties?[index];
                                                              bool isLiked =
                                                                  false;
                                                              return GestureDetector(
                                                                onTap: () {
                                                                  if (isCompareActive) {
                                                                    setState(() {
                                                                      if (compareProperty
                                                                          .contains(
                                                                            property,
                                                                          )) {
                                                                        // compareProperty.remove(property);
                                                                      } else {
                                                                        // compareProperty.add(property!);
                                                                      }
                                                                    });
                                                                  } else {
                                                                    NavigationService.navigateTo(
                                                                      AppRoutes
                                                                          .propertyDetailsView,
                                                                      arguments: {
                                                                        "id":
                                                                            property?.id,
                                                                      },
                                                                    );
                                                                  }
                                                                },
                                                                child: SizedBox(
                                                                  width: 338.w,
                                                                  child: Stack(
                                                                    children: [
                                                                      ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                              12,
                                                                            ),
                                                                        child: AppCacheImage(
                                                                          url:
                                                                              property?.thumbnailUrl ??
                                                                              '',
                                                                          // tempImage[getRandomBedUpTo3()],
                                                                          // ImagePath.homeImage,
                                                                          fit:
                                                                              BoxFit.cover,
                                                                          width:
                                                                              double.infinity,
                                                                          height:
                                                                              double.infinity,
                                                                        ),
                                                                      ),
                                                                      Positioned(
                                                                        bottom:
                                                                            0,
                                                                        right:
                                                                            0,
                                                                        left: 0,
                                                                        child: ClipRRect(
                                                                          borderRadius: BorderRadius.vertical(
                                                                            bottom: Radius.circular(
                                                                              12,
                                                                            ),
                                                                          ),
                                                                          child: BackdropFilter(
                                                                            filter: ImageFilter.blur(
                                                                              sigmaX:
                                                                                  7.1,
                                                                              sigmaY:
                                                                                  7.1,
                                                                            ),
                                                                            child: Container(
                                                                              padding: EdgeInsets.symmetric(
                                                                                horizontal:
                                                                                    10.h,
                                                                                vertical:
                                                                                    10.h,
                                                                              ),
                                                                              width:
                                                                                  MediaQuery.of(
                                                                                    context,
                                                                                  ).size.width *
                                                                                  0.8,
                                                                              decoration: BoxDecoration(
                                                                                color:
                                                                                    AppColors.iconOverlayColor,
                                                                              ),
                                                                              child: Column(
                                                                                crossAxisAlignment:
                                                                                    CrossAxisAlignment.start,
                                                                                mainAxisAlignment:
                                                                                    MainAxisAlignment.center,
                                                                                children: [
                                                                                  Row(
                                                                                    children: [
                                                                                      Expanded(
                                                                                        child: Text(
                                                                                          "\$${NumberFormat('#,###').format(property?.price ?? 0)}",
                                                                                          style: AppTextStyleSU.semiBold18(
                                                                                            AppColors.textWhiteColor,
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                      SvgPicture.asset(
                                                                                        ImagePath.propertyBadIcon,
                                                                                        height:
                                                                                            24,
                                                                                        width:
                                                                                            24,
                                                                                      ),
                                                                                      2.horizontalSpace,
                                                                                      Text(
                                                                                        removeTrailingZeros(
                                                                                          property?.bedrooms,
                                                                                        ),
                                                                                        style: AppTextStyleSU.regular13(
                                                                                          AppColors.textWhiteColor,
                                                                                        ),
                                                                                      ),
                                                                                      5.horizontalSpace,
                                                                                      SvgPicture.asset(
                                                                                        ImagePath.propertyBathIcon,
                                                                                        height:
                                                                                            24,
                                                                                        width:
                                                                                            24,
                                                                                      ),
                                                                                      2.horizontalSpace,
                                                                                      Text(
                                                                                        removeTrailingZeros(
                                                                                          property?.bathrooms,
                                                                                        ),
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
                                                                                        height:
                                                                                            16.h,
                                                                                        width:
                                                                                            16.w,
                                                                                        colorFilter: ColorFilter.mode(
                                                                                          Colors.white,
                                                                                          BlendMode.srcIn,
                                                                                        ),
                                                                                      ),
                                                                                      4.horizontalSpace,
                                                                                      Expanded(
                                                                                        child: Text(
                                                                                          property?.address ??
                                                                                              '',
                                                                                          // "Portland St. Mississauga, ON",
                                                                                          style: AppTextStyleSU.regular16(
                                                                                            AppColors.textWhiteColor,
                                                                                          ),
                                                                                          overflow:
                                                                                              TextOverflow.ellipsis,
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
                                                                        right:
                                                                            16,
                                                                        top: 16,
                                                                        child: ClipRRect(
                                                                          child: BackdropFilter(
                                                                            filter: ImageFilter.blur(
                                                                              sigmaX:
                                                                                  15,
                                                                              sigmaY:
                                                                                  15,
                                                                            ),
                                                                            child: CommonOverlayIcon(
                                                                              padding: EdgeInsets.all(
                                                                                9,
                                                                              ),
                                                                              iconPath:
                                                                                  ImagePath.propertyShareIcon,
                                                                              backgroundColor: AppColors.primaryText.withOpacity(
                                                                                .3,
                                                                              ),
                                                                              size:
                                                                                  40,
                                                                              onTap: () {
                                                                                setState(
                                                                                  () {
                                                                                    isCompareActive =
                                                                                        !isCompareActive;
                                                                                    compareProperty.add(
                                                                                      state.similarPropertiesResponse!.data!.referenceProperty!,
                                                                                    );
                                                                                    compareProperty.add(
                                                                                      property!,
                                                                                    );
                                                                                  },
                                                                                );
                                                                              },
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      Visibility(
                                                                        visible:
                                                                            isCompareActive,
                                                                        child: Positioned(
                                                                          left:
                                                                              8.w,
                                                                          top:
                                                                              8.h,
                                                                          child: Container(
                                                                            padding:
                                                                                EdgeInsets.zero,
                                                                            child: Transform.scale(
                                                                              scale:
                                                                                  1.5,
                                                                              child: Checkbox(
                                                                                value: compareProperty.contains(
                                                                                  property,
                                                                                ),
                                                                                checkColor:
                                                                                    Colors.white,
                                                                                // check mark color
                                                                                fillColor: WidgetStateProperty.resolveWith<
                                                                                  Color
                                                                                >(
                                                                                  (
                                                                                    Set<
                                                                                      WidgetState
                                                                                    >
                                                                                    states,
                                                                                  ) {
                                                                                    if (states.contains(
                                                                                      WidgetState.selected,
                                                                                    )) {
                                                                                      return AppColors.primaryColor; // filled when checked
                                                                                    }
                                                                                    return Colors.white; // white background before selected
                                                                                  },
                                                                                ),
                                                                                side: const BorderSide(
                                                                                  color:
                                                                                      Colors.black,
                                                                                  width:
                                                                                      2,
                                                                                ),
                                                                                // border for white box
                                                                                onChanged: (
                                                                                  value,
                                                                                ) {
                                                                                  setState(
                                                                                    () {
                                                                                      if (value!) {
                                                                                        compareProperty.add(
                                                                                          property!,
                                                                                        );
                                                                                      } else {
                                                                                        compareProperty.remove(
                                                                                          property,
                                                                                        );
                                                                                      }
                                                                                    },
                                                                                  );
                                                                                },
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
                                                        ),
                                                      112.verticalSpace,
                                                    ],
                                                  );
                                                },
                                              ),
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
              Positioned(
                bottom: 0,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      width: getScreenWidth(),
                      padding: EdgeInsets.only(left: 16, top: 16, right: 16),
                      decoration: BoxDecoration(
                        color: AppColors.newSurfaceColor.withValues(alpha: .5),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child:
                          widget.tourStatus ==
                                  PropertyScheduleStatus.cancelled.name
                              ? Column(
                                children: [
                                  AppCommonButton(
                                    width: getScreenWidth() - 32,
                                    text: "Book Again",
                                    backgroundColor: Colors.transparent,
                                    borderColor: Colors.white,
                                    onPressed: () async {
                                      NavigationService.navigateTo(
                                        AppRoutes.scheduleTourView,
                                        arguments: ScheduleTourArguments(
                                          useThreeStep: true,
                                          propertyId:
                                              widget.propertyId ??
                                              staticPropertyID!,
                                          tourId: widget.tourId,
                                        ),
                                      );
                                    },
                                  ),
                                  42.verticalSpace,
                                ],
                              )
                              : widget.isCancelButtonActive == true
                              ? Column(
                                children: [
                                  Row(
                                    children: [
                                      AppCommonOutlineButton(
                                        borderWidth: 1.5,
                                        borderRadius: BorderRadius.circular(16),
                                        borderColor: Colors.transparent,
                                        textColor: AppColors.activeBorderColor,
                                        text: "Cancel",
                                        onPressed: () {},
                                      ),
                                      16.horizontalSpace,
                                      Expanded(
                                        child: AppCommonButton(
                                          text: "Reserve",
                                          backgroundColor: Colors.transparent,
                                          borderColor: Colors.white,
                                          onPressed: () async {
                                            final timeDifference =
                                                tourDetailsData?.date
                                                    ?.difference(
                                                      DateTime.now(),
                                                    );
                                            if (!isUserFaceVerified) {
                                              await showDialog(
                                                context:
                                                    NavigationService.context,
                                                builder:
                                                    (context) =>
                                                        ConfirmTourDialogWidget(),
                                              );
                                              return;
                                            }
                                            if (timeDifference!.inHours >= 24 ||
                                                timeDifference.inHours <= 4) {
                                              showDialog(
                                                context:
                                                    NavigationService.context,
                                                builder:
                                                    (context) =>
                                                        DonnotMissTourWidget(
                                                          date:
                                                              tourDetailsData
                                                                  ?.date,
                                                        ),
                                              );
                                              return;
                                            }
                                            NavigationService.navigateTo(
                                              AppRoutes
                                                  .offerMoveInSelectionView,
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  42.verticalSpace,
                                ],
                              )
                              : BottomTourButton(tourDetails: tourDetailsData!),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
  }

  TourStep get getTourStatus {
    switch (tourDetailsData!.propertyScheduleStatus) {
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

class BottomTourButton extends StatefulWidget {
  final TourDetailsData tourDetails;

  const BottomTourButton({super.key, required this.tourDetails});

  @override
  State<BottomTourButton> createState() => _BottomTourButtonState();
}

class _BottomTourButtonState extends State<BottomTourButton> {
  bool isShowBottomButton = false;

  @override
  Widget build(BuildContext context) {
    final isTaskWithin24Hrs =
        widget.tourDetails.propertyScheduleStatus ==
            PropertyScheduleStatus.pending &&
        widget.tourDetails.date!.hour <= 24 &&
        widget.tourDetails.date!.hour >= 4;

    if (widget.tourDetails.propertyScheduleStatus !=
        PropertyScheduleStatus.completed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            // mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      "Mark A. has arrived",
                      style: AppTextStyleSU.semiBold20(
                        AppColors.textWhiteColor,
                      ),
                    ),
                    8.verticalSpace,
                    Text(
                      "Arrived at ${DateFormat("h:mm a").format(widget.tourDetails.date!)}",
                      style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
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
                  setState(() {
                    isShowBottomButton = !isShowBottomButton;
                  });
                },
              ),
            ],
          ),
          if (isShowBottomButton) 16.verticalSpace,
          if (isShowBottomButton)
            Row(
              children: [
                AppCommonOutlineButton(
                  borderWidth: 1.5,
                  borderRadius: BorderRadius.circular(16),
                  borderColor: /*widget.tourStatus != PropertyScheduleStatus.confirmed.name ? AppColors.activeBorderColor :*/
                      AppColors.textWhiteColor,
                  textColor: /*widget.tourStatus != PropertyScheduleStatus.confirmed.name ? AppColors.activeBorderColor : */
                      AppColors.textWhiteColor,
                  text: "Running late ?",
                  onPressed: () {
                    final tour = Tour(
                      id: widget.tourDetails.id,
                      propertyId:
                          widget.tourDetails.propertyId ?? staticPropertyID!,
                      date: widget.tourDetails.date,
                      property: Property(
                        thumbnailImage:
                            widget.tourDetails.property?.thumbnailUrl,
                        id: widget.tourDetails.property?.id,
                        latitude: widget.tourDetails.property?.latitude,
                        longitude: widget.tourDetails.property?.longitude,
                        address: widget.tourDetails.property?.address,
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
                    text: "Join meet now",
                    backgroundColor: AppColors.newPrimaryColor,
                    borderColor: Colors.transparent,
                    onPressed: () async {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "This will be work after Api integration",
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          42.verticalSpace,
        ],
      );
    }

    if (widget.tourDetails.propertyScheduleStatus ==
        PropertyScheduleStatus.confirmed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            // mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      "Mark A. is on time",
                      style: AppTextStyleSU.semiBold20(
                        AppColors.textWhiteColor,
                      ),
                    ),
                    8.verticalSpace,
                    Text(
                      "Arriving at ${DateFormat("h:mm a").format(widget.tourDetails.date!)}",
                      style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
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
                  setState(() {
                    isShowBottomButton = !isShowBottomButton;
                  });
                },
              ),
            ],
          ),
          if (isShowBottomButton) 16.verticalSpace,
          if (isShowBottomButton)
            Row(
              children: [
                AppCommonOutlineButton(
                  borderWidth: 1.5,
                  borderRadius: BorderRadius.circular(16),
                  borderColor: Colors.transparent,
                  textColor: AppColors.textWhiteColor,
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
                                  tourId: widget.tourDetails.id,
                                  propertyId:
                                      widget.tourDetails.propertyId ??
                                      staticPropertyID!,
                                ),
                              );
                            },
                            cancelAnywayTap: () {
                              context.read<YourTourCubit>().cancelAnywayTap(
                                widget.tourDetails.id!,
                                widget.tourDetails.propertyId ??
                                    staticPropertyID!,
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
                    text: "Reserve",
                    backgroundColor: Colors.transparent,
                    borderColor: Colors.white,
                    onPressed: () async {
                      final timeDifference = widget.tourDetails.date
                          ?.difference(DateTime.now());
                      if (!isUserFaceVerified) {
                        await showDialog(
                          context: NavigationService.context,
                          builder: (context) => ConfirmTourDialogWidget(),
                        );
                        return;
                      }
                      if (timeDifference!.inHours >= 24 ||
                          timeDifference.inHours <= 4) {
                        showDialog(
                          context: NavigationService.context,
                          builder:
                              (context) => DonnotMissTourWidget(
                                date: widget.tourDetails.date,
                              ),
                        );
                        return;
                      }
                      final tour = Tour(
                        id: widget.tourDetails.id,
                        propertyId:
                            widget.tourDetails.propertyId ?? staticPropertyID!,
                        date: widget.tourDetails.date,
                        property: Property(
                          thumbnailImage:
                              widget.tourDetails.property?.thumbnailUrl,
                          id: widget.tourDetails.property?.id,
                          latitude: widget.tourDetails.property?.latitude,
                          longitude: widget.tourDetails.property?.longitude,
                          address: widget.tourDetails.property?.address,
                        ),
                        // propertyScheduleStatus: PropertyScheduleStatus.confirmed,
                      );
                      context.read<YourTourCubit>().confirmTour(tour, context);
                    },
                  ),
                ),
              ],
            ),
          26.verticalSpace,
        ],
      );
    }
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
                "Auto Cancels:  ${formatRemainingTime(widget.tourDetails.date!)}",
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
                  backgroundColor: AppColors.newPrimaryColor,
                  borderColor: Colors.transparent,
                  onPressed: () async {
                    final timeDifference = widget.tourDetails.date?.difference(
                      DateTime.now(),
                    );
                    if (!isUserFaceVerified) {
                      await showDialog(
                        context: NavigationService.context,
                        builder: (context) => ConfirmTourDialogWidget(),
                      );
                      return;
                    }
                    if (timeDifference!.inHours >= 24 ||
                        timeDifference.inHours <= 4) {
                      showDialog(
                        context: NavigationService.context,
                        builder:
                            (context) => DonnotMissTourWidget(
                              date: widget.tourDetails.date,
                            ),
                      );
                      return;
                    }
                    final tour = Tour(
                      id: widget.tourDetails.id,
                      propertyId:
                          widget.tourDetails.propertyId ?? staticPropertyID!,
                      date: widget.tourDetails.date,
                      property: Property(
                        thumbnailImage:
                            widget.tourDetails.property?.thumbnailUrl,
                        id: widget.tourDetails.property?.id,
                        latitude: widget.tourDetails.property?.latitude,
                        longitude: widget.tourDetails.property?.longitude,
                        address: widget.tourDetails.property?.address,
                      ),
                      // propertyScheduleStatus: PropertyScheduleStatus.confirmed,
                    );
                    context.read<YourTourCubit>().confirmTour(tour, context);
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
        if (widget.tourDetails.propertyScheduleStatus ==
            PropertyScheduleStatus.confirmed)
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
                      "Arriving at ${DateFormat("h:mm a").format(widget.tourDetails!.date!)}",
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
        if (widget.tourDetails.propertyScheduleStatus ==
            PropertyScheduleStatus.confirmed)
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
                              tourId: widget.tourDetails.id,
                              propertyId:
                                  widget.tourDetails.propertyId ??
                                  staticPropertyID!,
                            ),
                          );
                        },
                        cancelAnywayTap: () {
                          context.read<YourTourCubit>().cancelAnywayTap(
                            widget.tourDetails.id!,
                            widget.tourDetails.propertyId ?? staticPropertyID!,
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
                  NavigationService.navigateTo(
                    AppRoutes.scheduleTourView,
                    arguments: ScheduleTourArguments(
                      useThreeStep: true,
                      propertyId:
                          widget.tourDetails.propertyId ?? staticPropertyID!,
                      tourId: widget.tourDetails.id,
                    ),
                  );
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
