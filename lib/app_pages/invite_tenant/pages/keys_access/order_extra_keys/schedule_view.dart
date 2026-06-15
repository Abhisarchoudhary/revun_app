import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_models.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/review_event_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_slots.dart';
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

  bool _loading = true;
  String? _error;
  List<AvailableDate> _dates = [];

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  Future<void> _loadSlots() async {
    final propertyId = widget.data.propertyId;
    if (propertyId == null || propertyId.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'No property selected.';
      });
      return;
    }
    try {
      final res = await TourAndTaskServices.fetchTourSlots(propertyId);
      final list = res?.data?.availableDatesList ?? [];
      if (!mounted) return;
      setState(() {
        _dates = list;
        _loading = false;
        _error = res?.success == false
            ? (res?.error?.message ?? 'Unable to load available slots.')
            : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Unable to load available slots.';
      });
    }
  }

  /// The currently selected [AvailableDate] (by calendar day), if any.
  AvailableDate? get _selectedDate {
    final sel = widget.data.scheduledDate;
    if (sel == null) return null;
    for (final d in _dates) {
      final date = d.availableDate;
      if (date != null &&
          date.year == sel.year &&
          date.month == sel.month &&
          date.day == sel.day) {
        return d;
      }
    }
    return null;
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
          Expanded(child: _content(selDate)),
          _bottom(canNext: selDate != null && selTime != null),
        ],
      ),
    );
  }

  Widget _content(DateTime? selDate) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: _blue),
      );
    }
    if (_dates.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Text(
            _error ?? 'No available slots at the moment.',
            textAlign: TextAlign.center,
            style: AppTextStyleSU.regular16(_subtext),
          ),
        ),
      );
    }

    final firstDate = _dates.first.availableDate;
    return SingleChildScrollView(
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
              style: AppTextStyleSU.regular16(_subtext).copyWith(height: 22 / 16),
              children: [
                TextSpan(
                  text: AppLocalizations.of(context).orderKeysChooseDateTime,
                ),
                TextSpan(
                  text: AppLocalizations.of(context).orderKeysAllTimesLocalZone,
                  style: AppTextStyleSU.semiBold16(_primary)
                      .copyWith(height: 22 / 16),
                ),
              ],
            ),
          ),
          24.verticalSpace,
          if (firstDate != null)
            Center(
              child: Text(
                "${_months[firstDate.month - 1]} ${firstDate.year}",
                style: AppTextStyleSU.semiBold16(_primary),
              ),
            ),
          16.verticalSpace,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final d in _dates) ...[
                  _dateTile(d),
                  if (d != _dates.last) 12.horizontalSpace,
                ],
              ],
            ),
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
            ..._buildTimeTiles(),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildTimeTiles() {
    final slots = _selectedDate?.availableTimeSlotsList ?? [];
    if (slots.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Text(
            'No time slots available for this date.',
            style: AppTextStyleSU.regular16(_subtext),
          ),
        ),
      ];
    }
    return slots
        .map(
          (s) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _timeTile(s),
          ),
        )
        .toList();
  }

  Widget _dateTile(AvailableDate d) {
    final date = d.availableDate;
    final sel = widget.data.scheduledDate;
    final selected = date != null &&
        sel != null &&
        date.year == sel.year &&
        date.month == sel.month &&
        date.day == sel.day;
    final weekday = (d.dayNameOfWeek != null && d.dayNameOfWeek!.isNotEmpty)
        ? d.dayNameOfWeek!
        : (date != null ? _weekdays[(date.weekday - 1) % 7] : '');
    return GestureDetector(
      onTap: date == null
          ? null
          : () {
              setState(() {
                widget.data.scheduledDate = date;
                widget.data.scheduledTime = null;
              });
              context.read<EventSchedulingCubit>().selectDate(date);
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
            Text(weekday, style: AppTextStyleSU.semiBold16(_primary)),
            6.verticalSpace,
            Text(
              date != null ? "${date.day}" : '',
              style: AppTextStyleSU.semiBold16(_primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeTile(AvailableTimeSlot slot) {
    final label = (slot.formattedTimeDisplay != null &&
            slot.formattedTimeDisplay!.isNotEmpty)
        ? slot.formattedTimeDisplay!
        : (slot.slotStartTime ?? '');
    final selected = widget.data.scheduledTime == label;
    return GestureDetector(
      onTap: () {
        setState(() => widget.data.scheduledTime = label);
        if (slot.slotDatetime != null) {
          context
              .read<EventSchedulingCubit>()
              .selectTimeSlot(slot.slotDatetime);
        }
      },
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _blue.withValues(alpha: 0.04) : Colors.white,
          border: Border.all(
            color: selected ? _blue : _border,
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          label,
          style: AppTextStyleSU.semiBold16(selected ? _blue : _primary),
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
          onTap: canNext
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewEventView(data: widget.data),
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
