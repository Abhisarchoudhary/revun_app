part of '../add_event_view.dart';

class TimeSlotSelector extends StatelessWidget {
  const TimeSlotSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddEventCubit, AddEventState>(
      builder: (context, state) {
        return Expanded(
          child: ListView.separated(
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  final timeSlot = state.availableTimeSlots?[index];
                  context.read<AddEventCubit>().selectTimeSlot(timeSlot);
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
                      width: 1.5,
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
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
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
        );
      },
    );
  }
}
