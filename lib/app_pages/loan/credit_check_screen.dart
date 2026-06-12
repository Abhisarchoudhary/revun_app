import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/loan/borrow_loan_screen.dart';
import 'package:revun/app_pages/loan/loan_models.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class CreditCheckScreen extends StatefulWidget {
  final double monthlyRent;
  final DateTime leaseEndDate;
  final Duration duration;

  const CreditCheckScreen({
    super.key,
    required this.monthlyRent,
    required this.leaseEndDate,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<CreditCheckScreen> createState() => _CreditCheckScreenState();
}

class _CreditCheckScreenState extends State<CreditCheckScreen> {
  bool _almostThere = false;
  Timer? _switchTimer;
  Timer? _doneTimer;

  static const Color _green = Color(0xFF5EA500);

  @override
  void initState() {
    super.initState();
    final switchMs = (widget.duration.inMilliseconds * 0.6).round();
    _switchTimer = Timer(Duration(milliseconds: switchMs), () {
      if (mounted) setState(() => _almostThere = true);
    });
    _doneTimer = Timer(widget.duration, _onDone);
  }

  @override
  void dispose() {
    _switchTimer?.cancel();
    _doneTimer?.cancel();
    super.dispose();
  }

  void _onDone() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BorrowLoanScreen(
          type: LoanType.flex,
          monthlyRent: widget.monthlyRent,
          leaseEndDate: widget.leaseEndDate,
          creditScore: 29,
          creditScoreMax: 140,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).loanTypeFlexLoan,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.string(_checkCircleSvg, width: 48.w, height: 48.w),
              20.verticalSpace,
              Text(
                AppLocalizations.of(context).loanCheckingYourCreditScore,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontWeight: FontWeight.w700,
                  fontSize: 20.sp,
                  color: _green,
                  height: 26 / 20,
                ),
              ),
              12.verticalSpace,
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  _almostThere
                      ? AppLocalizations.of(context).loanCreditCheckAlmostThere
                      : AppLocalizations.of(
                        context,
                      ).loanCreditCheckGiveUsAMoment,
                  key: ValueKey(_almostThere),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Helvetica',
                    fontWeight: FontWeight.w400,
                    fontSize: 16.sp,
                    color: _green,
                    letterSpacing: 0.32,
                    height: 22.4 / 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const String _checkCircleSvg =
      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="24" cy="24" r="20" stroke="#5EA500" stroke-width="3" fill="none"/>
<path d="M16 24 L22 30 L33 18" stroke="#5EA500" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
</svg>''';
}
