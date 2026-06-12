import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class PaymentSuccessView extends StatefulWidget {
  const PaymentSuccessView({super.key});

  @override
  State<PaymentSuccessView> createState() => _PaymentSuccessViewState();
}

class _PaymentSuccessViewState extends State<PaymentSuccessView> {
  static const Color _green = Color(0xFF6BB910);

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) Navigator.pop(context, true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.string(
              '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 24L21 30L33 18M44 24C44 35.0457 35.0457 44 24 44C12.9543 44 4 35.0457 4 24C4 12.9543 12.9543 4 24 4C35.0457 4 44 12.9543 44 24Z" stroke="#5EA500" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              width: 48,
              height: 48,
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).paymentSuccessPaymentComplete,
              style: AppTextStyleSU.semiBold20(_green),
            ),
            8.verticalSpace,
            Text(
              AppLocalizations.of(context).paymentSuccessNoFurtherAction,
              style: AppTextStyleSU.regular16(_green),
            ),
          ],
        ),
      ),
    );
  }
}
