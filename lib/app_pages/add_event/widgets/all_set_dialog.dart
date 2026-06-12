part of '../add_event_view.dart';

class _AllSetDialog extends StatelessWidget {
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
                        context.read<AddEventCubit>().closeAllSetDialog(
                          context,
                        );
                      },
                      child: SvgIcon(
                        assetPath: ImagePath.closeGreyIcon,
                        height: 16.h,
                        width: 16.w,
                      ),
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).addEventAllSetTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  20.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventConfirmedEventOf,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                  8.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventKeyPickupSafSigning,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                  ),
                  40.verticalSpace,
                  Material(
                    child: InkWell(
                      onTap: () {
                        // Add navigation to events screen here if needed
                        context.read<AddEventCubit>().closeAllSetDialog(
                          context,
                        );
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
                            AppLocalizations.of(context).addEventViewEvents,
                            style: AppTextStyleSU.semiBold18(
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
        ),
      ),
    );
  }
}
