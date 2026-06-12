import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/your_tour/widgets/tour_status_label.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart' show Tour;
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class TourListWidget extends StatelessWidget {
  final Tour tour;
  final bool showLabel;
  final bool showTourLabel;
  final String? newDateTime;
  final Duration timeDifference;
  final bool onGoogleMap;
  final VoidCallback? onCloseTapped;

  TourListWidget({
    super.key,
    required this.tour,
    this.showLabel = true,
    this.showTourLabel = false,
    this.newDateTime,
    this.onGoogleMap = false,
    this.onCloseTapped,
  }) : timeDifference = tour.date?.difference(DateTime.now()) ?? Duration.zero;

  @override
  Widget build(BuildContext context) {
    final date = tour.date;
    return SizedBox(
      width: onGoogleMap ? getScreenWidth() - 32 : double.infinity,
      height: onGoogleMap ? 284.h : null,
      child: Material(
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(onGoogleMap ? 16.r : 8.r),
              child: Stack(
                alignment: AlignmentDirectional.bottomStart,
                children: [
                  Image(
                    image:
                        tour.property?.thumbnailImage == null
                            ? AssetImage(ImagePath.tourTempImage1)
                            : NetworkImage(tour.property!.thumbnailImage!)
                                as ImageProvider,
                    height: onGoogleMap ? 284.h : 239.h,
                    width: double.infinity,
                    fit: BoxFit.fill,
                  ),
                  Positioned(
                    bottom: 0,
                    child: ClipRRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          height: 68.h,
                          width:
                              onGoogleMap
                                  ? getScreenWidth() - 32
                                  : getScreenWidth() * .85,
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.iconOverlayColor,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SvgPicture.string(
                                    '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4.11111 7.2H5.66667V8.8H4.11111V7.2ZM15 3.2V14.4C15 15.28 14.3 16 13.4444 16H2.55556C2.143 16 1.74733 15.8314 1.45561 15.5314C1.16389 15.2313 1 14.8243 1 14.4L1.00778 3.2C1.00778 2.32 1.69222 1.6 2.55556 1.6H3.33333V0H4.88889V1.6H11.1111V0H12.6667V1.6H13.4444C14.3 1.6 15 2.32 15 3.2ZM2.55556 4.8H13.4444V3.2H2.55556V4.8ZM13.4444 14.4V6.4H2.55556V14.4H13.4444ZM10.3333 8.8H11.8889V7.2H10.3333V8.8ZM7.22222 8.8H8.77778V7.2H7.22222V8.8Z" fill="white"/>
</svg>
''',
                                    colorFilter: const ColorFilter.mode(
                                      Colors.white,
                                      BlendMode.srcIn,
                                    ),
                                    height: 16.h,
                                    width: 16.w,
                                  ),
                                  4.horizontalSpace,
                                  Text(
                                    DateFormat('EEE, MMM d').format(date!),
                                    style:
                                        tour.propertyScheduleStatus ==
                                                PropertyScheduleStatus.cancelled
                                            ? AppTextStyleSU.semiBold16(
                                              AppColors.textWhiteColor,
                                            ).copyWith(
                                              decorationColor: Colors.white,
                                            )
                                            : AppTextStyleSU.semiBold16(
                                              AppColors.textWhiteColor,
                                            ),
                                  ),
                                  16.horizontalSpace,
                                  Container(
                                    height: 14.h,
                                    width: 1.5,
                                    color: Colors.grey,
                                  ),
                                  if (newDateTime == null) 16.horizontalSpace,
                                  if (newDateTime == null)
                                    SvgPicture.asset(
                                      ImagePath.clockIcon,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                      height: 14.h,
                                      width: 14.w,
                                    ),
                                  if (newDateTime == null) 4.horizontalSpace,
                                  if (newDateTime == null)
                                    Text(
                                      DateFormat('hh:mm a').format(date),
                                      style: AppTextStyleSU.semiBold16(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                  if (newDateTime != null) 16.horizontalSpace,
                                  if (newDateTime != null)
                                    SvgPicture.asset(
                                      ImagePath.clockIcon,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                      height: 14.h,
                                      width: 14.w,
                                    ),
                                  if (newDateTime != null) 4.horizontalSpace,
                                  if (newDateTime != null)
                                    Text(
                                      newDateTime!,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyleSU.semiBold16(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                ],
                              ),
                              12.verticalSpace,
                              Row(
                                children: [
                                  SvgPicture.string(
                                    '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8 0C6.40926 0.00189054 4.88418 0.664747 3.75935 1.84315C2.63452 3.02155 2.0018 4.61927 2 6.28578C2 11.6644 7.45455 15.7266 7.68705 15.8966C7.77876 15.9639 7.88802 16 8 16C8.11198 16 8.22124 15.9639 8.31295 15.8966C8.54545 15.7266 14 11.6644 14 6.28578C13.9982 4.61927 13.3655 3.02155 12.2406 1.84315C11.1158 0.664747 9.59075 0.00189054 8 0ZM8 4.00004C8.43152 4.00004 8.85335 4.1341 9.21215 4.38526C9.57095 4.63642 9.8506 4.9934 10.0157 5.41106C10.1809 5.82873 10.2241 6.28831 10.1399 6.7317C10.0557 7.17509 9.84791 7.58237 9.54278 7.90204C9.23765 8.2217 8.84888 8.4394 8.42565 8.5276C8.00242 8.61579 7.56373 8.57053 7.16505 8.39752C6.76638 8.22452 6.42563 7.93155 6.18588 7.55567C5.94614 7.17978 5.81818 6.73785 5.81818 6.28578C5.81818 5.67956 6.04805 5.09818 6.45722 4.66952C6.86639 4.24086 7.42135 4.00004 8 4.00004Z" fill="white"/>
</svg>
''',
                                    colorFilter: const ColorFilter.mode(
                                      Colors.white,
                                      BlendMode.srcIn,
                                    ),
                                    height: 16.h,
                                    width: 16.w,
                                  ),
                                  4.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      tour.property?.address ?? '',
                                      style: AppTextStyleSU.regular16(
                                        AppColors.textWhiteColor,
                                      ),
                                      maxLines: 1,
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
                  Visibility(
                    visible: showLabel,
                    child: Positioned(
                      top: 16.h,
                      left: 16.w,
                      child: TourStatusLabel(
                        status: tour.propertyScheduleStatus,
                      ),
                    ),
                  ),
                  if (onGoogleMap)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: GestureDetector(
                        onTap: () {
                          onCloseTapped?.call();
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.newSurfaceColor.withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 8,
                                    spreadRadius: 0,
                                    offset: Offset(0, 0),
                                    color: AppColors.newSurfaceColor.withValues(
                                      alpha: 0.48,
                                    ),
                                  ),
                                  BoxShadow(
                                    blurRadius: 2,
                                    spreadRadius: 0,
                                    offset: Offset(0, 0),
                                    color: AppColors.textWhiteColor.withValues(
                                      alpha: 0.40,
                                    ),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: SvgPicture.string(
                                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M18 6L6 18M6 6L18 18" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (showTourLabel)
                    Positioned(
                      top: 12.h,
                      right: 12.w,
                      child: ClipRRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 4.h,
                              horizontal: 12.w,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(.3),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Text(
                              AppLocalizations.of(context).tourLabel,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.textWhiteColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Visibility(
                    visible:
                        tour.propertyScheduleStatus ==
                            PropertyScheduleStatus.pending &&
                        showLabel &&
                        !onGoogleMap,
                    child: Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: ClipRRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 4.h,
                              horizontal: 8.w,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withAlpha(76),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Text(
                              "Auto Cancels:  ${timeDifference.inHours} hrs ${timeDifference.inMinutes.remainder(60)} mins",
                              style: AppTextStyleSU.regular10(
                                AppColors.textWhiteColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!onGoogleMap) 8.verticalSpace,
          ],
        ),
      ),
    );
  }
}
