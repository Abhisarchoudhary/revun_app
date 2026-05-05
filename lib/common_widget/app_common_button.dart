import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

import '../theme/app_colors.dart';

class AppCommonButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final VoidCallback? onDisablePressed;
  final double? width;
  final double? borderWidth;
  final double? height;
  final Color? backgroundColor;
  final Color? disabledBackgroundColor;
  final Color? textColor;
  final TextStyle? fontStyle;
  final Color borderColor;
  final bool isLoading;
  final bool isDisabled;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Widget? child;
  final double? elevation;

  const AppCommonButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.onDisablePressed,
    this.width,
    this.borderWidth = 1.0,
    this.height = 48.0,
    this.backgroundColor = AppColors.newPrimaryColor,
    this.disabledBackgroundColor = AppColors.disableButtonColor,
    this.textColor,
    this.borderColor = AppColors.newPrimaryColor,
    this.fontStyle,
    this.isLoading = false,
    this.isDisabled = false,
    this.padding,
    this.borderRadius,
    this.child,
    this.elevation = 0,
  });

  Color get textColorFinal =>
      isDisabled
          ? AppColors.disableButtonTextColor
          : (textColor ?? Colors.white);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        // onPressed: onDisablePressed ?? (isDisabled || isLoading ? null : onPressed),
        onPressed:
            isDisabled
                ? onDisablePressed
                : (isDisabled || isLoading ? null : onPressed),
        style: ElevatedButton.styleFrom(
          alignment: Alignment.center,
          // fixedSize: Size(width ?? double.infinity, height ?? 48.h),
          textStyle:
              fontStyle ?? AppTextStyleSU.semiBold16(textColor ?? Colors.white),
          backgroundColor:
              isDisabled ? AppColors.disableButtonColor : backgroundColor,
          foregroundColor: textColor,
          // elevation: elevation,
          padding: padding,
          elevation: 0,
          // 🔥 remove shadow
          shadowColor: Colors.transparent,
          // 🔥 make sure no shadow color
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.circular(16.r),
          ),
          side: BorderSide(
            color: isDisabled ? Colors.transparent : borderColor,
            width: borderWidth ?? 1.0,
          ),
          disabledBackgroundColor: disabledBackgroundColor,
        ),
        child:
            isLoading
                ? SizedBox(width: 24.w, height: 24.h, child: AppLoader())
                : child ??
                    Text(
                      text,
                      style:
                          fontStyle ??
                          AppTextStyleSU.semiBold18(textColorFinal),
                    ),
      ),
    );
  }
}
