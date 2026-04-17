part of '../documents_view.dart';

class DocRow extends StatelessWidget {
  final VoidCallback? onIconTap;
  final VoidCallback? onTileTap;
  final String title;
  final DocumentStatus status;
  final int currentStep;
  final int totalSteps;
  final String assetPath;
  final double iconHeight;
  final double iconWidth;
  final Color color;
  const DocRow({
    super.key,
    this.onIconTap,
    this.onTileTap,
    required this.title,
    required this.status,
    required this.currentStep,
    required this.totalSteps,
    required this.assetPath,
    required this.iconHeight,
    required this.iconWidth,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24.r),
      onTap: onTileTap,
      child: Container(
        // height: 72.h,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        // decoration: BoxDecoration(
        //   border: Border.all(color: AppColors.disableButtonColor, width: 1.5.w),
        //   borderRadius: BorderRadius.circular(24.r),
        // ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              children: [
                SvgIcon(
                  assetPath: assetPath,
                  height: iconHeight.h,
                  width: iconWidth.w,
                  color: color,
                ),
                16.horizontalSpace,
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.activeBorderColor),
                ),
                Text(title, style: AppTextStyleSU.regular18(color)),
              ],
            ),

            Container(
              // height: 40.h,
              // width: 40.w,
              // decoration: BoxDecoration(
              //   color: AppColors.backButtonBGColor,
              //   border: Border.all(
              //     color: AppColors.fieldBorderColor,
              //     width: 1.5.w,
              //   ),
              //   shape: BoxShape.circle,
              // ),
              child: Center(
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
            // 4.horizontalSpace,
            // Text(
            //   status.name,
            //   style: AppTextStyleSU.regular12(
            //     status.color,
            //   ).copyWith(fontStyle: FontStyle.italic),
            // ),
          ],
        ),
        // 12.verticalSpace,

        // StepIndicator(index: currentStep, totalSteps: totalSteps),
        // 16.horizontalSpace,

        // InkWell(
        //   onTap: onIconTap,
        //   child: SvgIcon(
        //     assetPath: ImagePath.,
        //     height: 40.h,
        //     width: 40.w,
        //   ),
        // ),
      ),
    );
  }
}

class DocRow2 extends StatelessWidget {
  final VoidCallback? onIconTap;
  final VoidCallback? onTileTap;
  final String title;
  final DocumentStatus status;
  final int currentStep;
  final int totalSteps;
  final bool info;

  const DocRow2({
    super.key,
    this.onIconTap,
    this.onTileTap,
    required this.title,
    required this.status,
    required this.currentStep,
    required this.totalSteps,
    required this.info,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.disableButtonColor, width: 1.5.w),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      // 👈 Wrap the title section to prevent overflow
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                              ),
                              overflow: TextOverflow.ellipsis, // 👈 add this
                              maxLines:
                                  1, // 👈 prevent wrapping to multiple lines
                            ),
                          ),
                          if (info) SizedBox(width: 8),
                          if (info)
                            InkWell(
                              onTap: onIconTap,
                              child: SvgIcon(
                                assetPath: ImagePath.infoIcon,
                                height: 16.h,
                                width: 16.w,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (status.name == "Required")
                      Text(
                        status.name,
                        style: AppTextStyleSU.regular12(
                          status.color,
                        ).copyWith(fontStyle: FontStyle.italic),
                      )
                    else
                      const SizedBox.shrink(),
                  ],
                ),
                12.verticalSpace,
                StepIndicator(index: currentStep, totalSteps: totalSteps),
              ],
            ),
          ),
          16.horizontalSpace,
          status.name == "Verified"
              ? InkWell(
                onTap: onTileTap,
                child: SvgIcon(
                  assetPath: ImagePath.viewIcon,
                  height: 40.h,
                  width: 40.w,
                ),
              )
              : InkWell(
                onTap: onTileTap,
                child: SvgIcon(
                  assetPath: ImagePath.uploadDocIcon,
                  height: 40.h,
                  width: 40.w,
                ),
              ),
        ],
      ),
    );
  }
}
