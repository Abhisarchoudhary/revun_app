import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/models/my_stays/early_access_request.dart';
import 'package:revun/models/my_stays/reserve.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Keys Early Access (Group C) — "Request Early Move-In" form.
/// Figma: node 31030:82906 (Revun-Tenant ▸ My Stays - Current Stay).
///
/// Submitting calls `POST /my-stays/key-access/early-access` via
/// [MyStaysService.requestEarlyAccess]. The resulting PENDING / APPROVED /
/// DECLINED status is shown as a card inside `KeysAccessView`, not here.
class EarlyAccessRequestView extends StatefulWidget {
  final Reserve? reserve;

  const EarlyAccessRequestView({super.key, this.reserve});

  static const String name = 'EarlyAccessRequestView';

  static Route route({Reserve? reserve}) => MaterialPageRoute(
        builder: (_) => EarlyAccessRequestView(reserve: reserve),
        settings: const RouteSettings(name: name),
      );

  @override
  State<EarlyAccessRequestView> createState() => _EarlyAccessRequestViewState();
}

class _EarlyAccessRequestViewState extends State<EarlyAccessRequestView> {
  static const Color _primary = Color(0xFF001D3D);
  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _secondary = Color(0xFF6E7787);
  static const Color _placeholder = Color(0xFF9AA2B0);
  static const Color _border = Color(0xFFF3F4F6);
  static const Color _offWhite = Color(0xFFF9FAFB);

  static const int _reasonMaxLength = 500;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final TextEditingController _reasonController = TextEditingController();
  final FocusNode _reasonFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    // Date defaults to today (Figma shows today's date pre-filled).
    _selectedDate = DateTime.now();
    _reasonController.addListener(() => setState(() {}));
    _reasonFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _reasonFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _reasonFocusNode.removeListener(_onFocusChanged);
    _reasonFocusNode.dispose();
    super.dispose();
  }

  /// "Current move-in date" value derived from the stay (key access time or
  /// move-in date), e.g. "After 9:00 AM April 1, 2026".
  String? get _currentMoveInLabel {
    final accessTime = widget.reserve?.keyAccess?.accessTime;
    if (accessTime != null) {
      return "After ${DateFormat('h:mm a').format(accessTime)} "
          "${DateFormat('MMMM d, yyyy').format(accessTime)}";
    }
    final moveIn = widget.reserve?.moveInDate;
    if (moveIn != null) return DateFormat('MMMM d, yyyy').format(moveIn);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          "Request Early Access",
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      bottomNavigationBar: _isKeyboardVisible
          ? KeyboardToolbar(focusNodes: [_reasonFocusNode])
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                child: AppCommonButton(
                  text: "Submit Request",
                  height: 50.h,
                  isLoading: _submitting,
                  isDisabled: _selectedDate == null,
                  onPressed: _submit,
                ),
              ),
            ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RichText(
                text: TextSpan(
                  style: AppTextStyleSU.bold24(_primary).copyWith(height: 28 / 24),
                  children: [
                    const TextSpan(text: "Request "),
                    TextSpan(text: "Early", style: TextStyle(color: _blue)),
                    const TextSpan(text: " Move-In"),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Enter the new date and time you want to move in, and tell "
                    "us why. Your request will be reviewed before a decision is "
                    "made.",
                    style: AppTextStyleSU.regular16(_secondary)
                        .copyWith(height: 22 / 16),
                  ),
                  32.verticalSpace,
                  _sectionTitle("Requested Move-In Date & Time"),
                  16.verticalSpace,
                  _dateTimeRow(),
                  16.verticalSpace,
                  if (_currentMoveInLabel != null) _currentMoveInPill(),
                  32.verticalSpace,
                  _sectionTitle("Reason for Early Access"),
                  16.verticalSpace,
                  _reasonField(),
                  32.verticalSpace,
                  _importantNotice(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: AppTextStyleSU.bold18(_primary).copyWith(height: 22 / 18),
      );

  Widget _dateTimeRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Time (left, fixed max width 120).
        SizedBox(
          width: 120.w,
          child: _fieldBox(
            onTap: _pickTime,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedTime != null
                      ? _formatTimeHm(_selectedTime!)
                      : "09:00",
                  style: AppTextStyleSU.regular18(
                    _selectedTime != null ? _primary : _placeholder,
                  ),
                ),
                Text(
                  _selectedTime != null ? _formatPeriod(_selectedTime!) : "AM",
                  style: AppTextStyleSU.regular18(
                    _selectedTime != null ? _primary : _placeholder,
                  ),
                ),
              ],
            ),
          ),
        ),
        8.horizontalSpace,
        // Date (right, flexible).
        Expanded(
          child: _fieldBox(
            onTap: _pickDate,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedDate != null
                        ? DateFormat('EEE, MMM dd, yyyy').format(_selectedDate!)
                        : "Select date",
                    style: AppTextStyleSU.regular18(
                      _selectedDate != null ? _primary : _placeholder,
                    ),
                  ),
                ),
                12.horizontalSpace,
                SvgPicture.string(_calendarSvg, width: 24.w, height: 24.w),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _fieldBox({required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 50.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: _border, width: 1.5),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: child,
      ),
    );
  }

  Widget _currentMoveInPill() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: _offWhite,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Text(
            "Current move-in date:",
            style: AppTextStyleSU.regular14(_subtext).copyWith(height: 20 / 14),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              _currentMoveInLabel!,
              style:
                  AppTextStyleSU.semiBold14(_subtext).copyWith(height: 20 / 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reasonField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 120.h,
          decoration: BoxDecoration(
            border: Border.all(color: _border, width: 1.5),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TextField(
            controller: _reasonController,
            focusNode: _reasonFocusNode,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            maxLength: _reasonMaxLength,
            style: AppTextStyleSU.regular16(_primary).copyWith(height: 22 / 16),
            decoration: InputDecoration(
              counterText: "",
              isCollapsed: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
              border: InputBorder.none,
              hintText: "Explain why you are requesting early access",
              hintStyle:
                  AppTextStyleSU.regular16(_placeholder).copyWith(height: 22 / 16),
            ),
          ),
        ),
        6.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            "${_reasonController.text.characters.length}/$_reasonMaxLength characters",
            style: AppTextStyleSU.regular14(_secondary),
          ),
        ),
      ],
    );
  }

  Widget _importantNotice() {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.regular16(_secondary).copyWith(height: 22 / 16),
        children: [
          TextSpan(
            text: "Important notice: ",
            style: AppTextStyleSU.bold16(_secondary).copyWith(height: 22 / 16),
          ),
          const TextSpan(
            text:
                "If approved, your lease, utility accounts, insurance, and any "
                "prorated rent must be updated before keys can be released.",
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- actions

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final moveIn = widget.reserve?.moveInDate;
    final lastDate = (moveIn != null && moveIn.isAfter(now))
        ? moveIn
        : now.add(const Duration(days: 365));
    final initial = _selectedDate ?? now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(lastDate) ? lastDate : initial,
      firstDate: now,
      lastDate: lastDate,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _blue,
            onPrimary: Colors.white,
            onSurface: _primary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _blue,
            onPrimary: Colors.white,
            onSurface: _primary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _submit() async {
    final date = _selectedDate;
    if (date == null || _submitting) return;
    FocusScope.of(context).unfocus();

    final stayId = widget.reserve?.id;
    final requestedTime =
        _selectedTime != null ? _formatTime(_selectedTime!) : null;
    final reason = _reasonController.text.trim();

    setState(() => _submitting = true);

    Map<String, dynamic>? response;
    if (stayId != null && stayId.isNotEmpty) {
      response = await MyStaysService.requestEarlyAccess(
        tenantStayId: stayId,
        requestedMoveInDate: DateFormat('yyyy-MM-dd').format(date),
        requestedTime: requestedTime,
        reason: reason,
      );
    }
    if (!mounted) return;
    setState(() => _submitting = false);

    // Without a stay id we're in placeholder mode; otherwise only proceed on
    // success (BaseService surfaces an error toast on failure).
    if (stayId != null && stayId.isNotEmpty && response == null) return;

    final created = EarlyAccessRequest(
      tenantStayId: stayId,
      status: 'PENDING',
      requestedMoveInDate: date,
      requestedTime: requestedTime,
      reason: reason.isEmpty ? null : reason,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Early access request submitted"),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop(created);
  }

  String _formatTime(TimeOfDay time) =>
      '${_formatTimeHm(time)} ${_formatPeriod(time)}';

  String _formatTimeHm(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    return '${hour.toString().padLeft(2, '0')}:$minute';
  }

  String _formatPeriod(TimeOfDay time) =>
      time.period == DayPeriod.am ? 'AM' : 'PM';

  static const String _calendarSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16 2V4.03519M8 2V4.03498M3 10H21M13 4H11C7.229 4 5.343 4 4.172 5.172C3.001 6.344 3 8.229 3 12V14C3 17.771 3 19.657 4.172 20.828C5.344 21.999 7.229 22 11 22H13C16.771 22 18.657 22 19.828 20.828C20.999 19.656 21 17.771 21 14V12C21 8.229 21 6.343 19.828 5.172C18.656 4.001 16.771 4 13 4Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.996 14H12.004M11.996 18H12.004M15.991 14H16M8 14H8.009M8 18H8.009" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';
}
