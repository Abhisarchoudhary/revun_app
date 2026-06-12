part of '../add_event_view.dart';

class DateSelector extends StatelessWidget {
  const DateSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddEventCubit, AddEventState>(
      builder: (context, state) {
        return SizedBox(
          child: EasyDateTimeLinePicker.itemBuilder(
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 60)),
            selectionMode: SelectionMode.autoCenter(),
            focusedDate: state.selectedDate,
            itemExtent: 78.w,
            headerOptions: HeaderOptions(headerType: HeaderType.none),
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
                    AppLocalizations.of(context).weekdayShortMon,
                    AppLocalizations.of(context).weekdayShortTue,
                    AppLocalizations.of(context).weekdayShortWed,
                    AppLocalizations.of(context).weekdayShortThu,
                    AppLocalizations.of(context).weekdayShortFri,
                    AppLocalizations.of(context).weekdayShortSat,
                    AppLocalizations.of(context).weekdayShortSun,
                  ][date.weekday - 1];
              return InkResponse(
                onTap: onTap,
                child: Container(
                  width: 78.w,
                  height: 68.h,
                  padding: EdgeInsets.symmetric(vertical: 7.h),
                  decoration:
                      isSelected && state.selectedDate != null
                          ? BoxDecoration(
                            border: Border.all(
                              color: AppColors.primaryColor,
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
              context.read<AddEventCubit>().updateSelectedDate(date);
            },
          ),
        );
      },
    );
  }
}
