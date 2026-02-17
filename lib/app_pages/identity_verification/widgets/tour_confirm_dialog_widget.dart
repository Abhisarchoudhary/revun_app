import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/tour_status_label.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class TourConfirmDialogWidget extends StatelessWidget {
  const TourConfirmDialogWidget({super.key, this.tour});
  final Tour? tour;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    24.horizontalSpace,
                    Text(
                      "You're All Set!",
                      style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                    ),
                    Material(
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgIcon(
                            assetPath: ImagePath.closeIcon,
                            color: AppColors.primaryColor,
                            height: 14.h,
                            width: 14.w,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                24.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    "We’ve Confirmed your tour—can’t wait to show you around!",
                    style: AppTextStyleSU.regular16(
                      AppColors.textBlackColor,
                      textHeight: 20 / 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                24.verticalSpace,
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Image(
                        image:
                            tour?.property?.thumbnailImage == null
                                ? const AssetImage(ImagePath.propertyTempImage2)
                                : NetworkImage(tour!.property!.thumbnailImage!)
                                    as ImageProvider,
                        height: 239.h,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                      Positioned(
                        top: 16.h,
                        left: 16.w,
                        child: TourStatusLabel(
                          status: PropertyScheduleStatus.confirmed,
                        ),
                      ),
                      Positioned(
                        top: 16.h,
                        right: 16.w,
                        child: ClipRRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryText.withAlpha(76),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Text(
                                "Tour",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(8.r),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Container(
                            height: 68.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.primaryText.withAlpha(76),
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(8.r),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.h,
                                vertical: 12.h,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      SvgIcon(
                                        assetPath: ImagePath.calenderIcon,
                                        color: AppColors.textWhiteColor,
                                        height: 14.h,
                                        width: 13.w,
                                      ),
                                      4.horizontalSpace,
                                      Text(
                                        DateFormat(
                                          "EEE, MMM d",
                                        ).format(tour?.date ?? DateTime.now()),
                                        style: AppTextStyleSU.semiBold14(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                      Container(
                                        height: 14.h,
                                        width: 1.w,
                                        margin: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                        ),
                                        color: AppColors.lightText,
                                      ),
                                      SvgIcon(
                                        assetPath: ImagePath.clockIcon,
                                        color: AppColors.textWhiteColor,
                                        height: 14.h,
                                        width: 14.w,
                                      ),
                                      4.horizontalSpace,
                                      Text(
                                        DateFormat(
                                          "h:mm a",
                                        ).format(tour?.date ?? DateTime.now()),
                                        style: AppTextStyleSU.semiBold14(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  12.verticalSpace,
                                  Row(
                                    children: [
                                      SvgIcon(
                                        assetPath: ImagePath.mapPinIcon,
                                        color: AppColors.textWhiteColor,
                                        height: 14.h,
                                        width: 12.w,
                                      ),
                                      4.horizontalSpace,
                                      Text(
                                        tour?.property?.address ??
                                            "1241-123 Main Street Niagara falls, ON.",
                                        style: AppTextStyleSU.regular14(
                                          AppColors.textWhiteColor,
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
                24.verticalSpace,
                AppCommonTextButton(
                  text: "Browse new similar listings",
                  onPressed: () {
                    NavigationService.navigateToReplacementAndRemove(
                      AppRoutes.scheduledTourWidgetView,
                      // untilRouteName: AppRoutes.yourTourView,
                      argument: ScheduledTourArguments(
                        propertyId: tour?.propertyId,
                        latitude: tour?.property?.latitude,
                        longitude: tour?.property?.longitude,
                        propertyAddress: tour?.property?.address,
                        propertyImage: tour?.property?.thumbnailImage,
                        selectedDateTimeSlot: tour?.date,
                        tourId: tour?.id,
                        tourStatus: tour?.status,
                      ),
                    );
                    NavigationService.navigateTo(AppRoutes.yourTourView);
                  },
                  width: double.infinity,
                  height: 50.h,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
