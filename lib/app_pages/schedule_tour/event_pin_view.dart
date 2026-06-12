import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/identity_verification/widgets/tour_confirm_dialog_widget.dart';
import 'package:revun/app_pages/profile_view/profile_screen.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_state.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/app_pages/schedule_tour/your_experience_view.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/common_overlay_icon.dart';
import 'package:revun/common_widget/tour_status_stepper.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/models/tour_details_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class EvenPinView extends StatefulWidget {
  final Tour tourData;
  final bool isRatingEnable;

  const EvenPinView({
    super.key,
    required this.tourData,
    this.isRatingEnable = false,
  });

  @override
  State<EvenPinView> createState() => _EvenPinViewState();
}

class _EvenPinViewState extends State<EvenPinView> {
  bool isCompareActive = false;

  List<PropertiesListData> compareProperty = [];

  int rating = 0;

  @override
  void initState() {
    fetchSimilarProperties();
    super.initState();
  }

  Future<void> fetchSimilarProperties() async {
    await context.read<ScheduleTourCubit>().fetchSimilarProperties(
      widget.tourData.propertyId,
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> addressParts =
        [
          widget.tourData.property?.address,
          widget.tourData.property?.city,
          // tourDetailsData?.property?.province,
          // tourDetailsData?.property?.postalCode,
        ].where((e) => e != null && e.trim().isNotEmpty).toList();
    final address = addressParts.join(', ');
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).scheduleTourEventTitle,
        actions: [
          GestureDetector(
            onTap: () {
              NavigationService.navigateTo(
                AppRoutes.safetyToolsView,
                arguments: {
                  'tourId': widget.tourData.id,
                  'agentId': widget.tourData.agentId,
                },
              );
            },
            child: Row(
              children: [
                SvgIcon(
                  assetPath: ImagePath.safetyIcon,
                  height: 22.h,
                  width: 22.w,
                  color: AppColors.primaryColor,
                ),
                4.horizontalSpace,
                Text(
                  AppLocalizations.of(context).scheduleTourSafety,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                16.horizontalSpace,
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            // height: 80.h,
            padding: EdgeInsets.all(16),
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              color: AppColors.newSurfaceColor.withOpacity(.5),
            ),
            child:
                widget.isRatingEnable
                    ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(
                                context,
                              ).scheduleTourThankYouForAttending,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.textWhiteColor,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: SvgIcon(
                                assetPath: ImagePath.closeIcon,
                                height: 12.h,
                                width: 12.w,
                                color: AppColors.textWhiteColor,
                              ),
                            ),
                          ],
                        ),
                        24.verticalSpace,
                        InkWell(
                          onTap: () async {
                            int? result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => YourExperienceView(),
                              ),
                            );
                            if (result != null) {
                              setState(() {
                                rating = result;
                              });
                              // NavigationService.navigateToAndRemoveAll(AppRoutes.bottomNavigationBarView);
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).scheduleTourYourExperience,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                              12.horizontalSpace,
                              ...List.generate(5, (index) {
                                if (index < rating)
                                  return Icon(Icons.star, color: Colors.white);
                                return Icon(
                                  Icons.star_border,
                                  color: Colors.white,
                                );
                              }),
                            ],
                          ),
                        ),
                        42.verticalSpace,
                      ],
                    )
                    : BottomTourButton(
                      tourDetails: TourDetailsData.fromJson(
                        widget.tourData.toJson(),
                      ),
                    ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  Text(
                    widget.isRatingEnable
                        ? AppLocalizations.of(context).scheduleTourTellUsWhatYouThink
                        : AppLocalizations.of(
                          context,
                        ).scheduleTourStartTourSafeWay,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  20.verticalSpace,
                  if (widget.isRatingEnable)
                    Row(
                      children: [
                        Expanded(
                          child: AppCommonOutlineButton(
                            borderRadius: BorderRadius.circular(16),
                            borderColor: AppColors.newPrimaryColor,
                            textColor: AppColors.newPrimaryColor,
                            text: AppLocalizations.of(
                              context,
                            ).scheduleTourNotInterested,
                            onPressed: () {
                              NavigationService.navigateToAndRemoveAll(
                                AppRoutes.bottomNavigationBarView,
                              );
                            },
                          ),
                        ),
                        15.horizontalSpace,
                        Expanded(
                          child: AppCommonButton(
                            text: AppLocalizations.of(
                              context,
                            ).scheduleTourReserve,
                            borderColor: AppColors.newPrimaryColor,
                            backgroundColor: AppColors.newPrimaryColor,
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder:
                                    (context) => TourConfirmDialogWidget(
                                      tour: widget.tourData,
                                    ),
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            ImagePath.propertyTempImage,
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
                                AppLocalizations.of(
                                  context,
                                ).scheduleTourSharePinAfterHostAsks,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                  textHeight: 25 / 16,
                                ),
                              ),
                              20.verticalSpace,
                              AppCommonButton(
                                backgroundColor: AppColors.disableButtonColor,
                                borderColor: Colors.transparent,
                                height: 40.h,
                                width: double.infinity,
                                fontStyle: AppTextStyleSU.semiBold20(
                                  AppColors.primaryText,
                                ),
                                text: AppLocalizations.of(
                                  context,
                                ).scheduleTourPinLabel,
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  32.verticalSpace,
                  Text(
                    AppLocalizations.of(context).scheduleTourTourDetails,
                    style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                  ),
                  24.verticalSpace,
                  Row(
                    children: [
                      SvgIcon(
                        assetPath:
                            widget.tourData.status == TourType.inPerson.name
                                ? ImagePath.personIcon
                                : ImagePath.virtualIcon,
                        width: 16.w,
                        height: 16.h,
                      ),
                      8.horizontalSpace,
                      Text(
                        widget.tourData.status == TourType.inPerson.name
                            ? AppLocalizations.of(
                              context,
                            ).scheduleTourInPersonTour
                            : AppLocalizations.of(context).scheduleTourVirtualTour,
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  Row(
                    children: [
                      SvgIcon(
                        assetPath: ImagePath.mapOutlinePinIcon,
                        width: 20.w,
                        height: 18.h,
                        fit: BoxFit.fitWidth,
                        color: AppColors.primaryText,
                      ),
                      8.horizontalSpace,
                      Expanded(
                        child: Text(
                          address,
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  Row(
                    children: [
                      SvgIcon(
                        assetPath: ImagePath.calenderIcon,
                        width: 16.w,
                        height: 16.h,
                      ),
                      8.horizontalSpace,
                      Text(
                        DateFormat(
                          "EEEE, MMMM d, y",
                        ).format(widget.tourData.date!),
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  Row(
                    children: [
                      SvgIcon(
                        assetPath: ImagePath.clockIcon,
                        width: 16.w,
                        height: 16.h,
                      ),
                      8.horizontalSpace,
                      Text(
                        // "hiu",
                        DateFormat("h:mm a").format(widget.tourData!.date!),
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  GestureDetector(
                    onTap:
                        () => NavigationService.navigateTo(
                          AppRoutes.propertyDetailsView,
                          arguments: {'id': widget.tourData.propertyId},
                        ),
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.fieldBorderColor),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              ImagePath.propertyTempImage,
                              height: 72.h,
                              width: 116.w,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).scheduleTourPropertyDetails,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryText,
                                ),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).scheduleTourMeetTheOwner,
                        style: AppTextStyleSU.semiBold20(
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
                                  builder: (context) => ProfileScreen(),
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
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: AssetImage(
                                        ImagePath.profileImage1,
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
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
                                "Mark A.",
                                style: AppTextStyleSU.semiBold20(
                                  AppColors.primaryColor,
                                ),
                              ),
                              8.verticalSpace,
                              Container(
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
                                          ),
                                    ),
                                  );
                                },
                                child: Column(
                                  children: [
                                    Text(
                                      "4.7",
                                      style: AppTextStyleSU.regular18(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                    8.verticalSpace,
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      textBaseline: TextBaseline.ideographic,
                                      children: [
                                        SvgPicture.asset(
                                          ImagePath.starOutLineIcon,
                                          height: 14.h,
                                          width: 14.w,
                                        ),
                                        4.horizontalSpace,
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 3.0,
                                          ),
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).scheduleTourRating,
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
                              margin: EdgeInsets.symmetric(horizontal: 12),
                              width: 1,
                              color: AppColors.lightGrayBorderColor,
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    "1358",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  8.verticalSpace,
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        ImagePath.pointIcon,
                                        height: 16,
                                        width: 16,
                                      ),
                                      4.horizontalSpace,
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 3.0,
                                        ),
                                        child: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).scheduleTourPoints,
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
                            Container(
                              margin: EdgeInsets.symmetric(horizontal: 12),
                              width: 1,
                              color: AppColors.lightGrayBorderColor,
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    "6",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  8.verticalSpace,
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        ImagePath.homeBottomIcon,
                                        height: 16,
                                        width: 16,
                                        colorFilter: const ColorFilter.mode(
                                          Color(0xFF99A1AF),
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      4.horizontalSpace,
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 3.0,
                                        ),
                                        child: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).scheduleTourProperties,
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
                          ],
                        ),
                      ),
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(context).scheduleTourTimeline,
                        style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      TourStatusStepper(
                        currentStep: TourStep.arrived,
                        time: DateFormat(
                          "h:mm a",
                        ).format(widget.tourData.date!),
                        date: DateFormat(
                          "dd/MM/yy",
                        ).format(widget.tourData.date!),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                ],
              ),
            ),
            BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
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
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Align(
                          alignment: AlignmentGeometry.centerLeft,
                          child: Text(
                            AppLocalizations.of(context).scheduleTourSimilarUnits,
                            style: AppTextStyleSU.semiBold20(
                              AppColors.primaryText,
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
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount:
                              state
                                  .similarPropertiesResponse
                                  ?.data
                                  ?.similarProperties
                                  ?.length ??
                              0,
                          physics: BouncingScrollPhysics(),
                          separatorBuilder:
                              (context, index) => 8.horizontalSpace,
                          itemBuilder: (context, index) {
                            final property =
                                state
                                    .similarPropertiesResponse
                                    ?.data
                                    ?.similarProperties?[index];
                            bool isLiked = false;
                            return GestureDetector(
                              onTap: () {
                                if (isCompareActive) {
                                  setState(() {
                                    if (compareProperty.contains(property)) {
                                      // compareProperty.remove(property);
                                    } else {
                                      // compareProperty.add(property!);
                                    }
                                  });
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
                                          filter: ImageFilter.blur(
                                            sigmaX: 7.1,
                                            sigmaY: 7.1,
                                          ),
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 10.h,
                                              vertical: 10.h,
                                            ),
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                0.8,
                                            decoration: BoxDecoration(
                                              color: AppColors.iconOverlayColor,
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
                                                        style:
                                                            AppTextStyleSU.semiBold18(
                                                              AppColors
                                                                  .textWhiteColor,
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
                                                      removeTrailingZeros(
                                                        property?.bedrooms,
                                                      ),
                                                      style:
                                                          AppTextStyleSU.regular13(
                                                            AppColors
                                                                .textWhiteColor,
                                                          ),
                                                    ),
                                                    5.horizontalSpace,
                                                    SvgPicture.asset(
                                                      ImagePath
                                                          .propertyBathIcon,
                                                      height: 24,
                                                      width: 24,
                                                    ),
                                                    2.horizontalSpace,
                                                    Text(
                                                      removeTrailingZeros(
                                                        property?.bathrooms,
                                                      ),
                                                      style:
                                                          AppTextStyleSU.regular13(
                                                            AppColors
                                                                .textWhiteColor,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                4.verticalSpace,
                                                Row(
                                                  children: [
                                                    SvgPicture.asset(
                                                      ImagePath
                                                          .mapOutlinePinIcon,
                                                      height: 16.h,
                                                      width: 16.w,
                                                      colorFilter:
                                                          ColorFilter.mode(
                                                            Colors.white,
                                                            BlendMode.srcIn,
                                                          ),
                                                    ),
                                                    4.horizontalSpace,
                                                    Expanded(
                                                      child: Text(
                                                        property?.address ?? '',
                                                        // "Portland St. Mississauga, ON",
                                                        style:
                                                            AppTextStyleSU.regular16(
                                                              AppColors
                                                                  .textWhiteColor,
                                                            ),
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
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
                                          filter: ImageFilter.blur(
                                            sigmaX: 15,
                                            sigmaY: 15,
                                          ),
                                          child: CommonOverlayIcon(
                                            padding: EdgeInsets.all(9),
                                            iconPath:
                                                ImagePath.propertyShareIcon,
                                            backgroundColor: AppColors
                                                .primaryText
                                                .withOpacity(.3),
                                            size: 40,
                                            onTap: () {
                                              setState(() {
                                                isCompareActive =
                                                    !isCompareActive;
                                                compareProperty.add(
                                                  state
                                                      .similarPropertiesResponse!
                                                      .data!
                                                      .referenceProperty!,
                                                );
                                                compareProperty.add(property!);
                                              });
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                    Visibility(
                                      visible: isCompareActive,
                                      child: Positioned(
                                        left: 8.w,
                                        top: 8.h,
                                        child: Container(
                                          padding: EdgeInsets.zero,
                                          child: Transform.scale(
                                            scale: 1.5,
                                            child: Checkbox(
                                              value: compareProperty.contains(
                                                property,
                                              ),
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
                                                setState(() {
                                                  if (value!) {
                                                    compareProperty.add(
                                                      property!,
                                                    );
                                                  } else {
                                                    compareProperty.remove(
                                                      property,
                                                    );
                                                  }
                                                });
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
                    24.verticalSpace,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
