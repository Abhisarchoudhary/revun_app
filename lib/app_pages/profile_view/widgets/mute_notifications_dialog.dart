import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Mute message-notifications dialog.
///
/// Returns the chosen mute period label (e.g. `7 days`, `Forever`) when the
/// user taps **Mute**, or `null` when cancelled / dismissed. The Mute action
/// stays disabled until a period is selected.
class MuteNotificationsDialog extends StatefulWidget {
  const MuteNotificationsDialog({super.key});

  static const List<String> options = ['1 day', '7 days', '15 days', 'Forever'];

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      barrierColor: AppColors.primaryText.withValues(alpha: 0.5),
      builder: (_) => const MuteNotificationsDialog(),
    );
  }

  @override
  State<MuteNotificationsDialog> createState() =>
      _MuteNotificationsDialogState();
}

class _MuteNotificationsDialogState extends State<MuteNotificationsDialog> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: const SizedBox.expand(),
          ),
        ),
        Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 345.w,
              padding: EdgeInsets.symmetric(vertical: 24.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      children: [
                        Text(
                          'Mute message notifications',
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.semiBold20(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        Text(
                          'The message notifications will be muted for the '
                          'time period you select.',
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
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      children: [
                        for (
                          int i = 0;
                          i < MuteNotificationsDialog.options.length;
                          i++
                        )
                          _radioRow(MuteNotificationsDialog.options[i], i),
                      ],
                    ),
                  ),
                  20.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Row(
                      children: [
                        Expanded(
                          child: _actionButton(
                            'Cancel',
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                            onTap: () => Navigator.of(context).pop(),
                          ),
                        ),
                        8.horizontalSpace,
                        Expanded(
                          child: _actionButton(
                            'Mute',
                            style: AppTextStyleSU.semiBold16(
                              _selected == null
                                  ? AppColors.buttonDisabledColor
                                  : AppColors.primaryText,
                            ),
                            onTap:
                                _selected == null
                                    ? null
                                    : () => Navigator.of(context).pop(
                                      MuteNotificationsDialog
                                          .options[_selected!],
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _radioRow(String label, int index) {
    final selected = _selected == index;
    return InkWell(
      onTap: () => setState(() => _selected = index),
      child: Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryText, width: 2),
              ),
              child:
                  selected
                      ? Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryText,
                        ),
                      )
                      : null,
            ),
            8.horizontalSpace,
            Expanded(
              child: Text(
                label,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    String text, {
    required TextStyle style,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
  }
}
