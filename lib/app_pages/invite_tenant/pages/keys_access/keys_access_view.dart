import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/models/my_stays/early_access_request.dart';
import 'package:revun/models/my_stays/key_access.dart';
import 'package:revun/models/my_stays/reserve.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/early_access/early_access_request_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/key_retrieval_checklist_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/keys_list_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/keys_photos_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/lockbox_detail_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/event_scheduled_dialog.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_intro_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_models.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_lockbox/order_lockbox_intro_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/report_issue/report_issue_view.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_screen.dart';
import 'package:revun/app_pages/my_stays/view/transaction_details.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

enum KeysAccessState { locked, blurredCode, revealedCode, retrieved }

class KeysAccessView extends StatefulWidget {
  final KeysAccessState initialState;
  final Reserve? reserve;

  const KeysAccessView(this.initialState, {this.reserve, super.key});

  static final name = "KeysAccessView";

  static Route route({
    KeysAccessState initialState = KeysAccessState.locked,
    Reserve? reserve,
  }) =>
      MaterialPageRoute(
        builder: (_) => KeysAccessView(initialState, reserve: reserve),
        settings: RouteSettings(name: KeysAccessView.name),
      );

  @override
  State<KeysAccessView> createState() => _KeysAccessViewState();
}

class _KeysAccessViewState extends State<KeysAccessView> {
  late KeysAccessState _state;

  /// An early-access request submitted in this session (shown immediately as a
  /// pending card without re-fetching the reserve).
  EarlyAccessRequest? _localEarlyAccess;

  /// Set when the user dismisses a declined early-access card.
  bool _earlyAccessDismissed = false;

  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _primary = Color(0xFF001D3D);
  static const Color _border = Color(0xFFF3F4F6);
  static const Color _muted = Color(0xFF9AA2B0);
  static const Color _iconBg = Color(0xFFF6F7F8);
  static const Color _offWhite = Color(0xFFF9FAFB);
  static const Color _pendingFg = Color(0xFFF0B100);
  static const Color _redBg = Color(0x0AEB1C26);
  static const Color _red = Color(0xFFEB1C26);

  ReservePropertyKeys? get _propertyKeys =>
      widget.reserve?.property?.propertyKeysEnhanced;

  /// Per-stay key access record (lockbox info, retrieved keys, deadline, media).
  KeyAccess? get _keyAccess => widget.reserve?.keyAccess;

  KeyLockbox? get _lockbox => _keyAccess?.lockbox;

  /// Lockbox code — prefers the per-stay key access record, then the property
  /// keys, then the design placeholder when the backend hasn't provided one.
  List<String> get _lockboxCode {
    final code = _lockbox?.lockboxCode ?? _propertyKeys?.lockboxCode;
    if (code != null && code.isNotEmpty) return code.split('');
    return const ['4', '9', '2', '1'];
  }

  String get _lockboxNumberLabel {
    final number = _lockbox?.lockboxNumber;
    if (number != null && number.isNotEmpty) return "Lockbox Number $number";
    return "Lockbox Number #13233";
  }

  String get _lockboxLocationLabel {
    final location = _lockbox?.lockboxLocation;
    if (location != null && location.isNotEmpty) return location;
    return "Building Entrance • East Side Wall";
  }

  int get _keysCount {
    if (_state == KeysAccessState.retrieved) {
      final retrieved = _keyAccess?.totalKeysRetrieved ?? 0;
      if (retrieved > 0) return retrieved;
    }
    final count = _propertyKeys?.totalKeysCount ?? 0;
    if (count > 0) return count;
    return _propertyKeys?.totalKeySets ?? 12;
  }

  String? get _accessDateLabel {
    final accessTime = _keyAccess?.accessTime;
    if (accessTime != null) {
      return "After ${DateFormat('h:mm a').format(accessTime)} "
          "${DateFormat('MMMM d, yyyy').format(accessTime)}";
    }
    final date = widget.reserve?.property?.availableDate ??
        widget.reserve?.moveInDate;
    if (date == null) return null;
    return "After ${DateFormat('MMMM d, yyyy').format(date)}";
  }

  String get _returnDeadlineLabel {
    final deadline = _keyAccess?.returnDeadline;
    if (deadline != null) {
      return DateFormat('h:mm a, MMMM d, yyyy').format(deadline);
    }
    return "12:00 PM, April 30, 2027";
  }

  String? get _propertyAddress {
    final property = widget.reserve?.property;
    if (property == null) return null;
    final parts = [
      property.streetAddress ?? property.address,
      property.city,
      property.province,
    ].whereType<String>().where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  num get _keyDepositAmount => widget.reserve?.lease?.keyDeposit ?? 250;

  num get _firstMonthAmount =>
      widget.reserve?.lease?.firstMonthRent ??
      widget.reserve?.lease?.monthlyRent ??
      widget.reserve?.monthlyRent ??
      2400;

  num get _lastMonthAmount =>
      widget.reserve?.lease?.lastMonthRent ??
      widget.reserve?.lease?.monthlyRent ??
      widget.reserve?.monthlyRent ??
      2400;

  String _money(num value) => "\$${NumberFormat('#,##0.00').format(value)}";

  @override
  void initState() {
    _state = _resolveInitialState();
    super.initState();
  }

  /// Derives the screen state from the per-stay key access record when present
  /// (so the screen reflects backend state), falling back to the caller-provided
  /// [KeysAccessView.initialState] when there's no key access data yet.
  KeysAccessState _resolveInitialState() {
    final keyAccess = widget.reserve?.keyAccess;
    if (keyAccess?.status == null) return widget.initialState;
    if (keyAccess!.isRetrieved || keyAccess.isReturned) {
      return KeysAccessState.retrieved;
    }
    if (keyAccess.isGranted) return KeysAccessState.blurredCode;
    return widget.initialState;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).keysAccessTitle,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
        actions:
            _state == KeysAccessState.locked
                ? null
                : [
                  Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: IconButton(
                      onPressed: () => _showMenu(context),
                      icon: Icon(Icons.more_vert, color: _primary, size: 24.w),
                    ),
                  ),
                ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _topSection(),
                  if (_latestEarlyAccess != null && !_earlyAccessDismissed) ...[
                    24.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _earlyAccessCard(_latestEarlyAccess!),
                    ),
                  ],
                  if (_state == KeysAccessState.locked) ...[
                    24.verticalSpace,
                    _paymentRequirements(),
                  ] else if (_state == KeysAccessState.retrieved) ...[
                    24.verticalSpace,
                    _extraKeyCard(),
                  ] else ...[
                    24.verticalSpace,
                    _lockboxCodeSection(),
                    24.verticalSpace,
                    _lockboxLocation(),
                    24.verticalSpace,
                    if (_state == KeysAccessState.revealedCode) ...[
                      _photosStrip(),
                      24.verticalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _importantNote(),
                      ),
                      16.verticalSpace,
                      _extraKeyCard(),
                    ],
                  ],
                ],
              ),
            ),
          ),
          _bottomCta(),
        ],
      ),
    );
  }

  Widget _topSection() {
    final granted = _state != KeysAccessState.locked;
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'Helvetica',
                      fontWeight: FontWeight.w700,
                      fontSize: 24.sp,
                      height: 32 / 24,
                    ),
                    children:
                        granted
                            ? [
                              TextSpan(
                                text: AppLocalizations.of(context).keysAccessGrantedHeadingPrefix,
                                style: TextStyle(color: _primary),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context).keysAccessGrantedHeadingHighlight,
                                style: TextStyle(color: _blue),
                              ),
                            ]
                            : [
                              TextSpan(
                                text: AppLocalizations.of(context).keysAccessPreMoveInHeadingPrefix,
                                style: TextStyle(color: _primary),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context).keysAccessPreMoveInHeadingHighlight,
                                style: TextStyle(color: _blue),
                              ),
                            ],
                  ),
                ),
              ),
              10.horizontalSpace,
              _statusIcon(granted: granted),
            ],
          ),
          12.verticalSpace,
          if (_state == KeysAccessState.locked)
            Text(
              AppLocalizations.of(context).keysAccessLockedSubtitle,
              style: AppTextStyleSU.regular16(
                _subtext,
              ).copyWith(height: 22 / 16),
            )
          else if (_state == KeysAccessState.retrieved) ...[
            _kvRow(
              AppLocalizations.of(context).keysAccessKeyStatusLabel,
              AppLocalizations.of(context).keysAccessKeyStatusRetrieved,
            ),
            _kvRow(
              AppLocalizations.of(context).keysAccessReturnDeadlineLabel,
              _returnDeadlineLabel,
            ),
          ] else
            _kvRow(
              AppLocalizations.of(context).keysAccessAccessTimeLabel,
              _accessDateLabel ?? "After 9:00 AM April 1, 2026",
            ),
          if (granted) ...[
            12.verticalSpace,
            _keysIncludedPill(
              label:
                  _state == KeysAccessState.retrieved
                      ? AppLocalizations.of(context).keysAccessKeysRetrievedPill
                      : AppLocalizations.of(context).keysAccessKeysIncludedPill,
              count: _keysCount,
              showBg: true,
              onTap: _openKeysList,
            ),
            if (_state == KeysAccessState.retrieved) ...[
              4.verticalSpace,
              _keysIncludedPill(
                label: AppLocalizations.of(context).keysAccessLockboxDetailPill,
                count: null,
                showBg: false,
                onTap: _openLockboxDetail,
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _statusIcon({required bool granted}) {
    return SvgPicture.string(
      granted
          ? '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<mask id="path-1-inside-1_30907_22157" fill="white">
<path d="M0 20C0 8.95431 8.95431 0 20 0C31.0457 0 40 8.95431 40 20C40 31.0457 31.0457 40 20 40C8.95431 40 0 31.0457 0 20Z"/>
</mask>
<path d="M0 20C0 8.95431 8.95431 0 20 0C31.0457 0 40 8.95431 40 20C40 31.0457 31.0457 40 20 40C8.95431 40 0 31.0457 0 20Z" fill="#176FEB" fill-opacity="0.04"/>
<path d="M0 20M40 20M40 20M0 20M20 0M40 20M20 40M0 20M20 40V38.4C9.83796 38.4 1.6 30.162 1.6 20H0H-1.6C-1.6 31.9293 8.07065 41.6 20 41.6V40ZM40 20H38.4C38.4 30.162 30.162 38.4 20 38.4V40V41.6C31.9293 41.6 41.6 31.9293 41.6 20H40ZM20 0V1.6C30.162 1.6 38.4 9.83796 38.4 20H40H41.6C41.6 8.07065 31.9293 -1.6 20 -1.6V0ZM20 0V-1.6C8.07065 -1.6 -1.6 8.07065 -1.6 20H0H1.6C1.6 9.83796 9.83796 1.6 20 1.6V0Z" fill="#6A7282" mask="url(#path-1-inside-1_30907_22157)"/>
<path d="M20 24.5V22.5" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round"/>
<path d="M12.268 26.8451C12.493 28.5151 13.876 29.8241 15.56 29.9011C16.976 29.9661 18.415 30.0001 20 30.0001C21.585 30.0001 23.024 29.9661 24.44 29.9001C26.124 29.8241 27.507 28.5151 27.732 26.8451C27.879 25.7551 28 24.6381 28 23.5001C28 22.3621 27.879 21.2451 27.732 20.1551C27.507 18.4851 26.124 17.1761 24.44 17.0991C22.961 17.0315 21.4806 16.9985 20 17.0001C18.415 17.0001 16.976 17.0341 15.56 17.1001C13.876 17.1761 12.493 18.4851 12.268 20.1551C12.12 21.2451 12 22.3621 12 23.5001C12 24.6381 12.121 25.7551 12.268 26.8451Z" stroke="#6A7282" stroke-width="1.5"/>
<path d="M15.5 17V14.5C15.5 13.3065 15.9741 12.1619 16.818 11.318C17.6619 10.4741 18.8065 10 20 10C21.96 10 23.5 11.5 24 13" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''
          : '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<mask id="path-1-inside-1_30907_21950" fill="white">
<path d="M0 20C0 8.95431 8.95431 0 20 0C31.0457 0 40 8.95431 40 20C40 31.0457 31.0457 40 20 40C8.95431 40 0 31.0457 0 20Z"/>
</mask>
<path d="M0 20C0 8.95431 8.95431 0 20 0C31.0457 0 40 8.95431 40 20C40 31.0457 31.0457 40 20 40C8.95431 40 0 31.0457 0 20Z" fill="#F6F7F8"/>
<path d="M0 20M40 20M40 20M0 20M20 0M40 20M20 40M0 20M20 40V38.4C9.83796 38.4 1.6 30.162 1.6 20H0H-1.6C-1.6 31.9293 8.07065 41.6 20 41.6V40ZM40 20H38.4C38.4 30.162 30.162 38.4 20 38.4V40V41.6C31.9293 41.6 41.6 31.9293 41.6 20H40ZM20 0V1.6C30.162 1.6 38.4 9.83796 38.4 20H40H41.6C41.6 8.07065 31.9293 -1.6 20 -1.6V0ZM20 0V-1.6C8.07065 -1.6 -1.6 8.07065 -1.6 20H0H1.6C1.6 9.83796 9.83796 1.6 20 1.6V0Z" fill="#99A1AF" mask="url(#path-1-inside-1_30907_21950)"/>
<path d="M20 24.5V22.5" stroke="#99A1AF" stroke-width="1.5" stroke-linecap="round"/>
<path d="M12.268 26.8451C12.493 28.5151 13.876 29.8241 15.56 29.9011C16.976 29.9661 18.415 30.0001 20 30.0001C21.585 30.0001 23.024 29.9661 24.44 29.9001C26.124 29.8241 27.507 28.5151 27.732 26.8451C27.879 25.7551 28 24.6381 28 23.5001C28 22.3621 27.879 21.2451 27.732 20.1551C27.507 18.4851 26.124 17.1761 24.44 17.0991C22.961 17.0315 21.4806 16.9985 20 17.0001C18.415 17.0001 16.976 17.0341 15.56 17.1001C13.876 17.1761 12.493 18.4851 12.268 20.1551C12.12 21.2451 12 22.3621 12 23.5001C12 24.6381 12.121 25.7551 12.268 26.8451Z" stroke="#99A1AF" stroke-width="1.5"/>
<path d="M15.5 17V14.5C15.5 13.3065 15.9741 12.1619 16.818 11.318C17.6619 10.4741 18.8065 10 20 10C21.1935 10 22.3381 10.4741 23.182 11.318C24.0259 12.1619 24.5 13.3065 24.5 14.5V17" stroke="#99A1AF" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      colorFilter:
          granted
              ? ColorFilter.mode(AppColors.newPrimaryColor, BlendMode.srcIn)
              : null,
    );
  }

  Widget _kvRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular16(
                _subtext,
              ).copyWith(height: 22 / 16),
            ),
          ),
          10.horizontalSpace,
          Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyleSU.regular16(_primary).copyWith(height: 22 / 16),
          ),
        ],
      ),
    );
  }

  Widget _keysIncludedPill({
    required String label,
    required int? count,
    required bool showBg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40.h,
        padding: EdgeInsets.fromLTRB(12.w, 0, 4.w, 0),
        decoration: BoxDecoration(
          color: showBg ? _blue.withValues(alpha: 0.04) : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: AppTextStyleSU.regular16(_primary)),
            ),
            if (count != null) ...[
              SizedBox(
                width: 32.w,
                child: Text(
                  "$count",
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular16(_blue),
                ),
              ),
              8.horizontalSpace,
            ],
            Icon(Icons.chevron_right, size: 24.w, color: _primary),
          ],
        ),
      ),
    );
  }

  Widget _paymentRequirements() {
    final items = [
      _PaymentReqItem(
        title: AppLocalizations.of(context).keysAccessFirstMonthRent,
        amount: _money(_firstMonthAmount),
        status: _PaymentReqStatus.paid,
      ),
      _PaymentReqItem(
        title: AppLocalizations.of(context).keysAccessLastMonthRent,
        amount: _money(_lastMonthAmount),
        status: _PaymentReqStatus.paid,
        isCurrent: true,
      ),
      _PaymentReqItem(
        title: AppLocalizations.of(context).keysAccessKeyDeposit,
        amount: _money(_keyDepositAmount),
        status: _PaymentReqStatus.pending,
      ),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).keysAccessPaymentRequirementsTitle,
            style: AppTextStyleSU.semiBold20(_primary),
          ),
          16.verticalSpace,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: _border, width: 1.5),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 21.w,
                  top: 22.w,
                  bottom: 22.w,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFF6F7F8),
                          Color(0xFF005CE6),
                          Color(0xFFF6F7F8),
                          Color(0xFFF6F7F8),
                        ],
                        stops: _gradientStops(items),
                      ),
                    ),
                  ),
                ),
                Column(
                  children: List.generate(items.length, (i) {
                    return _paymentReqRow(
                      items[i],
                      isLast: i == items.length - 1,
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<double> _gradientStops(List<_PaymentReqItem> items) {
    final divisor = (items.length - 1).clamp(1, 999);
    int lastPaid = -1;
    for (var i = 0; i < items.length; i++) {
      if (items[i].status == _PaymentReqStatus.paid) lastPaid = i;
    }
    if (lastPaid < 0) lastPaid = 0;
    final cut = (lastPaid / divisor).clamp(0.0, 1.0).toDouble();
    return [0.0, cut, cut, 1.0];
  }

  Widget _paymentReqRow(_PaymentReqItem item, {required bool isLast}) {
    final paid = item.status == _PaymentReqStatus.paid;
    final isCurrent =
        item.status == _PaymentReqStatus.paid && item.isCurrent;
    final pending = item.status == _PaymentReqStatus.pending;

    final iconBg =
        isCurrent
            ? _blue
            : paid
            ? _offWhite
            : _iconBg;
    final iconColor = isCurrent ? Colors.white : _primary;
    final iconData =
        paid
            ? '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 3.33801C15.4806 2.45874 13.7555 1.99712 12 2.00001C6.477 2.00001 2 6.47701 2 12C2 17.523 6.477 22 12 22C17.523 22 22 17.523 22 12C21.9987 11.3133 21.932 10.6467 21.8 10" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
<path d="M8 12.5C8 12.5 9.5 12.5 11.5 16C11.5 16 17.059 6.833 22 5" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''
            : '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 22C17.5228 22 22 17.5228 22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22Z" stroke="#E5E7EB" stroke-width="1.5"/>
<path d="M12 8V12L14 14" stroke="#E5E7EB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
    final titleColor = pending ? _muted : _primary;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 32.h),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: SvgPicture.string(
              iconData,
              colorFilter:
                  pending ? null : ColorFilter.mode(iconColor, BlendMode.srcIn),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppTextStyleSU.regular16(titleColor)),
                6.verticalSpace,
                Text(
                  item.amount,
                  style: AppTextStyleSU.regular14(pending ? _muted : _subtext),
                ),
              ],
            ),
          ),
          _statusBadge(item.status),
        ],
      ),
    );
  }

  Widget _statusBadge(_PaymentReqStatus status) {
    if (status == _PaymentReqStatus.paid) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: _blue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          AppLocalizations.of(context).keysAccessStatusPaid,
          style: AppTextStyleSU.semiBold12(_blue),
        ),
      );
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _pendingFg.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Text(
        AppLocalizations.of(context).keysAccessStatusPending,
        style: AppTextStyleSU.semiBold12(_pendingFg),
      ),
    );
  }

  Widget _lockboxCodeSection() {
    final blurred = _state == KeysAccessState.blurredCode;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).keysAccessLockboxCodeTitle,
            style: AppTextStyleSU.semiBold20(_primary),
          ),
          10.verticalSpace,
          Text(
            _lockboxNumberLabel,
            style: AppTextStyleSU.regular16(_subtext),
          ),
          16.verticalSpace,
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: _border, width: 1.5),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                _codeRow(blurred: blurred),
                16.verticalSpace,
                Text(
                  blurred
                      ? AppLocalizations.of(context).keysAccessCodeBlurredHint
                      : AppLocalizations.of(context).keysAccessCodeRevealedHint,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular14(
                    _subtext,
                  ).copyWith(height: 19.6 / 14),
                ),
                if (blurred) ...[
                  16.verticalSpace,
                  GestureDetector(
                    onTap:
                        () => setState(
                          () => _state = KeysAccessState.revealedCode,
                        ),
                    child: Container(
                      width: double.infinity,
                      height: 36.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: _blue, width: 1.5),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        AppLocalizations.of(context).keysAccessViewCodeButton,
                        style: AppTextStyleSU.semiBold16(_blue),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _codeRow({required bool blurred}) {
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children:
          _lockboxCode
              .map(
                (digit) => Container(
                  width: 64.w,
                  height: 72.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _blue.withValues(alpha: 0.04),
                    border: Border.all(color: _blue, width: 1.6),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    digit,
                    style: TextStyle(
                      fontFamily: 'Helvetica',
                      fontWeight: FontWeight.w700,
                      fontSize: 32.sp,
                      color: _blue,
                      letterSpacing: -0.32,
                      height: 1,
                    ),
                  ),
                ),
              )
              .toList(),
    );
    if (!blurred) return row;
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: row,
    );
  }

  Widget _lockboxLocation() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).keysAccessLockboxLocationTitle,
            style: AppTextStyleSU.semiBold20(_primary),
          ),
          16.verticalSpace,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 20.w,
                  color: _primary,
                ),
              ),
              8.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _lockboxLocationLabel,
                      style: AppTextStyleSU.regular16(_primary),
                    ),
                    4.verticalSpace,
                    Text(
                      _propertyAddress ?? "234 Portland St, Mississauga, ON",
                      style: AppTextStyleSU.regular16(_subtext),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _photosStrip() {
    final tiles = [
      _PhotoTile(asset: ImagePath.propertyTempImage2, isVideo: true),
      _PhotoTile(asset: ImagePath.propertyTempImage3, isVideo: false),
      _PhotoTile(asset: ImagePath.propertyTempImage4, isVideo: false),
      _PhotoTile(asset: ImagePath.propertyTempImage5, isVideo: false),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: _openPhotos,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.only(bottom: 12.h, right: 4.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).keysAccessKeyLockboxPhotosTitle,
                      style: AppTextStyleSU.semiBold20(_primary),
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 24.w, color: _primary),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 112.w,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: tiles.length,
              separatorBuilder: (_, __) => 8.horizontalSpace,
              itemBuilder: (_, i) {
                final t = tiles[i];
                return Container(
                  width: 112.w,
                  height: 112.w,
                  decoration: BoxDecoration(
                    color: _border,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(t.asset, fit: BoxFit.cover),
                      if (t.isVideo)
                        Center(
                          child: Container(
                            width: 24.w,
                            height: 24.w,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.play_arrow,
                              size: 16.w,
                              color: _primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _importantNote() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: _offWhite,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: RichText(
        text: TextSpan(
          style: AppTextStyleSU.regular14(_subtext).copyWith(height: 20 / 14),
          children: [
            TextSpan(
              text: AppLocalizations.of(context).keysAccessImportantNoteLabel,
              style: AppTextStyleSU.semiBold14(
                _subtext,
              ).copyWith(height: 20 / 14),
            ),
            TextSpan(
              text: AppLocalizations.of(context).keysAccessImportantNoteBody,
            ),
          ],
        ),
      ),
    );
  }

  Widget _extraKeyCard() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).keysAccessExtraPhysicalKeyTitle,
                        style: AppTextStyleSU.semiBold18(
                          _primary,
                        ).copyWith(height: 24 / 18),
                      ),
                      8.verticalSpace,
                      Text(
                        AppLocalizations.of(context).keysAccessSecurelyCutKey,
                        style: AppTextStyleSU.regular14(
                          _subtext,
                        ).copyWith(height: 20 / 14),
                      ),
                      8.verticalSpace,
                      RichText(
                        text: TextSpan(
                          style: AppTextStyleSU.regular16(
                            _subtext,
                          ).copyWith(height: 20 / 16),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(context).keysAccessServiceFeePrefix,
                            ),
                            TextSpan(
                              text: "\$149.99 + HST",
                              style: AppTextStyleSU.semiBold16(
                                _subtext,
                              ).copyWith(height: 20 / 16),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context).keysAccessServiceFeeSuffix,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                8.horizontalSpace,
                _priceLabel(),
              ],
            ),
          ),
          16.verticalSpace,
          Row(
            children: [
              SizedBox(
                width: 120.w,
                height: 36.h,
                child: GestureDetector(
                  onTap: () {},
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context).keysAccessLearnMore,
                      style: AppTextStyleSU.semiBold16(_blue),
                    ),
                  ),
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: GestureDetector(
                  onTap: _openOrderExtraKeys,
                  child: Container(
                    height: 36.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _blue,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      AppLocalizations.of(context).keysAccessOrderExtraKeys,
                      style: AppTextStyleSU.semiBold16(Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceLabel() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: "\$19",
                  style: TextStyle(
                    fontFamily: 'Helvetica',
                    fontWeight: FontWeight.w700,
                    fontSize: 20.sp,
                    color: _blue,
                    height: 1,
                  ),
                ),
                TextSpan(
                  text: ".99",
                  style: TextStyle(
                    fontFamily: 'Helvetica',
                    fontWeight: FontWeight.w700,
                    fontSize: 12.sp,
                    color: _blue,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          4.verticalSpace,
          Text(
            AppLocalizations.of(context).keysAccessPerKey,
            style: AppTextStyleSU.regular14(_subtext),
          ),
        ],
      ),
    );
  }

  Widget _bottomCta() {
    final padding = EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0);
    Widget? body;
    switch (_state) {
      case KeysAccessState.locked:
        body = Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).keysAccessOutstandingBalance,
                      style: AppTextStyleSU.regular18(
                        _primary,
                      ).copyWith(height: 20 / 18),
                    ),
                  ),
                  Text(
                    _money(_keyDepositAmount),
                    style: TextStyle(
                      fontFamily: 'Helvetica',
                      fontWeight: FontWeight.w700,
                      fontSize: 24.sp,
                      color: _primary,
                      letterSpacing: -0.32,
                      height: 28 / 24,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context).keysAccessPaymentRequiredNote,
                  style: AppTextStyleSU.regular14(_subtext),
                ),
              ),
            ),
            16.verticalSpace,
            _primaryButton(
              AppLocalizations.of(context).keysAccessPayNowToUnlock,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    settings: const RouteSettings(name: 'payment_flow'),
                    builder:
                        (_) => PaymentMethodScreen(
                          payableAmount: _keyDepositAmount.toDouble(),
                          breakdown: [],
                          onComplete: ({
                            required double paidAmount,
                            required List<BreakdownItem> breakdown,
                            required String paymentMethod,
                          }) {
                            Navigator.of(context).pop();
                            setState(
                              () => _state = KeysAccessState.blurredCode,
                            );
                          },
                        ),
                  ),
                );
              },
            ),
          ],
        );
        break;
      case KeysAccessState.blurredCode:
        body = _legalNote();
        break;
      case KeysAccessState.revealedCode:
        body = Column(
          children: [
            _primaryButton(
              AppLocalizations.of(context).keysAccessKeysRetrievedButton,
              onTap: _onKeysRetrievedTap,
            ),
          ],
        );
        break;
      case KeysAccessState.retrieved:
        body = _legalNote();
        break;
    }
    return Container(
      color: Colors.white,
      padding: padding,
      child: SafeArea(top: false, child: body),
    );
  }

  Widget _legalNote() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _redBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).keysLegalAcknowledgmentTitle,
            style: AppTextStyleSU.semiBold16(_red),
          ),
          4.verticalSpace,
          Text(
            AppLocalizations.of(context).keysLegalAcknowledgmentBody,
            style: AppTextStyleSU.regular14(_subtext).copyWith(height: 20 / 14),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton(String label, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50.h,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _blue,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Text(label, style: AppTextStyleSU.semiBold18(Colors.white)),
      ),
    );
  }

  Future<void> _onKeysRetrievedTap() async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const KeyRetrievalChecklistView()),
    );
    if (confirmed != true || !mounted) return;

    // Upsert the key access record (status RETRIEVED + liability agreement)
    // when this stay is backed by real data. Without a stay id we're in
    // placeholder mode, so just advance the UI.
    final stayId = widget.reserve?.id;
    if (stayId != null && stayId.isNotEmpty) {
      final keysRetrieved = _keysRetrievedPayload;
      final response = await MyStaysService.upsertKeyAccess(
        tenantStayId: stayId,
        status: 'RETRIEVED',
        keysRetrieved: keysRetrieved.isEmpty ? null : keysRetrieved,
        liabilityAgreed: true,
        retrievedAt: DateTime.now().toUtc().toIso8601String(),
      );
      if (!mounted) return;
      // On failure BaseService surfaces an error toast; keep the user on the
      // current screen so they can retry.
      if (response == null) return;
    }
    setState(() => _state = KeysAccessState.retrieved);
  }

  /// The keys-retrieved checklist payload for the upsert — prefers the property
  /// key inventory, falling back to any keys already recorded on the stay.
  Map<String, int> get _keysRetrievedPayload {
    final propertyKeys = _propertyKeys?.keysData;
    if (propertyKeys != null && propertyKeys.isNotEmpty) {
      return Map<String, int>.from(propertyKeys);
    }
    final existing = _keyAccess?.keysRetrieved;
    if (existing != null && existing.isNotEmpty) {
      return Map<String, int>.from(existing);
    }
    return const {};
  }

  void _openKeysList() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KeysListView()),
    );
  }

  void _openLockboxDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LockboxDetailView()),
    );
  }

  void _openPhotos() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KeysPhotosView()),
    );
  }

  void _openOrderExtraKeys() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderKeysIntroView(
          tenantStayId: widget.reserve?.id,
          propertyId: widget.reserve?.propertyId,
        ),
      ),
    );
  }

  void _openReportIssue() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportIssueView(
          tenantStayId: widget.reserve?.id,
          propertyId: widget.reserve?.propertyId,
        ),
      ),
    );
  }

  void _openOrderLockbox() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrderLockboxIntroView()),
    );
  }

  Future<void> _openEarlyAccess() async {
    final result = await Navigator.push(
      context,
      EarlyAccessRequestView.route(reserve: widget.reserve),
    );
    // The form pops the created request on success — show it immediately as a
    // pending card without re-fetching the reserve.
    if (result is EarlyAccessRequest && mounted) {
      setState(() {
        _localEarlyAccess = result;
        _earlyAccessDismissed = false;
      });
    }
  }

  /// The latest early-access request (with a status) for this stay, or null.
  /// A request submitted in this session takes precedence over reserve data.
  EarlyAccessRequest? get _latestEarlyAccess {
    if (_localEarlyAccess != null) return _localEarlyAccess;
    final requests = widget.reserve?.earlyAccessRequests ?? const [];
    final withStatus = requests.where((r) => r.status != null).toList();
    if (withStatus.isEmpty) return null;
    return withStatus.reduce((a, b) {
      final aDate = a.createdAt;
      final bDate = b.createdAt;
      if (aDate == null) return b;
      if (bDate == null) return a;
      return aDate.isAfter(bDate) ? a : b;
    });
  }

  /// The Early Access status card injected near the top of the Keys Access
  /// screen — amber while pending, blue once approved, red if declined.
  /// Figma: 31032:83167 (pending) / 31032:83319 (approved).
  Widget _earlyAccessCard(EarlyAccessRequest request) {
    const amber = Color(0xFFE8B931);
    switch (request.status?.toUpperCase()) {
      case 'APPROVED':
        return _eaCard(
          borderColor: _blue.withValues(alpha: 0.4),
          pillText: 'Approved',
          pillColor: _blue,
          child: _eaApprovedBody(request),
        );
      case 'DECLINED':
        return _eaCard(
          borderColor: _red.withValues(alpha: 0.4),
          pillText: 'Declined',
          pillColor: _red,
          child: _eaDeclinedBody(request),
        );
      default: // PENDING
        return _eaCard(
          borderColor: amber.withValues(alpha: 0.4),
          pillText: 'Awaiting Approval',
          pillColor: amber,
          child: RichText(
            text: TextSpan(
              style:
                  AppTextStyleSU.regular14(_subtext).copyWith(height: 20 / 14),
              children: [
                const TextSpan(text: 'Your request for early access on '),
                TextSpan(
                  text: _eaDate(request.requestedMoveInDate),
                  style: AppTextStyleSU.semiBold14(_subtext)
                      .copyWith(height: 20 / 14),
                ),
                const TextSpan(text: ' is under review.'),
              ],
            ),
          ),
        );
    }
  }

  Widget _eaCard({
    required Color borderColor,
    required String pillText,
    required Color pillColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Early Access', style: AppTextStyleSU.semiBold16(_primary)),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: pillColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child:
                    Text(pillText, style: AppTextStyleSU.semiBold12(pillColor)),
              ),
            ],
          ),
          12.verticalSpace,
          child,
        ],
      ),
    );
  }

  Widget _eaApprovedBody(EarlyAccessRequest request) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'To release your keys, please complete the final legal requirements:',
          style: AppTextStyleSU.regular14(_subtext).copyWith(height: 18 / 14),
        ),
        8.verticalSpace,
        _eaBullet(
          title: 'Pay Administrative Fee (\$99.99)',
          subtitle:
              'Covers the cost of lease revocation and document processing',
        ),
        4.verticalSpace,
        _eaBullet(title: 'Sign New Lease Agreement'),
        16.verticalSpace,
        Row(
          children: [
            Expanded(
              child: Text(
                'Access Time',
                style: AppTextStyleSU.regular16(_subtext),
              ),
            ),
            Text(
              _eaDate(request.requestedMoveInDate),
              style: AppTextStyleSU.regular16(_primary),
            ),
          ],
        ),
        16.verticalSpace,
        GestureDetector(
          onTap: () => _unlockKeysFlow(request),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: double.infinity,
            height: 36.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: _blue, width: 1.5),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              'Unlock Keys',
              style: AppTextStyleSU.semiBold16(_blue),
            ),
          ),
        ),
      ],
    );
  }

  Widget _eaDeclinedBody(EarlyAccessRequest request) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular14(_primary).copyWith(height: 20 / 14),
            children: [
              const TextSpan(
                text: 'Your request to change your move-in date to ',
              ),
              TextSpan(
                text: _eaDate(request.requestedMoveInDate),
                style: AppTextStyleSU.semiBold14(_primary)
                    .copyWith(height: 20 / 14),
              ),
              const TextSpan(
                text: ' has been reviewed by Management and ',
              ),
              TextSpan(
                text: 'could not be approved',
                style: AppTextStyleSU.semiBold14(_primary)
                    .copyWith(height: 20 / 14),
              ),
              const TextSpan(text: ' at this time.\n'),
              const TextSpan(
                text:
                    'Your original lease agreement remains in effect. You will '
                    'be granted property access on your scheduled move-in date '
                    'at 9:00 AM.',
              ),
            ],
          ),
        ),
        16.verticalSpace,
        GestureDetector(
          onTap: () => setState(() => _earlyAccessDismissed = true),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: double.infinity,
            height: 36.h,
            alignment: Alignment.center,
            child: Text('Dismiss', style: AppTextStyleSU.semiBold16(_subtext)),
          ),
        ),
      ],
    );
  }

  Widget _eaBullet({required String title, String? subtitle}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 7.h, right: 8.w, left: 4.w),
          child: Container(
            width: 4.w,
            height: 4.w,
            decoration: const BoxDecoration(
              color: _subtext,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    AppTextStyleSU.semiBold14(_primary).copyWith(height: 20 / 14),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style:
                      AppTextStyleSU.regular14(_muted).copyWith(height: 20 / 14),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _eaDate(DateTime? date) =>
      date != null ? DateFormat('EEE, MMM dd, yyyy').format(date) : '—';

  /// Approved early access → "Unlock Keys": pay the administrative fee, then
  /// run the same post-payment flow as Order Extra Keys — the "Event Scheduled"
  /// confirmation dialog followed by the task details screen.
  void _unlockKeysFlow(EarlyAccessRequest request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: 'payment_flow'),
        builder: (_) => PaymentMethodScreen(
          payableAmount: 999.99,
          breakdown: const [
            BreakdownItem(label: 'Administrative Fee', amount: 99.99),
            BreakdownItem(label: 'Additional Rent', amount: 900.00),
            BreakdownItem(label: 'Tax (13% HST)', amount: 0.00),
          ],
          onComplete: ({
            required double paidAmount,
            required List<BreakdownItem> breakdown,
            required String paymentMethod,
          }) {
            // Leave the payment flow, then mirror the extra-keys confirmation.
            Navigator.of(context).popUntil(
              (route) => route.settings.name != 'payment_flow',
            );
            _showEventScheduledAndOpenTask(request);
          },
        ),
      ),
    );
  }

  /// Post-payment confirmation, identical to Order Extra Keys: show the
  /// "Event Scheduled Successfully" dialog, then push the task details screen
  /// (clearing back to the Keys Access screen).
  Future<void> _showEventScheduledAndOpenTask(
    EarlyAccessRequest request,
  ) async {
    final data = OrderExtraKeysData(
      selections: const [],
      scheduledDate: request.requestedMoveInDate,
    );
    await showDialog(
      context: context,
      barrierColor: AppColors.primaryColor.withValues(alpha: 0.2),
      builder: (_) => EventScheduledDialog(data: data),
    );
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const TaskDetailsView(
          taskId: "d8961913-0fdc-44e0-b412-b631a3b87749",
          taskType: TaskType.keysOrder,
        ),
      ),
      (route) => route.settings.name == KeysAccessView.name,
    );
  }

  void _showMenu(BuildContext context) {
    showGeneralDialog(
      barrierLabel: AppLocalizations.of(context).keysAccessMenuBarrierLabel,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.2),
      transitionDuration: const Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 100, right: 16),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 230,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: const [
                    BoxShadow(blurRadius: 20, color: Colors.black12),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _menuItem(
                      title: "Request Early Access",
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 5V10L13.3333 11.6667M18.3333 10C18.3333 14.6024 14.6024 18.3333 10 18.3333C5.39763 18.3333 1.66667 14.6024 1.66667 10C1.66667 5.39763 5.39763 1.66667 10 1.66667C14.6024 1.66667 18.3333 5.39763 18.3333 10Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                      onTap: () {
                        Navigator.pop(context);
                        _openEarlyAccess();
                      },
                    ),
                    _menuItem(
                      title: AppLocalizations.of(context).keysAccessMenuOrderKeys,
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.5007 4.00098L13.5007 5.07137M12.7429 10.3521C13.6803 10.3518 14.5925 10.0482 15.343 9.48654C16.0936 8.92492 16.6423 8.1355 16.9071 7.23625C17.1719 6.33699 17.1386 5.37619 16.8122 4.49743C16.4858 3.61866 15.8838 2.86912 15.0961 2.36081C14.3084 1.8525 13.3774 1.61273 12.4422 1.67731C11.507 1.7419 10.6178 2.10738 9.90753 2.71914C9.19722 3.3309 8.70394 4.15608 8.50142 5.07137C8.29889 5.98667 8.39799 6.94293 8.7839 7.79724L3.33398 13.2472V15.4184H5.50526V13.9709H6.95279V12.5234H8.40031L10.9552 9.96852C11.5009 10.2146 12.106 10.3521 12.7429 10.3521Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.43256 15.5566L5.99453 17.6539L8.09182 17.0919L7.71718 15.6937L9.11537 15.319L8.74073 13.9209L10.1389 13.5462L11.9455 10.4171" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                      onTap: () {
                        Navigator.pop(context);
                        _openOrderExtraKeys();
                      },
                    ),
                    _menuItem(
                      title: AppLocalizations.of(context).keysAccessMenuOrderLockbox,
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_31007_128790)">
<path d="M14.9993 9.16412C14.6726 8.49745 13.7893 7.51829 11.9743 7.55995C11.9743 7.55995 10.5351 7.49745 8.90762 7.49745C7.28095 7.49745 6.51929 7.53495 5.21595 7.55995C4.38179 7.53912 2.79595 7.72662 2.06595 9.45579C1.58595 10.9141 1.56595 13.9783 1.85762 15.52C1.92012 16.3116 2.33762 17.4166 3.63095 18C4.42262 18.4166 5.69595 18.25 6.65595 18.3333M4.98595 6.82995C4.94429 4.85079 4.86095 3.28829 7.15512 1.99579C7.92679 1.68329 9.07429 1.41245 10.4926 2.07912C11.9735 2.97495 12.1585 3.92329 12.2868 4.16245C12.641 5.10079 12.4535 6.43412 12.4951 6.97579" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
<path d="M12.916 16.4462C12.916 16.6913 12.8675 16.9339 12.7734 17.1602C12.6792 17.3865 12.5412 17.5919 12.3673 17.7647C12.1934 17.9374 11.9871 18.074 11.7602 18.1667C11.5333 18.2593 11.2903 18.3062 11.0452 18.3045C10.0152 18.3045 9.16602 17.4828 9.16602 16.4462C9.16734 15.949 9.36604 15.4728 9.71843 15.1221C10.0708 14.7714 10.548 14.5751 11.0452 14.5762C12.0752 14.5762 12.916 15.4095 12.916 16.4462Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M12.6875 14.8247L14.3458 13.2064M14.3458 13.2064L15.5217 12.0756C15.7917 11.8456 16.3333 11.3072 16.9775 11.9231L18.3333 13.2064M14.3458 13.2064L15.6875 14.4947" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
</g>
<defs>
<clipPath id="clip0_31007_128790">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                      onTap: () {
                        Navigator.pop(context);
                        _openOrderLockbox();
                      },
                    ),
                    _menuItem(
                      title: AppLocalizations.of(context).keysAccessMenuReportIssue,
                      color: _red,
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4.18671 17.5001C4.20255 16.0534 4.20255 14.6284 4.19671 13.2667M4.19671 13.2667C4.17671 8.71756 4.09338 4.88506 4.32838 3.36923C4.63338 1.39923 7.82671 3.19173 11.6409 4.66506L13.36 5.40673C14.625 5.9509 16.4317 6.92006 15.6375 8.0509C15.3109 8.51673 14.6325 9.05006 13.3809 9.63923L4.19671 13.2667Z" stroke="#EB1C26" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                      onTap: () {
                        Navigator.pop(context);
                        _openReportIssue();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    );
  }

  Widget _menuItem({
    required String title,
    required String icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SvgPicture.string(icon, width: 20.w, height: 20.h),
            SizedBox(width: 8.w),
            Text(title, style: AppTextStyleSU.regular16(color ?? _primary)),
          ],
        ),
      ),
    );
  }
}

enum _PaymentReqStatus { paid, pending }

class _PaymentReqItem {
  final String title;
  final String amount;
  final _PaymentReqStatus status;
  final bool isCurrent;

  _PaymentReqItem({
    required this.title,
    required this.amount,
    required this.status,
    this.isCurrent = false,
  });
}

class _PhotoTile {
  final String asset;
  final bool isVideo;

  _PhotoTile({required this.asset, required this.isVideo});
}
