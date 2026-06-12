import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class BlockUserDialog extends StatelessWidget {
  final String userName;

  const BlockUserDialog({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Block $userName?',
              style: AppTextStyleSU.bold18(AppColors.primaryText),
            ),
            SizedBox(height: 12.h),
            Text(
              'If you block $userName, they will not be able to message or call you through Revun',
              style: AppTextStyleSU.regular16(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    AppLocalizations.of(context).cancel,
                    style: AppTextStyleSU.medium14(AppColors.primaryText),
                  ),
                ),
                SizedBox(width: 8.w),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    AppLocalizations.of(context).chatBlockUserConfirm,
                    style: AppTextStyleSU.medium14(AppColors.errorColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
