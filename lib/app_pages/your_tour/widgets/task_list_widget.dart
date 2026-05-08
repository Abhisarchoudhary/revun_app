import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class TaskListWidget extends StatelessWidget {
  final TaskData tour;
  final Duration timeDifference;

  TaskListWidget({super.key, required this.tour})
    : timeDifference = tour.date?.difference(DateTime.now()) ?? Duration.zero;

  @override
  Widget build(BuildContext context) {
    final date = tour.date;
    final String address = "Portland St, Mississauga, ON";
    [
      tour.streetAddress ?? 'Portland St',
      tour.city ?? "Mississauga",
      tour.province ?? "ON",
    ].where((e) => e.trim().isNotEmpty).join(', ');
    debugPrint("address: $address");
    return SizedBox(
      height: 393.h,
      width: 393.w,
      child: Stack(
        alignment: AlignmentDirectional.bottomStart,
        children: [
          Image(
            image:
                tour.property?.thumbnailImage == null
                    ? AssetImage(tour.meetingTypeStatus.imagePath)
                    : NetworkImage(tour.property!.thumbnailImage!)
                        as ImageProvider,
            height: 393.h,
            width: 393.w,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF001D3D).withValues(alpha: 0.3),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            ImagePath.calenderIcon,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                            height: 18.h,
                            width: 18.w,
                          ),
                          4.horizontalSpace,
                          Text(
                            DateFormat(
                              'EEE, MMM d',
                            ).format(date ?? DateTime.now()),
                            style: AppTextStyleSU.semiBold18(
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
                            height: 18.h,
                            width: 18.w,
                          ),
                          4.horizontalSpace,
                          Text(
                            DateFormat(
                              'hh:mm a',
                            ).format(date ?? DateTime.now()),
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ],
                      ),
                      12.verticalSpace,
                      Row(
                        children: [
                          SvgPicture.asset(
                            ImagePath.mapOutlinePinIcon,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                            height: 18.h,
                            width: 18.w,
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
                ),
              ),
            ),
          ),
          Positioned(top: 16.h, left: 16.w, child: _technicianPill()),
        ],
      ),
    );
  }

  Widget _technicianPill() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
        child: Container(
          width: 180,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: const Color(0xFF3D6195).withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 40.w,
                width: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: AssetImage(ImagePath.profileImageRounded),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              8.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Max F",
                    style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
                  ),
                  2.verticalSpace,
                  Text(
                    "Plumber",
                    style: AppTextStyleSU.regular14(
                      AppColors.lightGrayBorderColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
