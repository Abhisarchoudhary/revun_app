import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:rypm_app/app_pages/my_stays/current_stay_view.dart';
import 'package:rypm_app/common_widget/app_cache_image.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/config/static_function.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/models/offer/offer.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class MyStaysView extends StatefulWidget {
  const MyStaysView({super.key});

  @override
  State<MyStaysView> createState() => _MyStaysViewState();
}

class _MyStaysViewState extends State<MyStaysView>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    super.initState();
  }

  List<String> tabList = ["Current Stay", "Offers", "Moved-Out"];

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
      id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
      expiresIn: "19h 59m",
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
      id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683abf",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
      expiresIn: "",
      status: OfferStatus.approved.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      offerAmount: 1959,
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
      expiresIn: "",
      status: OfferStatus.declined.getFormattedStatus(),
      agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      offerAmount: 1719,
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
      expiresIn: "",
      status: OfferStatus.counterOffer.getFormattedStatus(),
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
      status: OfferStatus.counterNoticeGiven.getFormattedStatus(),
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
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "My Stays"),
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

  Widget _currentStayView() => ListView.separated(
    itemCount: activeOffers.length,
    shrinkWrap: false,
    primary: false,
    physics: const AlwaysScrollableScrollPhysics(),
    separatorBuilder: (context, index) => 24.verticalSpace,
    itemBuilder: (context, index) {
      return InkResponse(
        onTap: () {
          Navigator.push(context, CurrentStayView.route(activeOffers[index]));
        },
        child: _offerView(activeOffers[index]),
      );
    },
  );

  Widget _offersView() => ListView.separated(
    itemCount: offers.length,
    shrinkWrap: false,
    primary: false,
    physics: const AlwaysScrollableScrollPhysics(),
    separatorBuilder: (context, index) => 24.verticalSpace,
    itemBuilder: (context, index) {
      return InkResponse(
        onTap: () {
          Navigator.push(context, OfferReservationView.route(offers[index]));
        },
        child: _offerView(offers[index]),
      );
    },
  );

  Widget _movedOutView() => ListView.separated(
    itemCount: 3,
    shrinkWrap: false,
    primary: false,
    physics: const AlwaysScrollableScrollPhysics(),
    // padding: EdgeInsets.symmetric(horizontal: 16.w),
    separatorBuilder: (context, index) => 24.verticalSpace,
    itemBuilder: (context, index) {
      return InkResponse(
        onTap: () {
          Navigator.push(context, OfferReservationView.route(offers[index]));
        },
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
          child: Stack(
            children: [
              Image.asset(
                ImagePath.propertyTempImage2,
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
                        "Moved out",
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
                                          "\$${NumberFormat('#,###').format(offers[index].offerAmount)}",
                                      style: AppTextStyleSU.semiBold18(
                                        AppColors.textWhiteColor,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "/month",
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
                                removeTrailingZeros(1),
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
                                removeTrailingZeros(2),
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
                                    "Portland St. Mississauga, ON",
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
        ),
      );
    },
  );

  Widget _offerView(Offer offer) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
    child: Stack(
      children: [
        offer.property?.thumbnailImage == null
            ? Image.asset(
              ImagePath.propertyTempImage2,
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
                                text:
                                    "\$${NumberFormat('#,###').format(offer.offerAmount)}",
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.textWhiteColor,
                                ),
                                children: [
                                  TextSpan(
                                    text: "/month",
                                    style: AppTextStyleSU.regular16(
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
                          removeTrailingZeros(1),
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
                          removeTrailingZeros(2),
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
                          text: " · Expires in ${offer.expiresIn}",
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
