part of '../../documents_view.dart';

class SecondaryIDInfoDialog extends StatelessWidget {
  const SecondaryIDInfoDialog({super.key});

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
                              "Secondary ID",
                              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                            ),

                          ],
                        ),
                        SizedBox(
                          width: 20.w,
                          height: 20.h,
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
                          "What Counts as Valid Secondary ID?",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),

                    16.verticalSpace,
                    Text(
                      "If you are not a Canadian citizen or resident, you can upload a valid government-issued ID from your country of origin.",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 24 / 14,
                      ),
                    ),
                    Text(
                      "Accepted IDs include:",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 24 / 14,
                      ),
                    ),
                    ...[
                      "Valid Passport",
                      "National Identity Card",
                      "Government-issued Driver’s Licence",
                      "Residence Permit (if applicable in your country)",
                      "Voter ID (if it includes photo and full name)",
                    ].map((id) {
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
                    16.verticalSpace,
                    Text(
                      "Make sure the document:",
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryText,
                        textHeight: 24 / 14,
                      ),
                    ),
                    8.verticalSpace,
                    ...[
                      "Is issued by your government",
                      "Clearly shows your full name and photo",
                      "Is unexpired and fully visible (no cropping or blurring)",
                    ].map((id) {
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
