import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/view/transaction_details.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

typedef PaymentSuccessCallback = void Function({
  required double paidAmount,
  required List<BreakdownItem> breakdown,
  required String paymentMethod,
});

class PaymentSuccessScreen extends StatefulWidget {
  static const Color _success = Color(0xFF5EA500);

  final double paidAmount;
  final List<BreakdownItem> breakdown;
  final String paymentMethod;
  final PaymentSuccessCallback? onDone;

  const PaymentSuccessScreen({
    super.key,
    required this.paidAmount,
    required this.breakdown,
    required this.paymentMethod,
    this.onDone,
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  Timer? _autoCloseTimer;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _autoCloseTimer = Timer(const Duration(seconds: 3), _close);
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    super.dispose();
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    widget.onDone?.call(
      paidAmount: widget.paidAmount,
      breakdown: widget.breakdown,
      paymentMethod: widget.paymentMethod,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _autoCloseTimer?.cancel();
        _close();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.string(
                  '''<svg width="43" height="43" viewBox="0 0 43 43" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.5 21.5L18.5 27.5L30.5 15.5M41.5 21.5C41.5 32.5457 32.5457 41.5 21.5 41.5C10.4543 41.5 1.5 32.5457 1.5 21.5C1.5 10.4543 10.4543 1.5 21.5 1.5C32.5457 1.5 41.5 10.4543 41.5 21.5Z" stroke="#5EA500" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
                20.verticalSpace,
                Text(
                  AppLocalizations.of(context).paymentSuccessComplete,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold20(
                    PaymentSuccessScreen._success,
                  ).copyWith(height: 26 / 20),
                ),
                12.verticalSpace,
                Text(
                  AppLocalizations.of(context).paymentSuccessNoActionRequired,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular16(
                    PaymentSuccessScreen._success,
                  ).copyWith(height: 22.4 / 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
