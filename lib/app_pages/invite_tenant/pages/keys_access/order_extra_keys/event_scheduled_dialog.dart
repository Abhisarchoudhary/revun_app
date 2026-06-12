import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_models.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class EventScheduledDialog extends StatelessWidget {
  const EventScheduledDialog({super.key, required this.data});

  final OrderExtraKeysData data;

  static const Color _blue = Color(0xFF176FEB);
  static const Color _primary = Color(0xFF001D3D);

  static const List<String> _weekdaysFull = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String get _startDateLabel {
    final d = data.scheduledDate;
    if (d == null) return '';
    final start = d.subtract(const Duration(days: 1));
    return "${_weekdaysFull[(start.weekday - 1) % 7]}, ${_months[start.month - 1]} ${start.day}, ${start.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontWeight: FontWeight.w700,
                  fontSize: 20.sp,
                  height: 26 / 20,
                ),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).eventScheduledTitlePrefix,
                    style: TextStyle(color: _primary),
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(context).eventScheduledTitleSuffix,
                    style: TextStyle(color: _blue),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Image.asset(
              "assets/images/event_scheduled_keys.png",
              width: 98.w,
              height: 98.h,
            ),
            20.verticalSpace,
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: AppTextStyleSU.regular16(
                  _primary,
                ).copyWith(height: 22 / 16),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).eventScheduledStarting,
                  ),
                  TextSpan(
                    text: _startDateLabel,
                    style: AppTextStyleSU.semiBold16(
                      _primary,
                    ).copyWith(height: 22 / 16),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).eventScheduledReminder,
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            GestureDetector(
              onTap: () => Navigator.pop(context),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Text(
                  AppLocalizations.of(context).done,
                  style: AppTextStyleSU.semiBold16(_blue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
