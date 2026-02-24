import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class AppImage extends StatelessWidget {
  IconData? icon;
  String? svgPath;
  Color? color;

  AppImage({this.icon, this.svgPath, this.color});

  @override
  Widget build(BuildContext context) {
    final itemColor = color ?? AppColors.primaryText;

    return Row(
      children: [
        if (svgPath != null)
          SvgIcon(
            assetPath: svgPath!,
            height: 20.sp,
            width: 20.sp,
            color: itemColor,
          )
        else if (icon != null)
          Icon(icon, size: 20.sp, color: itemColor)
        else
          SizedBox(width: 0.sp),
        if (icon != null || svgPath != null) SizedBox(width: 12.w),
      ],
    );
  }
}
