import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:revun/app_pages/my_stays/current_stay_view.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/models/my_stays/reserve.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class MyStaysView extends StatefulWidget {
  const MyStaysView({super.key});

  @override
  State<MyStaysView> createState() => _MyStaysViewState();
}

class _MyStaysViewState extends State<MyStaysView>
    with TickerProviderStateMixin {
  late TabController _tabController;

  /// Reservations fetched from `GET /my-stays/reserves`. Kept as [Reserve] so
  /// property details (bedrooms/bathrooms) are available; adapted to [Offer]
  /// only where the existing offers UI/detail screen require it.
  List<Reserve> _reserves = [];
  ApiResponseState _reservesState = ApiResponseState.loading;

  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchReserves());
  }

  Future<void> _fetchReserves() async {
    final tenantId = context.read<AuthCubit>().state.userData?.id;
    if (tenantId == null || tenantId.isEmpty) {
      if (mounted) setState(() => _reservesState = ApiResponseState.error);
      return;
    }

    if (mounted) setState(() => _reservesState = ApiResponseState.loading);

    // Reserves the user owns (is primary tenant of) plus reserves they only
    // occupy. The occupant ones are discovered via `my-occupants` and loaded
    // through the primary tenant, so an occupant's My Stays is no longer empty.
    final results = await Future.wait([
      MyStaysService.getReserves(tenantId: tenantId),
      MyStaysService.getOccupantReserves(tenantId: tenantId),
    ]);
    if (!mounted) return;

    final merged = <String, Reserve>{};
    for (final reserve in results.expand((r) => r)) {
      final key = reserve.id ?? '${reserve.tenantId}|${reserve.propertyId}';
      merged.putIfAbsent(key, () => reserve);
    }

    setState(() {
      _reserves = merged.values.toList();
      _reservesState =
          _reserves.isEmpty
              ? ApiResponseState.noData
              : ApiResponseState.success;
    });
  }

  List<String> _tabList(BuildContext context) => [
    AppLocalizations.of(context).myStaysCurrentStay,
    AppLocalizations.of(context).myStaysOffers,
    AppLocalizations.of(context).myStaysMovedOut,
  ];

  final List<Map<String, String>> userData = [
    {"image": "assets/my_stays/profile1.png", "name": "John D"},
    {"image": "assets/my_stays/name.png", "name": "Emily C"},
  ];

  final List<Offer> offers = [
    Offer(
      id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
      expiresIn: "16h 19m",
      status: OfferStatus.pending.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      offerAmount: 1650,
      property: Property(
        id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
        name: "422 Cherry Street, Toronto, ON M5A 4T3",
        address: "422 Cherry Street, Toronto, ON M5A 4T3",
        latitude: "43.6494",
        longitude: "-79.3551",
        thumbnailImage:
            "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
    Offer(
      id: "c1ca5fb1-9643-4e8b-9bed-e00b339732ac",
      createdAt: DateTime.parse("2026-01-19T12:41:53.988Z"),
      moveInDate: DateTime.parse("2026-02-01T00:00:00.000Z"),
      expiresIn: "19h 59m",
      status: OfferStatus.pending.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "c1ca5fb1-9643-4e8b-9bed-e00b339732ac",
      offerAmount: 3500,
      property: Property(
        id: "c1ca5fb1-9643-4e8b-9bed-e00b339732ac",
        name: "Main Street, Toronto, ON M5V 2H1",
        address: "Main Street, Toronto, ON M5V 2H1",
        latitude: "43.6532",
        longitude: "-79.3832",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
    Offer(
      id: "156fa403-59e4-4efc-bdaa-03ef75f5dcab",
      createdAt: DateTime.parse("2025-12-02T19:37:48.803Z"),
      moveInDate: DateTime.parse("2025-12-11T00:00:00.000Z"),
      expiresIn: "",
      status: OfferStatus.approved.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "156fa403-59e4-4efc-bdaa-03ef75f5dcab",
      offerAmount: 2000,
      property: Property(
        id: "156fa403-59e4-4efc-bdaa-03ef75f5dcab",
        name: "Portland sea view, Toronto, ON M5V 2M9",
        address: "Portland sea view, Toronto, ON M5V 2M9",
        latitude: "43.6439201",
        longitude: "-79.3994776",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
    Offer(
      id: "a9f2291d-fe89-4156-899f-bdfd3f00a906",
      createdAt: DateTime.parse("2026-01-16T13:14:38.805Z"),
      moveInDate: DateTime.parse("2023-11-01T00:00:00.000Z"),
      expiresIn: "",
      status: OfferStatus.declined.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "a9f2291d-fe89-4156-899f-bdfd3f00a906",
      offerAmount: 4590,
      property: Property(
        id: "a9f2291d-fe89-4156-899f-bdfd3f00a906",
        name: "Galt Avenue, Toronto, ON M4M 2Z4",
        address: "Galt Avenue, Toronto, ON M4M 2Z4",
        latitude: "43.6678",
        longitude: "-79.3325",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
    Offer(
      id: "54e76290-3f6d-4470-861b-7c6eb1fe2e1a",
      createdAt: DateTime.parse("2026-01-16T13:14:36.861Z"),
      moveInDate: DateTime.parse("2023-09-06T00:00:00.000Z"),
      expiresIn: "",
      status: OfferStatus.counterOffer.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "54e76290-3f6d-4470-861b-7c6eb1fe2e1a",
      offerAmount: 2650,
      property: Property(
        id: "54e76290-3f6d-4470-861b-7c6eb1fe2e1a",
        name: "Kensington Ave, Toronto, ON M5T 2K2",
        address: "Kensington Ave, Toronto, ON M5T 2K2",
        latitude: "43.6549",
        longitude: "-79.4005",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
  ];

  final List<Offer> activeOffers = [
    Offer(
      id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
      expiresIn: "",
      status: OfferStatus.active.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      offerAmount: 1650,
      property: Property(
        id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
        name: "422 Cherry Street, Toronto, ON M5A 4T3",
        address: "422 Cherry Street, Toronto, ON M5A 4T3",
        latitude: "43.6494",
        longitude: "-79.3551",
        thumbnailImage:
            "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
    Offer(
      id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
      expiresIn: "August 15, 2026",
      status: OfferStatus.noticeGiven.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      offerAmount: 1650,
      property: Property(
        id: "c1ca5fb1-9643-4e8b-9bed-e00b339732ac",
        name: "Main Street, Toronto, ON M5V 2H1",
        address: "Main Street, Toronto, ON M5V 2H1",
        latitude: "43.6532",
        longitude: "-79.3832",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
    Offer(
      id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
      expiresIn: "",
      status: OfferStatus.counterNoticeGiven.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      offerAmount: 1650,
      property: Property(
        id: "c1ca5fb1-9643-4e8b-9bed-e00b339732ac",
        name: "Main Street, Toronto, ON M5V 2H1",
        address: "Main Street, Toronto, ON M5V 2H1",
        latitude: "43.6532",
        longitude: "-79.3832",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tabList = _tabList(context);
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).myStaysTitle),
      body: Column(
        children: [
          SizedBox(
            height: 30.h,
            child: TabBar(
              onTap: (value) => setState(() {}),
              controller: _tabController,
              // isScrollable: true,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(
                  color: AppColors.primaryText,
                  width: 2, // thickness of indicator
                ),
              ),
              dividerHeight: 0,
              indicatorSize: TabBarIndicatorSize.tab,
              labelPadding: EdgeInsets.zero,
              labelColor: AppColors.primaryText,
              unselectedLabelColor: AppColors.secondaryText,
              tabs: List.generate(
                tabList.length,
                (index) => Text(
                  tabList[index],
                  style:
                      _tabController.index == index
                          ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                          : AppTextStyleSU.regular16(AppColors.secondaryText),
                ),
              ),
            ),
          ),
          16.verticalSpace,
          Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              controller: _tabController,
              children: [_currentStayView(), _offersView(), _movedOutView()],
            ),
          ),
        ],
      ),
    );
  }

  List<Reserve> get _currentStayReserves {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    return _reserves.where((r) {
      if (r.moveInDate == null) return false;
      // Once a stay reaches its move-out date it leaves Current Stay and shows
      // under the Moved Out tab instead.
      if (r.hasMovedOut) return false;
      final moveIn = DateTime(r.moveInDate!.year, r.moveInDate!.month, r.moveInDate!.day);
      return !moveIn.isBefore(todayDate) && r.status?.toUpperCase() == 'ACCEPTED';
    }).toList();
  }

  /// Stays that have reached their move-out date — shown under the Moved Out
  /// tab. Mirrors the [hasMovedOut] rule used to exclude them from Current Stay.
  List<Reserve> get _movedOutReserves =>
      _reserves.where((r) => r.hasMovedOut).toList();

  Widget _currentStayView() {
    if (_reservesState == ApiResponseState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final currentStays = _currentStayReserves;

    if (currentStays.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchReserves,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 120.h),
            Center(
              child: Text(
                _reservesState == ApiResponseState.error
                    ? "Couldn't load your stays."
                    : "No current stay.",
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchReserves,
      child: ListView.separated(
        itemCount: currentStays.length,
        shrinkWrap: false,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(),
        separatorBuilder: (context, index) => 24.verticalSpace,
        itemBuilder: (context, index) {
          final reserve = currentStays[index];
          final offer = reserve.toOffer()..status = OfferStatus.active.getFormattedStatus();
          return InkResponse(
            onTap: () {
              Navigator.push(context, CurrentStayView.route(offer));
            },
            child: _offerView(
              offer,
              bedrooms: reserve.property?.bedrooms,
              bathrooms: reserve.property?.bathrooms,
            ),
          );
        },
      ),
    );
  }

  List<Reserve> get _offerReserves => _reserves;

  Widget _offersView() {
    if (_reservesState == ApiResponseState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final offers = _offerReserves;

    if (offers.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchReserves,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 120.h),
            Center(
              child: Text(
                _reservesState == ApiResponseState.error
                    ? AppLocalizations.of(context).myStaysCouldntLoadOffers
                    : AppLocalizations.of(context).myStaysNoOffersYet,
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchReserves,
      child: ListView.separated(
        itemCount: offers.length,
        shrinkWrap: false,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(),
        separatorBuilder: (context, index) => 24.verticalSpace,
        itemBuilder: (context, index) {
          final reserve = offers[index];
          return InkResponse(
            onTap: () {
              Navigator.push(
                context,
                OfferReservationView.route(reserve.tenantId ?? '', reserve.propertyId ?? ''),
              );
            },
            child: _offerView(
              reserve.toOffer(),
              bedrooms: reserve.property?.bedrooms,
              bathrooms: reserve.property?.bathrooms,
            ),
          );
        },
      ),
    );
  }

  Widget _movedOutView() {
    if (_reservesState == ApiResponseState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final movedOut = _movedOutReserves;

    if (movedOut.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchReserves,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 120.h),
            Center(
              child: Text(
                _reservesState == ApiResponseState.error
                    ? "Couldn't load your stays."
                    : "No moved out stays.",
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchReserves,
      child: ListView.separated(
        itemCount: movedOut.length,
        shrinkWrap: false,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(),
        separatorBuilder: (context, index) => 24.verticalSpace,
        itemBuilder: (context, index) {
          final reserve = movedOut[index];
          final offer = reserve.toOffer();
          return InkResponse(
            onTap: () {
              Navigator.push(context, CurrentStayView.route(offer));
            },
            child: _movedOutCard(reserve),
          );
        },
      ),
    );
  }

  Widget _movedOutCard(Reserve reserve) {
    final property = reserve.property;
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
      child: Stack(
        children: [
          property?.thumbnailUrl == null
              ? Image.asset(
                key: Key(reserve.id ?? ""),
                getShuffledImages().first,
                height: 393.h,
                width: double.infinity,
                fit: BoxFit.fill,
              )
              : AppCacheImage(
                url: property!.thumbnailUrl!,
                height: 393.h,
                width: double.infinity,
                fit: BoxFit.fill,
              ),
          Positioned(
            top: 16.h,
            left: 16.w,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.popUpBGColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Text(
                    AppLocalizations.of(context).myStaysMovedOutBadge,
                    style: AppTextStyleSU.semiBold14(
                      AppColors.textWhiteColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    color: AppColors.iconOverlayColor,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: EdgeInsets.only(top: 3.6.h),
                              child: RichText(
                                text: TextSpan(
                                  text:
                                      reserve.monthlyRent == null
                                          ? "--"
                                          : "\$${NumberFormat('#,###').format(reserve.monthlyRent)}",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.textWhiteColor,
                                  ),
                                  children: [
                                    TextSpan(
                                      text:
                                          AppLocalizations.of(
                                            context,
                                          ).myStaysPerMonth,
                                      style: AppTextStyleSU.regular12(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                          SvgPicture.asset(
                            ImagePath.propertyBadIcon,
                            height: 32.h,
                            width: 32.w,
                          ),
                          4.horizontalSpace,
                          Text(
                            removeTrailingZeros(property?.bedrooms ?? 1),
                            style: AppTextStyleSU.regular18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                          16.horizontalSpace,
                          SvgPicture.asset(
                            ImagePath.propertyBathIcon,
                            height: 32.h,
                            width: 32.w,
                          ),
                          4.horizontalSpace,
                          Text(
                            removeTrailingZeros(property?.bathrooms ?? 1),
                            style: AppTextStyleSU.regular18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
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
                            child: Padding(
                              padding: const EdgeInsets.only(top: 1.0),
                              child: Text(
                                property?.address ?? "",
                                style: AppTextStyleSU.regular16(
                                  AppColors.textWhiteColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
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
        ],
      ),
    );
  }

  Widget _offerView(Offer offer, {String? bedrooms, num? bathrooms}) =>
      Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
    child: Stack(
      children: [
        offer.property?.thumbnailImage == null
            ? Image.asset(
              key: Key(offer.id ?? ""),
              getShuffledImages().first,
              height: 393.h,
              width: double.infinity,
              fit: BoxFit.fill,
            )
            : AppCacheImage(
              url: offer.property!.thumbnailImage!,
              height: 393.h,
              width: double.infinity,
              fit: BoxFit.fill,
            ),
        Positioned(
          bottom: 0,
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                width: getScreenWidth(),
                decoration: BoxDecoration(color: AppColors.iconOverlayColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: EdgeInsets.only(top: 3.6.h),
                            child: RichText(
                              text: TextSpan(
                                // When the owner has countered, headline the
                                // counter amount and show the tenant's original
                                // offer struck-through next to it.
                                text:
                                    (offer.counterOfferAmount ??
                                                offer.offerAmount) ==
                                            null
                                        ? "--"
                                        : "\$${NumberFormat('#,###').format(offer.counterOfferAmount ?? offer.offerAmount)}",
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.textWhiteColor,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        AppLocalizations.of(
                                          context,
                                        ).myStaysPerMonth,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.textWhiteColor,
                                    ),
                                  ),
                                  if (offer.counterOfferAmount != null &&
                                      offer.offerAmount != null)
                                    TextSpan(
                                      text:
                                          "  \$${NumberFormat('#,###').format(offer.offerAmount)}",
                                      style: AppTextStyleSU.regular14(
                                        AppColors.textWhiteColor,
                                      ).copyWith(
                                        decoration:
                                            TextDecoration.lineThrough,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Spacer(),
                        SvgPicture.asset(
                          ImagePath.propertyBadIcon,
                          height: 32.h,
                          width: 32.w,
                        ),
                        4.horizontalSpace,
                        Text(
                          removeTrailingZeros(bedrooms ?? 1),
                          style: AppTextStyleSU.regular18(
                            AppColors.textWhiteColor,
                          ),
                        ),
                        16.horizontalSpace,
                        SvgPicture.asset(
                          ImagePath.propertyBathIcon,
                          height: 32.h,
                          width: 32.w,
                        ),
                        4.horizontalSpace,
                        Text(
                          removeTrailingZeros(bathrooms ?? 1),
                          style: AppTextStyleSU.regular18(
                            AppColors.textWhiteColor,
                          ),
                        ),
                      ],
                    ),
                    10.verticalSpace,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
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
                          child: Padding(
                            padding: const EdgeInsets.only(top: 1.0),
                            child: Text(
                              offer.property?.name ?? "",
                              style: AppTextStyleSU.regular16(
                                AppColors.textWhiteColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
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
          top: 16.h,
          left: 16.w,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                height: 32,
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: labelBGColor(offer.status ?? ""),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: RichText(
                  text: TextSpan(
                    text: offer.status ?? "",
                    style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
                    children: [
                      if (offer.expiresIn.isNotEmpty)
                        TextSpan(
                          text: " · Expires ${offer.expiresIn}",
                          style: AppTextStyleSU.regular16(
                            AppColors.textWhiteColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Color labelBGColor(String status) {
    switch (status) {
      case "Approved":
        return AppColors.verifyColor.withValues(alpha: 0.5);
      case "Declined":
        return AppColors.errorTextColor.withValues(alpha: 0.64);
      default:
        return AppColors.newSurfaceColor.withValues(alpha: 0.3);
    }
  }
}
