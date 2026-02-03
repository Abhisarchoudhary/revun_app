import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/tour_list_widget.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/tour_status_label.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/navigation.dart';

class TimeAdjustedDialogWidget extends StatelessWidget {
  final DateTime newDateTime;
  final Tour tour;
  const TimeAdjustedDialogWidget({
    super.key,
    required this.newDateTime,
    required this.tour,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Column(
            children: [
              Text(
                "Time Adjusted!",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              ),
              24.verticalSpace,
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Your tour has been rescheduled with a\n",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text:
                          "${newDateTime.difference(tour.date ?? DateTime.now()).inMinutes.abs()}-min ",
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text:
                          "delay \n",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text: "\nWe've informed the host — see you soon!",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              Container(
                width: MediaQuery.of(context).size.width * .9,
                child: Stack(
                  children: [
                    TourListWidget(
                      tour: tour,
                      showLabel: false,
                      newDateTime: DateFormat('hh:mm a').format(newDateTime),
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
                            child: Text("Tour",style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              16.verticalSpace,
              AppCommonTextButton(
                text: "Done",
                onPressed:
                    () => NavigationService.navigateToReplacementAndRemove(
                      AppRoutes.yourTourView,
                      untilRouteName: AppRoutes.bottomNavigationBarView,
                      argument: tour,
                    ),
                width: double.infinity,
                height: 50.h,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
