import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/properties/cubit/map_state.dart';
import 'package:revun/app_pages/properties/widgets/auth_verification.dart';
import 'package:revun/app_pages/properties/widgets/google_map_widget.dart';
import 'package:revun/app_pages/properties/widgets/property_search_overlay.dart';
import 'package:revun/app_pages/properties/widgets/scheduled_tours_banner.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/widgets/wishlist_bottom_sheet.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_state.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/property_list_widget.dart';
import 'package:revun/common_widget/search_with_actions.dart';
import 'package:revun/common_widget/voice_search_button.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/debouncer.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class PropertiesView extends StatefulWidget {
  final GlobalKey? mapButtonKey;
  final GlobalKey? filterButtonKey;
  final GlobalKey? wishlistButtonKey;
  final GlobalKey? calendarButtonKey;

  const PropertiesView({
    super.key,
    this.mapButtonKey,
    this.filterButtonKey,
    this.wishlistButtonKey,
    this.calendarButtonKey,
  });

  @override
  State<PropertiesView> createState() => _PropertiesViewState();
}

class _PropertiesViewState extends State<PropertiesView> with RouteAware {
  final ScrollController _scrollController = ScrollController();
  final Debouncer _debouncer = Debouncer(milliseconds: 500);

  // int _centeredIndex = 0;
  late double
  itemHeight; // Adjust this value to match actual item height incl. spacing
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController controller = TextEditingController();

  // "Schedule More Tours" banner: only show once, on the first open after a
  // tour is scheduled. Read the pref flag on mount, then immediately clear it
  // so a later revisit of this screen doesn't show the banner again.
  bool _showScheduledToursBanner = false;

  @override
  void initState() {
    super.initState();
    itemHeight = 404.h;
    _showScheduledToursBanner = PreferencesManager.getBool(
      PreferencesKeys.showSimilarListingsBanner,
    );
    if (_showScheduledToursBanner) {
      PreferencesManager.setBool(
        PreferencesKeys.showSimilarListingsBanner,
        false,
      );
    }
    context.read<MapCubit>().loadPropertiesList();
    context.read<YourTourCubit>().fetchTour();

    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      // Infinite scroll trigger
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        context.read<MapCubit>().loadMoreProperties();
      }

      // Debounced scroll center detection
      _debouncer.run(() {
        final scrollOffset = _scrollController.offset;
        final screenHeight = MediaQuery.of(context).size.height;

        final centerOffset = scrollOffset + screenHeight / 2;
        final newCenteredIndex = centerOffset ~/ itemHeight;

        if (newCenteredIndex != context.read<MapCubit>().state.centeredIndex &&
            newCenteredIndex <
                (context.read<MapCubit>().state.propertiesModel?.data?.length ??
                    0)) {
          context.read<MapCubit>().updateCenteredIndex(newCenteredIndex);
          // setState(() {
          //   _centeredIndex = newCenteredIndex;
          // });
        }
        if (scrollOffset == 0.0) {
          context.read<MapCubit>().updateCenteredIndex(0);
        }
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      NavigationService.routeObserver.subscribe(this, route);
    }
  }

  /// Re-check the "show banner" pref (may have been set while this screen was
  /// sitting behind another) and refresh tours so the listener re-fires.
  void _refreshScheduledToursBanner() {
    final shouldShow = PreferencesManager.getBool(
      PreferencesKeys.showSimilarListingsBanner,
    );
    if (shouldShow) {
      PreferencesManager.setBool(
        PreferencesKeys.showSimilarListingsBanner,
        false,
      );
    }
    if (shouldShow != _showScheduledToursBanner) {
      setState(() => _showScheduledToursBanner = shouldShow);
    }
    if (shouldShow) {
      context.read<YourTourCubit>().fetchTour();
    }
  }

  @override
  void dispose() {
    NavigationService.routeObserver.unsubscribe(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<YourTourCubit, YourTourState>(
      listenWhen:
          (prev, curr) =>
              prev.tourAndTaskResponse != curr.tourAndTaskResponse &&
              curr.tourAndTaskResponse != null,
      listener: (context, tourState) {
        if (!_showScheduledToursBanner) return;
        final tours = tourState.tourAndTaskResponse?.data?.tours ?? [];
        Tour? upcomingTour;
        for (final t in tours) {
          final status = t.propertyScheduleStatus;
          if (status == PropertyScheduleStatus.pending ||
              status == PropertyScheduleStatus.confirmed) {
            upcomingTour = t;
            break;
          }
        }
        if (upcomingTour != null) {
          final property = upcomingTour.property;
          context.read<MapCubit>().loadPropertiesList(
            radius: "2000",
            latitude: property?.latitude,
            longitude: property?.longitude,
          );
        }
      },
      child: BlocBuilder<MapCubit, MapState>(
        builder: (context, state) {
          final cubit = context.read<MapCubit>();
          return Scaffold(
            body: SafeArea(
              top: !state.showSearchSuggestion,
              child: Stack(
                children: [
                  Column(
                    children: [
                      // ✅ This stays fixed (not scrollable)
                      state.enableCompareSelection
                          ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10.0),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap:
                                      () => cubit.changeEnableCompareSelection(
                                        false,
                                      ),
                                  child: Container(
                                    height: 40.h,
                                    width: 40.w,
                                    margin: EdgeInsets.fromLTRB(12.w, 8, 8, 8),
                                    padding: const EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(60.r),
                                    ),
                                    child: SvgPicture.asset(
                                      ImagePath.closeIcon,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                Spacer(),
                                Text(
                                  "${state.selectedProperties.length} Selected",
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.horizontalSpace,
                              ],
                            ),
                          )
                          : SearchWithActions(
                            searchController: _searchController,
                            onTapToggle: () {
                              FocusScope.of(context).unfocus();
                              NavigationService.navigateTo(
                                AppRoutes.propertiesMapView,
                              );
                            },
                            isShowList: false,
                            onTextFieldTap: () {
                              controller.clear();
                              context.read<VoiceSearchCubit>().reset();
                              cubit.changeSearchSuggestion(true);
                            },
                            onChanged: (value) {},
                            mapButtonKey: widget.mapButtonKey,
                            filterButtonKey: widget.filterButtonKey,
                            wishlistButtonKey: widget.wishlistButtonKey,
                            calendarButtonKey: widget.calendarButtonKey,
                          ),
                      6.verticalSpace,
                      // ✅ Scrollable area
                      Expanded(
                        child: BlocBuilder<MapCubit, MapState>(
                          builder: (context, state) {
                            if (state.isPropertiesLoading ||
                                state.propertiesModel == null) {
                              return Center(child: AppLoader());
                            } else if (state.propertiesModel?.data?.isEmpty ==
                                    true &&
                                state.isLoadingMore == false) {
                              return Center(
                                child: Text(
                                  AppLocalizations.of(context).propertiesNoDataAvailable,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                  ),
                                ),
                              );
                            } else {
                              return CustomScrollView(
                                key: const PageStorageKey('propertiesScroll'),
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                controller: _scrollController,
                                slivers: [
                                  if (_showScheduledToursBanner)
                                    BlocBuilder<YourTourCubit, YourTourState>(
                                      builder: (context, tourState) {
                                        final tours =
                                            tourState
                                                .tourAndTaskResponse
                                                ?.data
                                                ?.tours ??
                                            [];
                                        return SliverToBoxAdapter(
                                          child: Column(
                                            children: [
                                              SimilarListingsNearbyBanner(
                                                tours: tours,
                                                onClearFilter:
                                                    () => setState(
                                                      () =>
                                                          _showScheduledToursBanner =
                                                              false,
                                                    ),
                                              ),
                                              18.verticalSpace,
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  SliverList.separated(
                                    itemCount:
                                        state.propertiesModel?.data?.length ??
                                        0,
                                    separatorBuilder:
                                        (context, index) => 24.verticalSpace,
                                    itemBuilder: (context, index) {
                                      final property =
                                          state.propertiesModel?.data?[index];

                                      return PropertyListWidget(
                                        key: PageStorageKey(index),
                                        propertyId: property?.id,
                                        price:
                                            (property?.price ?? 0).toDouble(),
                                        onTap: () {
                                          FocusScope.of(context).unfocus();
                                          NavigationService.navigateTo(
                                            AppRoutes.propertyDetailsView,
                                            arguments: {"id": property?.id},
                                          );
                                        },
                                        onCompareTap:
                                            () => cubit
                                                .changeEnableCompareSelection(
                                                  true,
                                                ),
                                        onChangeCheckbox: (value) {
                                          cubit.manageSelectedProperties(
                                            property!,
                                          );
                                        },
                                        selectedCheckBox: state
                                            .selectedProperties
                                            .contains(property),
                                        showCheckBox:
                                            state.enableCompareSelection,
                                        onHeartTap: () async {
                                          if (token == null) {
                                            WishlistAuthenticationBottomSheet.show(
                                              context,
                                            );
                                            return;
                                          }
                                          bool isLiked =
                                              property?.liked ?? false;
                                          if (!isLiked) {
                                            await context
                                                .read<WishListCubit>()
                                                .addToLikedApiCall(
                                                  property!.id.toString(),
                                                );
                                            showModalBottomSheet(
                                              context: context,
                                              isScrollControlled: true,
                                              backgroundColor:
                                                  Colors.transparent,
                                              barrierColor: Colors.transparent,
                                              builder:
                                                  (c) => WishlistBottomSheet(
                                                    propertyId:
                                                        property!.id.toString(),
                                                  ),
                                            );
                                            // context.read<WishListCubit>().addToLikeCount();
                                            context.read<MapCubit>().addToLiked(
                                              index,
                                            );
                                          } else {
                                            await context
                                                .read<WishListCubit>()
                                                .removeLikedApiCall([
                                                  property!.id.toString(),
                                                ]);
                                            context
                                                .read<MapCubit>()
                                                .removeFromLiked(index);
                                            // context.read<WishListCubit>().removeLikedWishlist();
                                          }

                                          // context.read<MapCubit>().addToWishlist(index);
                                        },
                                        image: property?.thumbnailUrl ?? '',
                                        address: [
                                          property?.address,
                                          property?.city,
                                          property?.province,
                                        ].join(', '),
                                        // address: property?.address ?? '',
                                        bed: property?.bedrooms ?? '0',
                                        bath: property?.bathrooms ?? '0',
                                        isFavourite: property?.liked ?? false,
                                        // isFavourite: state.wishListedProperty.contains(index),
                                        showAnimation:
                                            index == state.centeredIndex,
                                      );
                                    },
                                  ),
                                  if (state.isLoadingMore)
                                    SliverToBoxAdapter(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 24,
                                        ),
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                    ),
                                  SliverToBoxAdapter(child: 90.verticalSpace),
                                ],
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  if (state.showSearchSuggestion)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          cubit.changeSearchSuggestion(false);
                        },
                      ),
                    ),
                  if (state.showSearchSuggestion)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {},
                      child: PropertySearchOverlay(
                        controller: controller,
                        onClose: () => cubit.changeSearchSuggestion(false),
                        onNearbyTap: () {
                          cubit.changeSearchSuggestion(false);
                          NavigationService.navigateTo(
                            AppRoutes.propertiesMapView,
                            arguments: {
                              'action': MapInitialAction.nearby,
                            },
                          );
                        },
                        onLocalInfoTap: () {
                          cubit.changeSearchSuggestion(false);
                          NavigationService.navigateTo(
                            AppRoutes.propertiesMapView,
                            arguments: {
                              'action': MapInitialAction.localInfo,
                            },
                          );
                        },
                        onCityTap: (label, _) {
                          _searchController.text = label;
                          context.read<MapCubit>().loadPropertiesList(
                            search: label,
                          );
                          cubit.changeSearchSuggestion(false);
                        },
                        onSuggestionTap: (city) async {
                          _searchController.text = city['description'];
                          context.read<MapCubit>().loadPropertiesList(
                            search: city['description'],
                          );
                          cubit.changeSearchSuggestion(false);
                        },
                        onRecentTap: (city, _) async {
                          _searchController.text = city;
                          context.read<MapCubit>().loadPropertiesList(
                            search: city,
                          );
                          cubit.changeSearchSuggestion(false);
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget overlayIcon({required String iconPath}) {
    return Container(
      height: 30,
      width: 30,
      padding: EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.iconOverlayColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: SvgPicture.asset(iconPath),
    );
  }

  @override
  void didPopNext() {
    _refreshScheduledToursBanner();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
  }
}

// class PropertiesData {
//   String image;
//   double price;
//   String address;
//   int bed;
//   int bath;
//
//   PropertiesData({
//     required this.image,
//     required this.price,
//     required this.address,
//     required this.bed,
//     required this.bath,
//   });
// }
