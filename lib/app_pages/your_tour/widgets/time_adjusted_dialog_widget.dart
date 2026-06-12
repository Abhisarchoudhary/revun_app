import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/your_tour/widgets/tour_list_widget.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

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
              RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).tourTimeUpdatedTitlePrefix,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text:
                          AppLocalizations.of(
                            context,
                          ).tourTimeUpdatedTitleHighlight,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          AppLocalizations.of(
                            context,
                          ).tourRescheduledByPrefix,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text:
                          "${newDateTime.difference(tour.date ?? DateTime.now()).inMinutes.abs()} minutes ",
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text:
                          "\n\n${AppLocalizations.of(context).tourAgentNotified}",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              SizedBox(
                width: MediaQuery.of(context).size.width * .9,
                child: Stack(
                  children: [
                    TourListWidget(
                      tour: tour,
                      showLabel: false,
                      newDateTime: DateFormat('hh:mm a').format(newDateTime),
                    ),
                  ],
                ),
              ),
              16.verticalSpace,
              AppCommonTextButton(
                text: AppLocalizations.of(context).done,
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
