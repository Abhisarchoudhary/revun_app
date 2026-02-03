part of '../schedule_tour_view.dart';

class ScheduleTourTitleWidget extends StatelessWidget {
  const ScheduleTourTitleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
      builder: (context, state) {
        switch (state.stepOfBooking) {
          case 2:
            return RichText(
              text: TextSpan(
                text: "Ready to tour? Pick a",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: " date!",
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment2),
                  ),
                ],
              ),
            );
          case 3:
            return RichText(
              text: TextSpan(
                text: "Fast-track your",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: " approval!",
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment2),
                  ),
                ],
              ),
            );
          case 4:
            return RichText(
              text: TextSpan(
                text: "Almost done—just",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: " check!",
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment2),
                  ),
                ],
              ),
            );
          case 1:
          default:
            return RichText(
              text: TextSpan(
                text: "How would you like to",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: " tour?",
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                  ),
                ],
              ),
            );
        }
      },
    );
  }
}
