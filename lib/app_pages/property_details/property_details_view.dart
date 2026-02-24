import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_cubit.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_state.dart';
import 'package:rypm_app/app_pages/auth/model/request_models/signup_model.dart';
import 'package:rypm_app/app_pages/identity_verification/widgets/tour_confirm_dialog_widget.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/add_tenants/personal_information_tetants.dart';
import 'package:rypm_app/app_pages/properties/widgets/auth_verification.dart';
import 'package:rypm_app/app_pages/property_details/owner_profile_view.dart';
import 'package:rypm_app/app_pages/property_details/owner_properties_page.dart';
import 'package:rypm_app/app_pages/property_details/widgets/building_feature_widget.dart';
import 'package:rypm_app/app_pages/property_details/widgets/unit_feature_widget.dart';
import 'package:rypm_app/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:rypm_app/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:rypm_app/app_pages/wishlist/widgets/wishlist_bottom_sheet.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/confirm_tour_dialog_widget.dart';
import 'package:rypm_app/common_widget/app_cache_image.dart';
import 'package:rypm_app/common_widget/cancel_confirm_dialog.dart';
import 'package:rypm_app/common_widget/cancel_showing_dialog.dart';
import 'package:rypm_app/common_widget/compare_bottom_selection.dart';
import 'package:rypm_app/config/static_function.dart';
import 'package:rypm_app/models/properties_list_model.dart';
import 'package:rypm_app/models/property_details_model.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/utils/app_enums.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:share_plus/share_plus.dart';

import '../../common_widget/app_common_button_container.dart';
import '../../common_widget/app_loader.dart';
import '../../common_widget/common_overlay_icon.dart';
import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/image_path.dart';
import '../../utils/navigation.dart';
import '../../utils/strings.dart';
import '../../utils/svg_icon.dart';
import '../invite_tenant/cubit/add_tentants_cubit.dart';
import 'cubit/property_detail_cubit.dart';
import 'cubit/property_detail_state.dart';
import 'know_the_place.dart';

class PropertyDetailsView extends StatefulWidget {
  final Tour? isShowReserveDetails;
  final String propertyId;
  const PropertyDetailsView({
    super.key,
    this.isShowReserveDetails,
    required this.propertyId,
  });

  @override
  State<PropertyDetailsView> createState() => _PropertyDetailsViewState();
}

class _PropertyDetailsViewState extends State<PropertyDetailsView> {
  GoogleMapController? _mapController;
  final double _currentZoom = 15.0;

  bool isCompareActive = false;

  List<PropertiesListData> compareProperty = [];
  @override
  void initState() {
    context.read<PropertyDetailCubit>().loadProperty(widget.propertyId);
    context.read<PropertyDetailCubit>().loadSimilarProperties(
      widget.propertyId,
    );
    context.read<PropertyDetailCubit>().addPropertyMarker();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      FocusScope.of(context).unfocus();
    });
    super.initState();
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
    super.dispose();
  }

  bool isTimelineExpanded = false;
  // bool isPropertyLiked = false;
  final date = '10/02/24';
  final time = '9:55 AM';
  final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            BlocBuilder<PropertyDetailCubit, PropertyDetailState>(
              builder: (context, state) {
                final cubit = context.read<PropertyDetailCubit>();
                print(cubit.state.toString());
                return state.propertyDetailsModel?.data == null
                    ? AppLoader()
                    : CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverAppBar(
                          pinned: true,
                          expandedHeight: 393.h,
                          backgroundColor: Colors.white,
                          surfaceTintColor: Colors.white,
                          elevation: 0,
                          leadingWidth: 70.w,
                          leading: Padding(
                            padding: const EdgeInsets.all(6),
                            child:
                                isCompareActive
                                    ? InkWell(
                                      onTap:
                                          () => setState(() {
                                            compareProperty = [];
                                            isCompareActive = false;
                                          }),
                                      child: Container(
                                        height: 40.h,
                                        width: 40.w,
                                        padding: const EdgeInsets.all(14.0),
                                        child: SvgIcon(
                                          assetPath: ImagePath.closeIcon,
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                    )
                                    : GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: SvgIcon(
                                        assetPath: ImagePath.backIcon,
                                        height: 40.h,
                                        width: 40.w,
                                      ),
                                    ),
                          ),
                          actions:
                              isCompareActive
                                  ? [
                                    Text(
                                      "${compareProperty.length} Selected",
                                      style: AppTextStyleSU.semiBold16(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                    16.horizontalSpace,
                                  ]
                                  : [
                                    InkWell(
                                      onTap: () async {
                                        if (token == null) {
                                          WishlistAuthenticationBottomSheet.show(
                                            context,
                                          );
                                          return;
                                        }
                                        if (state
                                                .propertyDetailsModel
                                                ?.data
                                                ?.liked ==
                                            false) {
                                          await context
                                              .read<WishListCubit>()
                                              .addToLikedApiCall(
                                                widget.propertyId,
                                              );
                                          showModalBottomSheet(
                                            context: context,
                                            isScrollControlled: true,
                                            backgroundColor: Colors.transparent,
                                            barrierColor: Colors.transparent,
                                            builder:
                                                (c) => WishlistBottomSheet(
                                                  propertyId: widget.propertyId,
                                                ),
                                          );
                                          // isPropertyLiked = true;
                                        } else {
                                          await context
                                              .read<WishListCubit>()
                                              .removeLikedApiCall([
                                                widget.propertyId,
                                              ]);
                                          print("Hellooooooo");
                                          // isPropertyLiked = false;
                                        }
                                        cubit.toggleLiked();
                                        // setState(() {});
                                      },
                                      child: Container(
                                        height: 44.h,
                                        width: 44.w,
                                        padding: EdgeInsets.all(11),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor
                                              .withOpacity(.3),
                                          borderRadius: BorderRadius.circular(
                                            100,
                                          ),
                                        ),
                                        child: SvgPicture.asset(
                                          state
                                                      .propertyDetailsModel
                                                      ?.data
                                                      ?.liked ==
                                                  true
                                              ? ImagePath
                                                  .propertyFilledHeartIcon
                                              : ImagePath.propertyHeartIcon,
                                        ),
                                      ),
                                    ),
                                    8.horizontalSpace,
                                    InkWell(
                                      onTap:
                                          () => SharePlus.instance.share(
                                            ShareParams(
                                              text: "http://google.com",
                                            ),
                                          ),
                                      child: SvgIcon(
                                        assetPath: ImagePath.msgIcon,
                                        height: 44,
                                      ),
                                    ),
                                    16.horizontalSpace,
                                  ],
                          flexibleSpace: FlexibleSpaceBar(
                            background: InkWell(
                              onTap:
                                  () => NavigationService.navigateTo(
                                    AppRoutes.photosAndVideosView,
                                  ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // Image.asset(
                                  //   ImagePath.propertyTempImage,
                                  //   fit: BoxFit.cover,
                                  // ),
                                  ClipRRect(
                                    // borderRadius: BorderRadius.circular(12),
                                    child: PageView.builder(
                                      itemCount: fullPhotosList.length,
                                      itemBuilder: (context, index) {
                                        return Image.asset(
                                          fullPhotosList[index],
                                          fit: BoxFit.cover,
                                          height: 393.h,
                                        );
                                      },
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 16.h,
                                    right: 16.w,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(17),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(
                                          sigmaX: 4,
                                          sigmaY: 4,
                                        ),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 6.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryColor
                                                .withOpacity(0.3),
                                            borderRadius: BorderRadius.circular(
                                              16.r,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              SvgIcon(
                                                assetPath: ImagePath.imageIcon,
                                                height: 20.h,
                                                width: 20.w,
                                                color: Colors.white,
                                              ),
                                              4.horizontalSpace,
                                              Text(
                                                "14",
                                                style:
                                                    AppTextStyleSU.semiBold14(
                                                      AppColors.textWhiteColor,
                                                    ),
                                              ),
                                              10.horizontalSpace,
                                              SvgIcon(
                                                assetPath: ImagePath.videoIcon,
                                                height: 20.h,
                                                width: 20.w,
                                                color: Colors.white,
                                              ),
                                              4.horizontalSpace,
                                              Text(
                                                "01",
                                                style:
                                                    AppTextStyleSU.semiBold14(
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
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 90.h),
                            child: _buildDetailsSection(
                              context,
                              state.propertyDetailsModel?.data,
                            ),
                          ),
                        ),
                      ],
                    );
              },
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _buildBottomBar(context),
            ),
          ],
        ),
      ),
    );
    // return Scaffold(
    //   body:,
    //   bottomNavigationBar: _buildBottomBar(context),
    // );
  }

  Widget _buildDetailsSection(BuildContext context, PropertyDetailsData? data) {
    final addressLine1 = data?.address ?? '';
    final List<dynamic> addressParts =
        [
          data?.city.toString(),
          data?.province.toString(),
          data?.postalCode.toString(),
        ].where((e) => e != null && e.trim().isNotEmpty).toList();
    final addressLine2 = addressParts.join(', ');
    final buildingFeatureList = [
      SectionItem(
        title: "Property Info",
        features: [
          FeatureItem(
            title: "Address",
            subTitle: data?.address ?? '',
            iconPath: ImagePath.addressIcon,
          ),
          FeatureItem(
            title: "City",
            subTitle: data?.city ?? '',
            iconPath: ImagePath.cityIcon,
          ),
          FeatureItem(
            title: "Province",
            subTitle: data?.province ?? '',
            iconPath: ImagePath.provinceIcon,
          ),
          FeatureItem(
            title: "Postal/Zip Code",
            subTitle: data?.postalCode ?? '',
            iconPath: ImagePath.postalCodeZipIcon,
          ),
          FeatureItem(
            title: "Country",
            subTitle: data?.country ?? '',
            iconPath: ImagePath.unitCountryIcon,
          ),
          FeatureItem(
            title: "Category",
            subTitle: "Condominium",
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Date of Construction",
            subTitle: "Ontario",
            iconPath: ImagePath.dateOfConstructionIcon,
          ),
          FeatureItem(
            title: "Number of Floors",
            subTitle: "06",
            iconPath: ImagePath.numberOfFloorsIcon,
          ),
          FeatureItem(
            title: "Condo corporation",
            subTitle: "TSCC-135",
            iconPath: ImagePath.condoCorporationIcon,
          ),
          FeatureItem(
            title: "Building Name",
            subTitle: "SeventyFive",
            iconPath: ImagePath.buildingNameIcon,
          ),
          FeatureItem(
            title: "Building Management",
            subTitle: "Del Property Management",
            iconPath: ImagePath.buildingManagementIcon,
          ),
        ],
      ),
      SectionItem(
        title: "Parking & Transportation",
        // isShowImage: true,
        imagePath: ImagePath.tempParkingIcon,
        features: [
          FeatureItem(
            title: "Remote garage",
            subTitle: (data?.propertyDetails2?.remoteGarage ?? '').toString(),
            iconPath: ImagePath.buildingRemoteGarageIcon,
          ),
          FeatureItem(
            title: "Visitors parking",
            subTitle: (data?.propertyDetails2?.visitorParking ?? '').toString(),
            iconPath: ImagePath.buildingVisitorsParkingIcon,
          ),
          FeatureItem(
            title: "Parking garage",
            subTitle: (data?.propertyDetails2?.parkingGarage ?? '').toString(),
            iconPath: ImagePath.buildingParkingGarageIcon,
          ),
          FeatureItem(
            title: "Subway access",
            subTitle: (data?.propertyDetails2?.subwayAccess ?? '').toString(),
            iconPath: ImagePath.buildingSubwayAccessIcon,
          ),
          FeatureItem(
            title: "Bus transit",
            subTitle: (data?.propertyDetails2?.busTransit ?? '').toString(),
            iconPath: ImagePath.buildingBusTransitIcon,
          ),
          FeatureItem(
            title: "Car wash",
            subTitle: (data?.propertyDetails2?.carWash ?? '').toString(),
            iconPath: ImagePath.buildingCarWashIcon,
          ),
          FeatureItem(
            title: "EV charging station",
            subTitle:
                (data?.propertyDetails2?.evChargingStation ?? '').toString(),
            iconPath: ImagePath.buildingEVChargingPointIcon,
          ),
          FeatureItem(
            title: "Bike storage",
            subTitle: (data?.propertyDetails2?.bikeStorage ?? '').toString(),
            iconPath: ImagePath.buildingBikeStorageIcon,
          ),
          FeatureItem(
            title: "Parking security",
            subTitle:
                (data?.propertyDetails2?.parkingSecurity ?? '').toString(),
            iconPath: ImagePath.buildingParkingSecurityIcon,
          ),
          FeatureItem(
            title: "Wheelchair Access",
            subTitle:
                (data?.propertyDetails2?.wheelchairAccess ?? '').toString(),
            iconPath: ImagePath.wheelchairAccessIcon,
          ),
        ],
      ),
      SectionItem(
        title: "Outdoor Amenities",
        // isShowImage: true,
        imagePath: ImagePath.tempOutdoorAmenitiesIcon,
        features: [
          FeatureItem(
            title: "Barbecue area",
            subTitle: (data?.propertyDetails2?.barbecueArea ?? '').toString(),
            iconPath: ImagePath.barbecueAreaIcon,
          ),
          FeatureItem(
            title: "Rooftop Patio ",
            subTitle: (data?.propertyDetails2?.rooftopPatio ?? '').toString(),
            iconPath: ImagePath.rooftopPatioIcon,
          ),
          FeatureItem(
            title: "Outdoor Pool",
            subTitle: (data?.propertyDetails2?.outdoorPool ?? '').toString(),
            iconPath: ImagePath.outdoorPoolAmenitiesIcon,
          ),
          FeatureItem(
            title: "Outdoor Games",
            subTitle: (data?.propertyDetails2?.outdoorGames ?? '').toString(),
            iconPath: ImagePath.outdoorGames,
          ),
          FeatureItem(
            title: "Patio",
            subTitle: (data?.propertyDetails2?.patio ?? '').toString(),
            iconPath: ImagePath.patioIcon,
          ),
          FeatureItem(
            title: "Child Play Area",
            subTitle: (data?.propertyDetails2?.childPlayArea ?? '').toString(),
            iconPath: ImagePath.childPlayAreaAmenitiesIcon,
          ),
          FeatureItem(
            title: "Cabanas",
            subTitle: (data?.propertyDetails2?.cabanas ?? '').toString(),
            iconPath: ImagePath.cabanasIcon,
          ),
          FeatureItem(
            title: "Fire pit",
            subTitle: (data?.propertyDetails2?.firePit ?? '').toString(),
            iconPath: ImagePath.buildingFirePitIcon,
          ),
          FeatureItem(
            title: "Jacuzzi",
            subTitle: (data?.propertyDetails2?.jacuzzi ?? '').toString(),
            iconPath: ImagePath.buildingJacuzziIcon,
          ),
          FeatureItem(
            title: "Garden/Lawn",
            subTitle: (data?.propertyDetails2?.gardenLawn ?? '').toString(),
            iconPath: ImagePath.buildingGardenIcon,
          ),
          FeatureItem(
            title: "Sports Facilities",
            subTitle: (data?.propertyDetails2?.sportsFacility ?? '').toString(),
            iconPath: ImagePath.buildingSportsFacilitiesIcon,
          ),
          FeatureItem(
            title: "Outdoor light",
            subTitle: (data?.propertyDetails2?.outdoorLight ?? '').toString(),
            iconPath: ImagePath.buildingOutdoorLightIcon,
          ),
          FeatureItem(
            title: "Fencing",
            subTitle: (data?.propertyDetails2?.fencing ?? '').toString(),
            iconPath: ImagePath.buildingFencingIcon,
          ),
        ],
      ),
      SectionItem(
        title: "Recreational Amenities",
        // isShowImage: true,
        imagePath: ImagePath.temprRecreationalAmenitiesIcon,
        features: [
          FeatureItem(
            title: "Meeting room",
            subTitle: (data?.propertyDetails2?.meetingRoom ?? '').toString(),
            iconPath: ImagePath.meetingRoomIcon,
          ),
          FeatureItem(
            title: "Gym",
            subTitle: (data?.propertyDetails2?.gym ?? '').toString(),
            iconPath: ImagePath.gymIcon,
          ),
          FeatureItem(
            title: "Games room",
            subTitle: (data?.propertyDetails2?.gameRoom ?? '').toString(),
            iconPath: ImagePath.gamesRoomIcon,
          ),
          FeatureItem(
            title: "Library",
            subTitle:
                (data?.propertyDetails2?.propertyDetails2Library ?? '')
                    .toString(),
            iconPath: ImagePath.libraryIcon,
          ),
          FeatureItem(
            title: "Billiards room",
            subTitle: (data?.propertyDetails2?.billiardsRoom ?? '').toString(),
            iconPath: ImagePath.billiardsRoomIcon,
          ),
          FeatureItem(
            title: "Steam room",
            subTitle: (data?.propertyDetails2?.steamRoom ?? '').toString(),
            iconPath: ImagePath.steamRoomIcon,
          ),
          FeatureItem(
            title: "Basketball",
            subTitle: (data?.propertyDetails2?.basketball ?? '').toString(),
            iconPath: ImagePath.basketballIcon,
          ),
          FeatureItem(
            title: "Indoor pool",
            subTitle: (data?.propertyDetails2?.indoorPool ?? '').toString(),
            iconPath: ImagePath.indoorPoolIcon,
          ),
          FeatureItem(
            title: "Piano lounge",
            subTitle: (data?.propertyDetails2?.pianoLounge ?? '').toString(),
            iconPath: ImagePath.pianoLoungeIcon,
          ),
          FeatureItem(
            title: "Child play area",
            subTitle: (data?.propertyDetails2?.childPlayArea ?? '').toString(),
            iconPath: ImagePath.childPlayAreaAmenitiesIcon,
          ),
          FeatureItem(
            title: "Golf Range",
            subTitle: (data?.propertyDetails2?.golfRange ?? '').toString(),
            iconPath: ImagePath.golfRangeIcon,
          ),
          FeatureItem(
            title: "Yoga/Pilates Room",
            subTitle:
                (data?.propertyDetails2?.yogaPilatesRoom ?? '').toString(),
            iconPath: ImagePath.yogaRoomIcon,
          ),
          FeatureItem(
            title: "Rec Room",
            subTitle: (data?.propertyDetails2?.recRoom ?? '').toString(),
            iconPath: ImagePath.recRoomIcon,
          ),
          FeatureItem(
            title: "Party room",
            subTitle: (data?.propertyDetails2?.partyRoom ?? '').toString(),
            iconPath: ImagePath.partyRoomIcon,
          ),
          FeatureItem(
            title: "Movie room",
            subTitle: (data?.propertyDetails2?.movieRoom ?? '').toString(),
            iconPath: ImagePath.movieRoomIcon,
          ),
          FeatureItem(
            title: "Whirlpool",
            subTitle: (data?.propertyDetails2?.whirlpool ?? '').toString(),
            iconPath: ImagePath.whirlpoolIcon,
          ),
          FeatureItem(
            title: "Sauna",
            subTitle: (data?.propertyDetails2?.sauna ?? '').toString(),
            iconPath: ImagePath.saunaIcon,
          ),
          FeatureItem(
            title: "Outdoor pool",
            subTitle: (data?.propertyDetails2?.outdoorPool ?? '').toString(),
            iconPath: ImagePath.outdoorPoolIcon,
          ),
          FeatureItem(
            title: "Tennis",
            subTitle: (data?.propertyDetails2?.tennis ?? '').toString(),
            iconPath: ImagePath.tennisCourtIcon,
          ),
          FeatureItem(
            title: "Bowling alley",
            subTitle: (data?.propertyDetails2?.bowlingAlley ?? '').toString(),
            iconPath: ImagePath.bowlingAlleyIcon,
          ),
          FeatureItem(
            title: "Mini Bar",
            subTitle: (data?.propertyDetails2?.miniBar ?? '').toString(),
            iconPath: ImagePath.buildingMiniBarIcon,
          ),
        ],
      ),
    ];
    final sampleSections = [
      SectionItem(
        title: "General Info",
        features: [
          FeatureItem(
            title: "Available Date",
            subTitle:
                data?.availableDate != null
                    ? DateFormat(
                      "MMM d, yyyy",
                    ).format(data!.availableDate!).toString()
                    : '', //"Sep 1, 2025"
            iconPath: ImagePath.availableDateIcon,
          ),
          FeatureItem(
            title: "Bedrooms",
            subTitle: removeTrailingZeros(data?.bedrooms ?? '0'),
            iconPath: ImagePath.unitBedIcon,
          ),
          FeatureItem(
            title: "Bathrooms",
            subTitle: removeTrailingZeros(data?.bathrooms ?? '0'),
            iconPath: ImagePath.unitBathroomIcon,
          ),
          FeatureItem(
            title: "Parking garage",
            subTitle: removeTrailingZeros(data?.parkingGarage ?? '0'),
            iconPath: ImagePath.unitParkingIcon,
          ),
          FeatureItem(
            title: "Locker/Storage",
            subTitle: removeTrailingZeros(data?.lockerStorage ?? ''),
            iconPath: ImagePath.unitLockerIcon,
          ),
          FeatureItem(
            title: "Square feet",
            subTitle: "${removeTrailingZeros(data?.squareFeet ?? '0')} sqft.",
            iconPath: ImagePath.unitSquareFeetIcon,
          ),
          FeatureItem(
            title: "Property Condition",
            subTitle: data?.propertyCondition ?? '',
            iconPath: ImagePath.unitPropertyConditionIcon,
          ),
        ],
      ),
      SectionItem(
        title: "Living Room",
        // isShowImage: true,
        imagePath: ImagePath.tempLivingRoomIcon,
        features: [
          FeatureItem(
            title: "Flooring",
            subTitle: "Hardwood",
            iconPath: ImagePath.floorsInUnitsIcon,
          ),
          FeatureItem(
            title: "Fireplace",
            subTitle: "Electric Fireplace",
            iconPath: ImagePath.fireplaceIcon,
          ),
          FeatureItem(
            title: "Balcony",
            subTitle: "Open Balcony",
            iconPath: ImagePath.unitBalconyIcon,
          ),
          FeatureItem(
            title: "Window",
            subTitle: "Yes",
            iconPath: ImagePath.unitWindowIcon,
          ),
          FeatureItem(
            title: "Window Cover",
            subTitle: "Roller Blinds",
            iconPath: ImagePath.windowCoverinIcon,
          ),
          FeatureItem(
            title: "Included Furniture",
            subTitle: "",
            iconPath: ImagePath.unitPropertyConditionIcon,
            subFeatures: [
              FeatureItem(
                title: "Seating",
                subTitle: "Sofa bed",
                iconPath: ImagePath.unitSeatingIcon,
              ),
              FeatureItem(
                title: "Seating",
                subTitle: "Sofa",
                iconPath: ImagePath.unitSeatingIcon,
              ),
              FeatureItem(
                title: "Table",
                subTitle: "Console Table",
                iconPath: ImagePath.unitTableIcon,
              ),
              FeatureItem(
                title: "Table",
                subTitle: "Side Table",
                iconPath: ImagePath.unitTableIcon,
              ),
              FeatureItem(
                title: "Table",
                subTitle: "Accent Table",
                iconPath: ImagePath.unitTableIcon,
              ),
              FeatureItem(
                title: "Lighting",
                subTitle: "Chandeliers",
                iconPath: ImagePath.unitLightingIcon,
              ),
              FeatureItem(
                title: "Lighting",
                subTitle: "Floor Lamps",
                iconPath: ImagePath.unitLightingIcon,
              ),
              FeatureItem(
                title: "Lighting",
                subTitle: "Wall Sconces",
                iconPath: ImagePath.unitLightingIcon,
              ),
              FeatureItem(
                title: "TV",
                subTitle: "Wall Sconces",
                iconPath: ImagePath.unitTVIcon,
              ),
              FeatureItem(
                title: "Sound System",
                subTitle: "Wall Sconces",
                iconPath: ImagePath.unitSoundSystemIcon,
              ),
              FeatureItem(
                title: "Air conditioning",
                subTitle: "Included",
                iconPath: ImagePath.unitAirConditioningIcon,
              ),
              FeatureItem(
                title: "Heating",
                subTitle: "Included",
                iconPath: ImagePath.unitHeatingIcon,
              ),
              FeatureItem(
                title: "Dining Table",
                subTitle: "Included",
                iconPath: ImagePath.unitDiningTableIcon,
              ),
              FeatureItem(
                title: "Fire extinguisher",
                subTitle: "Included",
                iconPath: ImagePath.unitFireExtinguisherIcon,
              ),
              FeatureItem(
                title: "Mini fridge",
                subTitle: "Included",
                iconPath: ImagePath.unitMiniFridgeIcon,
              ),
              FeatureItem(
                title: "Wall Hangings",
                subTitle: "Included",
                iconPath: ImagePath.unitWallHangingsIcon,
              ),
              FeatureItem(
                title: "Indoor Plants",
                subTitle: "Included",
                iconPath: ImagePath.unitIndoorPlansIcon,
              ),
              FeatureItem(
                title: "Game Hub",
                subTitle: "Included",
                iconPath: ImagePath.unitGameHubIcon,
              ),
            ],
          ),
        ],
      ),
      SectionItem(
        title: "Kitchen",
        imagePath: ImagePath.tempPropertyKitchenImage,
        features: [
          FeatureItem(
            title: "Countertop",
            subTitle: "Marble",
            iconPath: ImagePath.unitKitchenCountertopsIcon,
          ),
          FeatureItem(
            title: "Flooring",
            subTitle: "Hardwood",
            iconPath: ImagePath.floorsInUnitsIcon,
          ),
          FeatureItem(
            title: "Last Renovated",
            subTitle: "2025",
            iconPath: ImagePath.unitLastRenovatedIcon,
          ),
          FeatureItem(
            title: "Windows",
            subTitle: "Yes",
            iconPath: ImagePath.unitWindowIcon,
          ),
          FeatureItem(
            title: "Window covering",
            subTitle: "Included",
            iconPath: ImagePath.windowCoverinIcon,
          ),
          FeatureItem(
            title: "Included Furniture",
            subTitle: "",
            iconPath: ImagePath.unitIncludedFurnitureIcon,
            subFeatures: [
              FeatureItem(
                title: "Pots and Pans",
                subTitle: "Cast Iron Skillet",
                iconPath: ImagePath.unitPotsAndPansIcon,
              ),
              FeatureItem(
                title: "Pots and Pans",
                subTitle: "Non-Stick Frying Pan",
                iconPath: ImagePath.unitPotsAndPansIcon,
              ),
              FeatureItem(
                title: "Cooking Utensil",
                subTitle: "Silicone Spatula",
                iconPath: ImagePath.unitCookingUtensilIcon,
              ),
              FeatureItem(
                title: "Cooking Utensil",
                subTitle: "Measuring Cups",
                iconPath: ImagePath.unitCookingUtensilIcon,
              ),
              FeatureItem(
                title: "Cooking Utensil",
                subTitle: "Stainless Steel Whisk",
                iconPath: ImagePath.unitCookingUtensilIcon,
              ),
              FeatureItem(
                title: "Glassware",
                subTitle: "Wine Glass",
                iconPath: ImagePath.unitGlasswareIcon,
              ),
              FeatureItem(
                title: "Glassware",
                subTitle: "Coffee Mug",
                iconPath: ImagePath.unitGlasswareIcon,
              ),
              FeatureItem(
                title: "Glassware",
                subTitle: "Decanter",
                iconPath: ImagePath.unitGlasswareIcon,
              ),
              FeatureItem(
                title: "Dishes and cutlery",
                subTitle: "Included",
                iconPath: ImagePath.unitDishesAndCutleryIcon,
              ),
              FeatureItem(
                title: "Cleaning products",
                subTitle: "Included",
                iconPath: ImagePath.unitCleaningProductsIcon,
              ),
              FeatureItem(
                title: "Plates & Cups",
                subTitle: "Included",
                iconPath: ImagePath.unitPlatesAndCupsIcon,
              ),
              FeatureItem(
                title: "Containers",
                subTitle: "Included",
                iconPath: ImagePath.unitContainersIcon,
              ),
              FeatureItem(
                title: "Dining Table",
                subTitle: "Included",
                iconPath: ImagePath.unitDiningTableIcon,
              ),
              FeatureItem(
                title: "Kettle",
                subTitle: "Included",
                iconPath: ImagePath.unitKettleIcon,
              ),
              FeatureItem(
                title: "Trash bin",
                subTitle: "Included",
                iconPath: ImagePath.unitTrashBinIcon,
              ),
              FeatureItem(
                title: "Fire extinguisher",
                subTitle: "Included",
                iconPath: ImagePath.unitFireExtinguisherIcon,
              ),
              FeatureItem(
                title: "Utensils storage",
                subTitle: "Included",
                iconPath: ImagePath.unitUtensilsStorageIcon,
              ),
              FeatureItem(
                title: "Toaster",
                subTitle: "Included",
                iconPath: ImagePath.unitToasterIcon,
              ),
            ],
          ),
          FeatureItem(
            title: "Kitchen appliances",
            subTitle: "",
            iconPath: ImagePath.unitKitchenAppliancesIcon,
            subFeatures: [
              FeatureItem(
                title: "Refrigerator",
                subTitle: "Included",
                iconPath: ImagePath.refrigeratorIcon,
              ),
              FeatureItem(
                title: "Range/Stove",
                subTitle: "Included",
                iconPath: ImagePath.rangeStoveIcon,
              ),
              FeatureItem(
                title: "Wall Oven",
                subTitle: "Included",
                iconPath: ImagePath.unitWallOvenIcon,
              ),
              FeatureItem(
                title: "Cooktop",
                subTitle: "Included",
                iconPath: ImagePath.cooktopIcon,
              ),
              FeatureItem(
                title: "Dishwasher",
                subTitle: "Included",
                iconPath: ImagePath.dishwasherIcon,
              ),
              FeatureItem(
                title: "Microwave",
                subTitle: "Included",
                iconPath: ImagePath.microwaveIcon,
              ),
              FeatureItem(
                title: "Wine Fridge",
                subTitle: "Included",
                iconPath: ImagePath.unitWineFridgeIcon,
              ),
              FeatureItem(
                title: "Ventilation Hood ",
                subTitle: "Included",
                iconPath: ImagePath.ventilationHoodIcon,
              ),
              FeatureItem(
                title: "Coffee Maker",
                subTitle: "Included",
                iconPath: ImagePath.unitCoffeeMakerIcon,
              ),
              FeatureItem(
                title: "Blender",
                subTitle: "Included",
                iconPath: ImagePath.unitBlenderIcon,
              ),
            ],
          ),
        ],
      ),
      SectionItem(
        title: "Bedrooms",
        // isShowImage: true,
        imagePath: ImagePath.tempBedRoomIcon,
        features: [
          FeatureItem(
            title: "Bedroom - 1",
            subTitle: "",
            iconPath: ImagePath.unitSquareFeetIcon,
            subFeatures: [
              FeatureItem(
                title: "Flooring",
                subTitle: "Hardwood",
                iconPath: ImagePath.floorsInUnitsIcon,
              ),
              FeatureItem(
                title: "Closets",
                subTitle: "Walk-In Closet",
                iconPath: ImagePath.closetsIcon,
              ),
              FeatureItem(
                title: "Fireplace",
                subTitle: "Wood-Burning Fireplace",
                iconPath: ImagePath.fireplaceIcon,
              ),
              FeatureItem(
                title: "Window",
                subTitle: "Yes",
                iconPath: ImagePath.unitWindowIcon,
              ),
              FeatureItem(
                title: "Window Cover",
                subTitle: "Roller Blinds",
                iconPath: ImagePath.windowCoverinIcon,
              ),
              FeatureItem(
                title: "Included Furniture",
                subTitle: "",
                iconPath: ImagePath.unitIncludedFurnitureIcon,
                subFeatures: [
                  FeatureItem(
                    title: "Beds",
                    subTitle: "King Bed",
                    iconPath: ImagePath.unitBedIcon,
                  ),
                  FeatureItem(
                    title: "Mattress",
                    subTitle: "Floor Mattress",
                    iconPath: ImagePath.unitMattressIcon,
                  ),
                  FeatureItem(
                    title: "Linens",
                    subTitle: "Bedding Sets",
                    iconPath: ImagePath.unitLinensIcon,
                  ),
                  FeatureItem(
                    title: "Linens",
                    subTitle: "Blankets",
                    iconPath: ImagePath.unitLinensIcon,
                  ),
                  FeatureItem(
                    title: "Air Circulation",
                    subTitle: "Ceiling Fan",
                    iconPath: ImagePath.unitAirCirculationIcon,
                  ),
                  FeatureItem(
                    title: "Air Circulation",
                    subTitle: "Portable Air Purifier",
                    iconPath: ImagePath.unitAirCirculationIcon,
                  ),
                  FeatureItem(
                    title: "Lighting",
                    subTitle: "Table Lamps",
                    iconPath: ImagePath.unitLightingIcon,
                  ),
                  FeatureItem(
                    title: "Lighting",
                    subTitle: "Smart Bulbs",
                    iconPath: ImagePath.unitLightingIcon,
                  ),
                  FeatureItem(
                    title: "Air conditioning",
                    subTitle: "Included",
                    iconPath: ImagePath.unitAirConditioningIcon,
                  ),
                  FeatureItem(
                    title: "Heating",
                    subTitle: "Included",
                    iconPath: ImagePath.unitHeatingIcon,
                  ),
                  FeatureItem(
                    title: "TV",
                    subTitle: "Wall Sconces",
                    iconPath: ImagePath.unitTVIcon,
                  ),
                  FeatureItem(
                    title: "Indoor Plants",
                    subTitle: "Included",
                    iconPath: ImagePath.unitIndoorPlansIcon,
                  ),
                  FeatureItem(
                    title: "Work space",
                    subTitle: "Included",
                    iconPath: ImagePath.unitWorkSpaceIcon,
                  ),
                  FeatureItem(
                    title: "Pillows",
                    subTitle: "Included",
                    iconPath: ImagePath.unitPillowIcon,
                  ),
                  FeatureItem(
                    title: "Dresser",
                    subTitle: "Included",
                    iconPath: ImagePath.unitDresserIcon,
                  ),
                  FeatureItem(
                    title: "Mirror",
                    subTitle: "Included",
                    iconPath: ImagePath.unitMirrorIcon,
                  ),
                  FeatureItem(
                    title: "Wall Hangings",
                    subTitle: "Included",
                    iconPath: ImagePath.unitWallHangingsIcon,
                  ),
                  FeatureItem(
                    title: "Mini fridge",
                    subTitle: "Included",
                    iconPath: ImagePath.unitMiniFridgeIcon,
                  ),
                ],
              ),
              FeatureItem(
                title: "En-Suite Bathroom",
                subTitle: "",
                iconPath: ImagePath.unitSquareFeetIcon,
                subFeatures: [
                  FeatureItem(
                    title: "Shower/Bath Type",
                    subTitle: "Walk-In Shower",
                    iconPath: ImagePath.unitShowerIcon,
                  ),
                  FeatureItem(
                    title: "Countertops",
                    subTitle: "Granite",
                    iconPath: ImagePath.unitCountertopsIcon,
                  ),
                  FeatureItem(
                    title: "Last Renovated",
                    subTitle: "2025",
                    iconPath: ImagePath.unitBathroomLastRenovatedIcon,
                  ),
                  FeatureItem(
                    title: "Window",
                    subTitle: "Yes",
                    iconPath: ImagePath.unitWindowIcon,
                  ),
                  FeatureItem(
                    title: "Window Cover",
                    subTitle: "Roller Blinds",
                    iconPath: ImagePath.windowCoverinIcon,
                  ),
                  FeatureItem(
                    title: "Included Furniture",
                    subTitle: "",
                    iconPath: ImagePath.unitBathroomIcon,
                    subFeatures: [
                      FeatureItem(
                        title: "Towels",
                        subTitle: "Cotton Bath Towel",
                        iconPath: ImagePath.unitTowelsIcon,
                      ),
                      FeatureItem(
                        title: "Towels",
                        subTitle: "Hammam Towel",
                        iconPath: ImagePath.unitTowelsIcon,
                      ),
                      FeatureItem(
                        title: "Bath curtain",
                        subTitle: "Included",
                        iconPath: ImagePath.unitBathCurtainIcon,
                      ),
                      FeatureItem(
                        title: "Indoor Plants",
                        subTitle: "Included",
                        iconPath: ImagePath.unitIndoorPlansIcon,
                      ),
                      FeatureItem(
                        title: "Shelf/Storage",
                        subTitle: "Included",
                        iconPath: ImagePath.unitShelfStorageIcon,
                      ),
                      FeatureItem(
                        title: "Mirror",
                        subTitle: "Included",
                        iconPath: ImagePath.unitMirrorIcon,
                      ),
                      FeatureItem(
                        title: "Essentials",
                        subTitle: "Included",
                        iconPath: ImagePath.unitEssentialsIcon,
                      ),
                      FeatureItem(
                        title: "Toilet paper",
                        subTitle: "Included",
                        iconPath: ImagePath.unitToiletPaperIcon,
                      ),
                      FeatureItem(
                        title: "Towel Rack",
                        subTitle: "Included",
                        iconPath: ImagePath.unitTowelRackIcon,
                      ),
                      FeatureItem(
                        title: "Soap dispenser",
                        subTitle: "Included",
                        iconPath: ImagePath.unitSoapDispenserIcon,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          FeatureItem(
            title: "Bedroom - 2",
            subTitle: "",
            iconPath: ImagePath.unitSquareFeetIcon,
            subFeatures: [
              FeatureItem(
                title: "Flooring",
                subTitle: "Hardwood",
                iconPath: ImagePath.floorsInUnitsIcon,
              ),
              FeatureItem(
                title: "Closets",
                subTitle: "Walk-In Closet",
                iconPath: ImagePath.closetsIcon,
              ),
              FeatureItem(
                title: "Fireplace",
                subTitle: "Wood-Burning Fireplace",
                iconPath: ImagePath.fireplaceIcon,
              ),
              FeatureItem(
                title: "Window",
                subTitle: "Yes",
                iconPath: ImagePath.unitWindowIcon,
              ),
              FeatureItem(
                title: "Window Cover",
                subTitle: "Roller Blinds",
                iconPath: ImagePath.windowCoverinIcon,
              ),
            ],
          ),
          // FeatureItem(
          //   title: "Den As Bedroom",
          //   subTitle: "",
          //   iconPath: ImagePath.unitSquareFeetIcon,
          //   subFeatures: [
          //     FeatureItem(
          //       title: "Flooring",
          //       subTitle: "Hardwood",
          //       iconPath: ImagePath.floorsInUnitsIcon,
          //     ),
          //     FeatureItem(
          //       title: "Closets",
          //       subTitle: "Walk-In Closet",
          //       iconPath: ImagePath.closetsIcon,
          //     ),
          //     FeatureItem(
          //       title: "Fireplace",
          //       subTitle: "Wood-Burning Fireplace",
          //       iconPath: ImagePath.fireplaceIcon,
          //     ),
          //     FeatureItem(
          //       title: "Window",
          //       subTitle: "Yes",
          //       iconPath: ImagePath.unitWindowIcon,
          //     ),
          //     FeatureItem(
          //       title: "Window Cover",
          //       subTitle: "Roller Blinds",
          //       iconPath: ImagePath.windowCoverinIcon,
          //     ),
          //   ],
          // ),
        ],
      ),
      SectionItem(
        title: "Den",
        imagePath: ImagePath.tempBedRoomIcon,
        features: [
          FeatureItem(
            title: "Den as bedroom",
            subTitle: "Yes",
            iconPath: ImagePath.denIcon,
          ),
          FeatureItem(
            title: "Flooring",
            subTitle: "Hardwood",
            iconPath: ImagePath.floorsInUnitsIcon,
          ),
          FeatureItem(
            title: "Closets",
            subTitle: "Walk-In Closet",
            iconPath: ImagePath.closetsIcon,
          ),
          FeatureItem(
            title: "Fireplace",
            subTitle: "Wood-Burning Fireplace",
            iconPath: ImagePath.fireplaceIcon,
          ),
          FeatureItem(
            title: "Window",
            subTitle: "Yes",
            iconPath: ImagePath.unitWindowIcon,
          ),
          FeatureItem(
            title: "Window Cover",
            subTitle: "Roller Blinds",
            iconPath: ImagePath.windowCoverinIcon,
          ),
        ],
      ),
      SectionItem(
        title: "Bathroom",
        // isShowImage: true,
        imagePath: ImagePath.tempBathroomIcon,
        features: [
          FeatureItem(
            title: "Shower/Bath Type",
            subTitle: "Walk-In Shower",
            iconPath: ImagePath.unitShowerIcon,
          ),
          FeatureItem(
            title: "Countertops",
            subTitle: "Granite",
            iconPath: ImagePath.unitCountertopsIcon,
          ),
          FeatureItem(
            title: "Last Renovated",
            subTitle: "2025",
            iconPath: ImagePath.unitBathroomLastRenovatedIcon,
          ),
          FeatureItem(
            title: "Window",
            subTitle: "Yes",
            iconPath: ImagePath.unitWindowIcon,
          ),
          FeatureItem(
            title: "Window Cover",
            subTitle: "Roller Blinds",
            iconPath: ImagePath.windowCoverinIcon,
          ),
          FeatureItem(
            title: "Included Furniture",
            subTitle: "",
            iconPath: ImagePath.unitBathroomIcon,
            subFeatures: [
              FeatureItem(
                title: "Towels",
                subTitle: "Cotton Bath Towel",
                iconPath: ImagePath.unitTowelsIcon,
              ),
              FeatureItem(
                title: "Towels",
                subTitle: "Hammam Towel",
                iconPath: ImagePath.unitTowelsIcon,
              ),
              FeatureItem(
                title: "Bath curtain",
                subTitle: "Included",
                iconPath: ImagePath.unitBathCurtainIcon,
              ),
              FeatureItem(
                title: "Indoor Plants",
                subTitle: "Included",
                iconPath: ImagePath.unitIndoorPlansIcon,
              ),
              FeatureItem(
                title: "Shelf/Storage",
                subTitle: "Included",
                iconPath: ImagePath.unitShelfStorageIcon,
              ),
              FeatureItem(
                title: "Mirror",
                subTitle: "Included",
                iconPath: ImagePath.unitMirrorIcon,
              ),
              FeatureItem(
                title: "Essentials",
                subTitle: "Included",
                iconPath: ImagePath.unitEssentialsIcon,
              ),
              FeatureItem(
                title: "Toilet paper",
                subTitle: "Included",
                iconPath: ImagePath.unitToiletPaperIcon,
              ),
              FeatureItem(
                title: "Towel Rack",
                subTitle: "Included",
                iconPath: ImagePath.unitTowelRackIcon,
              ),
              FeatureItem(
                title: "Soap dispenser",
                subTitle: "Included",
                iconPath: ImagePath.unitSoapDispenserIcon,
              ),
            ],
          ),
        ],
      ),
      SectionItem(
        title: "Laundry & HVAC",
        imagePath: ImagePath.tempLaundryIcon,
        features: [
          FeatureItem(
            title: "Central HVAC",
            subTitle: "Included",
            iconPath: ImagePath.centralHVACIcon,
          ),
          FeatureItem(
            title: "Heating & A/C Unit",
            subTitle: "Included",
            iconPath: ImagePath.unitAirConditioningIcon,
          ),
          FeatureItem(
            title: "Heated Floors",
            subTitle: "Included",
            iconPath: ImagePath.heatedFloorsIcon,
          ),
          FeatureItem(
            title: "Washer & Dryer",
            subTitle: "Included",
            iconPath: ImagePath.washerIcon,
          ),
          FeatureItem(
            title: "Extra appliances",
            subTitle: "",
            iconPath: ImagePath.unitExtraAppliancesIcon,
            subFeatures: [
              FeatureItem(
                title: "Furnace/Boiler",
                subTitle: "Included",
                iconPath: ImagePath.furnaceIcon,
              ),
              FeatureItem(
                title: "Water Heater Tank",
                subTitle: "Included",
                iconPath: ImagePath.waterHeaterIcon,
              ),
              FeatureItem(
                title: "Washer",
                subTitle: "Included",
                iconPath: ImagePath.washerIcon,
              ),
              FeatureItem(
                title: "Dryer",
                subTitle: "Included",
                iconPath: ImagePath.unitDryerIcon,
              ),
              FeatureItem(
                title: "Air Conditioning",
                subTitle: "Included",
                iconPath: ImagePath.unitAirConditioningIcon,
              ),
              FeatureItem(
                title: "Vacuum cleaner",
                subTitle: "Included",
                iconPath: ImagePath.unitVacuumCleanerIcon,
              ),
            ],
          ),
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        32.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  // text: '\$1650/',
                  text: '\$${removeTrailingZeros(data?.price ?? '0')}/',
                  style: AppTextStyleSU.semiBold28(AppColors.primaryText),
                ),
                TextSpan(
                  text: 'Mo',
                  style: AppTextStyleSU.semiBold20(
                    AppColors.primaryText,
                  ), // Smaller font size
                ),
              ],
            ),
          ),
        ),
        16.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: SvgIcon(
                  assetPath: ImagePath.mapPinIcon,
                  height: 14.h,
                  width: 10.w,
                  color: AppColors.primaryColor,
                ),
              ),
              4.horizontalSpace,
              Expanded(
                child: Text(
                  '$addressLine1\n$addressLine2',
                  // '704-75 Portland St.\nMississauga, ON, M5V 2M9, Canada',
                  style: AppTextStyleSU.semiBold18(
                    AppColors.primaryText,
                  ).copyWith(height: 1.38),
                ),
              ),
            ],
          ),
        ),
        16.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              _iconText(ImagePath.bedIcon, '${data?.bedrooms ?? 3} Bedrooms'),
              10.horizontalSpace,
              _iconText(
                ImagePath.bathroomIcon,
                '${data?.bathrooms ?? 2} Bathroom',
              ),
              10.horizontalSpace,
              _iconText(ImagePath.parkingIcon, '2 Parking'),
            ],
          ),
        ),
        // Visibility(
        //   visible: widget.isShowReserveDetails != null,
        //   replacement: 0.verticalSpace,
        //   child: 32.verticalSpace,
        // ),
        // Visibility(
        //   visible: widget.isShowReserveDetails != null,
        //   child: Padding(
        //     padding: EdgeInsets.symmetric(horizontal: 16.w),
        //     child: Text(
        //       "Tour Details",
        //       style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        //     ),
        //   ),
        // ),
        // Visibility(
        //   visible: widget.isShowReserveDetails != null,
        //   replacement: 0.verticalSpace,
        //   child: 24.verticalSpace,
        // ),
        // Visibility(
        //   visible: widget.isShowReserveDetails != null,
        //   child: _buildSchedule(context),
        // ),
        40.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            "Property Type",
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        24.verticalSpace,
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(width: 1.5, color: AppColors.backButtonBGColor),
          ),
          child: ListTile(
            leading: SvgIcon(
              assetPath: ImagePath.detachedHouseIcon,
              height: 40.h,
              width: 40.w,
            ),
            title: Text(
              'Detached House',
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
            subtitle: Text(
              'Full House',
              style: AppTextStyleSU.regular14(AppColors.lightText),
            ),
          ),
        ),
        40.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            "Unit Features",
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        24.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: UnitFeatureWidget(sections: sampleSections),
        ),
        40.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            "Building Features",
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        24.verticalSpace,
        // _unitFeatures(context, data),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: BuildingFeatureWidget(sections: buildingFeatureList),
        ),
        // _buildingFeatures(context, data),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: _whatsNearBy(context, data),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: _knowThePlace(context, data),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: ourOwnerWidget(),
        ),
        _similarUnits(context),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: _lineGraph(context, data),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: _progressBarProperty(context, data),
        ),
        50.verticalSpace,
      ],
    );
  }

  Widget _iconText(String icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgIcon(assetPath: icon, height: 20.h, color: AppColors.primaryColor),
        4.horizontalSpace,
        Text(
          text,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: AppTextStyleSU.regular15(AppColors.primaryText),
        ),
      ],
    );
  }

  Widget _whatsNearBy(BuildContext context, PropertyDetailsData? data) {
    final cubit = context.watch<PropertyDetailCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        40.verticalSpace,
        Text(
          Strings.exploerTheLocation,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),

        24.verticalSpace,

        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.backButtonBorderColor),
            color: Colors.white,
          ),
          child: Container(
            height: 360.h,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.backButtonBorderColor,
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  GoogleMap(
                    mapToolbarEnabled: false,
                    myLocationButtonEnabled: false,
                    initialCameraPosition: CameraPosition(
                      target: cubit.state.propertyLocation,
                      zoom: _currentZoom,
                    ),
                    markers: cubit.state.markers,
                    myLocationEnabled: false,
                    zoomControlsEnabled: false,
                    onMapCreated: (controller) async {
                      _mapController = controller;
                      _mapController!.moveCamera(
                        CameraUpdate.newLatLng(cubit.state.propertyLocation),
                      );
                      cubit.setSinglePropertyIcon();
                    },
                    gestureRecognizers: {}, // Disable all gestures
                  ),
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent, // important!
                      onTap: () {
                        NavigationService.navigateTo(
                          AppRoutes.propertyGoogleMapView,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    right: 16.w,
                    top: 10.h,
                    child: InkWell(
                      onTap: () {
                        NavigationService.navigateTo(
                          AppRoutes.propertyGoogleMapView,
                        );
                      },
                      child: SvgPicture.asset(
                        ImagePath.expanded,
                        height: 40.h,
                        width: 40.w,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  ourOwnerWidget() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OwnerProfileScreen()),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Meet The Owner",
            style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
          ),
          24.verticalSpace,
          Row(
            children: [
              Stack(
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
                        image: AssetImage(ImagePath.profileImageRounded),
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
              16.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 22.verticalSpace,
                  Text(
                    "Mark A",
                    style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
                  ),
                  // 48.verticalSpace,
                  // Container(
                  //   padding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 11.h),
                  //   decoration: BoxDecoration(
                  //     color: AppColors.backButtonBGColor,
                  //     borderRadius: BorderRadius.circular(50.r)
                  //   ),
                  //   child: Row(
                  //     children: [
                  //       SvgPicture.asset(
                  //         ImagePath.chatBottomIcon, height: 21.h, width: 21.w,
                  //         colorFilter: const ColorFilter.mode(
                  //           AppColors.primaryColor,
                  //           BlendMode.srcIn,
                  //         ),
                  //       ),
                  //       11.horizontalSpace,
                  //       Text("Chat",style: AppTextStyleSU.regular16(AppColors.primaryColor),),
                  //     ],
                  //   ),
                  // ),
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
                              (context) => OwnerProfileScreen(isReviews: true),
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
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          textBaseline: TextBaseline.ideographic,
                          children: [
                            SvgPicture.asset(
                              ImagePath.starOutLineIcon,
                              height: 14.h,
                              width: 14.w,
                            ),
                            4.horizontalSpace,
                            Padding(
                              padding: const EdgeInsets.only(top: 3.0),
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
                  margin: EdgeInsets.symmetric(horizontal: 12),
                  width: 1,
                  color: AppColors.lightGrayBorderColor,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "1358",
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                      8.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            ImagePath.pointIcon,
                            height: 16,
                            width: 16,
                          ),
                          4.horizontalSpace,
                          Padding(
                            padding: const EdgeInsets.only(top: 3.0),
                            child: Text(
                              "Points",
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
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OwnerPropertiesPage(),
                        ),
                      );
                    },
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
                              padding: const EdgeInsets.only(top: 3.0),
                              child: Text(
                                "Properties",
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _knowThePlace(BuildContext context, PropertyDetailsData? data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        40.verticalSpace,
        Text(
          Strings.knowThePlace,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        24.verticalSpace,
        Stack(
          children: [
            Column(
              children: [
                Text(
                  Strings.knowThePlaceShotDesc,
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 1.3,
                  ).copyWith(letterSpacing: 0),
                ),
                20.verticalSpace,
              ],
            ),
            // Positioned(
            //   bottom: 0,
            //   left: 0,
            //   right: 0,
            //   child: Container(
            //     height: 110.h,
            //     decoration: BoxDecoration(
            //       borderRadius: const BorderRadius.vertical(
            //         bottom: Radius.circular(16),
            //       ),
            //       gradient: LinearGradient(
            //         begin: Alignment.topCenter,
            //         end: Alignment.bottomCenter,
            //         colors: [
            //           Colors.white.withOpacity(0.0),
            //           Colors.white.withOpacity(0.7),
            //           Colors.white,
            //           Colors.white,
            //         ],
            //       ),
            //     ),
            //     alignment: Alignment.bottomCenter,
            //     child: InkWell(
            //       onTap: () {
            //         Navigator.push(
            //           context,
            //           MaterialPageRoute(builder: (_) => KnowThePlace()),
            //         );
            //       },
            //       child: Container(
            //         padding: const EdgeInsets.only(bottom: 12),
            //         child: Text(
            //           'Show More',
            //           style: AppTextStyleSU.semiBold14(AppColors.primaryText),
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
        14.verticalSpace,
        Align(
          alignment: Alignment.center,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => KnowThePlace()),
              );
            },
            child: Container(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Show More',
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
            ),
          ),
        ),
        32.verticalSpace,
      ],
    );
  }

  Widget _similarUnits(BuildContext context) {
    final similarPropertyList =
        context.read<PropertyDetailCubit>().state.similarPropertiesModel?.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        40.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
          child: Text(
            Strings.similarUnits,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        24.verticalSpace,
        SizedBox(
          height: 338.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: similarPropertyList?.similarProperties?.length ?? 0,
            physics: BouncingScrollPhysics(),
            separatorBuilder: (context, index) => 8.horizontalSpace,
            itemBuilder: (context, index) {
              final property = similarPropertyList?.similarProperties?[index];
              return GestureDetector(
                onTap: () {
                  if (isCompareActive) {
                    setState(() {
                      if (compareProperty.contains(property)) {
                        compareProperty.remove(property);
                      } else {
                        compareProperty.add(property!);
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
                            filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.h,
                                vertical: 10.h,
                              ),
                              width: MediaQuery.of(context).size.width * 0.8,
                              decoration: BoxDecoration(
                                color: AppColors.iconOverlayColor,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "\$${NumberFormat('#,###').format(property?.price)}",
                                          style: AppTextStyleSU.semiBold18(
                                            AppColors.textWhiteColor,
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
                                        removeTrailingZeros(property?.bedrooms),
                                        style: AppTextStyleSU.regular13(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                      5.horizontalSpace,
                                      SvgPicture.asset(
                                        ImagePath.propertyBathIcon,
                                        height: 24,
                                        width: 24,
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
                                        height: 16.h,
                                        width: 16.w,
                                        colorFilter: ColorFilter.mode(
                                          Colors.white,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      4.horizontalSpace,
                                      Expanded(
                                        child: Text(
                                          property?.address ?? '',
                                          // "Portland St. Mississauga, ON",
                                          style: AppTextStyleSU.regular16(
                                            AppColors.textWhiteColor,
                                          ),
                                          overflow: TextOverflow.ellipsis,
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
                            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                            child: CommonOverlayIcon(
                              padding: EdgeInsets.all(9),
                              iconPath: ImagePath.propertyShareIcon,
                              backgroundColor: AppColors.primaryText
                                  .withOpacity(.3),
                              size: 40,
                              onTap: () {
                                setState(() {
                                  isCompareActive = !isCompareActive;
                                  compareProperty.add(
                                    similarPropertyList!.referenceProperty!,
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
                                value: compareProperty.contains(property),
                                checkColor: Colors.white, // check mark color
                                fillColor: WidgetStateProperty.resolveWith<
                                  Color
                                >((Set<WidgetState> states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return AppColors
                                        .primaryColor; // filled when checked
                                  }
                                  return Colors
                                      .white; // white background before selected
                                }),
                                side: const BorderSide(
                                  color: Colors.black,
                                  width: 2,
                                ), // border for white box
                                onChanged: (value) {
                                  setState(() {
                                    if (value!) {
                                      compareProperty.add(property!);
                                    } else {
                                      compareProperty.remove(property);
                                    }
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Positioned(
                      //   right: 16,
                      //   top: 16,
                      //   child: StatefulBuilder(
                      //     builder: (context, setState1) {
                      //       return CommonOverlayIcon(
                      //         padding: EdgeInsets.all(9),
                      //         iconPath:
                      //             isLiked
                      //                 ? ImagePath.propertyFilledHeartIcon
                      //                 : ImagePath.propertyHeartIcon,
                      //         size: 40,
                      //         onTap: () {
                      //           setState1(() {
                      //             isLiked = !isLiked;
                      //           });
                      //         },
                      //       );
                      //     },
                      //   ),
                      // ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _lineGraph(BuildContext context, PropertyDetailsData? data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        40.verticalSpace,
        Text(
          Strings.medianLeasedTitle,
          style: AppTextStyleSU.semiBold20(
            AppColors.primaryText,
            textHeight: 1.2,
          ),
        ),
        24.verticalSpace,
        Text(
          Strings.pickering,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
        24.verticalSpace,

        // Container(height: 300, child: LineChartWidget()),
        SvgIcon(
          assetPath: ImagePath.chartImage,
          width: MediaQuery.of(context).size.width,
          height: 157.h,
        ),

        36.verticalSpace,

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              Strings.daysOnMarket,
              style: AppTextStyleSU.semiBold18(AppColors.greenText),
            ),
            8.verticalSpace,
            Text(
              Strings.daysOnMarketDesc,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
                textHeight: 1.3,
              ),
            ),
          ],
        ),
        36.verticalSpace,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              Strings.medianPrice,
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
            12.verticalSpace,
            Text(
              Strings.medianPriceDesc,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
                textHeight: 1.3,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _progressBarProperty(BuildContext context, PropertyDetailsData? data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        52.verticalSpace,
        Text(
          Strings.propertyTypeDistTitle,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        24.verticalSpace,
        Text(
          Strings.pickering,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),

        24.verticalSpace,
        Image.asset(ImagePath.progressImage, fit: BoxFit.cover, height: 102),
        5.verticalSpace,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("0%", style: AppTextStyleSU.semiBold12(AppColors.lightText)),
              Text(
                "100%",
                style: AppTextStyleSU.semiBold12(AppColors.lightText),
              ),
            ],
          ),
        ),

        12.verticalSpace,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            rowDistribution("Houses", AppColors.greenText),
            rowDistribution("Basements", AppColors.blueSegment),
            rowDistribution("Condos", AppColors.verifyColor),
            rowDistribution("Apartments", AppColors.primaryColor),
          ],
        ),

        36.verticalSpace,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              Strings.condoAptTitile,
              style: AppTextStyleSU.semiBold18(AppColors.greenText),
            ),
            8.verticalSpace,
            Text(
              Strings.condoAptTitileDesc,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
                textHeight: 1.3,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 105.h,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.w),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.transparent, // or any translucent color
                ),
              ),
            ),
          ),
        ),
        isCompareActive
            ? CompareBottomSelection(propertiesList: compareProperty)
            : Container(
              width: screenWidth,
              height: 105.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.5),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8.w),
                  topRight: Radius.circular(8.w),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stack(
                  //   children: [
                  //     CircleAvatar(
                  //       backgroundImage: AssetImage(ImagePath.profileImage1),
                  //       radius: 20,
                  //     ),
                  //     Positioned(
                  //       bottom: 0,
                  //       right: 0,
                  //       child: SvgIcon(
                  //         assetPath: ImagePath.imageVerifiedIcon,
                  //         height: 14.h,
                  //         width: 14.w,
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  //
                  // 12.horizontalSpace,
                  //
                  // // Name and Role
                  // Expanded(
                  //   flex: 2,
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       6.verticalSpace,
                  //       Text(
                  //         "Mark A.",
                  //         style: AppTextStyleSU.semiBold16(
                  //           AppColors.textWhiteColor,
                  //         ),
                  //       ),
                  //       4.verticalSpace,
                  //       Text(
                  //         "Owner",
                  //         style: AppTextStyleSU.regular12(AppColors.textWhiteColor),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  //
                  // 12.horizontalSpace,

                  // Buttons (Reserve + Schedule)
                  Expanded(
                    child: AppCommonButtonContainer(
                      height: 50.h,
                      text:
                          widget.isShowReserveDetails != null
                              ? 'Cancel'
                              : 'Reserve',
                      backgroundColor: Colors.transparent,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      // padding: EdgeInsets.symmetric(
                      //   horizontal: widget.isShowReserveDetails != null ? 16.w : 14.w,
                      // ),
                      fontStyle: AppTextStyleSU.semiBold18(
                        AppColors.textWhiteColor,
                      ),
                      onPressed: () {
                        if (widget.isShowReserveDetails != null) {
                          showDialog(
                            context: NavigationService.context,
                            builder:
                                (context) => CancelShowingDialog(
                                  rescheduleTap:
                                      () => NavigationService.navigateTo(
                                        AppRoutes.scheduleTourView,
                                        arguments: ScheduleTourArguments(
                                          propertyId: widget.propertyId,
                                        ),
                                      ),
                                  cancelAnywayTap: () {
                                    //TODO: we need to manage this after calling api
                                    NavigationService.goBack;
                                    showDialog(
                                      context: NavigationService.context,
                                      builder:
                                          (
                                            dialogContext,
                                          ) => CancelConfirmDialog(
                                            tour: widget.isShowReserveDetails!,
                                            firstButtonTap: () {
                                              if (dialogContext.mounted) {
                                                Navigator.of(
                                                  dialogContext,
                                                ).pop();
                                                NavigationService.navigateTo(
                                                  AppRoutes.scheduleTourView,
                                                  arguments: ScheduleTourArguments(
                                                    useThreeStep: true,
                                                    tourId:
                                                        widget
                                                            .isShowReserveDetails
                                                            ?.id,
                                                    propertyId:
                                                        widget
                                                            .isShowReserveDetails
                                                            ?.propertyId ??
                                                        staticPropertyID!,
                                                  ),
                                                );
                                              }
                                            },
                                            secondButtonTap: () {
                                              if (dialogContext.mounted) {
                                                NavigationService.navigateToAndRemoveAll(
                                                  AppRoutes
                                                      .bottomNavigationBarView,
                                                );
                                              }
                                            },
                                          ),
                                    );
                                  },
                                ),
                          );
                        } else {
                          if (token == null) {
                            loginOpeningPage = LoginOpeningPage.propertyDetails;
                            NavigationService.navigateTo(
                              AppRoutes.loginView,
                              arguments: {
                                "isFromScheduleTour": true,
                                "openingPage": AppRoutes.propertyDetailsView,
                              },
                            );
                          } else {
                            final authState = context.read<AuthCubit>().state;
                            if (authState.userData?.firstName == null ||
                                authState.userData?.firstName?.isEmpty ==
                                    true) {
                              final model = SignUpModel(
                                firstName: authState.userData?.firstName,
                                lastName: authState.userData?.lastName,
                                email: authState.userData?.email,
                                countryCode: authState.userData?.countryCode,
                                platform:
                                    Platform.isAndroid ? 'android' : 'ios',
                                phoneNumber: authState.userData?.phoneNumber,
                                authType: /*
                            authState.userData?.isEmailVerified == true
                                ? AuthType.signupWithEmail.name
                                :*/
                                    AuthType.loginWithMobile.name,
                                // deviceToken: authState.userData?.fcmToken,
                              );
                              log("model ==> ${model.toJson()}");
                              context.read<AuthCubit>().init(
                                args: {
                                  "isFromScheduleTour": true,
                                  "openingPage": AppRoutes.propertyDetailsView,
                                },
                              );
                              context.read<AuthCubit>().setSignUpModel(model);
                              context.read<AuthCubit>().onEmailChanged(
                                authState.userData?.email ?? '',
                              );
                              context.read<AuthCubit>().isVerifiedEmail(
                                authState.userData!.isEmailVerified!,
                              );
                              // if(authState.userData!.isEmailVerified!) {
                              //   context.read<AuthCubit>().signupWithEmail();
                              // }
                              // if(authState.userData!.isPhoneVerified!) {
                              //   context.read<AuthCubit>().loginWithMobile();
                              // }
                              context.read<AuthCubit>().onPhoneChanged(
                                authState.userData?.phoneNumber ?? '',
                                isButtonEnabled:
                                    !authState.userData!.isPhoneVerified!,
                                showError: '',
                                countryCode:
                                    authState.userData?.countryCode ?? '+1',
                                countryISOCode:
                                    authState.userData?.countryISOCode ?? 'CA',
                              );
                              context.read<AuthCubit>().isVerifiedPhone(
                                authState.userData!.isPhoneVerified!,
                              );
                              NavigationService.navigateTo(
                                AppRoutes.signUpView,
                                arguments: {
                                  "openingPage": AppRoutes.propertyDetailsView,
                                },
                              );
                            } else {
                              final authState = context.read<AuthCubit>().state;
                              if (authState.userData?.firstName == null ||
                                  authState.userData?.firstName?.isEmpty ==
                                      true) {
                                final model = SignUpModel(
                                  firstName: authState.userData?.firstName,
                                  lastName: authState.userData?.lastName,
                                  email: authState.userData?.email,
                                  countryCode: authState.userData?.countryCode,
                                  platform:
                                      Platform.isAndroid ? 'android' : 'ios',
                                  phoneNumber: authState.userData?.phoneNumber,
                                  authType: /*
                              authState.userData?.isEmailVerified == true
                                  ? AuthType.signupWithEmail.name
                                  :*/
                                      AuthType.loginWithMobile.name,
                                  // deviceToken: authState.userData?.fcmToken,
                                );
                                log("model ==> ${model.toJson()}");
                                context.read<AuthCubit>().init(
                                  args: {
                                    "isFromScheduleTour": true,
                                    "openingPage":
                                        AppRoutes.propertyDetailsView,
                                  },
                                );
                                context.read<AuthCubit>().setSignUpModel(model);
                                context.read<AuthCubit>().onEmailChanged(
                                  authState.userData?.email ?? '',
                                );
                                context.read<AuthCubit>().isVerifiedEmail(
                                  authState.userData!.isEmailVerified!,
                                );
                                // if(authState.userData!.isEmailVerified!) {
                                //   context.read<AuthCubit>().signupWithEmail();
                                // }
                                // if(authState.userData!.isPhoneVerified!) {
                                //   context.read<AuthCubit>().loginWithMobile();
                                // }
                                context.read<AuthCubit>().onPhoneChanged(
                                  authState.userData?.phoneNumber ?? '',
                                  isButtonEnabled:
                                      !authState.userData!.isPhoneVerified!,
                                  showError: '',
                                  countryCode:
                                      authState.userData?.countryCode ?? '+1',
                                  countryISOCode:
                                      authState.userData?.countryISOCode ??
                                      'CA',
                                );
                                context.read<AuthCubit>().isVerifiedPhone(
                                  authState.userData!.isPhoneVerified!,
                                );
                                NavigationService.navigateTo(
                                  AppRoutes.signUpView,
                                  arguments: {
                                    "openingPage":
                                        AppRoutes.propertyDetailsView,
                                  },
                                );
                              } else {
                                NavigationService.navigateTo(
                                  AppRoutes.offerMoveInSelectionView,
                                );
                                // context.read<TenantInformationCubit>().init();
                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //     builder: (context) => AddTenantInformation(),
                                //   ),
                                // );
                              }
                            }
                          }
                          // showDialog(context: NavigationService.context, builder: (context) => ConfirmTourDialogWidget(),);
                        }
                      },
                      borderWidth: 1.5,
                      borderColor: AppColors.textWhiteColor,
                    ),
                  ),
                  15.horizontalSpace,
                  Expanded(
                    child: AppCommonButtonContainer(
                      height: 50.h,
                      text:
                          widget.isShowReserveDetails != null
                              ? 'Reserve'
                              : 'Schedule Tour',
                      backgroundColor: AppColors.primaryColor,
                      // padding: EdgeInsets.symmetric(
                      //   horizontal: 24.w,
                      // ),
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      fontStyle: AppTextStyleSU.semiBold18(
                        AppColors.textWhiteColor,
                      ),
                      onPressed: () {
                        if (widget.isShowReserveDetails != null) {
                          if (isUserFaceVerified) {
                            showDialog(
                              context: context,
                              builder:
                                  (context) => TourConfirmDialogWidget(
                                    tour: widget.isShowReserveDetails,
                                  ),
                            );
                            // NavigationService.navigateTo(AppRoutes.termsAndConditionView);
                          } else {
                            showDialog(
                              context: NavigationService.context,
                              builder:
                                  (context) => ConfirmTourDialogWidget(
                                    isFromPropertyDetails: true,
                                  ),
                            );
                          }
                        } else {
                          NavigationService.navigateTo(
                            AppRoutes.scheduleTourView,
                            arguments: ScheduleTourArguments(
                              propertyId: widget.propertyId,
                            ),
                          );
                        }
                      },
                      borderWidth: 1.5,
                      borderColor: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _buildSchedule(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: screenWidth,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(10.h),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorderColor),
        color: AppColors.textWhiteColor,
        borderRadius: BorderRadius.all(Radius.circular(20.r)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgIcon(
                assetPath: ImagePath.calenderIcon,
                width: 13.w,
                height: 14.h,
                color: AppColors.primaryColor,
              ),
              4.horizontalSpace,
              Text(
                'Thu, May 15',
                style: AppTextStyleSU.semiBold14(AppColors.textBlackColor),
              ),
              6.horizontalSpace,
              SvgIcon(
                assetPath: ImagePath.clockIcon,
                width: 14.w,
                height: 14.h,
                color: AppColors.primaryColor,
              ),
              4.horizontalSpace,
              Text(
                '10:30 PM',
                style: AppTextStyleSU.semiBold14(AppColors.textBlackColor),
              ),
              Spacer(),
              AppCommonButtonContainer(
                height: 32.w,
                backgroundColor: AppColors.backButtonBGColor,
                text: '+ Invite',
                padding: EdgeInsets.symmetric(horizontal: 10),
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                fontStyle: AppTextStyleSU.semiBold12(AppColors.primaryColor),
                onPressed: () {
                  NavigationService.navigateTo(
                    AppRoutes.inviteTenantView,
                    arguments: true,
                  );
                },
              ),
              10.horizontalSpace,
              GestureDetector(
                onTap: () {
                  openGoogleMapsDirections("43.6480,43.6480");
                },
                child: SvgIcon(
                  assetPath: ImagePath.googleMapIcon,
                  height: 32.h,
                  width: 32.w,
                ),
              ),
              10.horizontalSpace,
              GestureDetector(
                onTap: () {
                  openUber(destLat: "43.6480", destLng: "43.6480");
                },
                child: SvgIcon(
                  assetPath: ImagePath.uberIcon,
                  height: 32.h,
                  width: 32.w,
                ),
              ),
            ],
          ),
          10.verticalSpace,
          SvgIcon(assetPath: ImagePath.dividerFadedIcon, height: 2),
          SizedBox(
            height: 36.h,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  isTimelineExpanded = !isTimelineExpanded;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Timeline",
                      style: AppTextStyleSU.semiBold14(
                        AppColors.textBlackColor,
                      ),
                    ),
                    4.horizontalSpace,
                    Icon(
                      size: 24.w,
                      isTimelineExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textBlackColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isTimelineExpanded)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Column(
                children: _buildTimelineItems(date, time, currentStageIndex: 0),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildTimelineItems(
    String date,
    String time, {
    int currentStageIndex = 0,
  }) {
    final timelineData = [
      {
        'title': 'Scheduled',
        'desc': 'Tenant has scheduled a showing with the agent.',
        'icon': ImagePath.scheduledIcon,
      },
      {
        'title': 'Confirmed',
        'desc': 'Tenant confirms the showing via the RYPM app.',
        'icon': ImagePath.rightIcon,
      },
      {
        'title': 'Arrived',
        'desc': 'Tenant arrives at the property for the showing.',
        'icon': ImagePath.arrivedIcon,
      },
      {
        'title': 'Departed',
        'desc': 'Tenant completes the showing with the Agent.',
        'icon': ImagePath.departedIcon,
      },
    ];

    return List.generate(timelineData.length, (index) {
      final item = timelineData[index];
      final isCompleted = index <= currentStageIndex;

      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline column (line + icon)
            Column(
              children: [
                // Top line (except first item)
                if (index != 0)
                  Container(
                    width: 1,
                    height: 16.h,
                    color: AppColors.primaryColor,
                  ),

                // Step circle with icon
                Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        isCompleted ? AppColors.textBlackColor : Colors.white,
                    border: Border.all(
                      color:
                          isCompleted
                              ? AppColors.textBlackColor
                              : AppColors.backButtonBGColor,
                      width: 1.5,
                    ),
                  ),
                  padding: EdgeInsets.all(6.w),
                  child: SvgIcon(
                    assetPath: item['icon'] as String,
                    width: 16.w,
                    height: 16.w,
                    color: isCompleted ? Colors.white : AppColors.primaryColor,
                  ),
                ),

                // Bottom line (except last item)
                if (index != timelineData.length - 1)
                  Expanded(
                    child: Container(width: 1, color: AppColors.primaryColor),
                  ),
              ],
            ),

            12.horizontalSpace,

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item['title'] as String,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.textBlackColor,
                            ),
                          ),
                        ),
                        6.horizontalSpace,
                        SvgIcon(
                          assetPath: ImagePath.clockIcon,
                          width: 12.w,
                          height: 12.w,
                          color: AppColors.lightText,
                        ),
                        6.horizontalSpace,
                        Text(
                          time,
                          style: AppTextStyleSU.regular12(AppColors.lightText),
                        ),
                        2.horizontalSpace,
                      ],
                    ),
                    4.verticalSpace,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item['desc'] as String,
                            style: AppTextStyleSU.regular12(
                              AppColors.lightText,
                              textHeight: 1.3,
                            ),
                          ),
                        ),
                        28.horizontalSpace,
                        SvgIcon(
                          assetPath: ImagePath.calenderIcon,
                          width: 12.w,
                          height: 12.w,
                          color: AppColors.lightText,
                        ),
                        6.horizontalSpace,
                        Text(
                          date,
                          style: AppTextStyleSU.regular12(AppColors.lightText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget rowDistribution(String title, Color color) {
    return Row(
      children: [
        Container(
          height: 15.h,
          width: 15.h,
          decoration: BoxDecoration(
            color: color, // replace with your desired color
            shape: BoxShape.circle,
          ),
        ),
        3.horizontalSpace,
        Text(title, style: AppTextStyleSU.regular14(AppColors.primaryText)),
      ],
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

  // Widget _buildBottomBar(BuildContext context) {
  //   return Container(
  //     height: 80.h,
  //     padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  //     decoration: BoxDecoration(
  //       color: AppColors.lightBg.withOpacity(0.5),
  //       borderRadius: const BorderRadius.only(
  //         topLeft: Radius.circular(8),
  //         topRight: Radius.circular(8),
  //       ),
  //     ),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         CircleAvatar(
  //           backgroundImage: AssetImage('assets/images/profile_image.png'),
  //           radius: 20,
  //         ),
  //         10.horizontalSpace,
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               6.verticalSpace,
  //               Text(
  //                 "Mark A.",
  //                 style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
  //               ),
  //               4.verticalSpace,
  //               Text(
  //                 "Property Owner",
  //                 style: AppTextStyleSU.regular12(AppColors.textWhiteColor),
  //               ),
  //             ],
  //           ),
  //         ),
  //         AppCommonButtonContainer(
  //           height: 44.h,
  //           width: 84.w,
  //           text: 'Reserve',
  //           backgroundColor: Colors.transparent,
  //           borderRadius: BorderRadius.all(Radius.circular(16)),
  //           fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
  //           onPressed: () {},
  //           borderWidth: 1.5,
  //           borderColor: AppColors.textWhiteColor,
  //         ),
  //         8.horizontalSpace,
  //         AppCommonButtonContainer(
  //           height: 44.h,
  //           width: 124.w,
  //           text: 'Schedule Tour',
  //           backgroundColor: AppColors.primaryColor,
  //           borderRadius: BorderRadius.all(Radius.circular(16)),
  //           fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
  //           onPressed: () {},
  //           borderWidth: 1.5,
  //           borderColor: AppColors.primaryColor,
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
