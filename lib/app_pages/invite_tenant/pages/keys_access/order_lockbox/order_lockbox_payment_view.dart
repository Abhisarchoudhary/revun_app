import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/keys_access_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/payment_success_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_lockbox/order_lockbox_detail_view.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_svgs.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class OrderLockboxPaymentView extends StatefulWidget {
  const OrderLockboxPaymentView({super.key});

  @override
  State<OrderLockboxPaymentView> createState() =>
      _OrderLockboxPaymentViewState();
}

class _OrderLockboxPaymentViewState extends State<OrderLockboxPaymentView> {
  static const Color _primary = Color(0xFF001D3D);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _blue = Color(0xFF176FEB);
  static const Color _border = Color(0xFFF3F4F6);

  static const double _lockboxPrice = 49.99;
  static const double _deliveryFee = 49.99;
  static const double _tax = 12.99;
  static const double _total = 112.97;

  final ValueNotifier<int> _selectedPaymentMethod = ValueNotifier(0);

  @override
  void dispose() {
    _selectedPaymentMethod.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).orderLockboxPaymentTitle,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).orderLockboxPaymentPriceBreakdown,
                    style: AppTextStyleSU.semiBold20(_primary),
                  ),
                  16.verticalSpace,
                  _priceCard(),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).orderLockboxPaymentPaymentMethods,
                    style: AppTextStyleSU.semiBold20(_primary),
                  ),
                  16.verticalSpace,
                  _paymentMethods(),
                ],
              ),
            ),
          ),
          _bottom(),
        ],
      ),
    );
  }

  Widget _priceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: _border, width: 1.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          _priceRow(
            AppLocalizations.of(context).orderLockboxPaymentLockboxPrice,
            "\$${_lockboxPrice.toStringAsFixed(2)}",
          ),
          12.verticalSpace,
          _priceRow(
            AppLocalizations.of(context).orderLockboxPaymentDeliveryFees,
            "\$${_deliveryFee.toStringAsFixed(2)}",
          ),
          12.verticalSpace,
          _priceRow(
            AppLocalizations.of(context).orderLockboxPaymentTaxHst,
            "\$${_tax.toStringAsFixed(2)}",
          ),
          12.verticalSpace,
          _priceRow(
            AppLocalizations.of(context).orderLockboxPaymentTotal,
            "\$${_total.toStringAsFixed(2)}",
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style:
                  bold
                      ? AppTextStyleSU.semiBold16(_primary)
                      : AppTextStyleSU.regular16(_subtext),
            ),
          ),
          Text(
            value,
            style:
                bold
                    ? AppTextStyleSU.semiBold16(_primary)
                    : AppTextStyleSU.regular16(_primary),
          ),
        ],
      ),
    );
  }

  Widget _paymentMethods() {
    return ValueListenableBuilder<int>(
      valueListenable: _selectedPaymentMethod,
      builder: (context, value, _) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(width: 1.5, color: AppColors.fieldBorderColor),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _selectedPaymentMethod.value = 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 30,
                  ),
                  decoration: BoxDecoration(
                    color:
                        value == 0 ? AppColors.selectedBGColor : Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16.r),
                    ),
                  ),
                  child: Row(
                    children: [
                      _RadioDot(selected: value == 0),
                      12.horizontalSpace,
                      Expanded(
                        child: SvgPicture.string(
                          PaymentMethodSvgs.applePay,
                          height: 22,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(height: 1, color: AppColors.fieldBorderColor),
              GestureDetector(
                onTap: () => _selectedPaymentMethod.value = 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 30,
                  ),
                  decoration: BoxDecoration(
                    color:
                        value == 1 ? AppColors.selectedBGColor : Colors.white,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(16.r),
                    ),
                  ),
                  child: Row(
                    children: [
                      _RadioDot(selected: value == 1),
                      12.horizontalSpace,
                      Expanded(
                        child: SvgPicture.string(
                          PaymentMethodSvgs.stripe,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bottom() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: _onComplete,
          child: Container(
            height: 50.h,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              AppLocalizations.of(context).orderLockboxPaymentCompletePayment,
              style: AppTextStyleSU.semiBold18(Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onComplete() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaymentSuccessView()),
    );
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const OrderLockboxDetailView()),
      (route) => route.settings.name == KeysAccessView.name,
    );
  }
}

class _RadioDot extends StatelessWidget {
  final bool selected;

  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primaryText, width: 2),
      ),
      child:
          selected
              ? Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryText,
                  ),
                ),
              )
              : null,
    );
  }
}
