import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class InviteOptionTile extends StatelessWidget {
  final String svgIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const InviteOptionTile({
    super.key,
    required this.svgIcon,
    required this.label,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.newPrimaryColor.withOpacity(0.04)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected
                ? AppColors.newPrimaryColor
                : AppColors.fieldBorderColor,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        child: Row(
          children: [
            SvgPicture.string(
              svgIcon,
              height: 24.h,
              width: 24.w,
            ),
            12.horizontalSpace,
            Text(
              label,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }
}
