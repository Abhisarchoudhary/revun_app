import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rypm_app/app_pages/properties/cubit/map_cubit.dart';
import 'package:rypm_app/app_pages/properties/cubit/map_state.dart';
import 'package:rypm_app/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:rypm_app/app_pages/properties/widgets/destination_tile.dart';
import 'package:rypm_app/app_pages/properties/widgets/map_toggle_button.dart';
import 'package:rypm_app/app_pages/properties/widgets/nearby_list_widget.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/common_widget/search_with_actions.dart';
import 'package:rypm_app/common_widget/voice_search_button.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/debouncer.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/stack_dialog_loader.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class GoogleMapWidget extends StatefulWidget {
  const GoogleMapWidget({super.key});

  @override
  State<GoogleMapWidget> createState() => _GoogleMapWidgetState();
}

class _GoogleMapWidgetState extends State<GoogleMapWidget> {
  GoogleMapController? _mapController;
  late List<String> recentSearches = [];
  late List<String> recentSearchPlaceIdList = [];
  final ScrollController _nearbyScrollController = ScrollController();
  final ScrollController _scrollController = ScrollController();

  final Debouncer _debouncer = Debouncer(milliseconds: 500);
  final TextEditingController _searchController = TextEditingController();
  TextEditingController controller = TextEditingController();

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

  void _scrollToCenter(int index) {
    double itemWidth =
        (12.h * 2) + // horizontal padding inside the item
        17.h + // icon width
        8 + // spacing
        110; // approx text width (adjust if needed)

    double screenWidth = MediaQuery.of(context).size.width;

    double offset =
        (index * (itemWidth + 6)) - (screenWidth / 2) + (itemWidth / 2);

    if (offset < 0) offset = 0;

    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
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
                  mapType:
                      state.mapType == MapType.none
                          ? MapType.normal
                          : state.mapType,
                  initialCameraPosition: CameraPosition(
                    target: state.currentLocation!,
                    zoom: 16,
                    // tilt: state.mapType == MapType.none ? 90 :0,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                    cubit.mapController = controller;
                    cubit.onCurrentLocationSelected(controller);
                    cubit.setMarkersInsidePolygon(isFilter: false);
                    final currentState =
                        context.read<RentalPreferencesCubit>().state;
                    if (currentState.data?.city != null &&
                        currentState.data?.city.isNotEmpty) {
                      context.read<MapCubit>().fetchCitySuggestions(
                        currentState.data?.city,
                        isNavigateOnFirst: true,
                      );
                    } else {
                      context.read<MapCubit>().loadInitialLocation(controller);
                    }
                    // cubit.initClusterManager(state.allMarkers, controller);
                    // context.read<MapCubit>().loadInitialLocation(controller);
                    setState(() {});
                  },
                  onCameraMove: (position) {
                    cubit.resetCurrentLocation(position);
                    cubit.clusterManager?.onCameraMove(position);
                    FocusScope.of(context).unfocus();
                    if (state.showSearchSuggestion) {
                      cubit.changeSearchSuggestion(false);
                    }
                    setState(() {});
                  },
                  onCameraIdle: () {
                    cubit.clusterManager?.updateMap();
                    cubit.getCenterLatLng(
                      _mapController!,
                      state.showNearBySheet,
                    );
                  },
                  markers: state.displayMarkers,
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
                  // background: linear-gradient(0deg, #001D3D -13.46%, rgba(0, 29, 61, 0.41) 67.22%, rgba(241, 252, 255, 0.00) 100%);
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF003E82),
                      Color(0xFF00499A).withAlpha(41),
                      Color(0xFF9EC5FF).withAlpha(0),
                    ],
                    stops: const [0, .67, 1],
                  ),
                ),
              ),
              SafeArea(
                top: !state.showSearchSuggestion,
                child: GestureDetector(
                  behavior:
                      state.showSearchSuggestion
                          ? HitTestBehavior.opaque
                          : null,
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    if (state.showSearchSuggestion) {
                      cubit.changeSearchSuggestion(false);
                    }
                  },
                  child: Column(
                    children: [
                      state.showSearchSuggestion
                          ? ClipRRect(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                              child: Container(
                                constraints: BoxConstraints(
                                  maxHeight:
                                      MediaQuery.of(context).size.height /
                                      (recentSearches.isNotEmpty ? 1.25 : 1.45),
                                ),
                                decoration: BoxDecoration(
                                  color: Color(
                                    0xFF3D6195,
                                  ).withValues(alpha: 0.5),
                                  borderRadius:
                                      BorderRadiusDirectional.vertical(
                                        bottom: Radius.circular(16),
                                      ),
                                ),
                                child: SafeArea(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        12.verticalSpace,
                                        // Search Bar
                                        Container(
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              InkWell(
                                                onTap: () {
                                                  cubit.changeSearchSuggestion(
                                                    false,
                                                  );
                                                  controller.clear();
                                                  context
                                                      .read<VoiceSearchCubit>()
                                                      .reset();
                                                },
                                                child: SizedBox(
                                                  height: 20,
                                                  width: 36,
                                                  child: Transform.scale(
                                                    scaleX: 1.1,
                                                    child: Icon(
                                                      Icons.arrow_back_ios_new,
                                                      size: 17,
                                                    ),
                                                  ),
                                                  // child: Center(
                                                  //   child: SvgIcon(
                                                  //     assetPath:
                                                  //         ImagePath
                                                  //             .backArrowIcon,
                                                  //     height: 12,
                                                  //     width: 7,
                                                  //   ),
                                                  // ),
                                                ),
                                              ),
                                              Expanded(
                                                child: BlocConsumer<
                                                  VoiceSearchCubit,
                                                  VoiceSearchState
                                                >(
                                                  listener: (context, state) {
                                                    if (state.recognizedText !=
                                                        controller.text) {
                                                      controller.text =
                                                          state.recognizedText;
                                                      _debouncer.run(() {
                                                        cubit.fetchCitySuggestions(
                                                          state.recognizedText,
                                                        );
                                                      });
                                                    }
                                                  },
                                                  builder: (context, state) {
                                                    return TextField(
                                                      controller: controller,
                                                      style:
                                                          AppTextStyleSU.regular14(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                      autofocus: true,
                                                      decoration: InputDecoration(
                                                        isDense: true,
                                                        contentPadding:
                                                            EdgeInsets.zero,
                                                        hintText: 'Search Here',
                                                        hintStyle:
                                                            AppTextStyleSU.regular14(
                                                              AppColors
                                                                  .lightText,
                                                            ),
                                                        border:
                                                            InputBorder.none,
                                                        focusedBorder:
                                                            InputBorder.none,
                                                      ),
                                                      onChanged: (value) {
                                                        context
                                                            .read<
                                                              VoiceSearchCubit
                                                            >()
                                                            .setRecognizedText(
                                                              value,
                                                            );
                                                        _debouncer.run(() {
                                                          cubit
                                                              .fetchCitySuggestions(
                                                                value,
                                                              );
                                                        });
                                                      },
                                                    );
                                                  },
                                                ),
                                              ),
                                              Icon(
                                                Icons.search,
                                                color: AppColors.lightText,
                                                size: 22,
                                              ),
                                              // VoiceSearchButton(
                                              //   iconColor:
                                              //       AppColors.primaryColor,
                                              // ),
                                              16.horizontalSpace,
                                            ],
                                          ),
                                        ),
                                        20.verticalSpace,
                                        Expanded(
                                          child: SingleChildScrollView(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                if (recentSearches.isNotEmpty)
                                                  Text(
                                                    "Recent Searches",
                                                    style:
                                                        AppTextStyleSU.regular14(
                                                          AppColors
                                                              .textWhiteColor,
                                                        ),
                                                  ),
                                                if (recentSearches.isNotEmpty)
                                                  8.verticalSpace,
                                                if (recentSearches.isNotEmpty)
                                                  ListView.builder(
                                                    keyboardDismissBehavior:
                                                        ScrollViewKeyboardDismissBehavior
                                                            .onDrag,
                                                    shrinkWrap: true,
                                                    physics:
                                                        NeverScrollableScrollPhysics(),
                                                    itemCount:
                                                        recentSearches.length,
                                                    itemBuilder: (
                                                      context,
                                                      index,
                                                    ) {
                                                      return DestinationTile(
                                                        onTap: () async {
                                                          print(
                                                            "You are tapped here",
                                                          );
                                                          // cubit.onCurrentLocationSelected(_mapController!);
                                                          StackDialogLoader.show();
                                                          try {
                                                            cubit
                                                                .changeSearchSuggestion(
                                                                  false,
                                                                );
                                                            LatLng?
                                                            cityLatLng = await cubit
                                                                .getLatLngFromPlaceId(
                                                                  recentSearchPlaceIdList[index],
                                                                );
                                                            if (cityLatLng !=
                                                                null) {
                                                              print(
                                                                "cityLatLng ==> $cityLatLng",
                                                              );
                                                              final cameraUpdate =
                                                                  CameraUpdate.newCameraPosition(
                                                                    CameraPosition(
                                                                      target:
                                                                          cityLatLng,
                                                                      zoom: 16,
                                                                    ),
                                                                  );
                                                              _mapController
                                                                  ?.moveCamera(
                                                                    cameraUpdate,
                                                                  );
                                                            }
                                                          } catch (e) {
                                                            print(
                                                              "Error here ==> ${e.toString()}",
                                                            );
                                                          } finally {
                                                            StackDialogLoader.hide();
                                                          }
                                                        },
                                                        iconPath:
                                                            ImagePath
                                                                .whiteMapPinIcon,
                                                        title:
                                                            recentSearches[index],
                                                        subtitle: "City",
                                                      );
                                                    },
                                                  ),
                                                if (recentSearches.isNotEmpty)
                                                  8.verticalSpace,
                                                Text(
                                                  "Suggested destinations",
                                                  style:
                                                      AppTextStyleSU.regular14(
                                                        AppColors
                                                            .textWhiteColor,
                                                      ),
                                                ),
                                                8.verticalSpace,
                                                // Suggested Tiles
                                                state.citySuggestions.isEmpty
                                                    ? ListView(
                                                      keyboardDismissBehavior:
                                                          ScrollViewKeyboardDismissBehavior
                                                              .onDrag,
                                                      padding: EdgeInsets.only(
                                                        bottom: 8,
                                                      ),
                                                      shrinkWrap: true,
                                                      physics:
                                                          NeverScrollableScrollPhysics(),
                                                      children: [
                                                        DestinationTile(
                                                          onTap: () {
                                                            cubit.onCurrentLocationSelected(
                                                              _mapController!,
                                                            );
                                                            cubit
                                                                .changeSearchSuggestion(
                                                                  false,
                                                                );
                                                          },
                                                          iconPath:
                                                              ImagePath
                                                                  .nearbySuggestionIcon,
                                                          title: 'Nearby',
                                                          subtitle:
                                                              "Find what's nearby you",
                                                        ),
                                                        DestinationTile(
                                                          onTap: () {
                                                            cubit
                                                                .onMapOptionSelected(
                                                                  'Local Info',
                                                                );
                                                            cubit
                                                                .disableDrawing();
                                                            cubit
                                                                .changeSearchSuggestion(
                                                                  false,
                                                                );
                                                          },
                                                          iconPath:
                                                              ImagePath
                                                                  .localInfoSuggestionIcon,
                                                          title:
                                                              'Local Information',
                                                          subtitle:
                                                              'Looking for grocery stores or schools?',
                                                        ),
                                                        DestinationTile(
                                                          onTap: () {
                                                            cubit.changeLocation(
                                                              _mapController!,
                                                              LatLng(
                                                                // coordinates of New York
                                                                40.712776,
                                                                -74.005974,
                                                              ),
                                                            );
                                                            cubit
                                                                .changeSearchSuggestion(
                                                                  false,
                                                                );
                                                          },
                                                          iconPath:
                                                              ImagePath
                                                                  .newYorkLogo,
                                                          title:
                                                              'New York, USA',
                                                          subtitle:
                                                              'Find your next home in the heart of the city.',
                                                        ),
                                                        DestinationTile(
                                                          onTap: () {
                                                            cubit.changeLocation(
                                                              _mapController!,
                                                              LatLng(
                                                                // coordinates of Tokyo
                                                                35.689487,
                                                                139.691711,
                                                              ),
                                                            );
                                                            cubit
                                                                .changeSearchSuggestion(
                                                                  false,
                                                                );
                                                          },
                                                          iconPath:
                                                              ImagePath
                                                                  .tokyoLogo,
                                                          title: 'Tokyo, Japan',
                                                          subtitle:
                                                              'Live closer to everything that matters.',
                                                        ),
                                                        DestinationTile(
                                                          onTap: () {
                                                            cubit.changeLocation(
                                                              _mapController!,
                                                              LatLng(
                                                                // coordinates of Paris
                                                                48.856613,
                                                                2.352222,
                                                              ),
                                                            );
                                                            cubit
                                                                .changeSearchSuggestion(
                                                                  false,
                                                                );
                                                          },
                                                          iconPath:
                                                              ImagePath
                                                                  .parisLogo,
                                                          title:
                                                              'Paris, France',
                                                          subtitle:
                                                              'Move-in ready homes in top locations.',
                                                        ),
                                                        DestinationTile(
                                                          onTap: () {
                                                            cubit.changeLocation(
                                                              _mapController!,
                                                              LatLng(
                                                                // coordinates of Toronto
                                                                43.65107,
                                                                -79.347015,
                                                              ),
                                                            );
                                                            cubit
                                                                .changeSearchSuggestion(
                                                                  false,
                                                                );
                                                          },
                                                          iconPath:
                                                              ImagePath
                                                                  .torontoLogo,
                                                          title:
                                                              'Toronto, Canada',
                                                          subtitle:
                                                              'From studios to villas—find it all here.',
                                                        ),
                                                      ],
                                                    )
                                                    : ListView.builder(
                                                      keyboardDismissBehavior:
                                                          ScrollViewKeyboardDismissBehavior
                                                              .onDrag,
                                                      shrinkWrap: true,
                                                      physics:
                                                          NeverScrollableScrollPhysics(),
                                                      itemCount:
                                                          state
                                                              .citySuggestions
                                                              .length,
                                                      itemBuilder: (
                                                        context,
                                                        index,
                                                      ) {
                                                        final city =
                                                            state
                                                                .citySuggestions[index];
                                                        return DestinationTile(
                                                          onTap: () async {
                                                            print(
                                                              "You are tapped here",
                                                            );
                                                            // cubit.onCurrentLocationSelected(_mapController!);
                                                            StackDialogLoader.show();
                                                            try {
                                                              cubit
                                                                  .changeSearchSuggestion(
                                                                    false,
                                                                  );
                                                              LatLng?
                                                              cityLatLng = await cubit
                                                                  .getLatLngFromPlaceId(
                                                                    city['place_id'],
                                                                  );
                                                              saveRecentSearch(
                                                                city:
                                                                    city['description'],
                                                                placeId:
                                                                    city['place_id'],
                                                              );
                                                              if (cityLatLng !=
                                                                  null) {
                                                                print(
                                                                  "cityLatLng ==> $cityLatLng",
                                                                );
                                                                final cameraUpdate =
                                                                    CameraUpdate.newCameraPosition(
                                                                      CameraPosition(
                                                                        target:
                                                                            cityLatLng,
                                                                        zoom:
                                                                            16,
                                                                      ),
                                                                    );
                                                                _mapController
                                                                    ?.moveCamera(
                                                                      cameraUpdate,
                                                                    );
                                                              }
                                                            } catch (e) {
                                                              print(
                                                                "Error here ==> ${e.toString()}",
                                                              );
                                                            } finally {
                                                              StackDialogLoader.hide();
                                                            }
                                                          },
                                                          iconPath:
                                                              ImagePath
                                                                  .whiteMapPinIcon,
                                                          title:
                                                              city['description'],
                                                          subtitle: "City",
                                                          highlightText:
                                                              controller.text,
                                                        );
                                                      },
                                                    ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                          : SearchWithActions(
                            onTapToggle: () => NavigationService.goBack,
                            isShowList: true,
                            onTextFieldTap: () {
                              controller.clear();
                              context.read<VoiceSearchCubit>().reset();
                              cubit.changeSearchSuggestion(true);
                            },
                            searchController: _searchController,
                          ),

                      Visibility(
                        visible:
                            state.mapOptionSelection == 'Local Info' &&
                            !state.showSearchSuggestion,
                        replacement: const SizedBox.shrink(),
                        child: SizedBox(
                          height: 40.h,
                          child: ListView.separated(
                            shrinkWrap: true,
                            controller: _scrollController,
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: localInfoList.length,
                            itemBuilder: (context, index) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 4,
                                    sigmaY: 4,
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      sheetInitialOffset = 0.0;
                                      cubit.onLocalInfoSelected(
                                        index,
                                        context,
                                        localInfoList[index]['searchText'],
                                        mapPinPath:
                                            localInfoList[index]['mapPinIcon'],
                                        googleMapController: _mapController!,
                                        isGoOnFirstMarker: true,
                                      );
                                      _scrollToCenter(index);
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.h,
                                        vertical: 12.h,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color:
                                            state.localInfoSelectedIndex ==
                                                    index
                                                ? AppColors.newPrimaryColor
                                                : AppColors.primaryColor
                                                    .withOpacity(.5),
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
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
                            separatorBuilder:
                                (context, index) => 6.horizontalSpace,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Show this full-screen transparent detector *only* when selection is active
              if (state.showMapTypeSelection)
                Positioned.fill(
                  child: GestureDetector(
                    behavior:
                        HitTestBehavior
                            .translucent, // Ensures it captures taps on empty space
                    onTap: () {
                      cubit.changeMapTypeSelection(false); // Dismiss the toggle
                    },
                    child: Container(), // Invisible full screen tap layer
                  ),
                ),
              // Top-right map view toggle
              Visibility(
                visible: state.showMapTypeSelection,
                child: Positioned(
                  bottom: 105.h,
                  left: MediaQuery.of(context).size.width * .37,
                  child: MapViewToggle(
                    selectedView: state.mapType,
                    onChanged: (view) async {
                      cubit.changeMapTypeSelection(false);
                      double zoom = await _mapController?.getZoomLevel() ?? 13;
                      final visibleRegion =
                          await _mapController!.getVisibleRegion();
                      final double centerLat =
                          (visibleRegion.northeast.latitude +
                              visibleRegion.southwest.latitude) /
                          2;
                      final double centerLng =
                          (visibleRegion.northeast.longitude +
                              visibleRegion.southwest.longitude) /
                          2;
                      LatLng currentLatLng = LatLng(centerLat, centerLng);
                      print("view ===> $view");
                      if (view == MapType.none) {
                        final cameraUpdate = CameraUpdate.newCameraPosition(
                          CameraPosition(
                            target: currentLatLng,
                            // target: state.currentLocation!,
                            zoom: 18,
                            tilt: 90,
                          ),
                        );
                        cubit.onMapOptionSelected('3D');
                        _mapController?.moveCamera(cameraUpdate);
                      } else {
                        final cameraUpdate = CameraUpdate.newCameraPosition(
                          CameraPosition(
                            target: currentLatLng,
                            // target: state.currentLocation!,
                            // zoom: 16,
                            zoom: zoom == 18 ? zoom - 3 : zoom,
                          ),
                        );
                        if (view == MapType.satellite) {
                          cubit.onMapOptionSelected('Satellite');
                        } else {
                          cubit.onMapOptionSelected('Map');
                        }
                        _mapController?.moveCamera(cameraUpdate);
                      }
                      cubit.onMapTypeChanged(view);
                    },
                  ),
                ),
              ),
              Visibility(
                visible: state.mapOptionSelection == "Draw",
                child: Positioned(
                  bottom: 116.h,
                  right: MediaQuery.of(context).size.width * .29,
                  child: ClipRRect(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        if (state.circlePolygons.isEmpty) {
                          cubit.resetAll();
                          cubit.onMapOptionSelected('');
                        } else {
                          cubit.clearDrawings();
                          cubit.toggleDrawing();
                          cubit.setMarkersInsidePolygon(isFilter: false);
                        }
                      },
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 9.h,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF3D6195).withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Row(
                            children: [
                              SvgIcon(
                                assetPath: ImagePath.closeIcon,
                                height: 13,
                              ),
                              8.horizontalSpace,
                              Text(
                                state.circlePolygons.isEmpty
                                    ? "Exit Draw Mode"
                                    : "Remove Boundary",
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.textWhiteColor,
                                  textHeight: 16 / 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Visibility(
                visible:
                    state.mapOptionSelection == "Draw" &&
                    state.displayMarkers.isEmpty &&
                    state.circlePolygons.isNotEmpty,
                child: Positioned(
                  top: 138.h,
                  right: MediaQuery.of(context).size.width * .3,
                  child: InkWell(
                    onTap: () {
                      if (state.circlePolygons.isEmpty) {
                        cubit.resetAll();
                        cubit.onMapOptionSelected('');
                      } else {
                        cubit.clearDrawings();
                        cubit.toggleDrawing();
                        cubit.setMarkersInsidePolygon(isFilter: false);
                      }
                    },
                    child: ClipRRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 9.h,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF3D6195).withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          child: Text(
                            "No Properties Found",
                            style: AppTextStyleSU.semiBold14(
                              AppColors.textWhiteColor,
                              textHeight: 16 / 10,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom center control buttons
              Positioned(
                bottom: 50.h,
                left: 24.w,
                right: 24.w,
                child: MapControlButtons(
                  // selected: 'Satellite',
                  buttonItems: getSelectedList(state),
                  selected: state.mapOptionSelection ?? '',
                  googleMapController: _mapController,
                  locationEnable: state.locationEnable,
                  onSelected: (label) async {
                    print("label ==> $label");
                    print("mapOptionSelection ==> ${state.mapOptionSelection}");
                    if (label != state.mapOptionSelection) {
                      cubit.resetAll(resetMap: label == "Local Info");
                    }
                    if (label == "Local Info") {
                      cubit.clearDrawings();
                      cubit.setMarkersInsidePolygon(isFilter: false);
                    }
                    // handle selection
                    cubit.onMapOptionSelected(label);
                    if ((label == "Satellite" ||
                            label == "3D" ||
                            label == "Map") &&
                        state.mapOptionSelection == "Local Info") {
                      cubit.setMarkersInsidePolygon(isFilter: false);
                    }
                    if (label == "Draw" &&
                        state.mapOptionSelection == "Local Info") {
                      cubit.setMarkersInsidePolygon(isFilter: false);
                    }
                    if (label == "Draw" && state.mapOptionSelection != "Draw") {
                      cubit.toggleDrawing();
                    } /* else if (label == "Draw" &&
                        state.mapOptionSelection == "Draw") {
                      cubit.resetAll();
                    }*/ else {
                      cubit.disableDrawing();
                    }
                    if (label == "Satellite" ||
                        label == "3D" ||
                        label == "Map") {
                      // cubit.changeMapTypeSelection(true);
                      double zoom = await _mapController?.getZoomLevel() ?? 13;
                      final visibleRegion =
                          await _mapController!.getVisibleRegion();
                      final double centerLat =
                          (visibleRegion.northeast.latitude +
                              visibleRegion.southwest.latitude) /
                          2;
                      final double centerLng =
                          (visibleRegion.northeast.longitude +
                              visibleRegion.southwest.longitude) /
                          2;
                      LatLng currentLatLng = LatLng(centerLat, centerLng);
                      if (label == "Map") {
                        final cameraUpdate = CameraUpdate.newCameraPosition(
                          CameraPosition(
                            target: currentLatLng,
                            // target: state.currentLocation!,
                            zoom: 18,
                            tilt: 90,
                          ),
                        );
                        cubit.onMapOptionSelected('3D');
                        _mapController?.moveCamera(cameraUpdate);
                        cubit.onMapTypeChanged(MapType.none);
                      } else {
                        final cameraUpdate = CameraUpdate.newCameraPosition(
                          CameraPosition(
                            target: currentLatLng,
                            // target: state.currentLocation!,
                            // zoom: 16,
                            zoom: zoom == 18 ? zoom - 3 : zoom,
                          ),
                        );
                        if (label == "3D") {
                          cubit.onMapOptionSelected('Satellite');
                          cubit.onMapTypeChanged(MapType.satellite);
                        } else {
                          cubit.onMapOptionSelected('3D');
                          cubit.onMapTypeChanged(MapType.normal);
                        }
                        _mapController?.moveCamera(cameraUpdate);
                      }
                      // print("view ==> $view");
                      // cubit.onMapTypeChanged(view);
                    }
                  },
                ),
              ),
              // Location buttons
              Positioned(
                bottom: 116.h,
                right: 24.w,
                child: GestureDetector(
                  onTap:
                      () => context.read<MapCubit>().onCurrentLocationSelected(
                        _mapController!,
                      ),
                  child: Container(
                    height: 40.h,
                    width: 40.w,
                    decoration: BoxDecoration(
                      color:
                          state.locationEnable
                              ? AppColors.primaryColor.withOpacity(.5)
                              : Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        ImagePath.currentLocationIcon,
                        height: 20,
                        width: 20,
                        colorFilter:
                            state.locationEnable
                                ? ColorFilter.mode(
                                  AppColors.textWhiteColor,
                                  BlendMode.srcIn,
                                )
                                : ColorFilter.mode(
                                  AppColors.errorColor,
                                  BlendMode.srcIn,
                                ),
                      ),
                    ),
                  ),
                ),
              ),
              state.showNearBySheet
                  ? NearbyListWidget(
                    googlePlaceDetailsList: state.places,
                    title: localInfoList[state.localInfoSelectedIndex]['title'],
                    scrollController: _nearbyScrollController,
                  )
                  : SizedBox.shrink(),
              // Visibility(
              //   visible: state.showNearBySheet,
              //   maintainInteractivity: true,
              //   maintainSize: true,
              //   maintainState: true,
              //   maintainAnimation: true,
              //   child: NearbyListWidget(
              //   googlePlaceDetailsList: state.places,
              //   title: localInfoList[state.localInfoSelectedIndex]['title'],
              //     scrollController: _nearbyScrollController,
              // ),
              // )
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
    context.read<VoiceSearchCubit>().reset();
    controller.dispose();
    super.dispose();
  }

  List<String> getSelectedList(MapState state) {
    if (state.mapType == MapType.none) {
      return ['Local Info', '3D', 'Draw'];
    } else if (state.mapType == MapType.normal) {
      return ['Local Info', 'Map', 'Draw'];
    } else {
      return ['Local Info', 'Satellite', 'Draw'];
    }
  }

  void saveRecentSearch({required String city, required String placeId}) {
    List<String> saveDataList = recentSearches;
    List<String> saveDataListId = recentSearchPlaceIdList;
    saveDataList.add(city);
    saveDataListId.add(placeId);

    PreferencesManager.setStringList(
      PreferencesKeys.recentSearch,
      saveDataList,
    );
    PreferencesManager.setStringList(
      PreferencesKeys.recentSearchPlaceId,
      saveDataListId,
    );
  }
}
