import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AutoPayCurrentDuesDialog extends StatelessWidget {
  const AutoPayCurrentDuesDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppLocalizations.of(context).autopayCurrentDuesTitle,
      barrierColor: AppColors.primaryColor.withOpacity(0.5),
      pageBuilder: (_, __, ___) => const AutoPayCurrentDuesDialog(),
      transitionBuilder: (_, animation, __, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 4 * animation.value,
            sigmaY: 4 * animation.value,
          ),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(context).autopayCurrentDuesQuestion,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.bold(AppColors.primaryText, 20),
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).autopayCurrentDuesMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.2),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(false),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Text(
                          AppLocalizations.of(context).cancel,
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(true),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Text(
                          AppLocalizations.of(context).autopayPay,
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.semiBold16(
                            const Color(0xFF5EA500),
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
      ),
    );
  }
}
