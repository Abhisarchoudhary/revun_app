import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class PickDateView extends StatefulWidget {
  const PickDateView({super.key});

  @override
  State<PickDateView> createState() => _PickDateViewState();
}

class _PickDateViewState extends State<PickDateView> {
  final TextEditingController _dateController = TextEditingController();

  List<DateTime> get months {
    final now = DateTime.now();
    return List.generate(12, (index) => DateTime(now.year, index + 1, 1));
  }

  @override
  void initState() {
    _dateController.text = "";
    context.read<EventSchedulingCubit>().initializePickDate();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).eventSchedulingScheduleTitle,
        iconHeight: 40,
      ),
      body: BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
        builder: (context, state) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 60.verticalSpace,
                // InkWell(
                //   onTap: () {
                //     Navigator.pop(context);
                //   },
                //   borderRadius: BorderRadius.circular(50),
                //   child: SizedBox(
                //     height: 40.h,
                //     width: 40.w,
                //     child: Center(
                //       child: SvgIcon(
                //         assetPath: ImagePath.backThemeIcon,
                //         height: 40.h,
                //         width: 40.w,
                //       ),
                //     ),
                //   ),
                // ),
                // 24.verticalSpace,
                // Text(
                //   "Schedule Event",
                //   style: AppTextStyleSU.semiBold16(
                //     AppColors.lightText,
                //     textHeight: 18 / 16,
                //   ),
                // ),
                8.verticalSpace,
                RichText(
                  text: TextSpan(
                    text: AppLocalizations.of(context).eventSchedulingReadyPickA,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context).eventSchedulingDateExclaim,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.blueSegment2,
                        ),
                      ),
                    ],
                  ),
                ),
                32.verticalSpace,
                Center(
                  child: Text(
                    DateFormat('MMMM yyyy').format(DateTime.now()),
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                ),
                32.verticalSpace,
                SizedBox(
                      child: EasyDateTimeLinePicker.itemBuilder(
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 5)),
                        selectionMode: SelectionMode.autoCenter(),
                        focusedDate: state.selectedDateTime,
                        itemExtent: 78.w,
                        headerOptions: HeaderOptions(
                          headerType: HeaderType.none,
                        ),
                        timelineOptions: TimelineOptions(height: 68.h),
                        itemBuilder: (
                          context,
                          date,
                          isSelected,
                          isDisabled,
                          isToday,
                          onTap,
                        ) {
                          final dayName =
                              [
                                AppLocalizations.of(context).eventSchedulingDayMon,
                                AppLocalizations.of(context).eventSchedulingDayTue,
                                AppLocalizations.of(context).eventSchedulingDayWed,
                                AppLocalizations.of(context).eventSchedulingDayThu,
                                AppLocalizations.of(context).eventSchedulingDayFri,
                                AppLocalizations.of(context).eventSchedulingDaySat,
                                AppLocalizations.of(context).eventSchedulingDaySun,
                              ][date.weekday - 1];
                          return InkResponse(
                            onTap: onTap,
                            child: Container(
                              width: 78.w,
                              height: 68.h,
                              padding: EdgeInsets.symmetric(vertical: 7.h),
                              decoration:
                                  isSelected && state.selectedDateTime != null
                                      ? BoxDecoration(
                                        border: Border.all(
                                          color: AppColors.primaryColor,
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                      )
                                      : BoxDecoration(
                                        border: Border.all(
                                          color:
                                              AppColors.backButtonBorderColor,
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                      ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    dayName,
                                    style: AppTextStyleSU.semiBold16(
                                      isSelected
                                          ? AppColors.primaryColor
                                          : AppColors.primaryColor,
                                    ),
                                  ),
                                  4.verticalSpace,
                                  Text(
                                    date.day.toString(),
                                    style: AppTextStyleSU.semiBold16(
                                      isSelected
                                          ? AppColors.primaryColor
                                          : AppColors.primaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        onDateChange: (date) {
                          context.read<EventSchedulingCubit>().selectDate(date);
                        },
                      ),
                    ),
                40.verticalSpace,
                if (state.selectedDateTime != null)
                  RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(context).eventSchedulingPickA,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).eventSchedulingTime,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.blueSegment,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).eventSchedulingForYourEvent,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                32.verticalSpace,
                Expanded(
                  child: ListView.separated(
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          final timeSlot = state.availableTimeSlots?[index];
                          context.read<EventSchedulingCubit>().selectTimeSlot(
                            timeSlot,
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color:
                                  state.selectedTimeSlot !=
                                          state.availableTimeSlots?[index]
                                      ? AppColors.backButtonBorderColor
                                      : AppColors.primaryColor,
                              width: state.selectedTimeSlot != state.availableTimeSlots?[index] ? 1.5 : 2,
                            ),
                          ),
                          height: 50.h,
                          child: Center(
                            child: Text(
                              state.availableTimeSlots?[index] != null
                                  ? DateFormat(
                                    'h:mm a',
                                  ).format(state.availableTimeSlots![index])
                                  : "",
                              style: AppTextStyleSU.semiBold18(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return SizedBox(height: 16.h);
                    },
                    itemCount: state.availableTimeSlots?.length ?? 0,
                  ),
                ),
                // const Spacer(),
                AppCommonButtonContainer(
                  text: AppLocalizations.of(context).eventSchedulingContinue,
                  onPressed: () {
                    context
                        .read<EventSchedulingCubit>()
                        .pickDateContinueButtonPressed();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  isDisabled:
                      state.selectedDateTime == null ||
                      state.selectedTimeSlot == null,
                ),

                10.verticalSpace,
                StepIndicator(index: 5, totalSteps: 6),
                24.verticalSpace,
              ],
            ),
          );
        },
      ),
    );
  }
}
