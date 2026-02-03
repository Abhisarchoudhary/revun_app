import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class CustomConfirmDialog extends StatelessWidget {
  final String title;
  final String description;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final String confirmText;
  final String? cancelText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final bool showSpace;

  const CustomConfirmDialog({
    super.key,
    required this.title,
    required this.description,
    this.titleStyle,
    this.descriptionStyle,
    required this.confirmText,
    required this.onConfirm,
    this.cancelText,
    this.onCancel,
    this.showSpace = true,
  });

  @override
  Widget build(BuildContext context) {
    final showCancel = cancelText != null && onCancel != null;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 16.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style:
                    titleStyle ??
                    AppTextStyleSU.semiBold20(AppColors.textBlackColor),
                textAlign: TextAlign.center,
              ),
              24.verticalSpace,
              Text(
                description,
                style:
                    descriptionStyle ??
                    AppTextStyleSU.regular16(AppColors.textBlackColor),
                textAlign: TextAlign.center,
              ),
              if (showSpace) 21.verticalSpace,
              showCancel
                  ? Row(
                    children: [
                      Expanded(
                        child: AppCommonTextButton(text: cancelText!, onPressed: onCancel!,fontStyle: AppTextStyleSU.regular18(AppColors.primaryText),),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: AppCommonTextButton(text: confirmText, onPressed: onConfirm),
                      ),
                    ],
                  )
                  : Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppCommonTextButton(text: confirmText, onPressed: onConfirm),
                    ],
                  ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     if (showCancel) ...[
              //       OutlinedButton(
              //         style: OutlinedButton.styleFrom(
              //           foregroundColor: const Color(0xFF001C3D),
              //           side: const BorderSide(color: Color(0xFF001C3D)),
              //           shape: RoundedRectangleBorder(
              //             borderRadius: BorderRadius.circular(12),
              //           ),
              //           padding: const EdgeInsets.symmetric(
              //             horizontal: 24, vertical: 12,
              //           ),
              //         ),
              //         onPressed: onCancel,
              //         child: Text(cancelText!),
              //       ),
              //       16.horizontalSpace,
              //     ],
              //     ElevatedButton(
              //       style: ElevatedButton.styleFrom(
              //         backgroundColor: const Color(0xFF001C3D),
              //         foregroundColor: Colors.white,
              //         padding: const EdgeInsets.symmetric(
              //           horizontal: 24, vertical: 12,
              //         ),
              //         shape: RoundedRectangleBorder(
              //           borderRadius: BorderRadius.circular(12),
              //         ),
              //       ),
              //       onPressed: onConfirm,
              //       child: Text(confirmText),
              //     ),
              //   ],
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
