import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/bank_deposit_info_screen.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/bank_deposit_payload.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_screen.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_svgs.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class PartialPaymentResult {
  final PaymentMethod? method;
  final BankDepositPayload? extraDeposit;
  final bool skipped;

  const PartialPaymentResult({
    this.method,
    this.extraDeposit,
    this.skipped = false,
  });
}

class PartialPaymentScreen extends StatefulWidget {
  final List<BankDepositPayload> deposits;
  final double remaining;

  const PartialPaymentScreen({
    super.key,
    required this.deposits,
    required this.remaining,
  });

  @override
  State<PartialPaymentScreen> createState() => _PartialPaymentScreenState();
}

class _PartialPaymentScreenState extends State<PartialPaymentScreen> {
  PaymentMethod _selected = PaymentMethod.applePay;

  String _money(double v) {
    final fixed = v.toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '\$$whole.${parts[1]}';
  }

  Future<void> _onPayNow() async {
    if (_selected == PaymentMethod.bankDeposit) {
      final payload = await Navigator.of(context).push<BankDepositPayload>(
        MaterialPageRoute(
          settings: const RouteSettings(name: 'bank_deposit_flow'),
          builder:
              (_) => BankDepositInfoScreen(payableAmount: widget.remaining),
        ),
      );
      if (!mounted || payload == null) return;
      Navigator.of(context).pop(PartialPaymentResult(extraDeposit: payload));
      return;
    }
    Navigator.of(context).pop(PartialPaymentResult(method: _selected));
  }

  void _onSkip() {
    Navigator.of(context).pop(const PartialPaymentResult(skipped: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).partialPaymentTitle),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  4.verticalSpace,
                  ...widget.deposits.map(_depositCard),
                  32.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).partialPaymentRemainingPayableAmount,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.subTextColor,
                          ),
                        ),
                      ),
                      Text(
                        _money(widget.remaining),
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                    ],
                  ),
                  32.verticalSpace,
                  Text(
                    AppLocalizations.of(context).partialPaymentSelectPaymentMethod,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  24.verticalSpace,
                  Container(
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
                          svg: PaymentMethodSvgs.applePay,
                          highlight: true,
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
                          trailing: Text(
                            AppLocalizations.of(context).partialPaymentChequeCash,
                            style: AppTextStyleSU.regular14(
                              AppColors.secondaryText,
                            ),
                          ),
                        ),
                        _divider(),
                        _option(
                          type: PaymentMethod.billPayment,
                          svg: PaymentMethodSvgs.billPayment,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: Row(
              children: [
                TextButton(
                  onPressed: _onSkip,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context).skip,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                ),
                12.horizontalSpace,
                Expanded(
                  child: AppCommonButton(
                    width: double.infinity,
                    text: AppLocalizations.of(context).partialPaymentPayNow,
                    onPressed: _onPayNow,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _depositCard(BankDepositPayload d) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F7F8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_money(d.amount)} Bank Deposit',
            style: AppTextStyleSU.semiBold(AppColors.primaryText, 18),
          ),
          24.verticalSpace,
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).partialPaymentPaymentDate,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
              ),
              Text(
                DateFormat('dd/MM/yyyy').format(d.paymentDate),
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),
          16.verticalSpace,
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).partialPaymentReferenceId,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
              ),
              Text(
                d.referenceId,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _option({
    required PaymentMethod type,
    required String svg,
    bool highlight = false,
    Widget? trailing,
  }) {
    final isSelected = _selected == type;
    return InkWell(
      onTap: () => setState(() => _selected = type),
      child: Container(
        height: 74.h,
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
            if (trailing != null) trailing,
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
}
