import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_svgs.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_fund_payload.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/amount_numpad.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/wallet_user_agreement_dialog.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

enum _RepayMode { idle, numpad }

enum _RepayPayMethod { applePay, stripe, bankDeposit, billPayment }

typedef RepayCallback =
    void Function({required double amount, required String paymentMethod});

class RepayScreen extends StatefulWidget {
  final RequestFundPayload payload;
  final RepayCallback? onPaid;

  const RepayScreen({super.key, required this.payload, this.onPaid});

  @override
  State<RepayScreen> createState() => _RepayScreenState();
}

class _RepayScreenState extends State<RepayScreen> {
  late String _amountRaw;
  _RepayMode _mode = _RepayMode.idle;
  _RepayPayMethod _selectedMethod = _RepayPayMethod.applePay;

  double get _outstanding {
    final repaid = widget.payload.repaidAmount ?? 0;
    final remaining = widget.payload.amount - repaid;
    return remaining < 0 ? 0 : remaining;
  }

  @override
  void initState() {
    super.initState();
    _amountRaw = _initialAmountRaw(_outstanding);
  }

  String _initialAmountRaw(double v) {
    if (v <= 0) return '';
    final fixed = v.toStringAsFixed(2);
    if (fixed.endsWith('.00')) return fixed.substring(0, fixed.length - 3);
    return fixed;
  }

  double get _amount => double.tryParse(_amountRaw) ?? 0;

  bool get _canPay => _amount > 0;

  void _openNumpad() => setState(() => _mode = _RepayMode.numpad);

  void _dismissAll() => setState(() => _mode = _RepayMode.idle);

  void _onKey(String key) {
    setState(() {
      if (key == '.') {
        if (_amountRaw.contains('.')) return;
        _amountRaw = _amountRaw.isEmpty ? '0.' : '$_amountRaw.';
        return;
      }
      if (_amountRaw.contains('.')) {
        final decimals = _amountRaw.split('.')[1];
        if (decimals.length >= 2) return;
      }
      _amountRaw =
          (_amountRaw.isEmpty || _amountRaw == '0') ? key : '$_amountRaw$key';
    });
  }

  void _onBackspace() {
    setState(() {
      if (_amountRaw.isEmpty) return;
      _amountRaw = _amountRaw.substring(0, _amountRaw.length - 1);
    });
  }

  String _formatAmount() {
    if (_amountRaw.isEmpty) return '0';
    final parts = _amountRaw.split('.');
    final intPart = parts[0];
    final reversed = intPart.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(reversed[i]);
    }
    final intGrouped = buf.toString().split('').reversed.join('');
    return parts.length > 1 ? '$intGrouped.${parts[1]}' : intGrouped;
  }

  String _methodLabel(_RepayPayMethod m) {
    switch (m) {
      case _RepayPayMethod.applePay:
        return 'Apple Pay';
      case _RepayPayMethod.stripe:
        return 'Stripe';
      case _RepayPayMethod.bankDeposit:
        return 'Bank deposit';
      case _RepayPayMethod.billPayment:
        return 'Bill payment';
    }
  }

  Future<void> _onPay() async {
    if (!_canPay) return;
    _dismissAll();
    final agreed = await WalletUserAgreementDialog.show(context);
    if (agreed != true || !mounted) return;
    widget.onPaid?.call(
      amount: _amount,
      paymentMethod: _methodLabel(_selectedMethod),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: CommonAppbar(title: AppLocalizations.of(context).repayTitle),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _dismissAll,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
                children: [
                  _recipientRow(),
                  16.verticalSpace,
                  _amountSection(),
                  32.verticalSpace,
                  _paymentMethodsSection(),
                  24.verticalSpace,
                ],
              ),
            ),
            _bottomArea(),
          ],
        ),
      ),
    );
  }

  Widget _recipientRow() => Padding(
    padding: EdgeInsets.symmetric(vertical: 4.h),
    child: Row(
      children: [
        Text(
          AppLocalizations.of(context).repaySendTo,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
        const Spacer(),
        _avatar(),
        8.horizontalSpace,
        Text(
          widget.payload.recipientName.isEmpty
              ? AppLocalizations.of(context).repayRecipient
              : widget.payload.recipientName,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    ),
  );

  Widget _amountSection() => GestureDetector(
    onTap: _openNumpad,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('\$', style: AppTextStyleSU.regular24(AppColors.lightText)),
          8.horizontalSpace,
          Text(
            _formatAmount(),
            style: AppTextStyleSU.semiBold(AppColors.newPrimaryColor, 40),
          ),
          if (_mode == _RepayMode.numpad)
            Container(
              margin: EdgeInsets.only(left: 2.w),
              width: 2.w,
              height: 32.h,
              color: AppColors.primaryColor,
            ),
        ],
      ),
    ),
  );

  Widget _paymentMethodsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).repayPaymentMethods,
          style: AppTextStyleSU.semiBold(AppColors.primaryText, 20),
        ),
        12.verticalSpace,
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(16.r),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _methodOption(
                type: _RepayPayMethod.applePay,
                svg: PaymentMethodSvgs.applePay,
                highlight: true,
              ),
              _methodDivider(),
              _methodOption(
                type: _RepayPayMethod.stripe,
                svg: PaymentMethodSvgs.stripe,
              ),
              _methodDivider(),
              _methodOption(
                type: _RepayPayMethod.bankDeposit,
                svg: PaymentMethodSvgs.bankDeposit,
              ),
              _methodDivider(),
              _methodOption(
                type: _RepayPayMethod.billPayment,
                svg: PaymentMethodSvgs.billPayment,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _methodOption({
    required _RepayPayMethod type,
    required String svg,
    bool highlight = false,
  }) {
    final isSelected = _selectedMethod == type;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = type),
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

  Widget _methodDivider() =>
      Container(height: 1, color: AppColors.fieldBorderColor);

  Widget _bottomArea() {
    if (_mode == _RepayMode.numpad) {
      return AmountNumpad(onKey: _onKey, onBackspace: _onBackspace);
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      child: AppCommonButton(
        width: double.infinity,
        text: AppLocalizations.of(context).repayPayButton,
        isDisabled: !_canPay,
        onPressed: _onPay,
      ),
    );
  }

  Widget _avatar() {
    final url = widget.payload.recipientAvatarUrl;
    return Container(
      width: 32.w,
      height: 32.w,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.backButtonBGColor,
      ),
      clipBehavior: Clip.antiAlias,
      child:
          url != null && url.contains('http')
              ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Icon(
                      Icons.person,
                      color: AppColors.subTextColor,
                      size: 18.r,
                    ),
              )
              : url != null
              ? Image.asset(ImagePath.profileImage1, fit: BoxFit.cover)
              : Icon(Icons.person, color: AppColors.subTextColor, size: 18.r),
    );
  }
}
