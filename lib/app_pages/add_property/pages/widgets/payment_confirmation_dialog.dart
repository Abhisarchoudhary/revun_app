part of '../property_assessment/property_assessment_just_check_page.dart';

class PaymentConfirmationDialog extends StatelessWidget {
  const PaymentConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddPropertyCubit, AddPropertyState>(
      builder: (context, state) {
        return SizedBox.expand(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withAlpha(25),
              ),
              child: Center(
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: AppColors.textWhiteColor,
                    borderRadius: BorderRadius.circular(24.r),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x4D20364D),
                        blurRadius: 20.r,
                        offset: Offset.zero,
                      ),
                    ],
                  ),
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.all(20.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppLocalizations.of(context).addPropertyWoohoo,
                        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      ),
                      16.verticalSpace,
                      FittedBox(
                        child: Text(
                          AppLocalizations.of(context)
                              .addPropertyConsultationScheduledSuccessfully,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                      ),
                      24.verticalSpace,
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: Image.asset(
                          ImagePath.pro,
                          height: 101.h,
                          width: 120.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                      24.verticalSpace,
                      RichText(
                        text: TextSpan(
                          text: AppLocalizations.of(context)
                              .addPropertyConfirmEventWithin24Hours,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      24.verticalSpace,
                      RichText(
                        text: TextSpan(
                          text: AppLocalizations.of(context)
                              .addPropertyStartingPrefix,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                          children: [
                            TextSpan(
                              text: DateFormat("EEEE, MMMM d, y").format(
                                state.propertyAssessmentData!.assessmentDate!,
                              ),
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                                textHeight: 20 / 16,
                              ),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context)
                                  .addPropertyReceiveReminderSuffix,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                                textHeight: 20 / 16,
                              ),
                            ),
                          ],
                        ),

                        textAlign: TextAlign.center,
                      ),
                      24.verticalSpace,
                      Material(
                        child: AppCommonButtonContainer(
                          onPressed: () {
                            NavigationService.navigatePopUntil(
                              AppRoutes.bottomNavigationBarView,
                            );
                            NavigationService.navigateTo(
                              AppRoutes.yourTourView,
                            );
                          },
                          height: 50.h,
                          text: AppLocalizations.of(context).done,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
