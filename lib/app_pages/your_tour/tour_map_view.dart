import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:intl/intl.dart' as intl;
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/app_pages/properties/widgets/location_permission_widget.dart';
import 'package:rypm_app/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:rypm_app/app_pages/your_tour/cubit/your_tour_state.dart';
import 'package:rypm_app/app_pages/your_tour/your_tour_view.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class TourMapView extends StatefulWidget {
  const TourMapView({super.key});

  @override
  State<TourMapView> createState() => _TourMapViewState();
}

class _TourMapViewState extends State<TourMapView> {
  GoogleMapController? googleMapController;
  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();
  bool isShowFilter = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<YourTourCubit, YourTourState>(
        builder: (context, state) {
          return Stack(
            // alignment: AlignmentGeometry.bottomCenter,
            children: [
              CalendarMapWidget(),
              Positioned(
                bottom: 54.h,
                width: MediaQuery.of(context).size.width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: SizedBox(
                        height: 48.h,
                        width: 48.w,
                      ),
                    ),
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(16.r),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: InkResponse(
                            onTap: () {
                              NavigationService.goBack;
                            },
                            child: Container(
                              height: 48.h,
                              width: 96.w,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16.w, vertical: 12.h),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withOpacity(.3),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(16.r),
                                  topRight: Radius.circular(16.r),
                                ),
                              ),
                              child: Row(
                                children: [
                                  SvgIcon(assetPath: ImagePath.listviewIcon,
                                    color: Colors.white,),
                                  8.horizontalSpace,
                                  Text(
                                    "List",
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
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: InkResponse(
                        onTap: () {
                          onCurrentLocationSelected();
                        },
                        child: Container(
                          height: 48.h,
                          width: 48.w,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              ImagePath.currentLocationIcon,
                              height: 20,
                              width: 20,
                              colorFilter: ColorFilter.mode(
                                AppColors.errorColor,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),),
              Container(
                height: 145.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  // background: linear-gradient(0deg, #001D3D -13.46%, rgba(0, 29, 61, 0.41) 67.22%, rgba(241, 252, 255, 0.00) 100%);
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
              if(!isShowFilter)
              Positioned(
                top: 0,
                width: MediaQuery.of(context).size.width,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w) + EdgeInsets.only(top: 60.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          child: SvgIcon(
                            assetPath: ImagePath.backThemeIcon,
                            height: 48.h,
                            width: 48.w,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SvgIcon(
                        assetPath: ImagePath.mapAdd,
                        height: 48.h,
                        width: 48.w,
                        color: Colors.transparent,
                      ),
                      Expanded(child: Center(child: Text("My events",style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),))),
                      GestureDetector(
                        onTap: () {
                          NavigationService.navigateTo(
                            AppRoutes.consultationView,
                          );
                        },
                        child: SvgIcon(
                        assetPath: ImagePath.mapAdd,
                        height: 48.h,
                        width: 48.w,
                        color: Colors.white,
                        ),
                        ),
                      GestureDetector(
                        onTap: () => setState(() => isShowFilter = true),
          child: SvgIcon(
          assetPath: ImagePath.mapFilter,
          height: 48.h,
          width: 48.w,
          color: Colors.white,
          ),
          ),
                    ],
                  ),
                ),
              ),
              if(isShowFilter)
              Positioned(
                top: 0,
                width: MediaQuery.of(context).size.width,
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(.5),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w) + EdgeInsets.only(top: 60.h),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: () => Navigator.pop(context),
                                  child: SvgIcon(
                                    assetPath: ImagePath.backThemeIcon,
                                    height: 48.h,
                                    width: 48.w,
                                    color: Colors.white,
                                  ),
                                ),
                                SvgIcon(
                                  assetPath: ImagePath.mapAdd,
                                  height: 48.h,
                                  width: 48.w,
                                  color: Colors.transparent,
                                ),
                                Expanded(child: SizedBox()),
                                InkResponse(
                                    onTap: () => setState(() => isShowFilter = false),
                                    child: Row(
                                      children: [
                                        Icon(Icons.close,color: AppColors.textWhiteColor,size: 20,),
                                        8.horizontalSpace,
                                        Text("Clear",style: AppTextStyleSU.regular18(AppColors.textWhiteColor),),
                                      ],
                                    ),
                                  ),
                                16.horizontalSpace,
                                InkResponse(
                                    onTap: () => setState(() => isShowFilter = false),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.check,color: AppColors.textWhiteColor,size: 20,),
                                        8.horizontalSpace,
                                        Text("Apply",style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),),
                                      ],
                                    ),
                                  ),
                                16.horizontalSpace
                              ],
                            ),
                            16.verticalSpace,
                            Row(
                              children: [
                                Expanded(
                                  child: MyAccountTextField(
                                    labelTextSize: 16,
                                    labelWidget: SizedBox.shrink(),
                                    labelSpace: 0.verticalSpace,
                                    readOnly: true,
                                    hintText: "From",
                                    suffixIcon: SizedBox(
                                      height: 24.h,
                                      width: 24.w,
                                      child: Center(
                                        child: SvgIcon(assetPath: ImagePath.calenderIcon,
                                          height: 24.h,
                                          width: 24.w,
                                          color: AppColors.textWhiteColor,
                                        ),
                                      ),
                                    ),
                                    onTap: () async {
                                      final picked = await showCustomDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                        lastDate: DateTime.now().add(const Duration(days: 365)),
                                      );
                                      if (picked != null) {
                                        // context.read<RentalPreferencesCubit>().updateMoveInDate(
                                        //   picked,
                                        // );
                                        fromDateController.text = intl.DateFormat(
                                          'dd/MM/yyyy',
                                        ).format(picked);
                                        // setState(() {});
                                      }
                                    },
                                    controller: fromDateController,
                                  ),
                                ),
                                15.horizontalSpace,
                                Expanded(
                                  child: MyAccountTextField(
                                    labelTextSize: 16,
                                    labelWidget: SizedBox.shrink(),
                                    labelSpace: 0.verticalSpace,
                                    readOnly: true,
                                    hintText: "To",
                                    suffixIcon: SizedBox(
                                      height: 24.h,
                                      width: 24.w,
                                      child: Center(
                                        child: SvgIcon(assetPath: ImagePath.calenderIcon,
                                          height: 24.h,
                                          width: 24.w,
                                          color: AppColors.textWhiteColor,
                                        ),
                                      ),
                                    ),
                                    onTap: () async {
                                      final picked = await showCustomDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                        lastDate: DateTime.now().add(const Duration(days: 365)),
                                      );
                                      if (picked != null) {
                                        // context.read<RentalPreferencesCubit>().updateMoveInDate(
                                        //   picked,
                                        // );
                                        toDateController.text = intl.DateFormat(
                                          'dd/MM/yyyy',
                                        ).format(picked);
                                        // setState(() {});
                                      }
                                    },
                                    controller: toDateController,
                                  ),
                                ),
                              ],
                            ),
                            16.verticalSpace,
                            Row(
                              children: List.generate(4, (index) {
                                return GestureDetector(
                                  onTap: () {
                                    context.read<YourTourCubit>().updateSelectedFilter(
                                      TourAndTaskFilter.values[index],
                                    );
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                                    decoration: BoxDecoration(
                                      // borderRadius: BorderRadius.circular(8.r),
                                      border: state.selectedFilter == TourAndTaskFilter.values[index]
                                          ? Border(
                                        bottom: BorderSide(
                                          color: AppColors.textWhiteColor,
                                          width: 2.w,
                                        ),
                                      )
                                          : null,
                                    ),
                                    child: Text(
                                      TourAndTaskFilter.values[index].displayName,
                                      style: state.selectedFilter == TourAndTaskFilter.values[index]
                                          ? AppTextStyleSU.semiBold16(
                                        AppColors.textWhiteColor,
                                        textHeight: 1.5,
                                      )
                                          : AppTextStyleSU.regular16(
                                        AppColors.textWhiteColor,
                                        textHeight: 1.5,
                                      ),
                                    ),
                                  ),
                                );
                              },),
                            ),
                            16.verticalSpace,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> onCurrentLocationSelected() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      // return null;
    }

    // Check location permission
    permission = await Geolocator.checkPermission();
    print("permission ==> ${permission}");
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ShowAppMessage.showToast(
          "Location permission is denied",
          type: ToastType.error,
        );
        // loadInitialLocation();
        return; // Permission denied
      }
    } else if (permission == LocationPermission.deniedForever) {
      showDialog(
        context: NavigationService.context,
        builder: (context) => LocationPermissionWidget(),
      ).then((value) async {
        LocationPermission newPermission = await Geolocator.checkPermission();
        if (newPermission == LocationPermission.whileInUse ||
            newPermission == LocationPermission.always) {
          onCurrentLocationSelected();
        }
      });
      // loadInitialLocation();
      return; // Permission permanently denied
    }
    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    googleMapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        16,
      ),
    );
  }
}
