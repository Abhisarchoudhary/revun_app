part of '../your_tour_view.dart';

class _EmptyTourListWidget extends StatelessWidget {
  const _EmptyTourListWidget();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<YourTourCubit, YourTourState>(
      builder: (context, state) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  16.horizontalSpace,
                  Text(
                    DateFormat(
                      'EEEE, d MMM',
                    ).format(state.selectedDate ?? DateTime.now()),
                    style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
                  ),
                ],
              ),
              48.verticalSpace,
              Text(
                "No Tours / Events scheduled Yet",
                style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
              ),
              16.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  "Looks like you haven't scheduled any tours or consultations yet.\nLet's get started and plan your next visit!",
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular14(
                    AppColors.lightText,
                    textHeight: 20 / 14,
                  ),
                ),
              ),
              24.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: InkWell(
                  onTap:
                      () => NavigationService.navigateTo(
                        AppRoutes.consultationView,
                      ),
                  child: Container(
                    height: 50.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppColors.primaryColor),
                    ),
                    child: Center(
                      child: Text(
                        "Scheduled an Event",
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              48.verticalSpace,
            ],
          ),
        );
      },
    );
  }
}
