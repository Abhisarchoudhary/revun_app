import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_fund_payload.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/flex_loan_promo_card.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class RequestFundMessageCard extends StatefulWidget {
  final RequestFundPayload payload;
  final VoidCallback? onView;
  final VoidCallback? onCancel;
  final VoidCallback? onDecline;
  final VoidCallback? onSendFunds;
  final VoidCallback? onRepay;
  final VoidCallback? onGetFlexLoan;
  final VoidCallback? onMakePayment;
  final VoidCallback? onCancelPayment;
  final bool incoming;
  final String deliveryStatus;

  const RequestFundMessageCard({
    super.key,
    required this.payload,
    this.onView,
    this.onCancel,
    this.onDecline,
    this.onSendFunds,
    this.onRepay,
    this.onGetFlexLoan,
    this.onMakePayment,
    this.onCancelPayment,
    this.incoming = false,
    this.deliveryStatus = 'Delivered',
  });

  @override
  State<RequestFundMessageCard> createState() => _RequestFundMessageCardState();
}

class _RequestFundMessageCardState extends State<RequestFundMessageCard> {
  bool _flexLoanDismissed = false;

  RequestFundPayload get payload => widget.payload;

  VoidCallback? get onView => widget.onView;

  VoidCallback? get onCancel => widget.onCancel;

  VoidCallback? get onDecline => widget.onDecline;

  VoidCallback? get onSendFunds => widget.onSendFunds;

  VoidCallback? get onRepay => widget.onRepay;

  VoidCallback? get onGetFlexLoan => widget.onGetFlexLoan;

  VoidCallback? get onMakePayment => widget.onMakePayment;

  VoidCallback? get onCancelPayment => widget.onCancelPayment;

  bool get incoming => widget.incoming;

  @override
  Widget build(BuildContext context) {
    final isCancelled = payload.status == RequestFundStatus.cancelled;
    final isInProcess = payload.status == RequestFundStatus.inProcess;
    final isTerminal =
        payload.status == RequestFundStatus.cancelled ||
        payload.status == RequestFundStatus.declined ||
        payload.status == RequestFundStatus.paid ||
        payload.status == RequestFundStatus.inProcess;
    final amountColor =
        isCancelled ? AppColors.secondaryText : AppColors.primaryText;
    final showInProcessActions =
        isInProcess && !payload.autoPay && !incoming;
    return Padding(
      padding: EdgeInsets.only(left: 8, right: 8, top: 4),
      child: Container(
        decoration: BoxDecoration(
          color: isCancelled ? Colors.white : AppColors.selectedBGColor,
          borderRadius: BorderRadius.circular(8.r),
          border:
              isCancelled
                  ? Border.all(color: AppColors.lightGrayBorderColor)
                  : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatAmount(payload.amount),
                          style: AppTextStyleSU.regular24(amountColor),
                        ),
                      ),
                      8.horizontalSpace,
                      _StatusPill(status: payload.status),
                    ],
                  ),
                  if (payload.repayBy != null) ...[
                    16.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).requestFundRepayBy,
                            style: AppTextStyleSU.regular16(
                              AppColors.secondaryText,
                            ),
                          ),
                        ),
                        Text(
                          _formatRepayBy(payload.repayBy!),
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                    8.verticalSpace,
                    Container(height: 1, color: AppColors.fieldBorderColor),
                  ],
                  if (payload.declinedAt != null) ...[
                    16.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).requestFundDeclinedLabel,
                            style: AppTextStyleSU.regular16(
                              AppColors.secondaryText,
                            ),
                          ),
                        ),
                        Text(
                          _formatRelativeDate(payload.declinedAt!),
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                    8.verticalSpace,
                    Container(height: 1, color: AppColors.fieldBorderColor),
                  ],
                  if ((payload.reason ?? '').trim().isNotEmpty) ...[
                    8.verticalSpace,
                    Text(
                      '"${payload.reason!.trim()}"',
                      style: TextStyle(
                        fontFamily: AppTextStyleSU.fontFamily,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w400,
                        fontSize: 16.sp.toInt().toDouble(),
                        height: 1.2,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                  if (isInProcess) ...[
                    16.verticalSpace,
                    Text(
                      payload.autoPay
                          ? 'Your funds will be transferred to ${payload.recipientName} as soon as they sign up on Revun'
                          : 'You will be reminded about this payment as soon as ${payload.recipientName} signs up on Revun. Till then, this payment will not be processed',
                      style: AppTextStyleSU.regular16(AppColors.secondaryText),
                    ),
                  ],
                ],
              ),
            ),
            if (showInProcessActions)
              Padding(
                padding: EdgeInsets.fromLTRB(4.w, 4.h, 4.w, 8.h),
                child: Column(
                  children: [
                    SizedBox(
                      height: 36.h,
                      child: InkWell(
                        onTap: onMakePayment,
                        borderRadius: BorderRadius.circular(16.r),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context).requestFundMakePayment,
                            style: AppTextStyleSU.semiBold16(
                              const Color(0xFFFB2C36),
                            ),
                          ),
                        ),
                      ),
                    ),
                    8.verticalSpace,
                    InkWell(
                      onTap: onCancelPayment,
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        height: 36.h,
                        decoration: BoxDecoration(
                          color: AppColors.newPrimaryColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          AppLocalizations.of(context).requestFundCancelPayment,
                          style: AppTextStyleSU.semiBold(
                            AppColors.textWhiteColor,
                            18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (!isTerminal)
              Padding(
                padding: EdgeInsets.fromLTRB(8.w, 0.h, 8.w, 8.h),
                child: Row(children: _buildActions()),
              ),
            if (_showRepayLink)
              Padding(
                padding: EdgeInsets.fromLTRB(8.w, 4.h, 8.w, 8.h),
                child: InkWell(
                  onTap: onRepay,
                  child: SizedBox(
                    height: 32.h,
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context).requestFundRepay,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (_showFlexLoan)
              FlexLoanPromoCard(
                onDismiss: () => setState(() => _flexLoanDismissed = true),
                onGetLoan: onGetFlexLoan,
              ),
            if (_showFlexLoan) 8.verticalSpace,
          ],
        ),
      ),
    );
  }

  bool get _showRepayLink =>
      payload.status == RequestFundStatus.paid &&
      payload.repayBy != null &&
      onRepay != null;

  bool get _showFlexLoan =>
      _showRepayLink && !_flexLoanDismissed && onGetFlexLoan != null;

  List<Widget> _buildActions() {
    final actions = <Widget>[];
    final viewBtn = Expanded(
      child: _CardButton(
        label: AppLocalizations.of(context).requestFundView,
        color: AppColors.newPrimaryColor,
        onTap: onView,
      ),
    );
    final cancelBtn = Expanded(
      child: _CardButton(
        label: AppLocalizations.of(context).cancel,
        color: const Color(0xFFFB2C36),
        onTap: onCancel,
      ),
    );
    final declineBtn = Expanded(
      flex: 2,
      child: _CardButton(
        label: AppLocalizations.of(context).requestFundDecline,
        color: const Color(0xFFFB2C36),
        onTap: onDecline,
      ),
    );
    final sendFundsBtn = Expanded(
      flex: 3,
      child: _CardButton(
        label: AppLocalizations.of(context).requestFundSendFunds,
        bg: AppColors.newPrimaryColor,
        color: AppColors.textWhiteColor,
        onTap: onSendFunds,
      ),
    );
    switch (payload.status) {
      case RequestFundStatus.pending:
        if (incoming) {
          actions.addAll([declineBtn, 8.horizontalSpace, sendFundsBtn]);
        } else {
          actions.addAll([viewBtn, 8.horizontalSpace, cancelBtn]);
        }
      case RequestFundStatus.accepted:
      case RequestFundStatus.paid:
      case RequestFundStatus.repaid:
      case RequestFundStatus.declined:
      case RequestFundStatus.cancelled:
      case RequestFundStatus.inProcess:
        actions.add(viewBtn);
    }
    return actions;
  }

  String _formatRepayBy(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final base = '$dd/$mm/${d.year}';
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final end = DateTime(d.year, d.month, d.day);
    final diff = end.difference(start).inDays;
    final suffix = diff >= 0 ? '(+${diff}d)' : '(${diff}d)';
    return '$base $suffix';
  }

  String _formatRelativeDate(DateTime d) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final end = DateTime(d.year, d.month, d.day);
    final diff = end.difference(start).inDays;
    if (diff == 0) return 'Today';
    if (diff == -1) return 'Yesterday';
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
    return '${months[d.month - 1]} ${d.day}';
  }

  String _formatAmount(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final reversed = intPart.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(reversed[i]);
    }
    final intGrouped = buf.toString().split('').reversed.join('');
    return '\$$intGrouped.${parts[1]}';
  }
}

class _StatusPill extends StatelessWidget {
  final RequestFundStatus status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final spec = _specFor(status);
    return Container(
      height: 32.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: spec.bg,
        border: Border.all(color: spec.border),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16.w,
            height: 16.w,
            child: SvgPicture.string(spec.buildIconSvg()),
          ),
          4.horizontalSpace,
          Text(spec.label, style: AppTextStyleSU.regular14(spec.text)),
        ],
      ),
    );
  }

  _PillSpec _specFor(RequestFundStatus status) {
    switch (status) {
      case RequestFundStatus.pending:
        return const _PillSpec(
          label: 'Pending',
          bg: Color(0x1AE8B931),
          border: Color(0xFFFF7B43),
          text: Color(0xFFFF7B43),
          iconHex: '#FF7B43',
        );
      case RequestFundStatus.accepted:
        return const _PillSpec(
          label: 'Accepted',
          bg: Color(0x1A3A9A76),
          border: Color(0xFF3A9A76),
          text: Color(0xFF3A9A76),
          iconHex: '#3A9A76',
        );
      case RequestFundStatus.paid:
        return const _PillSpec(
          label: 'Paid',
          bg: Color(0x1A82E600),
          border: Color(0xFF5EA500),
          text: Color(0xFF5EA500),
          iconHex: '#5EA500',
          iconShape: _IconShape.check,
        );
      case RequestFundStatus.declined:
        return const _PillSpec(
          label: 'Declined',
          bg: Color(0x1AFB2C36),
          border: Color(0xFFFB2C36),
          text: Color(0xFFFB2C36),
          iconHex: '#FB2C36',
          iconShape: _IconShape.cross,
        );
      case RequestFundStatus.repaid:
        return const _PillSpec(
          label: 'Repaid',
          bg: Color(0x1A82E600),
          border: Color(0xFF5EA500),
          text: Color(0xFF5EA500),
          iconHex: '#5EA500',
          iconShape: _IconShape.check,
        );
      case RequestFundStatus.cancelled:
        return const _PillSpec(
          label: 'Cancelled',
          bg: Color(0xFFFFFFFF),
          border: Color(0xFF6A7282),
          text: Color(0xFF6A7282),
          iconHex: '#6A7282',
          iconShape: _IconShape.cross,
        );
      case RequestFundStatus.inProcess:
        return const _PillSpec(
          label: 'In process',
          bg: Color(0x14E6AC00),
          border: Color(0xFFF59E0B),
          text: Color(0xFFA38904),
          iconHex: '#A38904',
          iconShape: _IconShape.clock,
        );
    }
  }
}

enum _IconShape { info, cross, check, clock }

class _PillSpec {
  final String label;
  final Color bg;
  final Color border;
  final Color text;
  final String iconHex;
  final _IconShape iconShape;

  String buildIconSvg() {
    switch (iconShape) {
      case _IconShape.cross:
        return '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5 5L11 11M11 5L5 11" stroke="$iconHex" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''';
      case _IconShape.info:
        return '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8 5.33V8M8 10.67H8.007M14.67 8C14.67 11.68 11.68 14.67 8 14.67C4.32 14.67 1.33 11.68 1.33 8C1.33 4.32 4.32 1.33 8 1.33C11.68 1.33 14.67 4.32 14.67 8Z" stroke="$iconHex" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
      case _IconShape.check:
        return '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.33 8.33L6.33 11.33L12.67 5" stroke="$iconHex" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
      case _IconShape.clock:
        return '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="8" cy="8" r="6" stroke="$iconHex" stroke-width="1.5"/>
<path d="M8 5V8L10 9.5" stroke="$iconHex" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
    }
  }

  const _PillSpec({
    required this.label,
    required this.bg,
    required this.border,
    required this.text,
    required this.iconHex,
    this.iconShape = _IconShape.info,
  });
}

class _CardButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color? bg;
  final VoidCallback? onTap;

  const _CardButton({
    required this.label,
    required this.color,
    this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        height: 36.h,
        decoration:
            bg == null
                ? null
                : BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(8),
                ),
        child: Center(
          child: Text(label, style: AppTextStyleSU.semiBold16(color)),
        ),
      ),
    );
  }
}
