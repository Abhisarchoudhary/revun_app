import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/app_pages/your_tour/widgets/tour_status_label.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/cancel_showing_dialog.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class TaskView extends StatefulWidget {
  final TaskData taskDetails;
  const TaskView({super.key, required this.taskDetails});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        titleWidget: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon(
              assetPath: ImagePath.consultationFinancingIcon,
              height: 16.h,
              width: 16.w,
              color: AppColors.primaryColor,
            ),
            SizedBox(width: 8.w),
            Text(
                widget.taskDetails.consultation??'',
              // "Consultation - Financing",
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            fit: StackFit.loose,
            alignment: AlignmentDirectional.bottomStart,
            children: [
              Image(
                image:
                    widget.taskDetails.property == null
                        ? const AssetImage(ImagePath.tourTempImage1)
                        : NetworkImage(widget.taskDetails.property!)
                            as ImageProvider,
                height: 299.h,
                width: double.infinity,
                fit: BoxFit.fill,
              ),
              Positioned(
                bottom: 0,
                child: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      height: 70.h,
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withAlpha(76),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(
                                ImagePath.calenderIcon,
                                colorFilter: const ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                                height: 14.h,
                                width: 13.w,
                              ),
                              4.horizontalSpace,
                              Text(
                                DateFormat(
                                  'EEE, MMM d',
                                ).format(widget.taskDetails.date!),
                                style:
                                    false
                                        ? AppTextStyleSU.semiBold14(
                                          AppColors.textWhiteColor,
                                        ).copyWith(
                                          decoration:
                                              TextDecoration.lineThrough,
                                          decorationColor: Colors.white,
                                        )
                                        : AppTextStyleSU.semiBold16(
                                          AppColors.textWhiteColor,
                                        ),
                              ),
                              8.horizontalSpace,
                              Container(
                                height: 14.h,
                                width: 1.5,
                                color: Colors.grey,
                              ),
                              8.horizontalSpace,
                              SvgPicture.asset(
                                ImagePath.clockIcon,
                                colorFilter: const ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                                height: 14.h,
                                width: 14.w,
                              ),
                              4.horizontalSpace,
                              Text(
                                DateFormat(
                                  'hh:mm a',
                                ).format(widget.taskDetails.date!),
                                style:
                                    false
                                        ? AppTextStyleSU.semiBold14(
                                          AppColors.textWhiteColor,
                                        ).copyWith(
                                          decoration:
                                              TextDecoration.lineThrough,
                                          decorationColor: Colors.white,
                                        )
                                        : AppTextStyleSU.semiBold16(
                                          AppColors.textWhiteColor,
                                        ),
                              ),
                            ],
                          ),
                          6.verticalSpace,
                          Row(
                            children: [
                              SvgPicture.asset(
                                ImagePath.mapPinIcon,
                                colorFilter: const ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                                height: 14.h,
                                width: 11.w,
                              ),
                              4.horizontalSpace,
                              Expanded(
                                child: Text(
                                  widget.taskDetails.location ?? '',
                                  style: AppTextStyleSU.regular14(
                                    AppColors.textWhiteColor,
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
                top: 16,
                left: 16,
                child: TourStatusLabel(
                  status:
                       PropertyScheduleStatus.pending,
                ),
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).taskLocationDetails,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  Container(
                    height: 132.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: AppColors.lightText,
                        width: 1.5.w,
                      ),
                    ),
                    padding: EdgeInsets.all(10.w),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: Image.asset(
                            rypmOfficeLocations[0].imagePath,
                            height: 112.h,
                            width: 179.w,
                            fit: BoxFit.cover,
                          ),
                        ),
                        10.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rypmOfficeLocations[0].name,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                              8.verticalSpace,
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 3.h),
                                    child: SvgIcon(
                                      assetPath: ImagePath.mapPinIcon,
                                      height: 12.h,
                                      width: 12.w,
                                    ),
                                  ),
                                  4.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      rypmOfficeLocations[0].address,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.primaryText,
                                        textHeight: 16 / 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Spacer(),
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      openGoogleMapsDirections(
                                        "43.6480,43.6480",
                                      );
                                    },
                                    child: SvgIcon(
                                      assetPath: ImagePath.googleMapIcon,
                                      height: 32,
                                      width: 32,
                                    ),
                                  ),
                                  10.horizontalSpace,
                                  InkWell(
                                    onTap: () {
                                      openUber(
                                        destLat: "43.6480",
                                        destLng: "43.6480",
                                      );
                                    },
                                    child: SvgIcon(
                                      assetPath: ImagePath.uberIcon,
                                      height: 32,
                                      width: 32,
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
                  Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            NavigationService.navigateTo(
                              AppRoutes.runningLateView,
                              arguments: widget.taskDetails,
                            );
                          },
                          child: Container(
                            height: 50.h,
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            decoration: BoxDecoration(
                              color: AppColors.primaryText,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: AppColors.primaryText,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: FittedBox(
                                child: Text(
                                  AppLocalizations.of(context).taskRunningLate,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      16.horizontalSpace,
                      InkWell(
                        onTap: () {
                          showDialog(
                            context: NavigationService.context,
                            builder:
                                (context) => CancelShowingDialog(
                                  rescheduleTap:
                                      () => NavigationService.navigateTo(
                                        AppRoutes.scheduleTourView,
                                        arguments: ScheduleTourArguments(
                                          useThreeStep: true,
                                          //TODO: pass actual property id
                                          propertyId: staticPropertyID!,
                                        ),
                                      ),
                                  cancelAnywayTap: () {
                                    //TODO: we need to manage this after managing backend
                                    // NavigationService.goBack;
                                    // showDialog(
                                    //   context: context,
                                    //   builder:
                                    //       (context) => CancelConfirmDialog(
                                    //         tour: Tour(
                                    //           scheduledTime: DateTime(
                                    //             2025,
                                    //             5,
                                    //             12,
                                    //             9,
                                    //             0,
                                    //           ),
                                    //           address:
                                    //               "123 Yonge St, Toronto, ON",
                                    //           status:
                                    //               PropertyScheduleStatus
                                    //                   .cancelled,
                                    //           propertyId: 2,
                                    //           propertyName:
                                    //               "Annual Physical Checkup",
                                    //           propertyImage:
                                    //               ImagePath.tourTempImage1,
                                    //           coordinates: Coordinates(
                                    //             latitude: 43.6510,
                                    //             longitude: -79.3750,
                                    //           ),
                                    //         ),
                                    //         firstButtonTap: () {
                                    //           NavigationService.goBack;
                                    //           NavigationService.navigateTo(
                                    //             AppRoutes.scheduleTourView,
                                    //             arguments: ScheduleTourArguments(
                                    //               useThreeStep: true,
                                    //               //TODO: pass actual property id
                                    //               propertyId:
                                    //                   staticPropertyID!,
                                    //             ),
                                    //           );
                                    //         },
                                    //         secondButtonTap:
                                    //             () => NavigationService.navigateToAndRemoveAll(
                                    //               AppRoutes
                                    //                   .bottomNavigationBarView,
                                    //             ),
                                    //       ),
                                    // );
                                  },
                                ),
                          );
                        },
                        child: Container(
                          height: 50.h,
                          width: 144.w,
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          decoration: BoxDecoration(
                            color: AppColors.textWhiteColor,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: AppColors.primaryText,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context).cancel,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class YouAreVerifiedDialog extends StatelessWidget {
  const YouAreVerifiedDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withAlpha(25),
          ),
          child: Center(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      16.verticalSpace,
                      Text(
                        AppLocalizations.of(context).taskAllSetTitle,
                        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      ),
                      Material(
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: SvgIcon(
                            assetPath: ImagePath.closeGreyIcon,
                            height: 16.h,
                            width: 16.w,
                          ),
                        ),
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: AppLocalizations.of(context).taskEventLockedIn,
                        style: AppTextStyleSU.regular14(
                          AppColors.primaryText,
                          textHeight: 20 / 14,
                        ),
                        children: [
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).taskFinancingConsultationConfirmed,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.primaryText,
                              textHeight: 20 / 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  16.verticalSpace,

                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Stack(
                      fit: StackFit.loose,
                      alignment: AlignmentDirectional.bottomStart,
                      children: [
                        Image.asset(
                          ConsultationType.financing.imagePath,
                          height: 239.h,
                          width: double.infinity,
                          fit: BoxFit.fill,
                        ),
                        Positioned(
                          bottom: 0,
                          child: ClipRRect(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                              child: Container(
                                height: 56.h,
                                width: MediaQuery.of(context).size.width,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 10.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor.withAlpha(76),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          ImagePath.calenderIcon,
                                          colorFilter: const ColorFilter.mode(
                                            Colors.white,
                                            BlendMode.srcIn,
                                          ),
                                          height: 14.h,
                                          width: 13.w,
                                        ),
                                        4.horizontalSpace,
                                        Text(
                                          DateFormat(
                                            'EEE, MMM d',
                                          ).format(DateTime.now()),
                                          style:
                                              false
                                                  ? AppTextStyleSU.semiBold14(
                                                    AppColors.textWhiteColor,
                                                  ).copyWith(
                                                    decoration:
                                                        TextDecoration
                                                            .lineThrough,
                                                    decorationColor:
                                                        Colors.white,
                                                  )
                                                  : AppTextStyleSU.semiBold14(
                                                    AppColors.textWhiteColor,
                                                  ),
                                        ),
                                        8.horizontalSpace,
                                        Container(
                                          height: 14.h,
                                          width: 1.5,
                                          color: Colors.grey,
                                        ),
                                        // const VerticalDivider(color: Colors.red, width: 1.5),
                                        8.horizontalSpace,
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
                                          ).format(DateTime.now()),
                                          style:
                                              false
                                                  ? AppTextStyleSU.semiBold14(
                                                    AppColors.textWhiteColor,
                                                  ).copyWith(
                                                    decoration:
                                                        TextDecoration
                                                            .lineThrough,
                                                    decorationColor:
                                                        Colors.white,
                                                  )
                                                  : AppTextStyleSU.semiBold14(
                                                    AppColors.textWhiteColor,
                                                  ),
                                        ),
                                      ],
                                    ),
                                    6.verticalSpace,
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          ImagePath.mapPinIcon,
                                          colorFilter: const ColorFilter.mode(
                                            Colors.white,
                                            BlendMode.srcIn,
                                          ),
                                          height: 14.h,
                                          width: 11.w,
                                        ),
                                        4.horizontalSpace,
                                        Expanded(
                                          child: Text(
                                            rypmOfficeLocations[0].address,
                                            style: AppTextStyleSU.regular14(
                                              AppColors.textWhiteColor,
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
                          top: 16,
                          left: 16,
                          child: TourStatusLabel(
                            status: PropertyScheduleStatus.confirmed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  16.verticalSpace,
                  Material(
                    child: AppCommonButtonContainer(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      height: 50.h,
                      text: AppLocalizations.of(context).done,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
