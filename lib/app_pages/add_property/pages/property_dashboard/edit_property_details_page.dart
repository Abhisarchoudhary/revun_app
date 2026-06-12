import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/add_property/pages/add_property/pin_your_property_page.dart';
import 'package:revun/app_pages/add_property/pages/essential_info/essential_info_page.dart';
import 'package:revun/app_pages/add_property/pages/set_monthly_rent/set_monthly_rent_page.dart';
import 'package:revun/app_pages/add_property/pages/utility_info/utility_info_new_page.dart';
import 'package:revun/app_pages/add_property/pages/key_access/key_access_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class EditPropertyDetailsPage extends StatelessWidget {
  const EditPropertyDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_buildHeader(context), _buildBody(context, state)],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 354.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image with Gradient
          Image.asset(
            ImagePath.livingSpaceImage,
            fit: BoxFit.cover,
            color: const Color(0xFF99A1AF),
            colorBlendMode: BlendMode.color,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.6),
                ],
                stops: const [0.6, 0.8, 1.0],
              ),
            ),
          ),

          // AppBar Actions
          Positioned(
            top: 60.h,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 48.w,
                      height: 48.h,
                      color: Colors.transparent,
                      alignment: Alignment.center,
                      child: SvgIcon(
                        assetPath: ImagePath.whiteBackIcon,
                        color: Colors.white,
                        height: 20.sp,
                        width: 20.sp,
                      ),
                    ),
                  ),
                  // 3 Dots Button
                  Container(
                    width: 48.w,
                    height: 48.h,
                    color: Colors.transparent,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 32.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Photo & Video Count Badges
          Positioned(
            bottom: 16.h,
            left: 16.w,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF001D3D).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(40.r),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                  child: Row(
                    children: [
                      _buildMediaCountBadge(ImagePath.imageIcon, "0"),
                      12.horizontalSpace,
                      _buildMediaCountBadge(ImagePath.videoIcon, "0"),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Edit Button
          Positioned(
            bottom: 16.h,
            right: 16.w,
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.addPhotosPage,
                  arguments: {'isEditMode': true},
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 9.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF001D3D).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(40.r),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit, color: Colors.white, size: 16.sp),
                        8.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).addPropertyEdit,
                          style: AppTextStyleSU.regular16(Colors.white),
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
  }

  Widget _buildMediaCountBadge(String iconPath, String count) {
    return Row(
      children: [
        SvgIcon(
          assetPath: iconPath,
          color: Colors.white,
          height: 20.sp,
          width: 20.sp,
        ),
        6.horizontalSpace,
        Text(count, style: AppTextStyleSU.regular14(Colors.white)),
      ],
    );
  }

  // --- Filled checks ---
  bool _isAddressFilled(AddPropertyState state) {
    return state.addPropertyData?.streetAddress != null &&
        state.addPropertyData!.streetAddress!.isNotEmpty;
  }

  bool _isEssentialInfoFilled(AddPropertyState state) {
    return state.essentialInfoData?.selectedNumberOfBedrooms != null;
  }

  bool _isPricingFilled(AddPropertyState state) {
    return state.pricingInfoState?.price != null &&
        state.pricingInfoState!.price!.isNotEmpty;
  }

  bool _isUtilitiesFilled(AddPropertyState state) {
    return state.utilitiesInfoList != null &&
        state.utilitiesInfoList!.isNotEmpty;
  }

  bool _isKeyLocationFilled(AddPropertyState state) {
    return state.keyAccessState?.keysProvided != null &&
        state.keyAccessState!.keysProvided!.isNotEmpty;
  }

  bool _isUnitFeaturesFilled(AddPropertyState state) {
    return state.detailedInfo != null &&
        (state.detailedInfo!.flooringType != null ||
            state.detailedInfo!.fireplaceType != null ||
            state.detailedInfo!.balconyType != null ||
            state.detailedInfo!.hasWindow != null);
  }

  bool _isBuildingFeaturesFilled(AddPropertyState state) {
    bool hasLaundry =
        state.laundryInfoState != null &&
        (state.laundryInfoState!.hasCentralHVAC != null ||
            state.laundryInfoState!.hasHeatingAndAC != null ||
            state.laundryInfoState!.hasHeatedFloors != null ||
            state.laundryInfoState!.hasWasherAndDryer != null ||
            (state.laundryInfoState!.appliances != null &&
                state.laundryInfoState!.totalSelectedItems > 0));

    bool hasParking =
        state.parkingInfoState?.totalSelectedItems != null &&
        state.parkingInfoState!.totalSelectedItems > 0;

    bool hasOutdoor =
        state.outdoorAmenitiesState?.totalSelectedItems != null &&
        state.outdoorAmenitiesState!.totalSelectedItems > 0;

    bool hasRecreational =
        state.recreationalAmenitiesState?.totalSelectedItems != null &&
        state.recreationalAmenitiesState!.totalSelectedItems > 0;

    return hasLaundry || hasParking || hasOutdoor || hasRecreational;
  }

  Widget _buildBody(BuildContext context, AddPropertyState state) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          24.verticalSpace,
          Text(
            AppLocalizations.of(context).editPropertyDetailsIntro,
            style: AppTextStyleSU.regular16(
              const Color(0xFF6A7282),
            ).copyWith(height: 1.4),
          ),
          24.verticalSpace,

          // Unit address
          _buildMenuRow(
            context: context,
            iconPath: ImagePath.unitAddressIcon,
            title: AppLocalizations.of(context).editPropertyDetailsUnitAddress,
            isFilled: _isAddressFilled(state),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => const PinYourPropertyPage(isEditMode: true),
                ),
              );
            },
          ),

          // Essential info
          _buildMenuRow(
            context: context,
            iconPath: ImagePath.essentialInfoIcon,
            title: AppLocalizations.of(context).editPropertyDetailsEssentialInfo,
            isFilled: _isEssentialInfoFilled(state),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => const EssentialInfoPage(isEditMode: true),
                ),
              );
            },
          ),

          // Unit pricing
          _buildMenuRow(
            context: context,
            iconPath: ImagePath.unitPricingIcon,
            title: AppLocalizations.of(context).editPropertyDetailsUnitPricing,
            isFilled: _isPricingFilled(state),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => const SetMonthlyRentPage(isEditMode: true),
                ),
              );
            },
          ),

          // Included utilities
          _buildMenuRow(
            context: context,
            iconPath: ImagePath.includedUtilityIcon,
            title:
                AppLocalizations.of(context).editPropertyDetailsIncludedUtilities,
            isFilled: _isUtilitiesFilled(state),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => const UtilityInfoNewPage(isEditMode: true),
                ),
              );
            },
          ),

          // Unit features
          _buildMenuRow(
            context: context,
            iconPath: ImagePath.unitFeatureIcon,
            title: AppLocalizations.of(context).editPropertyDetailsUnitFeatures,
            isFilled: _isUnitFeaturesFilled(state),
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.detailedInfoPage,
                arguments: {'isEditMode': true},
              );
            },
          ),

          // Building feature
          _buildMenuRow(
            context: context,
            iconPath: ImagePath.buildingFeatureIcon,
            title: AppLocalizations.of(context).editPropertyDetailsBuildingFeature,
            isFilled: _isBuildingFeaturesFilled(state),
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.laundryPage,
                arguments: {'isEditMode': true},
              );
            },
          ),

          // Key location
          _buildMenuRow(
            context: context,
            iconPath: ImagePath.keyLocationIcon,
            title: AppLocalizations.of(context).editPropertyDetailsKeyLocation,
            isFilled: _isKeyLocationFilled(state),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const KeyAccessPage(isEditMode: true),
                ),
              );
            },
          ),

          16.verticalSpace,
          Text(
            AppLocalizations.of(context).editPropertyDetailsUpdateAnytime,
            style: AppTextStyleSU.regular16(const Color(0xFF9AA2B0)),
          ),
          30.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildMenuRow({
    required BuildContext context,
    required String iconPath,
    required String title,
    bool isFilled = false,
    VoidCallback? onTap,
    double iconSize = 26,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            SvgIcon(
              assetPath: iconPath,
              height: iconSize.sp,
              width: iconSize.sp,
              color: const Color(0xFF001D3D),
            ),
            16.horizontalSpace,
            Expanded(
              child: Text(
                title,
                style: AppTextStyleSU.regular18(const Color(0xFF001D3D)),
              ),
            ),
            isFilled
                ? _buildEditTrailing(context)
                : Icon(
                  Icons.chevron_right,
                  color: const Color(0xFF6A7282),
                  size: 24.sp,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditTrailing(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgIcon(
          assetPath: ImagePath.pencilIcon,
          height: 18.sp,
          width: 18.sp,
          color: const Color(0xFF005CE6),
        ),
        6.horizontalSpace,
        Text(
          AppLocalizations.of(context).addPropertyEdit,
          style: AppTextStyleSU.regular16(const Color(0xFF005CE6)),
        ),
      ],
    );
  }
}
