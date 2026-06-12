part of '../schedule_tour_view.dart';

class RadioImageTile extends StatelessWidget {
  const RadioImageTile({super.key, required this.tourType});

  final TourType tourType;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            context.read<ScheduleTourCubit>().selectTourType(tourType);
          },
          child: Center(
            child: Container(
              height: 263.h,
              width: getScreenWidth() - 32,

              decoration: BoxDecoration(
                border:
                    state.selectedTourType == tourType
                        ? Border.all(width: 2, color: AppColors.newPrimaryColor)
                        : null,
                borderRadius: BorderRadius.circular(16.r),
                image: DecorationImage(
                  image: AssetImage(
                    tourType == TourType.inPerson
                        ? ImagePath.inPerson
                        : ImagePath.virtualTour,
                  ),
                  fit: BoxFit.fitWidth,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 16.w, top: 16.h),
                        child:
                            state.selectedTourType == tourType
                                ? SvgIcon(
                                  assetPath: ImagePath.radioCheckedIcon,
                                  height: 24.h,
                                  width: 24.w,
                                )
                                : SvgIcon(
                                  assetPath: ImagePath.radioBlankIcon,
                                  height: 24.h,
                                  width: 24.w,
                                ),
                      ),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(16.r),
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        height: 46.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.primaryText.withAlpha(76),
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(16.r),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            tourType == TourType.inPerson
                                ? AppLocalizations.of(context).scheduleTourInPersonTour
                                : AppLocalizations.of(context).scheduleTourVirtualTour,
                            style: AppTextStyleSU.bold16(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
