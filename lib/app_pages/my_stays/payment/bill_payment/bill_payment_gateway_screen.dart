import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/my_stays/payment/bill_payment/bill_payment_models.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class BillPaymentGatewayScreen extends StatefulWidget {
  final CanadianBank bank;
  final double payableAmount;

  const BillPaymentGatewayScreen({
    super.key,
    required this.bank,
    required this.payableAmount,
  });

  @override
  State<BillPaymentGatewayScreen> createState() =>
      _BillPaymentGatewayScreenState();
}

class _BillPaymentGatewayScreenState extends State<BillPaymentGatewayScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), _finish);
  }

  void _finish() {
    if (!mounted) return;
    final rng = Random();
    final ref = List.generate(5, (_) {
      const chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
      return chars[rng.nextInt(chars.length)];
    }).join();
    Navigator.of(context).pop(
      BillPaymentPayload(
        bank: widget.bank,
        referenceId: ref,
        paidAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Text(
            AppLocalizations.of(context).billPaymentGatewayRedirected,
            textAlign: TextAlign.center,
            style: AppTextStyleSU.semiBold18(AppColors.subTextColor),
          ),
        ),
      ),
    );
  }
}
