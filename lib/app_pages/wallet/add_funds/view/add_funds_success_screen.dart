import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AddFundsSuccessScreen extends StatefulWidget {
  static const Color _success = Color(0xFF5EA500);

  final double amount;
  final String paymentMethod;

  const AddFundsSuccessScreen({
    super.key,
    required this.amount,
    required this.paymentMethod,
  });

  @override
  State<AddFundsSuccessScreen> createState() => _AddFundsSuccessScreenState();
}

class _AddFundsSuccessScreenState extends State<AddFundsSuccessScreen> {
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
    Navigator.of(context).pop();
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
        appBar: CommonAppbar(title: ''),
        body: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.string(
                  '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14 24L21 31L34 18M44 24C44 35.0457 35.0457 44 24 44C12.9543 44 4 35.0457 4 24C4 12.9543 12.9543 4 24 4C35.0457 4 44 12.9543 44 24Z" stroke="#5EA500" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
                20.verticalSpace,
                Text(
                  AppLocalizations.of(context).addFundsSuccessTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold20(
                    AddFundsSuccessScreen._success,
                  ).copyWith(height: 26 / 20),
                ),
                12.verticalSpace,
                Text(
                  AppLocalizations.of(context).addFundsSuccessNoAction,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular16(
                    AddFundsSuccessScreen._success,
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
