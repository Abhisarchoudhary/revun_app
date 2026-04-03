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
                text: "Choose Your Tour",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: " Date",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            );
          case 3:
            return RichText(
              text: TextSpan(
                text: "Preferred Move-In",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: " Date",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            );
          case 4:
            return RichText(
              text: TextSpan(
                text: "Review & Confirm Your",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: " Tour",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            );
          case 1:
          default:
            return RichText(
              text: TextSpan(
                text: "How Would You Like To",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: " Tour?",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            );
        }
      },
    );
  }
}
