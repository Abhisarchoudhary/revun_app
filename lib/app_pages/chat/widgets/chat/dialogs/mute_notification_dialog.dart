import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

enum MuteDuration {
  oneDay(Duration(days: 1), '1 day'),
  sevenDays(Duration(days: 7), '7 days'),
  fifteenDays(Duration(days: 15), '15 days'),
  forever(null, 'Forever');

  final Duration? duration;
  final String label;
  const MuteDuration(this.duration, this.label);
}

class MuteNotificationDialog extends StatefulWidget {
  const MuteNotificationDialog({super.key});

  @override
  State<MuteNotificationDialog> createState() => _MuteNotificationDialogState();
}

class _MuteNotificationDialogState extends State<MuteNotificationDialog> {
  MuteDuration? _selected;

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
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Center(
              child: Text(
                'Mute message notifications',
                style: AppTextStyleSU.bold18(AppColors.primaryText),
              ),
            ),
            SizedBox(height: 8.h),
            Center(
              child: Text(
                'The message notifications will be muted for the time period you select.',
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
            ...MuteDuration.values.map((option) => _buildOption(option)),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: AppTextStyleSU.medium14(AppColors.primaryText),
                  ),
                ),
                SizedBox(width: 8.w),
                TextButton(
                  onPressed:
                      _selected != null
                          ? () => Navigator.pop(context, _selected)
                          : null,
                  child: Text(
                    'Mute',
                    style: AppTextStyleSU.medium14(
                      _selected != null
                          ? AppColors.primaryColor
                          : AppColors.disableButtonTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(MuteDuration option) {
    final isSelected = _selected == option;
    return InkWell(
      onTap: () => setState(() => _selected = option),
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      isSelected
                          ? AppColors.primaryColor
                          : AppColors.secondaryText,
                  width: isSelected ? 6.w : 1.5.w,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              option.label,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }
}
