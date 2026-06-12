import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_svgs.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum WalletPaymentMethod { applePay, stripe, bankDeposit, billPayment }

class SelectPaymentMethodScreen extends StatefulWidget {
  final String appBarTitle;
  final String heading;
  final String ctaText;

  const SelectPaymentMethodScreen({
    super.key,
    this.appBarTitle = 'Pay Due',
    this.heading = 'Payment Methods',
    this.ctaText = 'Pay',
  });

  static Future<String?> show(BuildContext context) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const SelectPaymentMethodScreen()),
    );
  }

  @override
  State<SelectPaymentMethodScreen> createState() =>
      _SelectPaymentMethodScreenState();
}

class _SelectPaymentMethodScreenState extends State<SelectPaymentMethodScreen> {
  WalletPaymentMethod _selected = WalletPaymentMethod.applePay;

  String _label(BuildContext context, WalletPaymentMethod m) {
    switch (m) {
      case WalletPaymentMethod.applePay:
        return AppLocalizations.of(context).selectPaymentMethodApplePay;
      case WalletPaymentMethod.stripe:
        return AppLocalizations.of(context).selectPaymentMethodStripe;
      case WalletPaymentMethod.bankDeposit:
        return AppLocalizations.of(context).selectPaymentMethodBankDeposit;
      case WalletPaymentMethod.billPayment:
        return AppLocalizations.of(context).selectPaymentMethodBillPayment;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: widget.appBarTitle),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
              children: [
                Text(
                  widget.heading,
                  style: AppTextStyleSU.semiBold(AppColors.primaryText, 20),
                ),
                12.verticalSpace,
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
                        type: WalletPaymentMethod.applePay,
                        svg: PaymentMethodSvgs.applePay,
                      ),
                      _divider(),
                      _option(
                        type: WalletPaymentMethod.stripe,
                        svg: PaymentMethodSvgs.stripe,
                      ),
                      _divider(),
                      _option(
                        type: WalletPaymentMethod.bankDeposit,
                        svg: PaymentMethodSvgs.bankDeposit,
                        trailing: Text(
                          AppLocalizations.of(
                            context,
                          ).selectPaymentMethodChequeCash,
                          style: AppTextStyleSU.regular14(
                            AppColors.secondaryText,
                          ),
                        ),
                      ),
                      _divider(),
                      _option(
                        type: WalletPaymentMethod.billPayment,
                        svg: PaymentMethodSvgs.billPayment,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: AppCommonButton(
              width: double.infinity,
              text: widget.ctaText,
              onPressed:
                  () => Navigator.of(context).pop(_label(context, _selected)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _option({
    required WalletPaymentMethod type,
    required String svg,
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
