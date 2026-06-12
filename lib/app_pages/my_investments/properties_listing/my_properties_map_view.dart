import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/app_pages/my_investments/properties_listing/property_listing_detail.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/properties/cubit/map_state.dart';
import 'package:revun/app_pages/properties/widgets/nearby_list_widget.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class MyPropertiesMapView extends StatefulWidget {
  const MyPropertiesMapView({super.key});

  @override
  State<MyPropertiesMapView> createState() => _MyPropertiesMapViewState();
}

class _MyPropertiesMapViewState extends State<MyPropertiesMapView> {
  GoogleMapController? _mapController;
  BitmapDescriptor? _propertyMarkerIcon;
  BitmapDescriptor? _selectedMarkerIcon;
  late List<String> recentSearches = [];
  late List<String> recentSearchPlaceIdList = [];
  final ScrollController _nearbyScrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<PropertiesListData> properties = [
    PropertiesListData(
      id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      address: "422 Cherry Street, Toronto, ON M5A 4T3",
      bedrooms: "1",
      bathrooms: "1",
      updatedAt: DateTime.parse("2026-05-13T10:01:08.173Z"),
      latitude: "43.6494",
      longitude: "-79.3551",
      price: 2500,
      thumbnailUrl:
          "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
      propertyType: "Apartment",
      city: "Toronto",
      province: "Ontario",
      postalCode: "M5A 4T3",
      parkingGarage: 1,
      squareFeet: 650,
      propertyCondition: "New",
      availableDate: DateTime.parse("2026-06-01T00:00:00.000Z"),
      propertyStatus: "Vacant",
      liked: false,
      isNewProperty: false,
    ),
  ];

  ValueNotifier<PropertiesListData?> selectedProperty = ValueNotifier(null);

  @override
  void initState() {
    sheetInitialOffset == 0.0;
    recentSearches = PreferencesManager.getStringList(
      PreferencesKeys.recentSearch,
    );
    recentSearchPlaceIdList = PreferencesManager.getStringList(
      PreferencesKeys.recentSearchPlaceId,
    );

    final mapState = context.read<MapCubit>().state;
    context.read<MapCubit>().loadInitialLocation(_mapController);
    if (mapState.mapOptionSelection != "Draw") {
      context.read<MapCubit>().resetAll();
      context.read<MapCubit>().onMapOptionSelected('');
    }
    super.initState();
  }

  Future<void> _setCustomMarkerIcon() async {
    final normalBytes = await _createCircularMarker(
      ImagePath.tempPropertyKitchenImage,
      50,
      withBorder: false,
    );

    final selectedBytes = await _createCircularMarker(
      ImagePath.tempPropertyKitchenImage,
      50,
      withBorder: true,
    );

    _propertyMarkerIcon = BitmapDescriptor.bytes(normalBytes);
    _selectedMarkerIcon = BitmapDescriptor.bytes(selectedBytes);

    if (mounted) {
      setState(() {});
    }
  }

  Future<Uint8List> _createCircularMarker(
    String image,
    int size, {
    bool withBorder = false,
  }) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);

    final rect = Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());
    final radius = size / 2.0;

    // Draw circular clip
    canvas.clipPath(
      Path()..addOval(
        Rect.fromCircle(center: Offset(radius, radius), radius: radius),
      ),
    );

    final byteData = await rootBundle.load(image);
    final codec = await instantiateImageCodec(
      byteData.buffer.asUint8List(),
      targetWidth: size,
      targetHeight: size,
    );
    final frame = await codec.getNextFrame();
    final imageInfo = frame.image;

    paintImage(canvas: canvas, rect: rect, image: imageInfo, fit: BoxFit.cover);

    if (withBorder) {
      final borderPaint =
          Paint()
            ..color = AppColors.blueSegment
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2;

      canvas.drawCircle(Offset(radius, radius), radius - 2, borderPaint);
    }

    final picture = recorder.endRecording();
    final img = await picture.toImage(size, size);
    final byteDataOut = await img.toByteData(format: ImageByteFormat.png);
    return byteDataOut!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        flexibleSpace: SafeArea(
          child: Row(
            children: [
              IconButton(
                icon: Padding(
                  padding: EdgeInsets.only(left: 4.0, bottom: 4.0),
                  child: SvgPicture.asset(
                    ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                    colorFilter: ColorFilter.mode(
                      AppColors.textWhiteColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).propertiesSearchProperty,
                    hintStyle: AppTextStyleSU.regular16(
                      AppColors.textWhiteColor,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 4.0),
                      child: Icon(
                        Icons.search,
                        color: AppColors.textWhiteColor,
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100),
                      borderSide: BorderSide(
                        color: AppColors.textWhiteColor,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100),
                      borderSide: BorderSide(
                        color: AppColors.textWhiteColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  NavigationService.goBack;
                },
                child: SvgPicture.string(
                  '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.5 18.75H33M19.5 24H33M19.5 29.25H33" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.75 19.5C16.1642 19.5 16.5 19.1642 16.5 18.75C16.5 18.3358 16.1642 18 15.75 18C15.3358 18 15 18.3358 15 18.75C15 19.1642 15.3358 19.5 15.75 19.5Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.75 24.75C16.1642 24.75 16.5 24.4142 16.5 24C16.5 23.5858 16.1642 23.25 15.75 23.25C15.3358 23.25 15 23.5858 15 24C15 24.4142 15.3358 24.75 15.75 24.75Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.75 30C16.1642 30 16.5 29.6642 16.5 29.25C16.5 28.8358 16.1642 28.5 15.75 28.5C15.3358 28.5 15 28.8358 15 29.25C15 29.6642 15.3358 30 15.75 30Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
              ),
              16.horizontalSpace,
            ],
          ),
        ),
      ),
      body: BlocBuilder<MapCubit, MapState>(
        builder: (context, state) {
          final cubit = context.read<MapCubit>();
          if (state.currentLocation == null) {
            return AppLoader();
          }
          return Stack(
            children: [
              GestureDetector(
                onPanStart:
                    state.drawPolygonEnabled
                        ? (details) => cubit.clearDrawings()
                        : null,
                onPanUpdate:
                    state.drawPolygonEnabled
                        ? (details) async {
                          // final controller = await _mapController.future;
                          cubit.handlePanUpdate(
                            details,
                            _mapController!,
                            Platform.isAndroid,
                          );
                        }
                        : null,
                onPanEnd:
                    state.drawPolygonEnabled
                        ? (_) {
                          cubit.finalizePolygonFromPan();
                          cubit.setMarkersInsidePolygon();
                          cubit.resetPanDrawing();
                        }
                        : null,
                child: GoogleMap(
                  style: '''[
  {
    "featureType": "poi",
    "stylers": [{ "visibility": "off" }]
  }
]''',
                  mapType: MapType.normal,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      double.tryParse(properties.first.latitude ?? "0.0") ??
                          0.0,
                      double.tryParse(properties.first.longitude ?? "0.0") ??
                          0.0,
                    ),
                    zoom: 16,
                    // tilt: state.mapType == MapType.none ? 90 :0,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                    cubit.mapController = controller;
                    _setCustomMarkerIcon();
                  },
                  onCameraMove: (position) {
                    cubit.resetCurrentLocation(position);
                    cubit.clusterManager?.onCameraMove(position);
                  },
                  onCameraIdle: () {
                    cubit.clusterManager?.updateMap();
                    cubit.getCenterLatLng(
                      _mapController!,
                      state.showNearBySheet,
                    );
                  },

                  markers:
                      _propertyMarkerIcon == null
                          ? {}
                          : {
                            Marker(
                              markerId: MarkerId(properties.first.id ?? ""),
                              position: LatLng(
                                double.tryParse(
                                      properties.first.latitude ?? "0.0",
                                    ) ??
                                    0.0,
                                double.tryParse(
                                      properties.first.longitude ?? "0.0",
                                    ) ??
                                    0.0,
                              ),
                              icon:
                                  selectedProperty.value?.id ==
                                          properties.first.id
                                      ? (_selectedMarkerIcon ??
                                          _propertyMarkerIcon!)
                                      : _propertyMarkerIcon!,
                              onTap: () {
                                selectedProperty.value = properties.first;
                                setState(() {});
                                debugPrint(
                                  "Marker tapped: ${properties.first.id}",
                                );

                                // Example: animate camera to marker
                                _mapController?.animateCamera(
                                  CameraUpdate.newLatLng(
                                    LatLng(
                                      double.tryParse(
                                            properties.first.latitude ?? "0.0",
                                          ) ??
                                          0.0,
                                      double.tryParse(
                                            properties.first.longitude ?? "0.0",
                                          ) ??
                                          0.0,
                                    ),
                                  ),
                                );

                                //show map card below
                              },
                            ),
                          },
                  polygons: state.circlePolygons,
                  polylines: state.userPolyLines,
                  myLocationButtonEnabled: false,
                  myLocationEnabled: true,
                ),
              ),
              Container(
                height: 145.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primaryColor.withAlpha(105),
                      AppColors.primaryColor.withAlpha(0),
                    ],
                    stops: const [0, .67, 1],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: SafeArea(
                  child: ValueListenableBuilder(
                    valueListenable: selectedProperty,
                    builder: (context, value, child) {
                      if (selectedProperty.value == null) {
                        return const SizedBox.shrink();
                      }
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            PropertyListingDetail.route(
                              selectedProperty.value?.id ?? "",
                            ),
                          );
                        },
                        child: Container(
                          width: getScreenWidth(),
                          height: 282.h,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              children: [
                                PageView.builder(
                                  controller: PageController(initialPage: 0),
                                  scrollDirection: Axis.horizontal,
                                  itemCount: 1,
                                  itemBuilder: (context, index) {
                                    return Image.asset(
                                      ImagePath.tempPropertyKitchenImage,
                                      height: 282.h,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    );
                                  },
                                ),
                                Positioned(
                                  bottom: 0,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(16),
                                      bottomRight: Radius.circular(16),
                                    ),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: 12,
                                        sigmaY: 12,
                                      ),
                                      child: Container(
                                        height: 64.h,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 11,
                                        ),
                                        width: getScreenWidth() * .92,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor
                                              .withAlpha(76),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            SvgPicture.string(
                                              '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M20 10.25C16.2734 10.25 13.25 13.1277 13.25 16.6719C13.25 20.75 17.75 27.2127 19.4023 29.4448C19.4709 29.5391 19.5608 29.6157 19.6647 29.6686C19.7686 29.7215 19.8835 29.749 20 29.749C20.1165 29.749 20.2314 29.7215 20.3353 29.6686C20.4392 29.6157 20.5291 29.5391 20.5977 29.4448C22.25 27.2136 26.75 20.7533 26.75 16.6719C26.75 13.1277 23.7266 10.25 20 10.25Z" stroke="white" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20 19.25C21.2426 19.25 22.25 18.2426 22.25 17C22.25 15.7574 21.2426 14.75 20 14.75C18.7574 14.75 17.75 15.7574 17.75 17C17.75 18.2426 18.7574 19.25 20 19.25Z" stroke="white" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                    Colors.white,
                                                    BlendMode.srcIn,
                                                  ),
                                            ),
                                            Container(
                                              constraints: BoxConstraints(
                                                maxWidth: 250.w,
                                              ),
                                              child: Text(
                                                [
                                                  selectedProperty
                                                      .value
                                                      ?.address,
                                                  selectedProperty.value?.city,
                                                  selectedProperty
                                                      .value
                                                      ?.province,
                                                  selectedProperty
                                                      .value
                                                      ?.postalCode,
                                                ].join(', '),
                                                style: AppTextStyleSU.regular16(
                                                  AppColors.textWhiteColor,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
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
                                  child: GestureDetector(
                                    onTap: () {
                                      selectedProperty.value = null;
                                    },
                                    child: Container(
                                      height: 40,
                                      width: 40,
                                      padding: EdgeInsets.all(13),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          100,
                                        ),
                                      ),
                                      child: SvgPicture.asset(
                                        ImagePath.closeIcon,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
    _nearbyScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
