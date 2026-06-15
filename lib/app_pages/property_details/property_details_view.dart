import 'dart:developer';
import 'dart:io';
import 'dart:ui' as dui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart' as intl;
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/agreement_dialog/agreement_dialog.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/app_pages/identity_verification/widgets/tour_confirm_dialog_widget.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/app_pages/photos_and_videos/photos_and_videos_view.dart';
import 'package:revun/app_pages/profile_view/profile_screen.dart';
import 'package:revun/app_pages/properties/widgets/auth_verification.dart';
import 'package:revun/app_pages/property_details/owner_properties_page.dart';
import 'package:revun/app_pages/property_details/property_detail_calculator.dart';
import 'package:revun/app_pages/property_details/widgets/building_feature_widget.dart';
import 'package:revun/app_pages/property_details/widgets/unit_feature_widget.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/widgets/wishlist_bottom_sheet.dart';
import 'package:revun/app_pages/your_tour/widgets/verify_identity_dialog_widget.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/cancel_confirm_dialog.dart';
import 'package:revun/common_widget/cancel_showing_dialog.dart';
import 'package:revun/common_widget/compare_bottom_selection.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/models/property_details_model.dart';
import 'package:revun/models/reserve/reserve_request.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/services/branch_service.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/constants.dart';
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
import 'cubit/property_detail_cubit.dart';
import 'cubit/property_detail_state.dart';
import 'know_the_place.dart';

class PropertyDetailsView extends StatefulWidget {
  final Tour? isShowReserveDetails;
  final String propertyId;
  final bool showBottomBar;

  const PropertyDetailsView({
    super.key,
    this.isShowReserveDetails,
    required this.propertyId,
    required this.showBottomBar,
  });

  @override
  State<PropertyDetailsView> createState() => _PropertyDetailsViewState();
}

class _PropertyDetailsViewState extends State<PropertyDetailsView> {
  GoogleMapController? _mapController;
  final double _currentZoom = 15.0;

  bool isCompareActive = false;
  bool _isReserving = false;

  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);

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
      // Agreement banner is only relevant to logged-in users (it relies on
      // AuthServices.getMe()). Guests get the intro tooltip tutorial instead.
      if (token != null) {
        _showAgreementBanner();
      } else {
        // TODO: start guest tooltip tutorial (no property-details coach exists
        // yet — needs target widgets / which coach to run).
      }
    });
    super.initState();
  }

  void _showAgreementBanner() async {
    // Source of truth is the server flag; skip if user already accepted.
    final me = await AuthServices.getMe();
    if (me?.data?.trrebAgreement == true) {
      await PreferencesManager.setBool("agreement_accepted", true);
      return;
    }

    if (!mounted) return;
    bool result = await AgreementRequiredDialog.show(context) ?? false;
    if (result && mounted) {
      result = await AgreementDialog.show(context) ?? false;
      if (result) {
        await PreferencesManager.setBool("agreement_accepted", result);
      }
    }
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
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            BlocBuilder<PropertyDetailCubit, PropertyDetailState>(
              builder: (context, state) {
                final cubit = context.read<PropertyDetailCubit>();
                print(cubit.state.toString());
                final propertyImageUrls =
                    state.propertyDetailsModel?.data?.imageUrls ??
                    const <String>[];

                final attachmentCounts =
                    state.propertyDetailsModel?.data?.attachmentCounts;
                int imageCount =
                    attachmentCounts?.images ?? propertyImageUrls.length;
                int videoCount = attachmentCounts?.videos ?? 0;
                if (imageCount == 0 && videoCount == 0) {
                  imageCount = 31;
                  videoCount = 1;
                }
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
                                    // Builder so `context` resolves to the share
                                    // button itself, giving the RenderBox used to
                                    // anchor the iOS/iPad share popover (share_plus
                                    // requires sharePositionOrigin there).
                                    Builder(
                                      builder:
                                          (context) => InkWell(
                                            onTap: () async {
                                              final data =
                                                  state
                                                      .propertyDetailsModel
                                                      ?.data;
                                              final images =
                                                  data?.imageUrls ?? [];
                                              final link =
                                                  await BranchService.createPropertyLink(
                                                    propertyId:
                                                        widget.propertyId,
                                                    title: data?.address,
                                                    imageUrl:
                                                        images.isNotEmpty
                                                            ? images.first
                                                            : null,
                                                    price:
                                                        data?.price?.toString(),
                                                  );
                                              final box =
                                                  context.findRenderObject()
                                                      as RenderBox?;
                                              await SharePlus.instance.share(
                                                ShareParams(
                                                  text: link,
                                                  sharePositionOrigin:
                                                      box != null
                                                          ? box.localToGlobal(
                                                                Offset.zero,
                                                              ) &
                                                              box.size
                                                          : null,
                                                ),
                                              );
                                            },
                                            child: SvgIcon(
                                              assetPath: ImagePath.msgIcon,
                                              height: 44,
                                            ),
                                          ),
                                    ),
                                    16.horizontalSpace,
                                  ],
                          flexibleSpace: FlexibleSpaceBar(
                            background: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder:
                                        (_) => PhotosAndVideosView(
                                          attachments:
                                              state
                                                  .propertyDetailsModel
                                                  ?.data
                                                  ?.propertyAttachments,
                                        ),
                                  ),
                                );
                              },
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    child: PageView.builder(
                                      itemCount:
                                          propertyImageUrls.isNotEmpty
                                              ? propertyImageUrls.length
                                              : fullPhotosList.length,
                                      itemBuilder: (context, index) {
                                        if (propertyImageUrls.isNotEmpty) {
                                          return AppCacheImage(
                                            url: propertyImageUrls[index],
                                            fit: BoxFit.cover,
                                            height: 393.h,
                                            width: double.infinity,
                                          );
                                        }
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
                                        filter: dui.ImageFilter.blur(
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
                                                imageCount.toString().padLeft(
                                                  2,
                                                  '0',
                                                ),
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
                                                videoCount.toString().padLeft(
                                                  2,
                                                  '0',
                                                ),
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
            if (widget.showBottomBar)
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildBottomBar(context),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context, PropertyDetailsData? data) {
    final addressLine1 = data?.streetAddress ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        32.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      // text: '\$1650/',
                      text: '\$${removeTrailingZeros(data?.price ?? '0')}',
                      style: AppTextStyleSU.semiBold28(AppColors.primaryText),
                    ),
                    TextSpan(
                      text:
                          AppLocalizations.of(context).propertyDetailsPerMonth,
                      style: AppTextStyleSU.regular20(
                        AppColors.primaryText,
                      ), // Smaller font size
                    ),
                  ],
                ),
              ),
              Builder(
                builder: (_) {
                  final createdAt = data?.createdAt;
                  String label = '';

                  if (createdAt != null) {
                    final now = DateTime.now();
                    final difference = now.difference(createdAt);
                    final days = difference.inDays;

                    if (days <= 0) {
                      label =
                          AppLocalizations.of(
                            context,
                          ).propertyDetailsListedToday;
                    } else if (days == 1) {
                      label =
                          AppLocalizations.of(
                            context,
                          ).propertyDetailsListedOneDayAgo;
                    } else {
                      label = 'Listed $days days ago';
                    }
                  }

                  return Text(
                    label,
                    style: AppTextStyleSU.regular15(AppColors.subTextColor),
                  );
                },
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
        16.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.string(
                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 1.875C6.89453 1.875 4.375 4.27305 4.375 7.22656C4.375 10.625 8.125 16.0105 9.50195 17.8707C9.55911 17.9492 9.63402 18.0131 9.72058 18.0572C9.80713 18.1012 9.90288 18.1242 10 18.1242C10.0971 18.1242 10.1929 18.1012 10.2794 18.0572C10.366 18.0131 10.4409 17.9492 10.498 17.8707C11.875 16.0113 15.625 10.6277 15.625 7.22656C15.625 4.27305 13.1055 1.875 10 1.875Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10 9.375C11.0355 9.375 11.875 8.53553 11.875 7.5C11.875 6.46447 11.0355 5.625 10 5.625C8.96447 5.625 8.125 6.46447 8.125 7.5C8.125 8.53553 8.96447 9.375 10 9.375Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              4.horizontalSpace,
              Expanded(
                child: RichText(
                  text: TextSpan(
                    text: addressLine1,
                    style: AppTextStyleSU.regular18(
                      AppColors.primaryText,
                    ).copyWith(height: 1.38),
                    children: [
                      if (data?.city != null)
                        TextSpan(
                          text: " • ${data?.city}",
                          style: AppTextStyleSU.regular18(
                            AppColors.subTextColor,
                          ).copyWith(height: 1.38),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        40.verticalSpace,
        _tabBars(),
        40.verticalSpace,
        _body(context, data),
        50.verticalSpace,
      ],
    );
  }

  Widget _tabBars() {
    final tabs = [" Details ", " Key facts ", " Calculator "];

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, value, _) {
        return SizedBox(
          width: getScreenWidth(),
          child: Row(
            children: List.generate(tabs.length, (index) {
              final bool isActive = value == index;
              final TextSpan span = TextSpan(
                text: tabs[index],
                style:
                    isActive
                        ? AppTextStyleSU.semiBold16(AppColors.primaryColor)
                        : AppTextStyleSU.regular16(AppColors.secondaryText),
              );

              final double textWidth = getScreenWidth() / 3 - 24;

              return Expanded(
                child: GestureDetector(
                  onTap: () => _selectedIndex.value = index,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      RichText(text: span),
                      12.verticalSpace,
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 2.h,
                        width: isActive ? textWidth : 0,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, PropertyDetailsData? data) =>
      ValueListenableBuilder(
        valueListenable: _selectedIndex,
        builder: (_, __, ___) {
          switch (_selectedIndex.value) {
            case 0:
              return _propertyDetailView(context, data);
            case 1:
              return _keyFacts(data);
            case 2:
              return PropertyDetailCalculator(
                daysOnMarketLabel: data?.daysOnMarketLabel,
              );
          }
          return SizedBox.shrink();
        },
      );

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

  Widget _propertyDetailView(BuildContext context, PropertyDetailsData? data) {
    final buildingFeatureList = [
      SectionItem(
        title:
            AppLocalizations.of(context).propertyDetailsParkingTransportation,
        // isShowImage: true,
        imagePath: ImagePath.tempParkingIcon,
        features: [
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureRemoteGarage,
            subTitle: (data?.propertyDetails2?.remoteGarage ?? '').toString(),
            iconPath: ImagePath.buildingRemoteGarageIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureVisitorsParking,
            subTitle: (data?.propertyDetails2?.visitorParking ?? '').toString(),
            iconPath: ImagePath.buildingVisitorsParkingIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureParkingGarage,
            subTitle: (data?.propertyDetails2?.parkingGarage ?? '').toString(),
            iconPath: ImagePath.buildingParkingGarageIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureSubwayAccess,
            subTitle: (data?.propertyDetails2?.subwayAccess ?? '').toString(),
            iconPath: ImagePath.buildingSubwayAccessIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureBusTransit,
            subTitle: (data?.propertyDetails2?.busTransit ?? '').toString(),
            iconPath: ImagePath.buildingBusTransitIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureCarWash,
            subTitle: (data?.propertyDetails2?.carWash ?? '').toString(),
            iconPath: ImagePath.buildingCarWashIcon,
          ),
          FeatureItem(
            title:
                AppLocalizations.of(context).propertyFeatureEvChargingStation,
            subTitle:
                (data?.propertyDetails2?.evChargingStation ?? '').toString(),
            iconPath: ImagePath.buildingEVChargingPointIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureBikeStorage,
            subTitle: (data?.propertyDetails2?.bikeStorage ?? '').toString(),
            iconPath: ImagePath.buildingBikeStorageIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureParkingSecurity,
            subTitle:
                (data?.propertyDetails2?.parkingSecurity ?? '').toString(),
            iconPath: ImagePath.buildingParkingSecurityIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureWheelchairAccess,
            subTitle:
                (data?.propertyDetails2?.wheelchairAccess ?? '').toString(),
            iconPath: ImagePath.wheelchairAccessIcon,
          ),
        ],
      ),
      SectionItem(
        title: AppLocalizations.of(context).propertyDetailsOutdoorAmenities,
        // isShowImage: true,
        imagePath: ImagePath.tempOutdoorAmenitiesIcon,
        features: [
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureBarbecueArea,
            subTitle: (data?.propertyDetails2?.barbecueArea ?? '').toString(),
            iconPath: ImagePath.barbecueAreaIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureRooftopPatio,
            subTitle: (data?.propertyDetails2?.rooftopPatio ?? '').toString(),
            iconPath: ImagePath.rooftopPatioIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureOutdoorPool,
            subTitle: (data?.propertyDetails2?.outdoorPool ?? '').toString(),
            iconPath: ImagePath.outdoorPoolAmenitiesIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureOutdoorGames,
            subTitle: (data?.propertyDetails2?.outdoorGames ?? '').toString(),
            iconPath: ImagePath.outdoorGames,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeaturePatio,
            subTitle: (data?.propertyDetails2?.patio ?? '').toString(),
            iconPath: ImagePath.patioIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureChildPlayArea,
            subTitle: (data?.propertyDetails2?.childPlayArea ?? '').toString(),
            iconPath: ImagePath.childPlayAreaAmenitiesIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureCabanas,
            subTitle: (data?.propertyDetails2?.cabanas ?? '').toString(),
            iconPath: ImagePath.cabanasIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureFirePit,
            subTitle: (data?.propertyDetails2?.firePit ?? '').toString(),
            iconPath: ImagePath.buildingFirePitIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureJacuzzi,
            subTitle: (data?.propertyDetails2?.jacuzzi ?? '').toString(),
            iconPath: ImagePath.buildingJacuzziIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureGardenLawn,
            subTitle: (data?.propertyDetails2?.gardenLawn ?? '').toString(),
            iconPath: ImagePath.buildingGardenIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureSportsFacilities,
            subTitle: (data?.propertyDetails2?.sportsFacility ?? '').toString(),
            iconPath: ImagePath.buildingSportsFacilitiesIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureOutdoorLight,
            subTitle: (data?.propertyDetails2?.outdoorLight ?? '').toString(),
            iconPath: ImagePath.buildingOutdoorLightIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureFencing,
            subTitle: (data?.propertyDetails2?.fencing ?? '').toString(),
            iconPath: ImagePath.buildingFencingIcon,
          ),
        ],
      ),
      SectionItem(
        title:
            AppLocalizations.of(context).propertyDetailsRecreationalAmenities,
        // isShowImage: true,
        imagePath: ImagePath.temprRecreationalAmenitiesIcon,
        features: [
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureMeetingRoom,
            subTitle: (data?.propertyDetails2?.meetingRoom ?? '').toString(),
            iconPath: ImagePath.meetingRoomIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureGym,
            subTitle: (data?.propertyDetails2?.gym ?? '').toString(),
            iconPath: ImagePath.gymIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureGamesRoom,
            subTitle: (data?.propertyDetails2?.gameRoom ?? '').toString(),
            iconPath: ImagePath.gamesRoomIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureLibrary,
            subTitle:
                (data?.propertyDetails2?.propertyDetails2Library ?? '')
                    .toString(),
            iconPath: ImagePath.libraryIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureBilliardsRoom,
            subTitle: (data?.propertyDetails2?.billiardsRoom ?? '').toString(),
            iconPath: ImagePath.billiardsRoomIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureSteamRoom,
            subTitle: (data?.propertyDetails2?.steamRoom ?? '').toString(),
            iconPath: ImagePath.steamRoomIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureBasketball,
            subTitle: (data?.propertyDetails2?.basketball ?? '').toString(),
            iconPath: ImagePath.basketballIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureIndoorPool,
            subTitle: (data?.propertyDetails2?.indoorPool ?? '').toString(),
            iconPath: ImagePath.indoorPoolIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeaturePianoLounge,
            subTitle: (data?.propertyDetails2?.pianoLounge ?? '').toString(),
            iconPath: ImagePath.pianoLoungeIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureChildPlayArea,
            subTitle: (data?.propertyDetails2?.childPlayArea ?? '').toString(),
            iconPath: ImagePath.childPlayAreaAmenitiesIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureGolfRange,
            subTitle: (data?.propertyDetails2?.golfRange ?? '').toString(),
            iconPath: ImagePath.golfRangeIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureYogaPilatesRoom,
            subTitle:
                (data?.propertyDetails2?.yogaPilatesRoom ?? '').toString(),
            iconPath: ImagePath.yogaRoomIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureRecRoom,
            subTitle: (data?.propertyDetails2?.recRoom ?? '').toString(),
            iconPath: ImagePath.recRoomIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeaturePartyRoom,
            subTitle: (data?.propertyDetails2?.partyRoom ?? '').toString(),
            iconPath: ImagePath.partyRoomIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureMovieRoom,
            subTitle: (data?.propertyDetails2?.movieRoom ?? '').toString(),
            iconPath: ImagePath.movieRoomIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureWhirlpool,
            subTitle: (data?.propertyDetails2?.whirlpool ?? '').toString(),
            iconPath: ImagePath.whirlpoolIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureSauna,
            subTitle: (data?.propertyDetails2?.sauna ?? '').toString(),
            iconPath: ImagePath.saunaIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureOutdoorPool,
            subTitle: (data?.propertyDetails2?.outdoorPool ?? '').toString(),
            iconPath: ImagePath.outdoorPoolIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureTennis,
            subTitle: (data?.propertyDetails2?.tennis ?? '').toString(),
            iconPath: ImagePath.tennisCourtIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureBowlingAlley,
            subTitle: (data?.propertyDetails2?.bowlingAlley ?? '').toString(),
            iconPath: ImagePath.bowlingAlleyIcon,
          ),
          FeatureItem(
            title: AppLocalizations.of(context).propertyFeatureMiniBar,
            subTitle: (data?.propertyDetails2?.miniBar ?? '').toString(),
            iconPath: ImagePath.buildingMiniBarIcon,
          ),
        ],
      ),
    ];
    final sampleSections = _buildUnitSections(data);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            AppLocalizations.of(context).propertyDetailsUnitFeatures,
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
            AppLocalizations.of(context).propertyDetailsBuildingFeatures,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        24.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: BuildingFeatureWidget(sections: buildingFeatureList),
        ),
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
          child: meetTheAgentWidget(),
        ),
        _similarUnits(context),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Unit Features — built dynamically from the property payload.
  // Only fields with a real value are shown; empty/null rows and empty
  // sections are dropped. Room sections appear based on room_details.
  // ---------------------------------------------------------------------------

  String? _val(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  // Hide boolean false (treat as not-available); keep everything else as-is.
  dynamic _hideFalse(dynamic v) => (v is bool && !v) ? null : v;

  String? _posNum(dynamic v) {
    if (_val(v) == null) return null;
    final cleaned = removeTrailingZeros(v);
    return (cleaned.isEmpty || cleaned == '0') ? null : cleaned;
  }

  FeatureItem? _leaf(String title, dynamic value, String icon) {
    final v = _val(value);
    return v == null
        ? null
        : FeatureItem(title: title, subTitle: v, iconPath: icon);
  }

  String _titleCase(String s) {
    if (s.isEmpty) return 'Room';
    return s
        .split(RegExp(r'[_\s]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String _applianceIcon(String? type) {
    switch ((type ?? '').toLowerCase()) {
      case 'refrigerator':
        return ImagePath.refrigeratorIcon;
      case 'range/stove':
        return ImagePath.rangeStoveIcon;
      case 'cooktop':
        return ImagePath.cooktopIcon;
      case 'dishwasher':
        return ImagePath.dishwasherIcon;
      case 'microwave':
        return ImagePath.microwaveIcon;
      case 'wine fridge':
        return ImagePath.unitWineFridgeIcon;
      case 'ventilation hood':
        return ImagePath.ventilationHoodIcon;
      default:
        return ImagePath.unitKitchenAppliancesIcon;
    }
  }

  FeatureItem? _applianceFeat(Appliance a) {
    final name = _val(a.type);
    if (name == null) return null;
    final sub = _val(a.color) ?? _val(a.age) ?? _val(a.brand) ?? 'Include';
    return FeatureItem(
      title: name,
      subTitle: sub,
      iconPath: _applianceIcon(a.type),
    );
  }

  FeatureItem? _appliancesGroup(RoomDetail room, {bool kitchen = false}) {
    final apps =
        (room.appliances ?? [])
            .map(_applianceFeat)
            .whereType<FeatureItem>()
            .toList();
    if (apps.isEmpty) return null;
    return FeatureItem(
      title: kitchen ? "Kitchen appliances" : "Appliances",
      subTitle: '',
      iconPath: ImagePath.unitKitchenAppliancesIcon,
      subFeatures: apps,
    );
  }

  FeatureItem? _furnishingsGroup(RoomDetail room) {
    final items = <FeatureItem>[];
    for (final f in room.furnishings ?? []) {
      String? name;
      String? sub;
      if (f is Map) {
        name =
            _val(f['type']) ??
            _val(f['name']) ??
            _val(f['title']) ??
            _val(f['label']);
        sub =
            _val(f['color']) ??
            _val(f['age']) ??
            _val(f['brand']) ??
            _val(f['quantity']);
      } else {
        name = _val(f);
      }
      if (name == null) continue;
      items.add(
        FeatureItem(
          title: name,
          subTitle: sub ?? 'Include',
          iconPath: ImagePath.unitIncludedFurnitureIcon,
        ),
      );
    }
    if (items.isEmpty) return null;
    return FeatureItem(
      title: "Included Furniture",
      subTitle: '',
      iconPath: ImagePath.unitIncludedFurnitureIcon,
      subFeatures: items,
    );
  }

  SectionItem? _generalInfoSection(PropertyDetailsData? data) {
    if (data == null) return null;
    final availableDate =
        data.availableDate != null
            ? intl.DateFormat("MMM d, yyyy").format(data.availableDate!)
            : null;
    final sqft = _posNum(data.squareFeet);
    final features =
        <FeatureItem?>[
          _leaf("Available Date", availableDate, ImagePath.availableDateIcon),
          _leaf("Bedrooms", _posNum(data.bedrooms), ImagePath.unitBedIcon),
          _leaf(
            "Bathrooms",
            _posNum(data.bathrooms),
            ImagePath.unitBathroomIcon,
          ),
          _leaf(
            "Parking garage",
            _posNum(data.parkingGarage),
            ImagePath.unitParkingIcon,
          ),
          _leaf(
            "Locker/Storage",
            _posNum(data.lockerStorage),
            ImagePath.unitLockerIcon,
          ),
          _leaf(
            "Square feet",
            sqft == null ? null : "$sqft sqft.",
            ImagePath.unitSquareFeetIcon,
          ),
          _leaf(
            "Property Condition",
            data.propertyCondition,
            ImagePath.unitPropertyConditionIcon,
          ),
          _leaf(
            "Construction",
            data.construction,
            ImagePath.dateOfConstructionIcon,
          ),
          _leaf("Heating Fuel", data.heatingFuel, ImagePath.unitHeatingIcon),
        ].whereType<FeatureItem>().toList();
    return features.isEmpty
        ? null
        : SectionItem(title: "General Info", features: features);
  }

  SectionItem? _roomSection(
    RoomDetail room,
    String title,
    String? image, {
    bool kitchen = false,
  }) {
    final features =
        <FeatureItem?>[
          _leaf("Flooring", room.flooring, ImagePath.floorsInUnitsIcon),
          _leaf(
            kitchen ? "Countertop" : "Countertops",
            room.countertop,
            kitchen
                ? ImagePath.unitKitchenCountertopsIcon
                : ImagePath.unitCountertopsIcon,
          ),
          _leaf("Fireplace", room.fireplace, ImagePath.fireplaceIcon),
          _leaf("Balcony", room.balcony, ImagePath.unitBalconyIcon),
          _leaf(
            "Shower/Bath Type",
            room.showerBathType,
            ImagePath.unitShowerIcon,
          ),
          _leaf("Closets", room.closets, ImagePath.closetsIcon),
          _leaf("Den as bedroom", room.denAsBedroom, ImagePath.denIcon),
          _leaf("Window", room.windows, ImagePath.unitWindowIcon),
          _leaf(
            "Window Cover",
            room.windowCovering,
            ImagePath.windowCoverinIcon,
          ),
          _leaf(
            "En-Suite Bathroom",
            room.ensuiteBathroom,
            ImagePath.unitBathroomIcon,
          ),
          _leaf(
            "Last Renovated",
            room.lastRenovated,
            ImagePath.unitLastRenovatedIcon,
          ),
          _appliancesGroup(room, kitchen: kitchen),
          _furnishingsGroup(room),
        ].whereType<FeatureItem>().toList();
    return features.isEmpty
        ? null
        : SectionItem(title: title, features: features, imagePath: image);
  }

  SectionItem? _laundryHvacSection(PropertyDetails2? p2) {
    if (p2 == null) return null;
    final features =
        <FeatureItem?>[
          _leaf(
            "Central HVAC",
            _hideFalse(p2.centralHvac),
            ImagePath.centralHVACIcon,
          ),
          _leaf(
            "Heating & A/C Unit",
            _hideFalse(p2.heatingAcUnit),
            ImagePath.unitAirConditioningIcon,
          ),
          _leaf(
            "Washer & Dryer",
            _hideFalse(p2.washerDryer),
            ImagePath.washerIcon,
          ),
          _leaf(
            "Water Heater Tank",
            _hideFalse(p2.waterHeaterTank),
            ImagePath.waterHeaterIcon,
          ),
        ].whereType<FeatureItem>().toList();
    return features.isEmpty
        ? null
        : SectionItem(
          title: "Laundry & HVAC",
          features: features,
          imagePath: ImagePath.tempLaundryIcon,
        );
  }

  List<SectionItem> _buildUnitSections(PropertyDetailsData? data) {
    final p2 = data?.propertyDetails2;
    final rooms = p2?.roomDetails ?? [];

    final byType = <String, List<RoomDetail>>{};
    for (final r in rooms) {
      byType.putIfAbsent((r.type ?? '').toLowerCase(), () => []).add(r);
    }

    const order = ['living_room', 'kitchen', 'bedroom', 'bathroom', 'den'];
    final orderedTypes = <String>[
      ...order.where(byType.containsKey),
      ...byType.keys.where((t) => !order.contains(t)),
    ];

    final sections = <SectionItem?>[_generalInfoSection(data)];

    for (final type in orderedTypes) {
      final list = byType[type]!;
      switch (type) {
        case 'bedroom':
          for (var i = 0; i < list.length; i++) {
            sections.add(
              _roomSection(
                list[i],
                list.length == 1 ? "Bedroom" : "Bedroom - ${i + 1}",
                ImagePath.tempBedRoomIcon,
              ),
            );
          }
          break;
        case 'living_room':
          for (final r in list) {
            sections.add(
              _roomSection(r, "Living Room", ImagePath.tempLivingRoomIcon),
            );
          }
          break;
        case 'kitchen':
          for (final r in list) {
            sections.add(
              _roomSection(
                r,
                "Kitchen",
                ImagePath.tempPropertyKitchenImage,
                kitchen: true,
              ),
            );
          }
          break;
        case 'bathroom':
          for (var i = 0; i < list.length; i++) {
            sections.add(
              _roomSection(
                list[i],
                list.length == 1 ? "Bathroom" : "Bathroom - ${i + 1}",
                ImagePath.tempBathroomIcon,
              ),
            );
          }
          break;
        case 'den':
          for (final r in list) {
            sections.add(_roomSection(r, "Den", ImagePath.tempBedRoomIcon));
          }
          break;
        default:
          final title = _titleCase(type);
          for (final r in list) {
            sections.add(_roomSection(r, title, null));
          }
      }
    }

    sections.add(_laundryHvacSection(p2));
    return sections.whereType<SectionItem>().toList();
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

  meetTheAgentWidget() {
    // A scheduled tour is fetched (by its id from `tour_scheduled`) in the
    // cubit; it carries the assigned agent. Hide this section unless a tour is
    // scheduled AND the fetched tour has agent info (name + id).
    final tour = context.read<PropertyDetailCubit>().state.scheduledTour;
    final String agentName = tour?.agent?.name ?? "";
    final String agentId = tour?.agent?.id ?? tour?.agentId ?? "";

    if (agentName.isEmpty || agentId.isEmpty) return const SizedBox.shrink();

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) =>
                    ProfileScreen(userName: agentName, userId: agentId),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).propertyDetailsMeetTheAgent,
            style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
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
                    agentName,
                    style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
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
                          builder: (context) => ProfileScreen(isReviews: true),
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
                            SvgPicture.string(
                              '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.35742 0.987305C7.61541 0.404412 8.38459 0.404412 8.64258 0.987305L10.0498 4.16797C10.3085 4.75291 10.8466 5.1684 11.4824 5.24707L14.8174 5.65918C15.3937 5.73044 15.6939 6.52581 15.2119 6.99121L12.7461 9.36914C12.287 9.81193 12.0868 10.4642 12.2061 11.0908L12.8613 14.5264C12.9939 15.2225 12.3061 15.6348 11.8242 15.3535L8.89355 13.6436C8.33923 13.3199 7.66077 13.3199 7.10645 13.6436L4.17578 15.3535C3.69395 15.6348 3.00606 15.2225 3.13867 14.5264L3.79395 11.0908C3.91315 10.4642 3.71298 9.81193 3.25391 9.36914L0.788086 6.99121C0.306062 6.5258 0.606334 5.73044 1.18262 5.65918L4.51758 5.24707C5.15338 5.1684 5.6915 4.75291 5.9502 4.16797L7.35742 0.987305Z" stroke="#6A7282" stroke-width="1.1"/>
</svg>
''',
                            ),
                            4.horizontalSpace,
                            Padding(
                              padding: const EdgeInsets.only(top: 3.0),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).propertyDetailsRating,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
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
                          SvgPicture.string(
                            '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.75 16.5V6C3.75 3.879 3.75 2.81775 4.40925 2.15925C5.06775 1.5 6.129 1.5 8.25 1.5H9.75C11.871 1.5 12.9323 1.5 13.5908 2.15925C14.25 2.81775 14.25 3.879 14.25 6V16.5H3.75Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M2.25 16.5H15.75M9 3.75V9.75M12 6.75H6M6 8.25V5.25C6 4.00875 6.25875 3.75 7.5 3.75H10.5C11.7412 3.75 12 4.00875 12 5.25V8.25C12 9.49125 11.7412 9.75 10.5 9.75H7.5C6.25875 9.75 6 9.49125 6 8.25Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6.00502 12.75H5.99902" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          ),
                          4.horizontalSpace,
                          Padding(
                            padding: const EdgeInsets.only(top: 3.0),
                            child: Text(
                              AppLocalizations.of(context).propertyDetailsTours,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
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
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.string(
                              '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30894_1414)">
<path d="M8.62432 1.56821L14.6407 6.3171C14.7947 6.43842 14.907 6.60473 14.9621 6.79287C15.0171 6.98101 15.0121 7.18163 14.9479 7.36682C14.8836 7.552 14.7631 7.71254 14.6033 7.82609C14.4436 7.93965 14.2523 8.00057 14.0563 8.00038H13.5993V10.4501C13.5993 12.4294 13.5993 13.4198 12.9841 14.0343C12.3695 14.6495 11.3792 14.6495 9.39982 14.6495H6.60019C4.62084 14.6495 3.63047 14.6495 3.01595 14.0343C2.40073 13.4198 2.40073 12.4294 2.40073 10.4501V8.00038H1.94369C1.74766 8.00057 1.55645 7.93965 1.39666 7.82609C1.23687 7.71254 1.11645 7.552 1.05215 7.36682C0.987858 7.18163 0.982886 6.98101 1.03793 6.79287C1.09298 6.60473 1.2053 6.43842 1.35927 6.3171L7.37568 1.56821C7.55353 1.42788 7.77346 1.35156 8 1.35156C8.22654 1.35156 8.44648 1.42788 8.62432 1.56821Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.74954 14.6494V11.4998C9.74954 10.8454 9.74954 10.5185 9.60886 10.2749C9.51672 10.1153 9.3842 9.98282 9.22461 9.89068C8.98104 9.75 8.65419 9.75 7.99977 9.75C7.34536 9.75 7.0185 9.75 6.77493 9.89068C6.61535 9.98282 6.48282 10.1153 6.39068 10.2749C6.25 10.5185 6.25 10.8454 6.25 11.4998V14.6494" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30894_1414">
<rect width="16" height="16" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                            ),
                            4.horizontalSpace,
                            Padding(
                              padding: const EdgeInsets.only(top: 3.0),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).propertyDetailsListings,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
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
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 1.3,
                  ).copyWith(letterSpacing: 0),
                ),
                20.verticalSpace,
              ],
            ),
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
                AppLocalizations.of(context).propertyDetailsShowMore,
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
                            filter: dui.ImageFilter.blur(
                              sigmaX: 7.1,
                              sigmaY: 7.1,
                            ),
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
                                          "\$${intl.NumberFormat('#,###').format(property?.price)}",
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
                            filter: dui.ImageFilter.blur(
                              sigmaX: 15,
                              sigmaY: 15,
                            ),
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
                                checkColor: Colors.white,
                                // check mark color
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
                                ),
                                // border for white box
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

  Future<void> _callReserveAndNavigate(BuildContext context) async {
    if (_isReserving) return;
    setState(() => _isReserving = true);
    try {
      final tenantId = context.read<AuthCubit>().state.userData?.id;
      final response = await MyStaysService.reserve(
        ReserveRequest(tenantId: tenantId, propertyId: widget.propertyId),
      );
      if (!mounted) return;
      final tenantStayId = response?['data']?['id'] as String?;
      final ownerId =
          context
              .read<PropertyDetailCubit>()
              .state
              .propertyDetailsModel
              ?.data
              ?.ownerId;
      context.read<ReserveCubit>().start(
        tenantId: tenantId,
        propertyId: widget.propertyId,
        ownerId: ownerId,
        tenantStayId: tenantStayId,
      );
      NavigationService.navigateTo(AppRoutes.reserveRoleSelectionView);
    } finally {
      if (mounted) setState(() => _isReserving = false);
    }
  }

  Widget _buildBottomBar(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool showReserveOnly =
        context
            .watch<PropertyDetailCubit>()
            .state
            .propertyDetailsModel
            ?.data
            ?.tourScheduled !=
        null;
    final bool hideFirst =
        showReserveOnly && widget.isShowReserveDetails != null;
    final bool hideSecond =
        showReserveOnly && widget.isShowReserveDetails == null;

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
              filter: dui.ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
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
                color: AppColors.newSurfaceColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8.w),
                  topRight: Radius.circular(8.w),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!hideFirst)
                    Expanded(
                      child: AppCommonButtonContainer(
                        height: 50.h,
                        text:
                            widget.isShowReserveDetails != null
                                ? AppLocalizations.of(context).cancel
                                : AppLocalizations.of(
                                  context,
                                ).propertyDetailsReserve,
                        backgroundColor: Colors.transparent,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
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
                                              tour:
                                                  widget.isShowReserveDetails!,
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
                              loginOpeningPage =
                                  LoginOpeningPage.propertyDetails;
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
                                  authType: AuthType.loginWithMobile.name,
                                );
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
                                final authState =
                                    context.read<AuthCubit>().state;
                                if (authState.userData?.firstName == null ||
                                    authState.userData?.firstName?.isEmpty ==
                                        true) {
                                  final model = SignUpModel(
                                    firstName: authState.userData?.firstName,
                                    lastName: authState.userData?.lastName,
                                    email: authState.userData?.email,
                                    countryCode:
                                        authState.userData?.countryCode,
                                    platform:
                                        Platform.isAndroid ? 'android' : 'ios',
                                    phoneNumber:
                                        authState.userData?.phoneNumber,
                                    authType: AuthType.loginWithMobile.name,
                                  );
                                  log("model ==> ${model.toJson()}");
                                  context.read<AuthCubit>().init(
                                    args: {
                                      "isFromScheduleTour": true,
                                      "openingPage":
                                          AppRoutes.propertyDetailsView,
                                    },
                                  );
                                  context.read<AuthCubit>().setSignUpModel(
                                    model,
                                  );
                                  context.read<AuthCubit>().onEmailChanged(
                                    authState.userData?.email ?? '',
                                  );
                                  context.read<AuthCubit>().isVerifiedEmail(
                                    authState.userData!.isEmailVerified!,
                                  );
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
                                  _callReserveAndNavigate(context);
                                }
                              }
                            }
                          }
                        },
                        borderWidth: 1.5,
                        borderColor: AppColors.textWhiteColor,
                      ),
                    ),
                  if (!hideFirst && !hideSecond) 15.horizontalSpace,
                  if (!hideSecond)
                    Expanded(
                      child: AppCommonButtonContainer(
                        height: 50.h,
                        text:
                            widget.isShowReserveDetails != null
                                ? AppLocalizations.of(
                                  context,
                                ).propertyDetailsReserve
                                : AppLocalizations.of(
                                  context,
                                ).propertyDetailsScheduleTour,
                        backgroundColor: AppColors.newPrimaryColor,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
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
                            } else {
                              showDialog(
                                context: NavigationService.context,
                                builder:
                                    (context) => VerifyIdentityDialogWidget(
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
                        borderColor: AppColors.newPrimaryColor,
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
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

  Widget _keyFacts(PropertyDetailsData? data) {
    final details2 = data?.propertyDetails2;

    String pick(String? value, String fallback) {
      if (value == null) return fallback;
      final v = value.trim();
      if (v.isEmpty || v == '-' || v == '0') return fallback;
      return v;
    }

    final priceFromApi = removeTrailingZeros(data?.price ?? '0');
    final priceText =
        priceFromApi.isEmpty || priceFromApi == '0'
            ? '\$2,500/month'
            : '\$$priceFromApi/month';
    final listingStart = data?.listingStartDate ?? data?.createdAt;
    final startDateText =
        listingStart != null
            ? intl.DateFormat("MMM d, yyyy").format(listingStart)
            : 'May 13, 2026';
    final daysOnMarketText = data?.daysOnMarketLabel ?? '-';
    final taxText = data?.tax != null ? '${data!.tax}' : '-';
    final availableDateText =
        data?.availableDate != null
            ? intl.DateFormat("MMM d, yyyy").format(data!.availableDate!)
            : 'Immediately';
    final squareFeetText =
        (data?.squareFeet != null && data!.squareFeet! > 0)
            ? '${data.squareFeet} sq.ft'
            : '-';
    final lockerStorageText =
        (data?.lockerStorage != null && data!.lockerStorage! > 0)
            ? '${data.lockerStorage}'
            : '-';
    final totalRoomsText =
        data?.totalRooms != null
            ? '${data!.totalRooms!.toInt()}'
            : ((details2?.roomDetails?.isNotEmpty ?? false)
                ? '${details2!.roomDetails!.length}'
                : '4');
    final totalParkingText =
        data?.totalParking != null
            ? '${data!.totalParking!.toInt()}'
            : pick(removeTrailingZeros(data?.parkingGarage ?? '0'), '1');

    final keyFactsSections = [
      SectionItem(
        title: "Listing Information",
        features: [
          FeatureItem(
            title: "Price",
            subTitle: priceText,
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "MLS Listing ID",
            subTitle: pick(data?.mlsListingId, 'C8472193'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Listed by",
            subTitle: pick(data?.listedBy, 'Tricon Residential'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Days on Market",
            subTitle: daysOnMarketText,
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Listing Start Date",
            subTitle: startDateText,
            iconPath: ImagePath.dateOfConstructionIcon,
          ),
          FeatureItem(
            title: "Data source",
            subTitle: pick(data?.dataSource, 'triconliving.com'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Status",
            subTitle: pick(data?.propertyStatus, 'Active'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Available Date",
            subTitle: availableDateText,
            iconPath: ImagePath.dateOfConstructionIcon,
          ),
        ],
      ),

      SectionItem(
        title: "Property Info",
        features: [
          FeatureItem(
            title: "Unit No.",
            subTitle: pick(data?.unitNo, '-'),
            iconPath: ImagePath.unitSquareFeetIcon,
          ),
          FeatureItem(
            title: "Address",
            subTitle: pick(
              data?.streetAddress,
              '422 Cherry Street, Toronto, ON M5A 4T3',
            ),
            iconPath: ImagePath.addressIcon,
          ),
          FeatureItem(
            title: "City",
            subTitle: pick(data?.city, 'Toronto'),
            iconPath: ImagePath.cityIcon,
          ),
          FeatureItem(
            title: "Province",
            subTitle: pick(data?.province, 'Ontario'),
            iconPath: ImagePath.provinceIcon,
          ),
          FeatureItem(
            title: "Postal/Zip Code",
            subTitle: pick(data?.postalCode, 'M5A 4T3'),
            iconPath: ImagePath.postalCodeZipIcon,
          ),
          FeatureItem(
            title: "Country",
            subTitle: pick(data?.country, 'Canada'),
            iconPath: ImagePath.unitCountryIcon,
          ),
          FeatureItem(
            title: "Community",
            subTitle: pick(data?.community, 'Canary Landing'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Municipality",
            subTitle: pick(data?.municipality, 'Toronto'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Fronting on",
            subTitle: pick(data?.frontingOn, 'Cherry Street'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Portion for rent",
            subTitle: pick(data?.portionForRent, 'Entire Unit'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Category",
            subTitle: pick(data?.propertyType, 'Apartment'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "House Type",
            subTitle: pick(data?.houseType, '-'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Floor",
            subTitle: pick(details2?.floorInUnit?.toString(), '-'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Style",
            subTitle: pick(data?.style, 'Modern'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Condo corporation",
            subTitle: pick(details2?.condoCorporationNumber, '-'),
            iconPath: ImagePath.condoCorporationIcon,
          ),
          FeatureItem(
            title: "Building Name",
            subTitle: pick(details2?.buildingName, '-'),
            iconPath: ImagePath.buildingNameIcon,
          ),
          FeatureItem(
            title: "Building MGMT",
            subTitle: pick(
              data?.buildingMgmt ?? details2?.buildingManagedBy,
              '-',
            ),
            iconPath: ImagePath.buildingManagementIcon,
          ),
          FeatureItem(
            title: "Building Age",
            subTitle: pick(
              data?.buildingAge ?? details2?.yearBuilt?.toString(),
              '-',
            ),
            iconPath: ImagePath.dateOfConstructionIcon,
          ),
          FeatureItem(
            title: "Construction",
            subTitle: pick(data?.construction, 'Concrete'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Tax",
            subTitle: taxText,
            iconPath: ImagePath.categoryIcon,
          ),
        ],
      ),

      SectionItem(
        title: "Rooms Info",
        features: [
          FeatureItem(
            title: "Bedrooms",
            subTitle: pick(removeTrailingZeros(data?.bedrooms ?? '0'), '1'),
            iconPath: ImagePath.unitBedIcon,
          ),
          FeatureItem(
            title: "Bathrooms",
            subTitle: pick(removeTrailingZeros(data?.bathrooms ?? '0'), '1'),
            iconPath: ImagePath.unitBathroomIcon,
          ),
          FeatureItem(
            title: "Bathroom detail",
            subTitle: pick(data?.bathroomDetail, 'Shower'),
            iconPath: ImagePath.unitBathroomIcon,
          ),
          FeatureItem(
            title: "Basement type",
            subTitle: pick(details2?.basementDetails?.toString(), 'No'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Kitchen",
            subTitle:
                data?.kitchen != null
                    ? pick(removeTrailingZeros(data!.kitchen), '1')
                    : '1',
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Total Rooms",
            subTitle: totalRoomsText,
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Square Feet",
            subTitle: squareFeetText,
            iconPath: ImagePath.unitSquareFeetIcon,
          ),
        ],
      ),

      SectionItem(
        title: "Utilities Info",
        features: [
          FeatureItem(
            title: "Water",
            subTitle: pick(details2?.waterProvider, 'City of Toronto'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Cooling",
            subTitle: pick(data?.cooling, 'Central'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Heating type",
            subTitle: pick(data?.heatingType, 'Central'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Heating fuel",
            subTitle: pick(data?.heatingFuel, 'Electric'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Electricity",
            subTitle:
                details2?.electricityNotCoveredByRent == true
                    ? 'Not Included'
                    : 'Include',
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Electricity provider",
            subTitle: pick(details2?.electricityProvider, '-'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Gas",
            subTitle:
                details2?.gasNotCoveredByRent == true
                    ? 'Not Included'
                    : 'Include',
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Gas provider",
            subTitle: pick(details2?.gasProvider, '-'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Hot water tank",
            subTitle:
                details2?.hotWaterTankNotCoveredByRent == true
                    ? 'Not Included'
                    : 'Include',
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Hot water provider",
            subTitle: pick(details2?.hotWaterTankProvider, '-'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Cable",
            subTitle:
                details2?.cableTvNotCoveredByRent == true
                    ? 'Not Available'
                    : 'Available',
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Telephone",
            subTitle: pick(data?.telephone, '(647) 725-7832'),
            iconPath: ImagePath.categoryIcon,
          ),
        ],
      ),

      SectionItem(
        title: "Parking Info",
        features: [
          FeatureItem(
            title: "Garage",
            subTitle: pick(
              data?.garage,
              details2?.parkingGarage == true ? 'Underground' : 'Underground',
            ),
            iconPath: ImagePath.unitParkingIcon,
          ),
          FeatureItem(
            title: "Parking places",
            subTitle: pick(
              removeTrailingZeros(data?.parkingGarage ?? '0'),
              '1',
            ),
            iconPath: ImagePath.unitParkingIcon,
          ),
          FeatureItem(
            title: "Total parking",
            subTitle: totalParkingText,
            iconPath: ImagePath.unitParkingIcon,
          ),
          FeatureItem(
            title: "Locker / Storage",
            subTitle: lockerStorageText,
            iconPath: ImagePath.unitParkingIcon,
          ),
        ],
      ),

      SectionItem(
        title: "Land Info",
        features: [
          FeatureItem(
            title: "Sewer",
            subTitle: pick(data?.sewer, 'Municipal'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Frontage",
            subTitle: pick(data?.frontage, '-'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Depth",
            subTitle: pick(data?.depth, '-'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Lot size",
            subTitle: pick(data?.lotSize, '-'),
            iconPath: ImagePath.categoryIcon,
          ),
          FeatureItem(
            title: "Cross Street",
            subTitle: pick(data?.crossStreet, 'Cherry St & Mill St'),
            iconPath: ImagePath.categoryIcon,
          ),
        ],
      ),
    ];

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: keyFactsSections.length,
      primary: false,
      shrinkWrap: true,
      itemBuilder: (ctx, index) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              keyFactsSections[index].title,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            ...keyFactsSections[index].features.map(
              (e) => Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        e.title,
                        style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      flex: 1,
                      child: Text(
                        e.subTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AppTextStyleSU.regular16(AppColors.primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      separatorBuilder: (_, index) => 40.verticalSpace,
    );
  }
}
