import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_fund_payload.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/lacking_funds_dialog.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class RequestFundTransactionDetailsScreen extends StatefulWidget {
  final RequestFundPayload payload;
  final String requesterName;
  final String? requesterAvatarUrl;
  final String? note;
  final String referenceId;
  final bool showLoanPromoOnOpen;
  final VoidCallback? onRepay;

  const RequestFundTransactionDetailsScreen({
    super.key,
    required this.payload,
    this.requesterName = 'John D',
    this.requesterAvatarUrl,
    this.note,
    this.referenceId = '#71d99721f54a',
    this.showLoanPromoOnOpen = false,
    this.onRepay,
  });

  @override
  State<RequestFundTransactionDetailsScreen> createState() =>
      _RequestFundTransactionDetailsScreenState();
}

class _RequestFundTransactionDetailsScreenState
    extends State<RequestFundTransactionDetailsScreen> {
  RequestFundPayload get payload => widget.payload;

  String get requesterName => widget.requesterName;

  String? get requesterAvatarUrl => widget.requesterAvatarUrl;

  String? get note => widget.note;

  String get referenceId => widget.referenceId;

  @override
  void initState() {
    super.initState();
    if (widget.showLoanPromoOnOpen) {
      final repaid = payload.repaidAmount ?? 0;
      final fullyRepaid =
          payload.status == RequestFundStatus.repaid ||
          repaid >= payload.amount;
      if (!fullyRepaid) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) LackingFundsDialog.show(context);
        });
      }
    }
  }

  static const Color _statusBg = Color(0x1A727B8C);
  static const Color _mutedFg = Color(0xFF9AA2B0);
  static const Color _trackBg = Color(0xFFF6F7F8);

  static String _editIcon(bool current) =>
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.3457 16.1972L16.1747 3.36719M18.6317 11.0552L16.4317 13.2552M14.5547 15.1092L13.5757 16.0882" stroke="${current ? 'white' : '#001D3D'}" stroke-width="2" stroke-linecap="round"/>
<path d="M3.175 16.141C2.80249 15.7686 2.50699 15.3265 2.30538 14.8399C2.10377 14.3533 2 13.8317 2 13.305C2 12.7783 2.10377 12.2567 2.30538 11.7701C2.50699 11.2835 2.80249 10.8414 3.175 10.469L10.469 3.175C10.8414 2.80249 11.2835 2.50699 11.7701 2.30538C12.2567 2.10377 12.7783 2 13.305 2C13.8317 2 14.3533 2.10377 14.8399 2.30538C15.3265 2.50699 15.7686 2.80249 16.141 3.175L20.825 7.859C21.1975 8.23139 21.493 8.67351 21.6946 9.16012C21.8962 9.64672 22 10.1683 22 10.695C22 11.2217 21.8962 11.7433 21.6946 12.2299C21.493 12.7165 21.1975 13.1586 20.825 13.531L13.531 20.825C13.1586 21.1975 12.7165 21.493 12.2299 21.6946C11.7433 21.8962 11.2217 22 10.695 22C10.1683 22 9.64672 21.8962 9.16012 21.6946C8.67351 21.493 8.23139 21.1975 7.859 20.825L3.175 16.141Z" stroke="${current ? 'white' : '#001D3D'}" stroke-width="2"/>
<path d="M4 22H20" stroke="${current ? 'white' : '#001D3D'}" stroke-width="2" stroke-linecap="round"/>
</svg>
''';

  static String _clockIcon(bool current) =>
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 22C6.477 22 2 17.523 2 12C2 6.477 6.477 2 12 2C16.478 2 20.226 4.943 21.5 9H19" stroke="${current ? 'white' : '#001D3D'}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12 8V12L14 14M21.955 13C21.985 12.67 22 12.3367 22 12M15 22C15.3401 21.8873 15.6739 21.7565 16 21.608M20.79 17C20.984 16.628 21.1557 16.2433 21.305 15.846M18.192 20.229C18.5373 19.9437 18.863 19.6363 19.169 19.307" stroke="${current ? 'white' : '#001D3D'}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static String _billIcon(bool current) =>
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.755 2H7.245C6.086 2 5.507 2 5.039 2.163C4.59793 2.31972 4.19885 2.57586 3.87267 2.91158C3.54649 3.24731 3.30195 3.6536 3.158 4.099C3 4.581 3 5.177 3 6.37V20.374C3 21.232 3.985 21.688 4.608 21.118C4.78279 20.9565 5.01202 20.8668 5.25 20.8668C5.48798 20.8668 5.71721 20.9565 5.892 21.118L6.375 21.56C6.68121 21.8432 7.08293 22.0004 7.5 22.0004C7.91707 22.0004 8.31879 21.8432 8.625 21.56C8.93121 21.2768 9.33293 21.1196 9.75 21.1196C10.1671 21.1196 10.5688 21.2768 10.875 21.56C11.1812 21.8432 11.5829 22.0004 12 22.0004C12.4171 22.0004 12.8188 21.8432 13.125 21.56C13.4312 21.2768 13.8329 21.1196 14.25 21.1196C14.6671 21.1196 15.0688 21.2768 15.375 21.56C15.6812 21.8432 16.0829 22.0004 16.5 22.0004C16.9171 22.0004 17.3188 21.8432 17.625 21.56L18.108 21.118C18.2828 20.9565 18.512 20.8668 18.75 20.8668C18.988 20.8668 19.2172 20.9565 19.392 21.118C20.015 21.688 21 21.232 21 20.374V6.37C21 5.177 21 4.58 20.842 4.1C20.6982 3.65441 20.4537 3.24792 20.1275 2.91202C19.8013 2.57612 19.4022 2.31982 18.961 2.163C18.493 2 17.914 2 16.755 2Z" stroke="${current ? 'white' : '#001D3D'}" stroke-width="1.5"/>
<path d="M9.5 10.4L10.929 12L14.5 8" stroke="${current ? 'white' : '#001D3D'}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7.5 15.5H16.5" stroke="${current ? 'white' : '#001D3D'}" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''';

  static String _crossIcon(bool current) =>
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6 6L18 18M18 6L6 18" stroke="${current ? 'white' : '#001D3D'}" stroke-width="2" stroke-linecap="round"/>
</svg>
''';

  String get _displayNote {
    final n = (note ?? '').trim();
    if (n.isNotEmpty) return n;
    return (payload.reason ?? '').trim();
  }

  double get _remaining {
    final repaid = payload.repaidAmount ?? 0;
    final r = payload.amount - repaid;
    return r < 0 ? 0 : r;
  }

  bool get _showRepaySection =>
      payload.status == RequestFundStatus.paid &&
      payload.repayBy != null &&
      _remaining > 0;

  String _formatRepayDateTime(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = d.hour;
    final minute = d.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '${months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}, ${d.year} | ${displayHour.toString().padLeft(2, '0')}:$minute $period';
  }

  Widget _repaySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        14.verticalSpace,
        GestureDetector(
          onTap: widget.onRepay,
          child: Container(
            height: 50.h,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.newPrimaryColor,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              'Repay ${_money(_remaining)}',
              style: AppTextStyleSU.semiBold18(Colors.white),
            ),
          ),
        ),
        16.verticalSpace,
        Center(
          child: Text(
            '${_money(_remaining)} is yet to be repaid',
            style: AppTextStyleSU.regular16(AppColors.secondaryText),
          ),
        ),
        32.verticalSpace,
        if (payload.repayBy != null)
          _summaryRow(
            label: AppLocalizations.of(context).requestFundDetailsRepayBy,
            value: _formatRepayDateTime(payload.repayBy!),
          ),
        if (_displayNote.isNotEmpty)
          _summaryRow(
            label:
                '${requesterName.split(" ").first}${AppLocalizations.of(context).requestFundDetailsNoteSuffix}',
            valueWidget: Container(
              constraints: BoxConstraints(maxWidth: 189),
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                '"$_displayNote"',
                textAlign: TextAlign.left,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                ).copyWith(height: 1.3),
              ),
            ),
          ),
      ],
    );
  }

  String _money(double v) {
    final fixed = v.toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '\$$whole.${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).requestFundDetailsTransactionDetail,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.more_vert,
                color: AppColors.primaryText,
                size: 24.w,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _statusBlock(),
            if (_showRepaySection) _repaySection(),
            _summarySection(),
            _timelineSection(),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _statusBlock() {
    final isRepaid = payload.status == RequestFundStatus.repaid;
    return Container(
      width: double.infinity,
      color: isRepaid ? const Color(0xFFF6FBF7) : Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 32.h),
      child: Column(
        children: [
          _badge(_statusLabel(payload.status), repaid: isRepaid),
          12.verticalSpace,
          Text(
            _money(payload.amount),
            style: TextStyle(
              fontFamily: 'Helvetica',
              fontWeight: FontWeight.w700,
              fontSize: 32.sp,
              color: AppColors.primaryText,
              letterSpacing: -0.32,
              height: 1.2,
            ),
          ),
          12.verticalSpace,
          SizedBox(
            width: 240.w,
            child: Text(
              AppLocalizations.of(context).requestFundDetailsPaymentsInCad,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular14(
                AppColors.subTextColor,
              ).copyWith(height: 19.6 / 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, {bool repaid = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: repaid ? const Color(0xFFD7F5D7) : _statusBg,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        text,
        style: AppTextStyleSU.regular16(
          repaid ? const Color(0xFF5EA500) : AppColors.primaryText,
        ),
      ),
    );
  }

  Widget _summarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
          child: Text(
            AppLocalizations.of(context).requestFundDetailsSummary,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        10.verticalSpace,
        _summaryAvatarRow(
          label: AppLocalizations.of(context).requestFundDetailsRequestedBy,
          value: requesterName,
          avatarUrl: requesterAvatarUrl ?? ImagePath.profileImage2,
        ),
        _summaryAvatarRow(
          label: AppLocalizations.of(context).requestFundDetailsRequestedFrom,
          value: payload.recipientName,
          avatarUrl: payload.recipientAvatarUrl ?? ImagePath.profileImage1,
        ),
        _summaryRow(
          label: AppLocalizations.of(context).requestFundDetailsReferenceId,
          valueWidget: GestureDetector(
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: referenceId));
              ShowAppMessage.showToast(
                AppLocalizations.of(context).requestFundDetailsCopiedToClipboard,
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  referenceId,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                8.horizontalSpace,
                Icon(
                  Icons.copy_outlined,
                  size: 18.w,
                  color: AppColors.primaryText,
                ),
              ],
            ),
          ),
        ),
        if (_displayNote.isNotEmpty)
          _summaryRow(
            label: AppLocalizations.of(context).requestFundDetailsYourNote,
            valueWidget: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    '"$_displayNote"',
                    textAlign: TextAlign.right,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
                8.horizontalSpace,
                Icon(
                  Icons.copy_outlined,
                  size: 18.w,
                  color: AppColors.primaryText,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _summaryAvatarRow({
    required String label,
    required String value,
    String? avatarUrl,
  }) {
    return _summaryRow(
      label: label,
      valueWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            decoration: const BoxDecoration(
              color: _trackBg,
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child:
                avatarUrl != null
                    ? avatarUrl.contains("http") == true
                        ? Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => Icon(
                                Icons.person,
                                size: 18.w,
                                color: AppColors.subTextColor,
                              ),
                        )
                        : Image.asset(avatarUrl, fit: BoxFit.cover)
                    : Icon(
                      Icons.person,
                      size: 18.w,
                      color: AppColors.subTextColor,
                    ),
          ),
          8.horizontalSpace,
          Text(value, style: AppTextStyleSU.regular16(AppColors.primaryText)),
        ],
      ),
    );
  }

  Widget _summaryRow({
    required String label,
    String? value,
    Widget? valueWidget,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 48.h,
            width: 130.w,
            child: Text(
              label,
              style: AppTextStyleSU.regular18(AppColors.subTextColor),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child:
                  valueWidget ??
                  Text(
                    value ?? '',
                    textAlign: TextAlign.right,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.3),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineSection() {
    final steps = _stepsFor(payload.status);
    final footer = _timelineFooter(payload.status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 16.h),
          child: Text(
            AppLocalizations.of(context).requestFundDetailsPaymentTimeline,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++)
                  _timelineStep(
                    icon: steps[i].icon(steps[i].isCurrent),
                    title: steps[i].title,
                    time: steps[i].time,
                    date: steps[i].date,
                    isCurrentlyActive: steps[i].isCurrent,
                    active: steps[i].isActive,
                    isLast: i == steps.length - 1,
                  ),
                24.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    footer,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular14(
                      AppColors.secondaryText,
                    ).copyWith(height: 19.6 / 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _timelineStep({
    required String icon,
    required String title,
    String? time,
    String? date,
    required bool active,
    required bool isCurrentlyActive,
    required bool isLast,
  }) {
    final iconBg = isCurrentlyActive ? AppColors.newPrimaryColor : _trackBg;
    final titleColor = active ? AppColors.primaryText : _mutedFg;

    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 21.w,
            top: 44.h,
            bottom: 0,
            child: Container(
              width: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors:
                      active
                          ? [
                            AppColors.newPrimaryColor,
                            AppColors.newPrimaryColor.withValues(alpha: 0.4),
                          ]
                          : [_trackBg, _trackBg],
                ),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 24.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(10),
                child: SvgPicture.string(icon),
              ),
              8.horizontalSpace,
              Expanded(
                child: Text(
                  title,
                  style:
                      isCurrentlyActive
                          ? AppTextStyleSU.semiBold16(titleColor)
                          : AppTextStyleSU.regular16(titleColor),
                ),
              ),
              if (time != null && date != null)
                SizedBox(
                  width: 108.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16.w,
                            color: AppColors.secondaryText,
                          ),
                          4.horizontalSpace,
                          Text(
                            time,
                            style: AppTextStyleSU.regular14(
                              AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                      8.verticalSpace,
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16.w,
                            color: AppColors.secondaryText,
                          ),
                          4.horizontalSpace,
                          Text(
                            date,
                            style: AppTextStyleSU.regular14(
                              AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _statusLabel(RequestFundStatus s) {
    final l = AppLocalizations.of(context);
    switch (s) {
      case RequestFundStatus.pending:
        return l.requestFundDetailsStatusRequested;
      case RequestFundStatus.accepted:
        return l.requestFundDetailsStatusAccepted;
      case RequestFundStatus.paid:
        return l.requestFundDetailsStatusCompleted;
      case RequestFundStatus.repaid:
        return l.requestFundDetailsStatusRepaid;
      case RequestFundStatus.declined:
        return l.requestFundDetailsStatusDeclined;
      case RequestFundStatus.cancelled:
        return l.requestFundDetailsStatusCancelled;
      case RequestFundStatus.inProcess:
        return l.requestFundDetailsStatusInProcess;
    }
  }

  String _timelineFooter(RequestFundStatus s) {
    if (s == RequestFundStatus.paid) {
      return AppLocalizations.of(context).requestFundDetailsFooterProcessing;
    }
    if (s == RequestFundStatus.cancelled || s == RequestFundStatus.declined) {
      return 'This request has been ${_statusLabel(s).toLowerCase()} and will not be processed.';
    }
    return AppLocalizations.of(context).requestFundDetailsFooterProcessing;
  }

  List<_TimelineStep> _stepsFor(RequestFundStatus s) {
    final l = AppLocalizations.of(context);
    final time = _formatTime(payload.postedAt);
    final date = _formatDate(payload.postedAt);
    switch (s) {
      case RequestFundStatus.pending:
        return [
          _TimelineStep(
            title: l.requestFundDetailsStepRequested,
            icon: _editIcon,
            isCurrent: true,
            isActive: true,
            time: time,
            date: date,
          ),
          _TimelineStep(
            title: l.requestFundDetailsStepInProcess,
            icon: _clockIcon,
            isCurrent: false,
            isActive: false,
          ),
          _TimelineStep(
            title: l.requestFundDetailsStepCompleted,
            icon: _billIcon,
            isCurrent: false,
            isActive: false,
          ),
        ];
      case RequestFundStatus.accepted:
        return [
          _TimelineStep(
            title: l.requestFundDetailsStepRequested,
            icon: _editIcon,
            isCurrent: false,
            isActive: true,
            time: time,
            date: date,
          ),
          _TimelineStep(
            title: l.requestFundDetailsStepInProcess,
            icon: _clockIcon,
            isCurrent: true,
            isActive: true,
          ),
          _TimelineStep(
            title: l.requestFundDetailsStepCompleted,
            icon: _billIcon,
            isCurrent: false,
            isActive: false,
          ),
        ];
      case RequestFundStatus.paid:
        return [
          _TimelineStep(
            title: l.requestFundDetailsStepRequested,
            icon: _editIcon,
            isCurrent: false,
            isActive: true,
            time: time,
            date: date,
          ),
          _TimelineStep(
            title: l.requestFundDetailsStepInProcess,
            icon: _clockIcon,
            isCurrent: false,
            isActive: true,
          ),
          _TimelineStep(
            title: l.requestFundDetailsStepCompleted,
            icon: _billIcon,
            isCurrent: true,
            isActive: true,
          ),
        ];
      case RequestFundStatus.repaid:
      case RequestFundStatus.declined:
      case RequestFundStatus.cancelled:
        return [
          _TimelineStep(
            title: l.requestFundDetailsStepRequested,
            icon: _editIcon,
            isCurrent: false,
            isActive: true,
            time: time,
            date: date,
          ),
          _TimelineStep(
            title: _statusLabel(s),
            icon: _crossIcon,
            isCurrent: true,
            isActive: true,
          ),
        ];
      case RequestFundStatus.inProcess:
        return [
          _TimelineStep(
            title: l.requestFundDetailsStepRequested,
            icon: _editIcon,
            isCurrent: false,
            isActive: true,
            time: time,
            date: date,
          ),
          _TimelineStep(
            title: l.requestFundDetailsStepInProcess,
            icon: _clockIcon,
            isCurrent: true,
            isActive: true,
          ),
          _TimelineStep(
            title: l.requestFundDetailsStepCompleted,
            icon: _billIcon,
            isCurrent: false,
            isActive: false,
          ),
        ];
    }
  }

  String _formatTime(DateTime d) {
    final hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final period = d.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

typedef _IconBuilder = String Function(bool current);

class _TimelineStep {
  final String title;
  final _IconBuilder icon;
  final bool isCurrent;
  final bool isActive;
  final String? time;
  final String? date;

  const _TimelineStep({
    required this.title,
    required this.icon,
    required this.isCurrent,
    required this.isActive,
    this.time,
    this.date,
  });
}
