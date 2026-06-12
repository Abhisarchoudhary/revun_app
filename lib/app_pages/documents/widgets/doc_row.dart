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

  /// When true, a filled row (currentStep > 0) shows an edit icon + "Edit"
  /// instead of the forward chevron. The Corporate section opts out of this.
  final bool showEditWhenFilled;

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
    this.showEditWhenFilled = true,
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

                Text(title, style: AppTextStyleSU.regular18(color)),
              ],
            ),

            // When the document already has data show an edit icon + "Edit";
            // when it's empty show the forward chevron.
            currentStep > 0 && showEditWhenFilled
                ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 14.sp,
                      color: AppColors.subTextColor,
                    ),
                    4.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).documentsEdit,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ],
                )
                : Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primaryColor,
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
