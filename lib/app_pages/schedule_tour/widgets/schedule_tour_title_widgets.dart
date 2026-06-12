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
                text: AppLocalizations.of(context).scheduleTourChooseYourTour,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).scheduleTourDateSuffix,
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            );
          case 3:
            return RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).scheduleTourPreferredMoveIn,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).scheduleTourDateSuffix,
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            );
          case 4:
            return RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).scheduleTourReviewAndConfirmYour,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).scheduleTourTourSuffix,
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            );
          case 1:
          default:
            return RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).scheduleTourHowWouldYouLikeTo,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).scheduleTourTourQuestionSuffix,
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
