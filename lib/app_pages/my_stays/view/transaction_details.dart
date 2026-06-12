import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/loan/loan_dashboard_screen.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/extra_payment_dialog.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:super_tooltip/super_tooltip.dart';

enum TxnDetailStatus { paid, pending, unpaid }

enum TxnTimelineVariant { standard, billPayment }

class BreakdownItem {
  final String label;
  final double amount;

  const BreakdownItem({required this.label, required this.amount});
}

class TransactionDetails extends StatelessWidget {
  final TxnDetailStatus status;
  final double amount;
  final String paidBy;
  final String paidByAvatar;
  final String? receivedByLogo;
  final String receivedBy;
  final String paidTo;
  final String paidToAvatar;
  final String leaseNo;
  final String referenceId;
  final String paymentMethod;
  final List<BreakdownItem> breakdown;
  final String? badgeLabel;
  final String? typeLabel;
  final String? typeTooltip;
  final bool showLeaseInfo;
  final bool showBreakdown;
  final bool showPaymentMethod;
  final Widget? paidToWidget;
  final Widget? receivedByWidget;
  final Widget? paidByWidget;
  final String? bankReceiptId;
  final DateTime? postedAt;
  final double? extraPaymentAmount;
  final TxnTimelineVariant timelineVariant;
  final DateTime? dueDate;
  final double? payNowAmount;
  final String? billImagePath;
  final VoidCallback? onPay;
  final double loanPromoMax;
  final VoidCallback? onGetInstantLoan;

  const TransactionDetails({
    super.key,
    this.status = TxnDetailStatus.pending,
    this.amount = 1650,
    this.paidBy = "Amelia W",
    this.paidByAvatar = "assets/my_stays/profile1.png",
    this.receivedByLogo,
    this.receivedBy = "MS Rentals",
    this.paidTo = "John D",
    this.paidToAvatar = "assets/my_stays/profile2.png",
    this.leaseNo = "87654321",
    this.referenceId = "#71d99721f54a",
    this.paymentMethod = "Apple Pay",
    this.breakdown = const [
      BreakdownItem(label: "Last month's rent", amount: 1650),
    ],
    this.badgeLabel,
    this.typeLabel,
    this.typeTooltip,
    this.showLeaseInfo = true,
    this.showBreakdown = true,
    this.showPaymentMethod = true,
    this.paidToWidget,
    this.receivedByWidget,
    this.paidByWidget,
    this.bankReceiptId,
    this.postedAt,
    this.extraPaymentAmount,
    this.timelineVariant = TxnTimelineVariant.standard,
    this.dueDate,
    this.payNowAmount,
    this.billImagePath,
    this.onPay,
    this.loanPromoMax = 1750,
    this.onGetInstantLoan,
  });

  static const Color _success = Color(0xFF5EA500);
  static const Color _pendingFg = Color(0xFFA38904);
  static const Color _pendingBg = Color(0xFFF5F2D7);
  static const Color _pendingBlock = Color(0xFFFBFBF6);
  static const Color _paidBlock = Color(0xFFF6FBF7);
  static const Color _errorRed = Color(0xFFEB1C26);
  static const Color _errorBg = Color(0x1AEB1C26);

  Future<void> _showDownloadMenu(BuildContext context) async {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(
          button.size.bottomLeft(Offset.zero),
          ancestor: overlay,
        ),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );
    final selected = await showMenu<String>(
      context: context,
      position: position,
      color: Colors.white,
      elevation: 1,
      constraints: BoxConstraints(maxWidth: 195),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
        side: BorderSide(color: AppColors.fieldBorderColor),
      ),
      items: [
        PopupMenuItem<String>(
          value: 'download',
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.string(
                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17.5 12.5V13.5C17.5 14.9001 17.5 15.6002 17.2275 16.135C16.9878 16.6054 16.6054 16.9878 16.135 17.2275C15.6002 17.5 14.9001 17.5 13.5 17.5H6.5C5.09987 17.5 4.3998 17.5 3.86502 17.2275C3.39462 16.9878 3.01217 16.6054 2.77248 16.135C2.5 15.6002 2.5 14.9001 2.5 13.5V12.5M5.83333 8.33333L10 12.5L14.1667 8.33333M10 12.5V2.5" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                width: 20.w,
                height: 20.w,
                colorFilter: ColorFilter.mode(
                  AppColors.primaryText,
                  BlendMode.srcIn,
                ),
              ),
              8.horizontalSpace,
              Text(
                AppLocalizations.of(context).transactionDetailsDownloadReceipt,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),
        ),
      ],
    );
    if (selected == 'download') {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).transactionDetailsReceiptDownloaded,
      );
    }
  }

  String _money(double v) {
    final fixed = v.toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return "\$$whole.${parts[1]}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).transactionDetailsTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Builder(
              builder:
                  (btnContext) => IconButton(
                    onPressed: () => _showDownloadMenu(btnContext),
                    icon: Icon(
                      Icons.more_vert,
                      color: AppColors.primaryText,
                      size: 24.w,
                    ),
                  ),
            ),
          ),
        ],
      ),
      body: _ExtraPaymentTrigger(
        extra: extraPaymentAmount,
        child:
            status == TxnDetailStatus.unpaid
                ? _unpaidBody(context)
                : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _statusBlock(),
                      _summarySection(),
                      if (showBreakdown) _breakdownSection(),
                      _timelineSection(),
                      42.verticalSpace,
                    ],
                  ),
                ),
      ),
    );
  }

  Widget _unpaidBody(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _statusBlock(),
                _unpaidSummary(),
                _instantLoanPromo(context),
                if (showBreakdown) _unpaidBreakdown(),
                if (billImagePath != null) _billPreview(),
                24.verticalSpace,
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
          child: SafeArea(
            top: false,
            child: AppCommonButton(
              width: double.infinity,
              text: AppLocalizations.of(context).transactionDetailsPay,
              onPressed: onPay ?? () {},
            ),
          ),
        ),
      ],
    );
  }

  Widget _unpaidSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
          child: Text(
            'Summary',
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        if (typeLabel != null)
          _summaryRow(
            label: 'Type',
            valueWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  typeLabel!,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                6.horizontalSpace,
                SuperTooltip(
                  interactionConfig: const InteractionConfiguration(
                    hideOnBarrierTap: true,
                    hideOnTap: true,
                  ),
                  arrowConfig: const ArrowConfiguration(
                    baseWidth: 11,
                    length: 6,
                    // tipDistance = gap between target (info icon) and arrow tip.
                    tipDistance: 16,
                    tipRadius: 4,
                  ),
                  // Small outside margin so the tooltip body can sit centered
                  // under the info icon (arrow tracks target.dx; if the body
                  // is pushed away from screen edges it clamps the arrow to
                  // the body edge → arrow looks misaligned).
                  positionConfig: const PositionConfiguration(
                    preferredDirection: TooltipDirection.down,
                    minimumOutsideMargin: 10,
                  ),
                  // Near-zero opacity instead of fully transparent so the
                  // barrier's GestureDetector reliably absorbs taps anywhere
                  // on screen to dismiss the tooltip.
                  barrierConfig: const BarrierConfiguration(
                    show: true,
                    color: Color(0x01000000),
                  ),
                  constraints: BoxConstraints(maxWidth: 252.w),
                  style: const TooltipStyle(
                    backgroundColor: Color(0xFF333333),
                    shadowColor: Colors.transparent,
                    borderRadius: 8,
                  ),
                  content: Padding(
                    padding: EdgeInsets.all(8.w),
                    child: Text(
                      typeTooltip ??
                          'This is a deposit used for your last month of rent. It will be applied to your final rental period, as shown in your lease and in the My Stays section of the app.',
                      style: AppTextStyleSU.regular14(
                        Colors.white,
                      ).copyWith(height: 1.3),
                    ),
                  ),
                  child: Icon(
                    Icons.info_outline,
                    size: 18.w,
                    color: AppColors.subTextColor,
                  ),
                ),
              ],
            ),
          ),
        if (showLeaseInfo) _summaryRow(label: 'Lease no.', value: leaseNo),
        if (showLeaseInfo)
          _summaryRow(
            label: 'Reference ID',
            valueWidget: GestureDetector(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: referenceId));
                ShowAppMessage.showToast('Copied to clipboard');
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
        if (postedAt != null)
          _summaryRow(
            label: 'Posted',
            value: DateFormat('MMM d, yyyy | hh:mm a').format(postedAt!),
          ),
        if (dueDate != null)
          _summaryRow(
            label: 'Due',
            value: DateFormat('MMM d, yyyy | hh:mm a').format(dueDate!),
          ),
      ],
    );
  }

  Widget _instantLoanPromo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => LoanDashboardScreen(
                    leaseEndDate: DateTime.now().add(const Duration(days: 90)),
                  ),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Image.asset(
            'assets/images/flex_loan.png',
            fit: BoxFit.cover,
            width: getScreenWidth() - 32,
            height: 177,
          ),
        ),
      ),
    );
  }

  Widget _unpaidBreakdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 12.h),
          child: Text(
            'Breakdown',
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        ...breakdown.map(
          (b) => Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    b.label,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  ),
                ),
                Text(
                  _money(b.amount),
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Divider(height: 1, color: AppColors.fieldBorderColor),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Pay now',
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
              ),
              Text(
                _money(payNowAmount ?? amount),
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _billPreview() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Image.asset(
          billImagePath!,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _statusBlock() {
    Color bg;
    Widget badge;
    switch (status) {
      case TxnDetailStatus.paid:
        bg = _paidBlock;
        badge = _badge(
          badgeLabel ?? "Paid",
          _success,
          _success.withValues(alpha: 0.1),
        );
        break;
      case TxnDetailStatus.pending:
        bg = _pendingBlock;
        badge = _badge(badgeLabel ?? "Pending", _pendingFg, _pendingBg);
        break;
      case TxnDetailStatus.unpaid:
        bg = const Color(0xFFFEF6F6);
        badge = _badge(badgeLabel ?? "Unpaid", _errorRed, _errorBg);
        break;
    }

    return Container(
      width: double.infinity,
      color: bg,
      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 32.h),
      child: Column(
        children: [
          badge,
          12.verticalSpace,
          Text(
            _money(amount),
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
              "All payments are processed in Canadian dollars (CAD).",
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

  Widget _badge(String text, Color fg, Color bg) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(text, style: AppTextStyleSU.regular16(fg)),
    );
  }

  Widget _summarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
          child: Text(
            "Summary",
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        if (typeLabel != null) _summaryRow(label: "Type", value: typeLabel),
        if (paidByWidget != null)
          _summaryRow(label: "Paid by", valueWidget: paidByWidget!)
        else
          _summaryAvatarRow(
            label: "Paid by",
            value: paidBy,
            avatar: paidByAvatar,
          ),
        _summaryRow(
          label: "Received by",
          valueWidget:
              receivedByWidget ??
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32.w,
                    height: 32.w,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    alignment: Alignment.center,
                    child:
                        receivedByLogo?.contains("svg") == true
                            ? SvgPicture.asset(receivedByLogo ?? "")
                            : Image.asset(
                              receivedByLogo ?? "assets/images/ms_rentals.png",
                            ),
                  ),
                  8.horizontalSpace,
                  Text(
                    receivedBy,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ],
              ),
        ),
        if (paidToWidget != null)
          _summaryRow(label: "Paid to", valueWidget: paidToWidget!)
        else
          _summaryAvatarRow(
            label: "Paid to",
            value: paidTo,
            avatar: paidToAvatar,
          ),
        if (showLeaseInfo) _summaryRow(label: "Lease no.", value: leaseNo),
        if (showLeaseInfo)
          _summaryRow(
            label: "Reference ID",
            valueWidget: GestureDetector(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: referenceId));
                ShowAppMessage.showToast("Copied to clipboard");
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
        if (bankReceiptId != null)
          _summaryRow(label: 'Bank receipt ID', value: bankReceiptId),
        if (postedAt != null)
          _summaryRow(
            label: 'Posted',
            value: DateFormat('MMM d, yyyy | hh:mm a').format(postedAt!),
          ),
        if (showPaymentMethod)
          _summaryRow(
            label: "Payment method",
            valueWidget:
                paymentMethod.toLowerCase().contains("apple")
                    ? Image.asset(
                      "assets/image_icons/apple_pay.png",
                      width: 43,
                      height: 18,
                    )
                    : Text(
                      paymentMethod,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
          ),
      ],
    );
  }

  Widget _summaryAvatarRow({
    required String label,
    required String value,
    required String avatar,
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
              color: Color(0xFFF6F7F8),
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(avatar, fit: BoxFit.cover),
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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular18(AppColors.subTextColor),
            ),
          ),
          if (valueWidget != null)
            valueWidget
          else
            Text(
              value ?? "",
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
        ],
      ),
    );
  }

  Widget _breakdownSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 12.h),
          child: Text(
            "Breakdown",
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        ...breakdown.map(
          (b) => Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    b.label,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  ),
                ),
                Text(
                  _money(b.amount),
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _timelineSection() {
    if (timelineVariant == TxnTimelineVariant.billPayment) {
      return _billPaymentTimelineSection();
    }
    final paid = status == TxnDetailStatus.paid;
    final pending = status == TxnDetailStatus.pending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 16.h),
          child: Text(
            "Payment Timeline",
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
                Stack(
                  children: [
                    Positioned(
                      left: 21.w,
                      top: 22.h,
                      bottom: 22.h,
                      child: Container(
                        width: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.newPrimaryColor.withValues(alpha: 0.15),
                              AppColors.newPrimaryColor,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        _timelineStep(
                          icon:
                              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.3457 16.1972L16.1747 3.36719M18.6317 11.0552L16.4317 13.2552M14.5547 15.1092L13.5757 16.0882" stroke="#001D3D" stroke-width="2" stroke-linecap="round"/>
<path d="M3.175 16.141C2.80249 15.7686 2.50699 15.3265 2.30538 14.8399C2.10377 14.3533 2 13.8317 2 13.305C2 12.7783 2.10377 12.2567 2.30538 11.7701C2.50699 11.2835 2.80249 10.8414 3.175 10.469L10.469 3.175C10.8414 2.80249 11.2835 2.50699 11.7701 2.30538C12.2567 2.10377 12.7783 2 13.305 2C13.8317 2 14.3533 2.10377 14.8399 2.30538C15.3265 2.50699 15.7686 2.80249 16.141 3.175L20.825 7.859C21.1975 8.23139 21.493 8.67351 21.6946 9.16012C21.8962 9.64672 22 10.1683 22 10.695C22 11.2217 21.8962 11.7433 21.6946 12.2299C21.493 12.7165 21.1975 13.1586 20.825 13.531L13.531 20.825C13.1586 21.1975 12.7165 21.493 12.2299 21.6946C11.7433 21.8962 11.2217 22 10.695 22C10.1683 22 9.64672 21.8962 9.16012 21.6946C8.67351 21.493 8.23139 21.1975 7.859 20.825L3.175 16.141Z" stroke="#001D3D" stroke-width="2"/>
<path d="M4 22H20" stroke="#001D3D" stroke-width="2" stroke-linecap="round"/>
</svg>
''',
                          title: "Paid",
                          time: "9:15 AM",
                          date: "Jan 18, 2026",
                          active: pending || paid,
                          isCurrentlyActive: false,
                          isLast: false,
                        ),
                        _timelineStep(
                          icon:
                              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 22C6.477 22 2 17.523 2 12C2 6.477 6.477 2 12 2C16.478 2 20.226 4.943 21.5 9H19" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12 8V12L14 14M21.955 13C21.985 12.67 22 12.3367 22 12M15 22C15.3401 21.8873 15.6739 21.7565 16 21.608M20.79 17C20.984 16.628 21.1557 16.2433 21.305 15.846M18.192 20.229C18.5373 19.9437 18.863 19.6363 19.169 19.307" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          title: "In process",
                          time: "10:24 AM",
                          date: "Jan 18, 2026",
                          active: pending || paid,
                          isCurrentlyActive: pending,
                          isLast: false,
                        ),
                        _timelineStep(
                          icon:
                              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.755 2H7.245C6.086 2 5.507 2 5.039 2.163C4.59793 2.31972 4.19885 2.57586 3.87267 2.91158C3.54649 3.24731 3.30195 3.6536 3.158 4.099C3 4.581 3 5.177 3 6.37V20.374C3 21.232 3.985 21.688 4.608 21.118C4.78279 20.9565 5.01202 20.8668 5.25 20.8668C5.48798 20.8668 5.71721 20.9565 5.892 21.118L6.375 21.56C6.68121 21.8432 7.08293 22.0004 7.5 22.0004C7.91707 22.0004 8.31879 21.8432 8.625 21.56C8.93121 21.2768 9.33293 21.1196 9.75 21.1196C10.1671 21.1196 10.5688 21.2768 10.875 21.56C11.1812 21.8432 11.5829 22.0004 12 22.0004C12.4171 22.0004 12.8188 21.8432 13.125 21.56C13.4312 21.2768 13.8329 21.1196 14.25 21.1196C14.6671 21.1196 15.0688 21.2768 15.375 21.56C15.6812 21.8432 16.0829 22.0004 16.5 22.0004C16.9171 22.0004 17.3188 21.8432 17.625 21.56L18.108 21.118C18.2828 20.9565 18.512 20.8668 18.75 20.8668C18.988 20.8668 19.2172 20.9565 19.392 21.118C20.015 21.688 21 21.232 21 20.374V6.37C21 5.177 21 4.58 20.842 4.1C20.6982 3.65441 20.4537 3.24792 20.1275 2.91202C19.8013 2.57612 19.4022 2.31982 18.961 2.163C18.493 2 17.914 2 16.755 2Z" stroke="white" stroke-width="1.5"/>
<path d="M9.5 10.4L10.929 12L14.5 8" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7.5 15.5H16.5" stroke="white" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''',
                          title: "Completed",
                          time: paid ? "11:47 AM" : null,
                          date: paid ? "Jan 19, 2026" : null,
                          active: paid,
                          isCurrentlyActive: paid,
                          isLast: true,
                        ),
                      ],
                    ),
                  ],
                ),
                24.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    paid
                        ? "Funds are processed after payment completion and may take 1–3 business days to settle."
                        : "Funds are processing and may take 1–3 business days to settle.",
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor,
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
    final iconBg =
        isCurrentlyActive ? AppColors.newPrimaryColor : const Color(0xFFF6F7F8);
    final titleColor = active ? AppColors.primaryText : const Color(0xFF9AA2B0);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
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
                        color: AppColors.subTextColor,
                      ),
                      4.horizontalSpace,
                      Text(
                        time,
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                    ],
                  ),
                  8.verticalSpace,
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16.w,
                        color: AppColors.subTextColor,
                      ),
                      4.horizontalSpace,
                      Text(
                        date,
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _billPaymentTimelineSection() {
    final initiated = postedAt ?? DateTime.now();
    final initiatedTime = DateFormat('HH:mm').format(initiated);
    final initiatedDate = DateFormat('MMM d').format(initiated);
    final verifyTime = DateFormat(
      'HH:mm',
    ).format(initiated.add(const Duration(minutes: 12)));
    final verifyDate = DateFormat('MMM d').format(initiated);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
          child: Text(
            'Timeline',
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
            child: Stack(
              children: [
                Positioned(
                  left: 21.w,
                  top: 22.h,
                  bottom: 22.h,
                  child: Container(width: 2, color: AppColors.primaryText),
                ),
                Column(
                  children: [
                    _timelineStep(
                      icon: _billPaymentIconCard,
                      title: 'Payment initiated',
                      time: initiatedTime,
                      date: initiatedDate,
                      active: true,
                      isCurrentlyActive: false,
                      isLast: false,
                    ),
                    _timelineStep(
                      icon: _billPaymentIconClock,
                      title: 'Verifying',
                      time: verifyTime,
                      date: verifyDate,
                      active: true,
                      isCurrentlyActive: true,
                      isLast: false,
                    ),
                    _timelineStep(
                      icon: _billPaymentIconBill,
                      title: 'Payment complete',
                      time: 'TBD',
                      date: 'TBD',
                      active: false,
                      isCurrentlyActive: false,
                      isLast: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static const String _billPaymentIconCard =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="2" y="6" width="20" height="14" rx="2" stroke="#001D3D" stroke-width="2"/>
<path d="M2 10H22" stroke="#001D3D" stroke-width="2"/>
<path d="M6 16H10" stroke="#001D3D" stroke-width="2" stroke-linecap="round"/>
</svg>''';

  static const String _billPaymentIconClock =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="12" cy="12" r="9" stroke="white" stroke-width="2"/>
<path d="M12 7V12L15 14" stroke="white" stroke-width="2" stroke-linecap="round"/>
</svg>''';

  static const String _billPaymentIconBill =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5 3 H17 A2 2 0 0 1 19 5 V21 L16 19 L13 21 L10 19 L7 21 L5 19 V5 A2 2 0 0 1 5 3 Z" stroke="#001D3D" stroke-width="1.5" fill="none"/>
<path d="M9 10 L11 12 L15 8" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';
}

class _ExtraPaymentTrigger extends StatefulWidget {
  final double? extra;
  final Widget child;

  const _ExtraPaymentTrigger({required this.extra, required this.child});

  @override
  State<_ExtraPaymentTrigger> createState() => _ExtraPaymentTriggerState();
}

class _ExtraPaymentTriggerState extends State<_ExtraPaymentTrigger> {
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    final extra = widget.extra;
    if (extra != null && extra > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _fired) return;
        _fired = true;
        ExtraPaymentDialog.show(context, extra);
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
