import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

import '../theme/app_colors.dart';

class AppCommonTextButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final VoidCallback? onDisablePressed;
  final double? width;
  final double? height;
  final Color? textColor;
  final Color? disabledTextColor;
  final TextStyle? fontStyle;
  final bool isLoading;
  final bool isDisabled;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Widget? child;

  const AppCommonTextButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.onDisablePressed,
    this.width,
    this.height = 48.0,
    this.textColor,
    this.disabledTextColor = AppColors.disableButtonTextColor,
    this.fontStyle,
    this.isLoading = false,
    this.isDisabled = false,
    this.padding,
    this.borderRadius,
    this.child,
  });

  Color get finalTextColor =>
      isDisabled ? disabledTextColor! : (textColor ?? AppColors.newPrimaryColor);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: TextButton(
        onPressed:
        isDisabled ? onDisablePressed : (isLoading ? null : onPressed),
        style: TextButton.styleFrom(
          padding: padding ?? EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          alignment: Alignment.center,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.circular(16.r),
          ),
          foregroundColor: finalTextColor,
          overlayColor: AppColors.primaryColor.withOpacity(0.1),
        ),
        child: isLoading
            ? SizedBox(width: 24.w, height: 24.h, child: AppLoader())
            : child ??
            Text(
              text,
              style: fontStyle ??
                  AppTextStyleSU.semiBold18(finalTextColor),
            ),
      ),
    );
  }
}
