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
        padding: EdgeInsets.symmetric(horizontal: 12.w),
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

            Container(
              height: 40.h,
              width: 40.w,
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
          ],
        ),
      ),
    );
  }
}
