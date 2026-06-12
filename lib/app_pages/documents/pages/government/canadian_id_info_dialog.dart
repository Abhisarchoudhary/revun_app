part of '../../documents_view.dart';

class CanadianIDInfoDialog extends StatelessWidget {
  const CanadianIDInfoDialog({super.key});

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
              child: Material(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            2.horizontalSpace,
                            Text(
                              AppLocalizations.of(context).canadianIdInfoTitle,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 24.w,
                          height: 24.h,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            child: SvgIcon(assetPath: ImagePath.closeSVGIcon),
                          ),
                        ),
                      ],
                    ),
                    40.verticalSpace,
                    Text(
                      AppLocalizations.of(context).canadianIdInfoHeading,
                      style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                    ),
                    16.verticalSpace,
                    ...governmentIdList.map((id) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "•",
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                              textHeight: 24 / 14,
                            ),
                          ),
                          8.horizontalSpace,
                          Expanded(
                            child: Text(
                              id,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                                textHeight: 24 / 14,
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
