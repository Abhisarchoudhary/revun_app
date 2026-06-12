part of '../add_event_view.dart';

class _ConfirmDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(),
          child: Center(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: () {
                        context.read<AddEventCubit>().closeConformationDialog();
                      },
                      child: SvgIcon(
                        assetPath: ImagePath.closeGreyIcon,
                        height: 16.h,
                        width: 16.w,
                      ),
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).addEventConfirmEventPrompt,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  20.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventReviewTimeDateBeforeProceeding,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventKeyPickup,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 7.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backButtonBGColor,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.personIcon,
                          height: 16.h,
                          width: 16.w,
                        ),
                        4.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).addEventKeyPickup,
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.regular12(
                            AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      16.verticalSpace,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.calenderIcon,
                            height: 16.h,
                            width: 16.w,
                          ),
                          10.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).addEventSampleDate,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.clockIcon,
                            height: 16.h,
                            width: 16.w,
                          ),
                          10.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).addEventSampleTime,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.mapPinIcon,
                            height: 16.h,
                            width: 16.w,
                          ),
                          10.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).addEventSampleLocation,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                    ],
                  ),
                  40.verticalSpace,
                  Material(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              context
                                  .read<AddEventCubit>()
                                  .closeConformationDialog();
                              context
                                  .read<AddEventCubit>()
                                  .openChangeOfPlanDialog();
                            },
                            child: Container(
                              height: 42,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              decoration: BoxDecoration(
                                color: AppColors.textWhiteColor,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: AppColors.primaryText,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  AppLocalizations.of(context).addEventCancel,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        16.horizontalSpace,
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              context.read<AddEventCubit>().confirmAddEvent();
                            },
                            child: Container(
                              height: 42,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              decoration: BoxDecoration(
                                color: AppColors.primaryText,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: AppColors.primaryText,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  AppLocalizations.of(context).addEventConfirm,
                                  style: AppTextStyleSU.semiBold16(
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
