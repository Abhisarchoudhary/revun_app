import 'package:flutter/material.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

import '../theme/app_colors.dart';

class AppCommonButtonContainer extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final double? borderWidth;
  final double? height;
  final Color? backgroundColor;
  final Color? textColor;
  final TextStyle? fontStyle;
  final Color? borderColor;
  final bool isLoading;
  final bool isDisabled;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Widget? child;
  final Widget? prefixIcon;
  final EdgeInsetsGeometry? prefixIconPadding;

  const AppCommonButtonContainer({
    super.key,
    required this.text,
    required this.onPressed,
    this.width,
    this.borderWidth = 1.0,
    this.height = 48.0,
    this.backgroundColor,
    this.textColor,
    this.borderColor = AppColors.textWhiteColor,
    this.fontStyle,
    this.isLoading = false,
    this.isDisabled = false,
    this.padding,
    this.borderRadius,
    this.child,
    this.prefixIcon,
    this.prefixIconPadding,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(8);

    return SizedBox(
      width: width,
      height: height,
      child: InkWell(
        borderRadius: effectiveBorderRadius,
        onTap: isDisabled || isLoading ? null : onPressed,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color:
                isDisabled
                    ? AppColors.disableButtonColor
                    : backgroundColor ?? Theme.of(context).primaryColor,
            border: Border.all(
              color: borderColor ?? AppColors.textWhiteColor,
              width: borderWidth ?? 1.0,
            ),
            borderRadius: effectiveBorderRadius,
          ),
          alignment: Alignment.center,
          child:
              isLoading
                  ? SizedBox(width: 24, height: 24, child: AppLoader())
                  : child ??
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (prefixIcon != null) ...[
                            Padding(
                              padding:
                                  prefixIconPadding ??
                                  EdgeInsets.symmetric(horizontal: 10),
                              child: prefixIcon!,
                            ),
                          ],
                          Text(
                            text,
                            style:
                                fontStyle ??
                                AppTextStyleSU.semiBold16(
                                  isDisabled
                                      ? AppColors.disableButtonTextColor
                                      : textColor ?? Colors.white,
                                ),
                          ),
                        ],
                      ),
        ),
      ),
    );
  }
}
