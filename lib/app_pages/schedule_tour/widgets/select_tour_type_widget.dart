part of '../schedule_tour_view.dart';

class SelectTourTypeWidget extends StatelessWidget {
  const SelectTourTypeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        40.verticalSpace,
        RadioImageTile(tourType: TourType.inPerson),
        40.verticalSpace,
        RadioImageTile(tourType: TourType.virtual),
        Spacer(),
        AppCommonButtonContainer(
          height: 50.h,
          onPressed: () {
            context.read<ScheduleTourCubit>().continueToNextStep1();
          },
          isDisabled:
              context.watch<ScheduleTourCubit>().state.selectedTourType == null,
          text: "Continue",
          borderRadius: BorderRadius.circular(16.r),
        ),
      ],
    );
  }
}
