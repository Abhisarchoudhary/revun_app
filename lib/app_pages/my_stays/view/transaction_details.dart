import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

enum TxnDetailStatus { paid, pending, unpaid }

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
  final String receivedBy;
  final String paidTo;
  final String paidToAvatar;
  final String leaseNo;
  final String referenceId;
  final String paymentMethod;
  final List<BreakdownItem> breakdown;

  const TransactionDetails({
    super.key,
    this.status = TxnDetailStatus.pending,
    this.amount = 1650,
    this.paidBy = "Amelia W",
    this.paidByAvatar = "assets/my_stays/profile1.png",
    this.receivedBy = "MS Rentals",
    this.paidTo = "John D",
    this.paidToAvatar = "assets/my_stays/profile2.png",
    this.leaseNo = "87654321",
    this.referenceId = "#71d99721f54a",
    this.paymentMethod = "Apple Pay",
    this.breakdown = const [
      BreakdownItem(label: "Last month's rent", amount: 1650),
    ],
  });

  static const Color _success = Color(0xFF5EA500);
  static const Color _pendingFg = Color(0xFFA38904);
  static const Color _pendingBg = Color(0xFFF5F2D7);
  static const Color _pendingBlock = Color(0xFFFBFBF6);
  static const Color _paidBlock = Color(0xFFF6FBF7);
  static const Color _errorRed = Color(0xFFEB1C26);
  static const Color _errorBg = Color(0x1AEB1C26);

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
          "Transaction detail",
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
            _summarySection(),
            _breakdownSection(),
            _timelineSection(),
            42.verticalSpace,
          ],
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
        badge = _badge("Paid", _success, _success.withValues(alpha: 0.1));
        break;
      case TxnDetailStatus.pending:
        bg = _pendingBlock;
        badge = _badge("Pending", _pendingFg, _pendingBg);
        break;
      case TxnDetailStatus.unpaid:
        bg = const Color(0xFFFEF6F6);
        badge = _badge("Unpaid", _errorRed, _errorBg);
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
        _summaryAvatarRow(
          label: "Paid by",
          value: paidBy,
          avatar: paidByAvatar,
        ),
        _summaryRow(
          label: "Received by",
          valueWidget: Row(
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
                child: Image.asset("assets/images/ms_rentals.png"),
              ),
              8.horizontalSpace,
              Text(
                receivedBy,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),
        ),
        _summaryAvatarRow(
          label: "Paid to",
          value: paidTo,
          avatar: paidToAvatar,
        ),
        _summaryRow(label: "Lease no.", value: leaseNo),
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
        _summaryRow(
          label: "Payment method",
          valueWidget:
              paymentMethod.toLowerCase().contains("apple")
                  ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.apple,
                        size: 18.w,
                        color: AppColors.primaryText,
                      ),
                      2.horizontalSpace,
                      Text(
                        "Pay",
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                    ],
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
                _timelineStep(
                  icon: Icons.credit_card,
                  title: "Paid",
                  time: "9:15 AM",
                  date: "Jan 18, 2026",
                  active: pending || paid,
                  isCurrentlyActive: false,
                  isLast: false,
                ),
                _timelineStep(
                  icon: Icons.access_time,
                  title: "In process",
                  time: "10:24 AM",
                  date: "Jan 18, 2026",
                  active: pending || paid,
                  isCurrentlyActive: pending,
                  isLast: false,
                ),
                _timelineStep(
                  icon: Icons.receipt_long_outlined,
                  title: "Completed",
                  time: paid ? "11:47 AM" : null,
                  date: paid ? "Jan 19, 2026" : null,
                  active: paid,
                  isCurrentlyActive: paid,
                  isLast: true,
                ),
                12.verticalSpace,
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
    required IconData icon,
    required String title,
    String? time,
    String? date,
    required bool active,
    required bool isCurrentlyActive,
    required bool isLast,
  }) {
    final iconBg =
        isCurrentlyActive ? AppColors.newPrimaryColor : const Color(0xFFF6F7F8);
    final iconColor = isCurrentlyActive ? Colors.white : AppColors.primaryText;
    final titleColor = active ? AppColors.primaryText : const Color(0xFF9AA2B0);

    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 21.w,
            top: 44.h,
            bottom: 0,
            child: Container(width: 2, color: AppColors.primaryText),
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
                child: Icon(icon, size: 22.w, color: iconColor),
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
                            style: AppTextStyleSU.regular14(
                              AppColors.subTextColor,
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
                            color: AppColors.subTextColor,
                          ),
                          4.horizontalSpace,
                          Text(
                            date,
                            style: AppTextStyleSU.regular14(
                              AppColors.subTextColor,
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
}
