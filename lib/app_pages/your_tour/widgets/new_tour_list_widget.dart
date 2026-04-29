import 'dart:ui';

import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:rypm_app/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/donnot_miss_tour_widget.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/tour_status_label.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/verify_identity_dialog_widget.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_common_outline_button.dart';
import 'package:rypm_app/common_widget/cancel_showing_dialog.dart';
import 'package:rypm_app/config/static_function.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class NewTourListWidget extends StatelessWidget {
  final Tour tour;
  final Duration timeDifference;

  NewTourListWidget({super.key, required this.tour})
    : timeDifference = tour.date?.difference(DateTime.now()) ?? Duration.zero;

  @override
  Widget build(BuildContext context) {
    final date = tour.date;
    final address = tour.property?.address ?? '';
    return Stack(
      alignment: AlignmentDirectional.bottomStart,
      children: [
        Image(
          image:
              tour.property?.thumbnailImage == null
                  ? const AssetImage(ImagePath.tourTempImage1)
                  : NetworkImage(tour.property!.thumbnailImage!)
                      as ImageProvider,
          height: 393.h,
          width: double.infinity,
          fit: BoxFit.fill,
        ),
        Positioned(
          bottom: 0,
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                width: MediaQuery.of(context).size.width,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                decoration: BoxDecoration(color: AppColors.iconOverlayColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.only(bottom: 2.5.h),
                              child: SvgPicture.asset(
                                ImagePath.calenderIcon,
                                colorFilter: const ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                                height: 18.h,
                                width: 16.w,
                              ),
                            ),
                            4.horizontalSpace,
                            Text(
                              DateFormat(
                                'EEE, MMM d',
                              ).format(date ?? DateTime.now()),
                              style:
                                  tour.propertyScheduleStatus ==
                                          PropertyScheduleStatus.cancelled
                                      ? AppTextStyleSU.semiBold18(
                                        AppColors.textWhiteColor,
                                      ).copyWith(
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor: Colors.white,
                                      )
                                      : AppTextStyleSU.semiBold18(
                                        AppColors.textWhiteColor,
                                      ),
                            ),
                            16.horizontalSpace,
                            Container(
                              height: 14.h,
                              width: 2.w,
                              color: AppColors.lightText,
                            ),
                            16.horizontalSpace,
                            SvgPicture.asset(
                              ImagePath.clockIcon,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                              height: 14.h,
                              width: 14.w,
                            ),
                            8.horizontalSpace,
                            Text(
                              DateFormat(
                                'hh:mm a',
                              ).format(date ?? DateTime.now()),
                              style:
                                  tour.propertyScheduleStatus ==
                                          PropertyScheduleStatus.cancelled
                                      ? AppTextStyleSU.semiBold16(
                                        AppColors.textWhiteColor,
                                      ).copyWith(
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor: Colors.white,
                                      )
                                      : AppTextStyleSU.semiBold16(
                                        AppColors.textWhiteColor,
                                      ),
                            ),
                          ],
                        ),
                        12.verticalSpace,
                        Row(
                          children: [
                            SizedBox(
                              height: 18.h,
                              width: 18.w,
                              child: SvgPicture.asset(
                                ImagePath.mapOutlinePinIcon,
                                colorFilter: const ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            4.horizontalSpace,
                            Expanded(
                              child: Text(
                                address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyleSU.regular18(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    12.verticalSpace,
                    Container(
                      height: 1.5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white10,
                            Colors.white,
                            Colors.white10,
                          ],
                        ),
                      ),
                    ),
                    12.verticalSpace,
                    _getTourActionButtons(tour.propertyScheduleStatus, context),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 16.h,
          left: 16.w,
          child: TourStatusLabel(
            status: tour.propertyScheduleStatus,
            expiresIn:
                (tour.propertyScheduleStatus ==
                            PropertyScheduleStatus.pending &&
                        timeDifference.inHours <= 24 &&
                        timeDifference.inHours >= 4)
                    ? "Expires in ${timeDifference.inHours}h ${timeDifference.inMinutes.remainder(60)}m"
                    : null,
          ),
        ),
        if (tour.propertyScheduleStatus == PropertyScheduleStatus.confirmed)
          Positioned(
            top: 16.h,
            right: 16.w,
            child: SizedBox(height: 24.h, width: 60.w).blurred(
              blurColor: AppColors.primaryColor,
              colorOpacity: 0.3,
              borderRadius: BorderRadius.circular(16.r),
              overlay: Text(
                "Tour",
                style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
              ),
            ),
          ),
      ],
    );
  }

  Widget _getTourActionButtons(
    PropertyScheduleStatus status,
    BuildContext context,
  ) {
    switch (status) {
      case PropertyScheduleStatus.completed:
        return Row(
          children: [
            AppCommonButton(
              height: 42.h,
              fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
              borderRadius: BorderRadius.circular(16.r),
              borderColor: Colors.transparent,
              backgroundColor: Colors.transparent,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              text: "Book Again",
              onPressed: () {
                NavigationService.navigateTo(
                  AppRoutes.scheduleTourView,
                  arguments: ScheduleTourArguments(
                    useThreeStep: true,
                    propertyId: tour.propertyId ?? staticPropertyID!,
                    tourId: tour.id,
                  ),
                );
              },
            ),
            const Spacer(),
            AppCommonButton(
              height: 42.h,
              backgroundColor: Colors.transparent,
              borderColor: Colors.white,
              borderWidth: 1.5,
              width: 229,
              fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
              borderRadius: BorderRadius.circular(16.r),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              text: "Reserve",
              onPressed: () => _reserve(context),
            ),
          ],
        );
      case PropertyScheduleStatus.confirmed:
        return Row(
          children: [
            buildCancelButton(),
            const Spacer(),
            AppCommonButton(
              height: 42.h,
              backgroundColor: Colors.transparent,
              borderColor: Colors.white,
              borderWidth: 1.5,
              width: 229,
              fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
              borderRadius: BorderRadius.circular(16.r),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              text: "Running Late?",
              onPressed: () {
                NavigationService.navigateTo(
                  AppRoutes.runningLateView,
                  arguments: tour,
                );
              },
            ),
            const Spacer(),
            GestureDetector(
              onTap:
                  () => openGoogleMapsDirections(
                    "${tour.property!.latitude},${tour.property!.longitude}",
                  ),
              child: Image.asset(
                ImagePath.googleMapImage,
                height: 40.h,
                width: 40.h,
              ),
            ),
            12.horizontalSpace,
            GestureDetector(
              onTap:
                  () => openUber(
                    destLat: tour.property?.latitude.toString() ?? '',
                    destLng: tour.property?.longitude.toString() ?? '',
                  ),
              child: SvgPicture.asset(
                ImagePath.uberIcon,
                height: 40.h,
                width: 40.h,
              ),
            ),
          ],
        );
      case PropertyScheduleStatus.pending:
        return Row(
          children: [
            buildCancelButton(),
            const Spacer(),
            if (timeDifference.inHours <= 24 && timeDifference.inHours >= 4)
              AppCommonButton(
                height: 42.h,
                backgroundColor: Colors.transparent,
                borderColor: Colors.white,
                borderWidth: 1.5,
                width: 229,
                fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
                padding: EdgeInsets.symmetric(horizontal: 34.w),
                borderRadius: BorderRadius.circular(16.r),
                text: "Confirm",
                onPressed: () async {
                  if (!isUserFaceVerified) {
                    context.read<YourTourCubit>().updateTourDetail(tour);
                    await showDialog(
                      context: NavigationService.context,
                      builder: (context) => VerifyIndentityDialogWidget(),
                    );
                    return;
                  }
                  if (timeDifference.inHours >= 24 ||
                      timeDifference.inHours <= 4) {
                    showDialog(
                      context: NavigationService.context,
                      builder:
                          (context) => DonnotMissTourWidget(date: tour.date),
                    );
                    return;
                  }
                  context.read<YourTourCubit>().confirmTour(tour, context);
                },
              )
            else
              AppCommonButton(
                height: 42.h,
                backgroundColor: Colors.transparent,
                borderColor: Colors.white,
                borderWidth: 1.5,
                width: 229,
                fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                borderRadius: BorderRadius.circular(16.r),
                text: "Reschedule",
                onPressed: () {
                  NavigationService.navigateTo(
                    AppRoutes.scheduleTourView,
                    arguments: ScheduleTourArguments(
                      useThreeStep: true,
                      propertyId: tour.propertyId ?? staticPropertyID!,
                      tourId: tour.id,
                    ),
                  );
                },
              ),
          ],
        );
      case PropertyScheduleStatus.cancelled:
        return Row(
          children: [
            AppCommonButton(
              height: 42.h,
              fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
              borderRadius: BorderRadius.circular(16.r),
              backgroundColor: Colors.transparent,
              borderColor: Colors.transparent,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              text: "Reserve",
              onPressed: () => _reserve(context),
            ),
            const Spacer(),
            AppCommonButton(
              height: 42.h,
              backgroundColor: Colors.transparent,
              borderColor: Colors.white,
              borderWidth: 1.5,
              width: 229,
              fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              borderRadius: BorderRadius.circular(16.r),
              text: "Book Again",
              onPressed: () {
                NavigationService.navigateTo(
                  AppRoutes.scheduleTourView,
                  arguments: ScheduleTourArguments(
                    useThreeStep: true,
                    propertyId: tour.propertyId ?? staticPropertyID!,
                    tourId: tour.id,
                  ),
                );
              },
            ),
          ],
        );
    }
  }

  _reserve(context) async {
    final timeDifference = tour.date?.difference(DateTime.now());
    if (!isUserFaceVerified) {
      await showDialog(
        context: NavigationService.context,
        builder: (context) => VerifyIndentityDialogWidget(),
      );
      return;
    }
    if (timeDifference!.inHours >= 24 || timeDifference.inHours <= 4) {
      showDialog(
        context: NavigationService.context,
        builder: (context) => DonnotMissTourWidget(date: tour.date),
      );
      return;
    }
    final tourC = Tour(
      id: tour.id,
      propertyId: tour.propertyId ?? staticPropertyID!,
      date: tour.date,
      property: Property(
        thumbnailImage: tour.property?.thumbnailImage,
        id: tour.property?.id,
        latitude: tour.property?.latitude,
        longitude: tour.property?.longitude,
        address: tour.property?.address,
      ),
      // propertyScheduleStatus: PropertyScheduleStatus.confirmed,
    );
    context.read<YourTourCubit>().confirmTour(tourC, context);
  }

  AppCommonOutlineButton buildCancelButton() {
    return AppCommonOutlineButton(
      height: 42.h,
      fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
      borderRadius: BorderRadius.circular(16.r),
      borderColor: Colors.transparent,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      text: "Cancel",
      onPressed: () {
        showDialog(
          context: NavigationService.context,
          builder:
              (context) => CancelShowingDialog(
                rescheduleTap: () {
                  NavigationService.navigateTo(
                    AppRoutes.scheduleTourView,
                    arguments: ScheduleTourArguments(
                      useThreeStep: true,
                      tourId: tour.id,
                      propertyId: tour.propertyId ?? staticPropertyID!,
                    ),
                  );
                },
                cancelAnywayTap: () {
                  context.read<YourTourCubit>().cancelAnywayTap(
                    tour.id!,
                    tour.propertyId ?? staticPropertyID!,
                    context,
                  );
                },
              ),
        );
      },
    );
  }
}
