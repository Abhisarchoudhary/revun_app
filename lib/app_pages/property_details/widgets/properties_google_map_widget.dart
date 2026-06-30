import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/app_pages/properties/widgets/nearby_list_widget.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_state.dart';
import 'package:revun/models/property_details_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../cubit/property_detail_cubit.dart';

class PropertiesGoogleMapWidget extends StatefulWidget {
  const PropertiesGoogleMapWidget({super.key});

  @override
  State<PropertiesGoogleMapWidget> createState() =>
      _PropertiesGoogleMapWidgetState();
}

class _PropertiesGoogleMapWidgetState extends State<PropertiesGoogleMapWidget>
    with RouteAware {
  GoogleMapController? _mapController;
  late PropertyDetailCubit _PropertyDetailCubit;
  final ItemScrollController _scrollController = ItemScrollController();
  final ScrollController _nearbyScrollController = ScrollController();

  bool _seededFromArgs = false;

  @override
  void initState() {
    final cubit = context.read<PropertyDetailCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.scrollTo(
        index: cubit.state.selectedIndex, // approx width of each item
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      // cubit.onInfoSelected(cubit.state.selectedItem,context,localInfoList[cubit.state.selectedItem]['searchText'],mapPinPath: localInfoList[cubit.state.selectedItem]['mapPinIcon'],googleMapController: _mapController!);
    });
    super.initState();
  }

  // void _scrollToCenter(int index) {
  //   double itemWidth =  (12.h * 2) +  // horizontal padding inside the item
  //       17.h +        // icon width
  //       8 +           // spacing
  //       110;           // approx text width (adjust if needed)
  //
  //   double screenWidth = MediaQuery.of(context).size.width;
  //
  //   double offset =
  //       (index * (itemWidth + 6)) - (screenWidth / 2) + (itemWidth / 2);
  //
  //   if (offset < 0) offset = 0;
  //
  //   _scrollController.animateTo(
  //     offset,
  //     duration: const Duration(milliseconds: 350),
  //     curve: Curves.easeOut,
  //   );
  // }

  void _scrollToAndCenterItem(int index) {
    _scrollController.scrollTo(
      index: index,
      duration: Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      alignment: 0.4, // 0.0 for top, 0.5 for center, 1.0 for bottom
    );
  }

  // Future<void> _setMapStyle() async {
  //   final style = await rootBundle.loadString('assets/map_style.json');
  //   _mapController?.setMapStyle(style);
  // }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: BlocBuilder<PropertyDetailCubit, PropertyDetailState>(
        builder: (context, state) {
          final cubit = context.read<PropertyDetailCubit>();
          return Stack(
            children: [
              GestureDetector(
                child: GoogleMap(
                  // style: cubit.buildCategoryStyle(localInfoList[state.selectedIndex]['searchText']),
                  style: '''[
  {
    "featureType": "poi",
    "stylers": [{ "visibility": "off" }]
  }
]''',
                  initialCameraPosition: CameraPosition(
                    target: state.propertyLocation,
                    zoom: 13,
                    // tilt: state.mapType == MapType.none ? 90 :0,
                  ),
                  onMapCreated: (controller) {
                    // _setMapStyle();
                    _mapController = controller;
                    // cubit.mapController = controller;
                    // cubit.initClusterManager(state.allMarkers, controller);
                    cubit.onInfoSelected(
                      state.selectedIndex,
                      context,
                      localInfoList[state.selectedIndex]['searchText'],
                      mapPinPath:
                          localInfoList[state.selectedIndex]['mapPinIcon'],
                      googleMapController: _mapController!,
                    );
                    setState(() {});
                  },
                  onCameraMove: (position) {
                    cubit.clusterManager?.onCameraMove(position);
                    FocusScope.of(context).unfocus();
                  },
                  onCameraIdle: () {
                    cubit.clusterManager?.updateMap();
                    cubit.getCenterLatLng(
                      mapType: localInfoList[state.selectedIndex]['searchText'],
                      mapPinPath:
                          localInfoList[state.selectedIndex]['mapPinIcon'],
                      googleMapController: _mapController!,
                      showNearBySheet: state.showNearBySheet,
                    );
                  },
                  markers: state.markers,
                  myLocationButtonEnabled: false,
                  myLocationEnabled: true,
                  zoomControlsEnabled: false,
                ),
              ),

              Positioned(
                top: 80.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 40.h,
                      width: MediaQuery.of(context).size.width - 60.w,
                      child: ScrollablePositionedList.separated(
                        itemScrollController: _scrollController,
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                              child: InkWell(
                                onTap: () {
                                  cubit.onInfoSelected(
                                    index,
                                    context,
                                    localInfoList[index]['searchText'],
                                    mapPinPath:
                                        localInfoList[index]['mapPinIcon'],
                                    googleMapController: _mapController!,
                                  );
                                  _scrollToAndCenterItem(index);
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.h,
                                    vertical: 12.h,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color:
                                        state.selectedIndex == index
                                            ? AppColors.newPrimaryColor
                                            : AppColors.newSurfaceColor
                                                .withOpacity(.5),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                        localInfoList[index]['image'],
                                        height: 17.h,
                                        width: 14.h,
                                        fit: BoxFit.fill,
                                      ),
                                      8.horizontalSpace,
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 1.0,
                                        ),
                                        child: Text(
                                          localInfoList[index]['title'],
                                          textAlign: TextAlign.center,
                                          style: AppTextStyleSU.regular16(
                                            Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (context, index) => 6.horizontalSpace,
                        itemCount: localInfoList.length,
                      ),
                    ),
                    8.horizontalSpace,
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 40.h,
                        width: 40.h,
                        padding: EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.newSurfaceColor.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: SvgIcon(
                          assetPath: ImagePath.closeIcon,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Align(alignment: Alignment.center,child: CustomPropertyMarker(text: '\$${Random().nextInt(1001) + 1000}',),),
              // Top-right map view toggle
              Positioned(
                bottom: 140,
                right: 30,
                child: GestureDetector(
                  onTap:
                      () => context
                          .read<PropertyDetailCubit>()
                          .onCurrentLocationSelected(_mapController!),
                  child: Container(
                    height: 40.h,
                    width: 40.w,
                    decoration: BoxDecoration(
                      color:
                          state.locationEnable
                              ? AppColors.newSurfaceColor.withValues(alpha: 0.5)
                              : Colors.white,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Center(
                      child: SvgIcon(
                        assetPath: ImagePath.currentLocationIcon,
                        height: 20,
                        width: 20,
                        color:
                            cubit.state.locationEnable
                                ? AppColors.textWhiteColor
                                : AppColors.errorColor,
                      ),
                    ),
                  ),
                ),
              ),
              //
              state.showNearBySheet
                  ? NearbyListWidget(
                    googlePlaceDetailsList: state.places,
                    title: localInfoList[state.selectedIndex]['title'],
                    fromPropertyDetails: true,
                    scrollController: _nearbyScrollController,
                  )
                  : SizedBox.shrink(),
            ],
          );
        },
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _PropertyDetailCubit = context.read<PropertyDetailCubit>();
    NavigationService.routeObserver.subscribe(this, ModalRoute.of(context)!);

    // Runs once, before the first build — seed the property location/details
    // from the route arguments so the GoogleMap's initialCameraPosition and the
    // marker are correct on first paint.
    if (_seededFromArgs) return;
    _seededFromArgs = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _PropertyDetailCubit.seedFromArgs(
        location: args['propertyLocation'] as LatLng?,
        model: args['propertyDetailsModel'] as PropertyDetailsModel?,
      );
    }
    _PropertyDetailCubit.addPropertyMarker();
  }

  @override
  void dispose() {
    NavigationService.routeObserver.unsubscribe(this);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
    _nearbyScrollController.dispose();
    super.dispose();
  }

  @override
  void didPopNext() {
    // Called when you return to this screen
    final nextRoute = ModalRoute.of(context);
    // if (nextRoute is MaterialPageRoute) {
    print("nextRoute is ModalBottomSheetRoute ===> ${nextRoute.runtimeType}");
    _PropertyDetailCubit.toggleBottomSheet(true);
    // }
  }
}
