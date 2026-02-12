import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class AppCommonOutlineButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final double? height;
  final double borderWidth;
  final Color borderColor;
  final Color? textColor;
  final TextStyle? fontStyle;
  final bool isLoading;
  final bool isDisabled;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Widget? child;

  const AppCommonOutlineButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width,
    this.height = 48.0,
    this.borderWidth = 1.0,
    this.borderColor = AppColors.outlineButtonBorderColor,
    this.textColor,
    this.fontStyle,
    this.isLoading = false,
    this.isDisabled = false,
    this.padding,
    this.borderRadius,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: OutlinedButton(
        onPressed: isDisabled || isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          alignment: Alignment.center,
          fixedSize: Size(width ?? double.infinity, height ?? 48.h),
          textStyle: fontStyle ?? AppTextStyleSU.semiBold16(textColor ?? Colors.white),
          padding: padding,
          side: BorderSide(color: isDisabled ? AppColors.disableButtonColor : borderColor, width: borderWidth),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: borderColor,width: borderWidth),
            borderRadius: borderRadius ?? BorderRadius.circular(8),
          ),
          disabledBackgroundColor: AppColors.lightGrayBorderColor,
        ),
        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: AppLoader(),
              )
            : child ??
                Text(
                  text,
                  style: fontStyle ??
                      AppTextStyleSU.semiBold16(isDisabled ? Colors.white : textColor ?? Colors.black),
                ),
      ),
    );
  }
}
