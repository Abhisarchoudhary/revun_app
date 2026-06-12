import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_models.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/review_event_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key, required this.data});

  final OrderExtraKeysData data;

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _primary = Color(0xFF001D3D);
  static const Color _border = Color(0xFFF3F4F6);
  static const Color _muted = Color(0xFF9AA2B0);

  static const List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const List<String> _times = [
    '9 AM', '9:30 AM', '10 AM', '10:30 AM', '11 AM',
  ];

  late final List<DateTime> _dates = _buildDates();

  List<DateTime> _buildDates() {
    final base = DateTime(2025, 5, 12);
    return List.generate(4, (i) => base.add(Duration(days: i)));
  }

  DateTime _parseTimeOnDate(String label, DateTime date) {
    final parts = label.split(' ');
    final hm = parts[0].split(':');
    var hour = int.tryParse(hm[0]) ?? 0;
    final minute = hm.length > 1 ? (int.tryParse(hm[1]) ?? 0) : 0;
    final isPm = parts.last.toUpperCase() == 'PM';
    if (isPm && hour < 12) hour += 12;
    if (!isPm && hour == 12) hour = 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  @override
  Widget build(BuildContext context) {
    final selDate = widget.data.scheduledDate;
    final selTime = widget.data.scheduledTime;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).orderKeysScheduleTitle,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: 'Helvetica',
                        fontWeight: FontWeight.w700,
                        fontSize: 24.sp,
                        height: 32 / 24,
                      ),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).orderKeysSelectA,
                          style: TextStyle(color: _primary),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).orderKeysDate,
                          style: TextStyle(color: _blue),
                        ),
                      ],
                    ),
                  ),
                  12.verticalSpace,
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.regular16(_subtext)
                          .copyWith(height: 22 / 16),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).orderKeysChooseDateTime,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).orderKeysAllTimesLocalZone,
                          style: AppTextStyleSU.semiBold16(_primary)
                              .copyWith(height: 22 / 16),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  Center(
                    child: Text(
                      "${_months[_dates.first.month - 1]} ${_dates.first.year}",
                      style: AppTextStyleSU.semiBold16(_primary),
                    ),
                  ),
                  16.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _dates.map((d) => _dateTile(d)).toList(),
                  ),
                  if (selDate != null) ...[
                    32.verticalSpace,
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontFamily: 'Helvetica',
                          fontWeight: FontWeight.w700,
                          fontSize: 24.sp,
                          height: 32 / 24,
                        ),
                        children: [
                          TextSpan(
                            text: AppLocalizations.of(context).orderKeysPickA,
                            style: TextStyle(color: _primary),
                          ),
                          TextSpan(
                            text: AppLocalizations.of(context).orderKeysTime,
                            style: TextStyle(color: _blue),
                          ),
                        ],
                      ),
                    ),
                    16.verticalSpace,
                    ..._times.map(
                      (t) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: _timeTile(t),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          _bottom(canNext: selDate != null && selTime != null),
        ],
      ),
    );
  }

  Widget _dateTile(DateTime d) {
    final selected =
        widget.data.scheduledDate != null &&
        widget.data.scheduledDate!.day == d.day;
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.data.scheduledDate = d;
          widget.data.scheduledTime = null;
        });
        context.read<EventSchedulingCubit>().selectDate(d);
        context.read<EventSchedulingCubit>().selectTimeSlot(null);
      },
      child: Container(
        width: 70.w,
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: selected ? _blue : _border,
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            Text(
              _weekdays[(d.weekday - 1) % 7],
              style: AppTextStyleSU.semiBold16(_primary),
            ),
            6.verticalSpace,
            Text(
              "${d.day}",
              style: AppTextStyleSU.semiBold16(_primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeTile(String time) {
    final selected = widget.data.scheduledTime == time;
    return GestureDetector(
      onTap: () {
        setState(() => widget.data.scheduledTime = time);
        final date = widget.data.scheduledDate;
        if (date != null) {
          context.read<EventSchedulingCubit>().selectTimeSlot(
            _parseTimeOnDate(time, date),
          );
        }
      },
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              selected
                  ? _blue.withValues(alpha: 0.04)
                  : Colors.white,
          border: Border.all(
            color: selected ? _blue : _border,
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          time,
          style: AppTextStyleSU.semiBold16(
            selected ? _blue : _primary,
          ),
        ),
      ),
    );
  }

  Widget _bottom({required bool canNext}) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap:
              canNext
                  ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => ReviewEventView(data: widget.data),
                      ),
                    );
                  }
                  : null,
          child: Container(
            height: 50.h,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: canNext ? _blue : _border,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              AppLocalizations.of(context).next,
              style: AppTextStyleSU.semiBold18(
                canNext ? Colors.white : _muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
