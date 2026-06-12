import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/bank_deposit_info_screen.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/bank_deposit_payload.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/partial_payment_screen.dart';
import 'package:revun/app_pages/my_stays/payment/bill_payment/bill_payment_bank_select_screen.dart';
import 'package:revun/app_pages/my_stays/payment/bill_payment/bill_payment_models.dart';
import 'package:revun/app_pages/wallet/add_funds/widgets/topup_summary_icons.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_svgs.dart';
import 'package:revun/app_pages/my_stays/payment/payment_success_screen.dart';
import 'package:revun/app_pages/my_stays/view/transaction_details.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum PaymentMethod { applePay, stripe, bankDeposit, billPayment }

class PaymentMethodScreen extends StatefulWidget {
  final double payableAmount;
  final List<BreakdownItem> breakdown;
  final PaymentSuccessCallback onComplete;

  const PaymentMethodScreen({
    super.key,
    required this.payableAmount,
    required this.breakdown,
    required this.onComplete,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  PaymentMethod _selected = PaymentMethod.applePay;

  String _money(double v) =>
      "\$${v.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},')}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).paymentTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  20.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).paymentPayableAmount,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.subTextColor,
                            ),
                          ),
                        ),
                        Text(
                          _money(widget.payableAmount),
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  32.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      AppLocalizations.of(context).paymentSelectMethod,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    ),
                  ),
                  24.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: AppColors.fieldBorderColor,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          _option(
                            type: PaymentMethod.applePay,
                            highlight: true,
                            svg: PaymentMethodSvgs.applePay,
                          ),
                          _divider(),
                          _option(
                            type: PaymentMethod.stripe,
                            svg: PaymentMethodSvgs.stripe,
                          ),
                          _divider(),
                          _option(
                            type: PaymentMethod.bankDeposit,
                            svg: PaymentMethodSvgs.bankDeposit,
                          ),
                          _divider(),
                          _option(
                            type: PaymentMethod.billPayment,
                            svg: PaymentMethodSvgs.billPayment,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _payButton(),
        ],
      ),
    );
  }

  Widget _option({
    required PaymentMethod type,
    required String svg,
    bool highlight = false,
  }) {
    final isSelected = _selected == type;
    return InkWell(
      onTap: () => setState(() => _selected = type),
      child: Container(
        height: 74,
        color: isSelected ? const Color(0xFFF6F7F8) : Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          children: [
            _radio(isSelected),
            12.horizontalSpace,
            Expanded(
              child: SvgPicture.string(
                svg,
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _radio(bool selected) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primaryText, width: 1.5),
        color: Colors.white,
      ),
      child:
          selected
              ? Center(
                child: Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              )
              : null,
    );
  }

  Widget _divider() => Container(height: 1, color: AppColors.fieldBorderColor);

  String _methodLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.applePay:
        return "Apple Pay";
      case PaymentMethod.stripe:
        return "Stripe";
      case PaymentMethod.bankDeposit:
        return "Bank deposit";
      case PaymentMethod.billPayment:
        return "Bill payment";
    }
  }

  Widget _payButton() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: _onPayNow,
          child: Container(
            height: 50.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.newPrimaryColor,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              AppLocalizations.of(context).paymentPayNow,
              style: AppTextStyleSU.semiBold18(Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onPayNow() async {
    if (_selected == PaymentMethod.bankDeposit) {
      await _runBankDepositFlow();
      return;
    }
    if (_selected == PaymentMethod.billPayment) {
      await _runBillPaymentFlow();
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: 'payment_flow'),
        builder: (_) => PaymentSuccessScreen(
          paidAmount: widget.payableAmount,
          breakdown: widget.breakdown,
          paymentMethod: _methodLabel(_selected),
          onDone: widget.onComplete,
        ),
      ),
    );
  }

  Future<void> _runBillPaymentFlow() async {
    final payload = await Navigator.of(context).push<BillPaymentPayload>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'bill_payment_flow'),
        builder: (_) => BillPaymentBankSelectScreen(
          payableAmount: widget.payableAmount,
        ),
      ),
    );
    if (!mounted || payload == null) return;
    Navigator.of(context).popUntil((route) {
      final name = route.settings.name;
      return name != 'payment_flow' && name != 'bill_payment_flow';
    });
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionDetails(
          status: TxnDetailStatus.paid,
          amount: widget.payableAmount,
          breakdown: widget.breakdown,
          paymentMethod: 'Bill payment - ${payload.bank.name}',
          bankReceiptId: payload.referenceId,
          postedAt: payload.paidAt,
          receivedByWidget: const TopUpReceivedByRevunRow(),
          timelineVariant: TxnTimelineVariant.billPayment,
        ),
      ),
    );
  }

  Future<void> _runBankDepositFlow() async {
    final deposits = <BankDepositPayload>[];
    double remaining = widget.payableAmount;

    Future<BankDepositPayload?> openDeposit(double amount) async {
      return Navigator.of(context).push<BankDepositPayload>(
        MaterialPageRoute(
          settings: const RouteSettings(name: 'bank_deposit_flow'),
          builder: (_) => BankDepositInfoScreen(payableAmount: amount),
        ),
      );
    }

    final first = await openDeposit(remaining);
    if (!mounted || first == null) return;
    deposits.add(first);
    remaining = widget.payableAmount - _sum(deposits);

    while (mounted && remaining > 0) {
      final result = await Navigator.of(context).push<PartialPaymentResult>(
        MaterialPageRoute(
          settings: const RouteSettings(name: 'payment_flow'),
          builder: (_) => PartialPaymentScreen(
            deposits: List.unmodifiable(deposits),
            remaining: remaining,
          ),
        ),
      );
      if (!mounted || result == null || result.skipped) break;
      if (result.extraDeposit != null) {
        deposits.add(result.extraDeposit!);
        remaining = widget.payableAmount - _sum(deposits);
        continue;
      }
      if (result.method != null && result.method != PaymentMethod.bankDeposit) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            settings: const RouteSettings(name: 'payment_flow'),
            builder: (_) => PaymentSuccessScreen(
              paidAmount: widget.payableAmount,
              breakdown: widget.breakdown,
              paymentMethod: _methodLabel(result.method!),
              onDone: widget.onComplete,
            ),
          ),
        );
        return;
      }
      break;
    }

    if (!mounted) return;
    _finalizeBankDeposit(deposits);
  }

  double _sum(List<BankDepositPayload> deposits) =>
      deposits.fold(0.0, (a, d) => a + d.amount);

  void _finalizeBankDeposit(List<BankDepositPayload> deposits) {
    final paid = _sum(deposits);
    final extra = paid - widget.payableAmount;
    final receiptIds = deposits.map((d) => d.referenceId).join(', ');
    Navigator.of(context).popUntil((route) {
      final name = route.settings.name;
      return name != 'payment_flow' && name != 'bank_deposit_flow';
    });
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionDetails(
          status: TxnDetailStatus.pending,
          amount: paid,
          breakdown: widget.breakdown,
          paymentMethod: 'Bank deposit',
          bankReceiptId: receiptIds,
          postedAt: deposits.first.paymentDate,
          receivedByWidget: const TopUpReceivedByRevunRow(),
          extraPaymentAmount: extra > 0 ? extra : null,
        ),
      ),
    );
  }
}
