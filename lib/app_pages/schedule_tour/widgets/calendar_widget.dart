part of '../schedule_tour_view.dart';

class CalendarWidget extends StatelessWidget {
  final bool useThreeStep;

  const CalendarWidget({super.key, required this.useThreeStep});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
      builder: (context, state) {
        AvailableDate? selectedDate;
        if (state.selectedDate != null) {
          selectedDate = state.tourSlotsResponse?.data?.availableDatesList
              ?.firstWhere((element) {
                return element.availableDate == state.selectedDate;
              });
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Center(
              child: Text(
                DateFormat('MMMM yyyy').format(DateTime.now()),
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
            ),
            30.verticalSpace,
            SizedBox(
              height: 68.h,
              width: double.infinity,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final AvailableDate? availableDate =
                      state.tourSlotsResponse?.data?.availableDatesList?[index];
                  bool isSelected = false;
                  if (state.selectedDate != null &&
                      availableDate?.availableDate != null) {
                    isSelected =
                        state.selectedDate == availableDate!.availableDate;
                  }
                  return InkResponse(
                    onTap: () {
                      final date = availableDate?.availableDate;
                      if (date == null) return;
                      context.read<ScheduleTourCubit>().updateSelectedDate(
                        date,
                      );
                    },
                    child: Container(
                      width: 78.w,
                      height: 68.h,
                      padding: EdgeInsets.symmetric(vertical: 7.h),
                      decoration:
                          isSelected
                              ? BoxDecoration(
                                color: AppColors.newPrimaryColor.withValues(
                                  alpha: 0.04,
                                ),
                                border: Border.all(
                                  color: AppColors.newPrimaryColor,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(16.r),
                              )
                              : BoxDecoration(
                                border: Border.all(
                                  color: AppColors.backButtonBorderColor,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            availableDate?.dayNameOfWeek ?? "",
                            style: AppTextStyleSU.semiBold16(
                              isSelected
                                  ? AppColors.primaryColor
                                  : AppColors.primaryColor,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            availableDate?.formattedDateDisplay
                                    ?.split(" ")
                                    .last ??
                                "",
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
                separatorBuilder: (context, index) => 16.horizontalSpace,
                itemCount:
                    state.tourSlotsResponse?.data?.availableDatesList?.length ??
                    0,
              ),
            ),
            48.verticalSpace,
            if (state.selectedDate != null)
              RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).scheduleTourChooseYourTour,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).scheduleTourTimeWord,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            20.verticalSpace,
            Expanded(
              child: ListView.separated(
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      final AvailableTimeSlot? availableTimeSlot =
                          selectedDate?.availableTimeSlotsList?[index];
                      context.read<ScheduleTourCubit>().selectTimeSlot(
                        availableTimeSlot,
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        color:
                            state.selectedTimeSlot ==
                                    selectedDate
                                        ?.availableTimeSlotsList?[index]
                                        .slotDatetime
                                ? AppColors.newPrimaryColor.withValues(
                                  alpha: 0.04,
                                )
                                : null,
                        border: Border.all(
                          color:
                              state.selectedTimeSlot ==
                                      selectedDate
                                          ?.availableTimeSlotsList?[index]
                                          .slotDatetime
                                  ? AppColors.newPrimaryColor
                                  : AppColors.selectedBGColor,
                          width: 1.5,
                        ),
                      ),
                      height: 50.h,
                      child: Center(
                        child: Text(
                          selectedDate
                                  ?.availableTimeSlotsList?[index]
                                  .formattedTimeDisplay ??
                              "",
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
                itemCount: selectedDate?.availableTimeSlotsList?.length ?? 0,
              ),
            ),
            12.verticalSpace,
            AppCommonButtonContainer(
              onPressed: () async {
                if (state.selectedDate == null ||
                    state.selectedTimeSlot == null) {
                  ShowAppMessage.showToast(
                    AppLocalizations.of(context).scheduleTourSelectDateAndTime,
                    type: ToastType.error,
                  );
                } else {
                  if (useThreeStep) {
                    context.read<ScheduleTourCubit>().continueToNextStep3(
                      useThreeStep,
                    );
                  } else {
                    // Skips the move-in page when a usable saved date exists.
                    final skip = await context
                        .read<ScheduleTourCubit>()
                        .continueToNextStep2(context);
                    if (skip && context.mounted) {
                      await _proceedAfterMoveInDate(context);
                    }
                  }
                }
              },
              backgroundColor: AppColors.newPrimaryColor,
              isDisabled:
                  state.selectedDate == null || state.selectedTimeSlot == null,
              text: AppLocalizations.of(context).scheduleTourContinue,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ],
        );
      },
    );
  }
}
