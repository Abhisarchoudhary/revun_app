import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ConfirmationDialog extends StatelessWidget {
  final String firstName;
  final String middleName;
  final String surname;
  final String gender;
  final int age;
  final VoidCallback onEdit;
  final VoidCallback onConfirm;
  final VoidCallback onClose;

  const ConfirmationDialog({
    super.key,
    required this.firstName,
    required this.middleName,
    required this.surname,
    required this.gender,
    required this.age,
    required this.onEdit,
    required this.onConfirm,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 14.w),
      backgroundColor: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).confirmationDialogTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: ClipOval(
                    // ensures blur stays circular
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: 2.13, // horizontal blur
                        sigmaY: 2.13, // vertical blur
                      ),
                      child: Container(
                        height: 24.h,
                        width: 24.h,
                        decoration: BoxDecoration(
                          color: const Color(0x4D001D3D), // #001D3D4D
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: AppColors.textWhiteColor,
                          size: 20.h,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          8.verticalSpace,
          // Content
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                Text(
                  AppLocalizations.of(context).confirmationDialogReviewInfo,
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 20 / 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).confirmationDialogOnce,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                          textHeight: 20 / 16,
                        ),
                      ),
                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).confirmationDialogConfirmed,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryText,
                          textHeight: 20 / 16,
                        ),
                      ),
                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).confirmationDialogCannotEdit,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                          textHeight: 20 / 16,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                8.verticalSpace,
              ],
            ),
          ),

          // Action buttons
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      height: 48.h,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primaryColor),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context).confirmationDialogEdit,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                16.horizontalSpace,
                Expanded(
                  child: GestureDetector(
                    onTap: onConfirm,
                    child: Container(
                      height: 48.h,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context).confirm,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
