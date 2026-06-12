part of '../schedule_tour_view.dart';

class SelectTourTypeWidget extends StatelessWidget {
  const SelectTourTypeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              32.verticalSpace,
              RadioImageTile(tourType: TourType.inPerson),
              16.verticalSpace,
              RadioImageTile(tourType: TourType.virtual),
            ],
          ),
        ),
        Column(
          children: [
            Spacer(),
            AppCommonButtonContainer(
              height: 50.h,
              onPressed: () {
                context.read<ScheduleTourCubit>().continueToNextStep1();
              },
              isDisabled:
                  context.watch<ScheduleTourCubit>().state.selectedTourType ==
                  null,
              text: AppLocalizations.of(context).scheduleTourContinue,
              backgroundColor: AppColors.newPrimaryColor,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ],
        ),
      ],
    );
  }
}
