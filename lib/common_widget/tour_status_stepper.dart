import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';


enum TourStep {
  scheduled,
  confirmed,
  arrived,
  departed,
  cancelled,
}

class TourStatusStepper extends StatefulWidget {
  final TourStep currentStep;
  final String time;
  final String date;

  const TourStatusStepper({
    super.key,
    required this.currentStep,
    required this.time,
    required this.date,
  });

  static const steps = [
    TourStep.scheduled,
    TourStep.confirmed,
    TourStep.arrived,
    TourStep.departed,
    TourStep.cancelled,
  ];

  @override
  State<TourStatusStepper> createState() => _TourStatusStepperState();
}

class _TourStatusStepperState extends State<TourStatusStepper> {
  String _title(BuildContext context, TourStep step) {
    switch (step) {
      case TourStep.scheduled:
        return AppLocalizations.of(context).commonTourStatusScheduled;
      case TourStep.confirmed:
        return AppLocalizations.of(context).commonTourStatusConfirmed;
      case TourStep.arrived:
        return AppLocalizations.of(context).commonTourStatusArrived;
      case TourStep.departed:
        return AppLocalizations.of(context).commonTourStatusDeparted;
      case TourStep.cancelled:
        return AppLocalizations.of(context).commonTourStatusCancelled;
    }
  }

  String _description(BuildContext context, TourStep step) {
    switch (step) {
      case TourStep.scheduled:
        return AppLocalizations.of(context).commonTourStatusScheduledDescription;
      case TourStep.confirmed:
        return AppLocalizations.of(context).commonTourStatusConfirmedDescription;
      case TourStep.arrived:
        return AppLocalizations.of(context).commonTourStatusArrivedDescription;
      case TourStep.departed:
        return AppLocalizations.of(context).commonTourStatusDepartedDescription;
      case TourStep.cancelled:
        return AppLocalizations.of(context).commonTourStatusCancelledDescription;
    }
  }

  String _getStepIcon(TourStep step) {
    switch (step) {
      case TourStep.scheduled:
        return ImagePath.scheduledIcon;
      case TourStep.confirmed:
        return ImagePath.checkIcon;
      case TourStep.arrived:
        return ImagePath.arrivedIcon;
      case TourStep.departed:
        return ImagePath.departedIcon;
      case TourStep.cancelled:
        return ImagePath.closeSVGIcon;
    }
  }

  bool isShowMore = false;

  @override
  Widget build(BuildContext context) {
    final activeIndex = TourStatusStepper.steps.indexOf(widget.currentStep);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.fieldBorderColor)
      ),
      child: Column(
        children: [
          12.verticalSpace,
          if(isShowMore)
          for (int i = 0; i <= 3; i++)
            _StepItem(
              isActive: i == activeIndex,
              isCompleted: i < activeIndex,
              showDivider: i != 3,
              iconPath: _getStepIcon(TourStatusStepper.steps[i]),
              title: _title(context, TourStatusStepper.steps[i]),
              description: _description(context, TourStatusStepper.steps[i]),
              time: i == activeIndex ? widget.time : null,
              date: i == activeIndex ? widget.date : null,
            )
          else
          for (int i = 0; i <= activeIndex; i++)
            _StepItem(
              isActive: i == activeIndex,
              isCompleted: i < activeIndex,
              // showDivider: i != activeIndex,
              showDivider: true,
              iconPath: _getStepIcon(TourStatusStepper.steps[i]),
              title: _title(context, TourStatusStepper.steps[i]),
              description: _description(context, TourStatusStepper.steps[i]),
              time: i == activeIndex ? widget.time : null,
              date: i == activeIndex ? widget.date : null,
            ),
          AppCommonTextButton(
            width: double.infinity,
            fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
            text: isShowMore ? AppLocalizations.of(context).commonShowLess : AppLocalizations.of(context).commonShowMore, onPressed: () {
              setState(() {
                isShowMore = !isShowMore;
              });
          },
          )
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final bool isActive;
  final bool isCompleted;
  final bool showDivider;
  final String title;
  final String description;
  final String iconPath;
  final String? time;
  final String? date;

  const _StepItem({
    required this.isActive,
    required this.isCompleted,
    required this.showDivider,
    required this.title,
    required this.description,
    required this.iconPath,
    this.time,
    this.date,
  });

  @override
  Widget build(BuildContext context) {
    final color = const Color(0xFF001F3F);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LEFT TIMELINE
        Column(
          children: [
            Container(
              width: 44.h,
              height: 44.w,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgIcon(
                  assetPath: iconPath,
                  height: 24.h,
                  width: 24.w,
                  // color: Colors.white,
                ),
              ),
            ),
            if (showDivider)
              Container(
                width: 2,
                height: 40,
                color: color,
              ),
          ],
        ),
        8.horizontalSpace,

        // CONTENT
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const Spacer(),
                  if (time != null)
                    Row(
                      children: [
                        SvgIcon(assetPath: ImagePath.clockIcon,height: 16.h,width: 16.w,color: AppColors.subTextColor),
                        4.horizontalSpace,
                        Text(time!, style: AppTextStyleSU.regular14(AppColors.subTextColor)),
                        2.horizontalSpace,
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      description,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor,textHeight: 20/14),
                    ),
                  ),
                  if (date != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        SvgIcon(assetPath: ImagePath.calenderIcon,height: 16.h,width: 16.w,color: AppColors.subTextColor,),
                        4.horizontalSpace,
                        Text(date!, style: AppTextStyleSU.regular14(AppColors.subTextColor)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
              )
            ],
          ),
        )
      ],
    );
  }
}
