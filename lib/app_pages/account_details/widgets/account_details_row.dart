part of '../account_details_view.dart';

class AccountDetailsRow extends StatelessWidget {
  const AccountDetailsRow({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
    required this.iconPath,
    required this.iconWidth,
    required this.iconHeight,
  });

  final String title;
  final String iconPath;
  final double value;
  final VoidCallback onTap;
  final double iconWidth;
  final double iconHeight;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.5.h),
        // height: 62.h,
        width: double.infinity,
        // decoration: BoxDecoration(
        //   borderRadius: BorderRadius.circular(24.r),
        //   border: Border.all(color: AppColors.fieldBorderColor, width: 1.5.w),
        // ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SvgIcon(
                  assetPath: iconPath,
                  height: iconHeight.h,
                  width: iconWidth.w,
                ),
                24.horizontalSpace,
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
              ],
            ),

            if (value != 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.edit_outlined,
                    size: 14.sp,
                    color: AppColors.subTextColor,
                  ),
                  4.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).accountDetailsEdit,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                ],
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primaryColor,
                size: 24.sp,
              ),
          ],
        ),
      ),
    );
  }
}
