import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/my_stays/payment/bill_payment/bill_payment_gateway_screen.dart';
import 'package:revun/app_pages/my_stays/payment/bill_payment/bill_payment_models.dart';
import 'package:revun/app_pages/my_stays/payment/bill_payment/canadian_bank_logos.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class BillPaymentBankSelectScreen extends StatefulWidget {
  final double payableAmount;
  final List<CanadianBank> banks;

  const BillPaymentBankSelectScreen({
    super.key,
    required this.payableAmount,
    this.banks = CanadianBankLogos.defaultBanks,
  });

  @override
  State<BillPaymentBankSelectScreen> createState() =>
      _BillPaymentBankSelectScreenState();
}

class _BillPaymentBankSelectScreenState
    extends State<BillPaymentBankSelectScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final hasSelection = _selectedId != null;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          'Payment method',
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(top: 20.h, bottom: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
                    child: Text(
                      'Select bank',
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                    ),
                  ),
                  ...widget.banks.map(_bankRow),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: AppCommonButton(
              width: double.infinity,
              text: 'Continue',
              isDisabled: !hasSelection,
              onPressed: hasSelection ? _onContinue : () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _bankRow(CanadianBank bank) {
    final selected = _selectedId == bank.id;
    return InkWell(
      onTap: () => setState(() => _selectedId = bank.id),
      child: Container(
        height: 64.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        color: selected ? const Color(0xFFF7F9FC) : Colors.white,
        child: Row(
          children: [
            SizedBox(
              width: 50.w,
              height: 50.w,
              child: Image.asset(bank.logoAsset, fit: BoxFit.contain),
            ),
            16.horizontalSpace,
            Expanded(
              child: Text(
                bank.name,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onContinue() async {
    final bank = widget.banks.firstWhere((b) => b.id == _selectedId);
    final confirmed = await _showRedirectDialog();
    if (!mounted || confirmed != true) return;

    final payload = await Navigator.of(context).push<BillPaymentPayload>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'bill_payment_flow'),
        builder: (_) => BillPaymentGatewayScreen(
          bank: bank,
          payableAmount: widget.payableAmount,
        ),
      ),
    );
    if (!mounted || payload == null) return;
    Navigator.of(context).pop(payload);
  }

  Future<bool?> _showRedirectDialog() {
    return showDialog<bool>(
      context: context,
      barrierColor: const Color(0x80001D3D),
      builder: (ctx) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Text(
                      'You will be redirected to a trusted online banking website to make the payment.\n\nOnce the payment is successful, you will be brought back here',
                      textAlign: TextAlign.center,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                      ).copyWith(height: 22.4 / 16),
                    ),
                  ),
                  20.verticalSpace,
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => Navigator.pop(ctx, false),
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              child: Text(
                                'Cancel',
                                textAlign: TextAlign.center,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => Navigator.pop(ctx, true),
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              child: Text(
                                'Pay',
                                textAlign: TextAlign.center,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
