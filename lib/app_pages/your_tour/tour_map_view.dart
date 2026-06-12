import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' as intl;
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_state.dart';
import 'package:revun/app_pages/your_tour/widgets/tour_list_widget.dart';
import 'package:revun/app_pages/your_tour/your_tour_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class TourMapView extends StatefulWidget {
  const TourMapView({super.key});

  @override
  State<TourMapView> createState() => _TourMapViewState();
}

class _TourMapViewState extends State<TourMapView> {
  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();
  bool isShowFilter = false;
  ValueNotifier<bool> clearEnabled = ValueNotifier(false);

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
                      child: SizedBox(height: 48.h, width: 48.w),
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
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minWidth: 88),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: ShapeDecoration(
                                  color: const Color(0x7F3D6195),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  spacing: 8,
                                  children: [
                                    SvgPicture.string(
                                      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.5 6.75H21M7.5 12H21M7.5 17.25H21" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M3.75 7.5C4.16421 7.5 4.5 7.16421 4.5 6.75C4.5 6.33579 4.16421 6 3.75 6C3.33579 6 3 6.33579 3 6.75C3 7.16421 3.33579 7.5 3.75 7.5Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M3.75 12.75C4.16421 12.75 4.5 12.4142 4.5 12C4.5 11.5858 4.16421 11.25 3.75 11.25C3.33579 11.25 3 11.5858 3 12C3 12.4142 3.33579 12.75 3.75 12.75Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M3.75 18C4.16421 18 4.5 17.6642 4.5 17.25C4.5 16.8358 4.16421 16.5 3.75 16.5C3.33579 16.5 3 16.8358 3 17.25C3 17.6642 3.33579 18 3.75 18Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                    ),
                                    Text(
                                      AppLocalizations.of(context).tourMapList,
                                      style: TextStyle(
                                        color: Colors.white /* White */,
                                        fontSize: 16,
                                        fontFamily: 'Helvetica',
                                        fontWeight: FontWeight.w400,
                                        height: 1.20,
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
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: InkResponse(
                        onTap: () {
                          context
                              .read<YourTourCubit>()
                              .onCurrentLocationSelected();
                        },
                        child: Container(
                          height: 48.h,
                          width: 48.w,
                          decoration: BoxDecoration(
                            color: const Color(0x7F3D6195),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              ImagePath.currentLocationIcon,
                              height: 20,
                              width: 20,
                              colorFilter: ColorFilter.mode(
                                AppColors.textWhiteColor,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
                      const Color(0xFF003E82),
                      const Color(0x68004999),
                      const Color(0x009DC4FF),
                    ],
                    stops: const [0, .67, 1],
                  ),
                ),
              ),
              if (!isShowFilter)
                Positioned(
                  top: 0,
                  width: MediaQuery.of(context).size.width,
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w) +
                        EdgeInsets.only(top: 60.h),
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
                        Expanded(
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context).tourMapMyEvents,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.textWhiteColor,
                              ),
                            ),
                          ),
                        ),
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
              if (isShowFilter)
                Positioned(
                  top: 0,
                  width: MediaQuery.of(context).size.width,
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.newSurfaceColor.withValues(
                            alpha: .5,
                          ),
                        ),
                        child: Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 16.w) +
                              EdgeInsets.only(top: 60.h, bottom: 16),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                    onTap: () {
                                      if (clearEnabled.value) {
                                        setState(() => isShowFilter = false);
                                      }
                                    },
                                    child: ValueListenableBuilder(
                                      valueListenable: clearEnabled,
                                      builder: (context, value, child) {
                                        return Row(
                                          children: [
                                            Icon(
                                              Icons.close,
                                              color:
                                                  clearEnabled.value
                                                      ? AppColors.textWhiteColor
                                                      : AppColors
                                                          .activeBorderColor,
                                              size: 20,
                                            ),
                                            8.horizontalSpace,
                                            Text(
                                              AppLocalizations.of(
                                                context,
                                              ).tourMapClear,
                                              style: AppTextStyleSU.regular18(
                                                clearEnabled.value
                                                    ? AppColors.textWhiteColor
                                                    : AppColors
                                                        .activeBorderColor,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                  16.horizontalSpace,
                                  InkResponse(
                                    onTap:
                                        () => setState(
                                          () => isShowFilter = false,
                                        ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check,
                                          color: AppColors.textWhiteColor,
                                          size: 20,
                                        ),
                                        8.horizontalSpace,
                                        Text(
                                          AppLocalizations.of(context).tourMapApply,
                                          style: AppTextStyleSU.semiBold18(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  16.horizontalSpace,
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
                                      hintText: AppLocalizations.of(
                                        context,
                                      ).tourMapFrom,
                                      hintStyle: AppTextStyleSU.regular16(
                                        AppColors.dividerColor,
                                      ),
                                      suffixIcon: SizedBox(
                                        height: 24.h,
                                        width: 24.w,
                                        child: Center(
                                          child: SvgIcon(
                                            assetPath: ImagePath.calenderIcon,
                                            height: 24.h,
                                            width: 24.w,
                                            color: AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ),
                                      onTap: () async {
                                        final picked =
                                            await showCustomDatePicker(
                                              context: context,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime.now()
                                                  .subtract(
                                                    const Duration(days: 365),
                                                  ),
                                              lastDate: DateTime.now().add(
                                                const Duration(days: 365),
                                              ),
                                            );
                                        if (picked != null) {
                                          // context.read<RentalPreferencesCubit>().updateMoveInDate(
                                          //   picked,
                                          // );
                                          clearEnabled.value = true;
                                          fromDateController
                                              .text = intl.DateFormat(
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
                                      hintText: AppLocalizations.of(
                                        context,
                                      ).tourMapTill,
                                      hintStyle: AppTextStyleSU.regular16(
                                        AppColors.dividerColor,
                                      ),
                                      suffixIcon: SizedBox(
                                        height: 24.h,
                                        width: 24.w,
                                        child: Center(
                                          child: SvgIcon(
                                            assetPath: ImagePath.calenderIcon,
                                            height: 24.h,
                                            width: 24.w,
                                            color: AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ),
                                      onTap: () async {
                                        final picked =
                                            await showCustomDatePicker(
                                              context: context,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime.now()
                                                  .subtract(
                                                    const Duration(days: 365),
                                                  ),
                                              lastDate: DateTime.now().add(
                                                const Duration(days: 365),
                                              ),
                                            );
                                        if (picked != null) {
                                          // context.read<RentalPreferencesCubit>().updateMoveInDate(
                                          //   picked,
                                          // );
                                          clearEnabled.value = true;
                                          toDateController
                                              .text = intl.DateFormat(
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
                                      clearEnabled.value = true;
                                      context
                                          .read<YourTourCubit>()
                                          .updateSelectedFilter(
                                            TourAndTaskFilter.values[index],
                                          );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                      ),
                                      decoration: BoxDecoration(
                                        // borderRadius: BorderRadius.circular(8.r),
                                        border:
                                            state.selectedFilter ==
                                                    TourAndTaskFilter
                                                        .values[index]
                                                ? Border(
                                                  bottom: BorderSide(
                                                    color:
                                                        AppColors
                                                            .textWhiteColor,
                                                    width: 2.w,
                                                  ),
                                                )
                                                : null,
                                      ),
                                      child: Text(
                                        TourAndTaskFilter
                                            .values[index]
                                            .displayName,
                                        style:
                                            state.selectedFilter ==
                                                    TourAndTaskFilter
                                                        .values[index]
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
                                }),
                              ),
                              16.verticalSpace,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (state.selectedTour != null)
                Positioned(
                  bottom: 16.h,
                  left: 16.w,
                  right: 16.w,
                  child: SafeArea(
                    child: GestureDetector(
                      onTap: () {
                        final selected = state.selectedTour!;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => TourDetailsView(
                                  tourId: selected.id!,
                                  tourStatus:
                                      selected.propertyScheduleStatus.name,
                                  propertyId: selected.propertyId,
                                  imagePath: selected.property?.thumbnailImage,
                                ),
                          ),
                        );
                      },
                      child: TourListWidget(
                        tour: state.selectedTour!,
                        onGoogleMap: true,
                        onCloseTapped: () {
                          context.read<YourTourCubit>().selectTourMarker(null);
                        },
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
}
