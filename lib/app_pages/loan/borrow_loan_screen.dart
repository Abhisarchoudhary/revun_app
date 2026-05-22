import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/loan/active_loan_screen.dart';
import 'package:revun/app_pages/loan/loan_dashboard_screen.dart';
import 'package:revun/app_pages/loan/loan_learn_more_screen.dart';
import 'package:revun/app_pages/loan/loan_models.dart';
import 'package:revun/app_pages/wallet/autopay/view/autopay_intro_screen.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class BorrowLoanScreen extends StatefulWidget {
  final LoanType type;
  final double monthlyRent;
  final DateTime leaseEndDate;
  final int? creditScore;
  final int? creditScoreMax;

  const BorrowLoanScreen({
    super.key,
    required this.type,
    required this.monthlyRent,
    required this.leaseEndDate,
    this.creditScore,
    this.creditScoreMax,
  });

  @override
  State<BorrowLoanScreen> createState() => _BorrowLoanScreenState();
}

class _BorrowLoanScreenState extends State<BorrowLoanScreen> {
  late double _amount;
  late double _maxAmount;
  LoanFrequency _frequency = LoanFrequency.weekly;
  bool _agreed = false;

  double get _interestRate => widget.type == LoanType.instant ? 19 : 14;

  double get _minAmount => 100;

  double get _stopValue =>
      widget.type == LoanType.instant ? 200 : widget.monthlyRent;

  @override
  void initState() {
    super.initState();
    _maxAmount =
        widget.type == LoanType.instant
            ? widget.monthlyRent
            : widget.monthlyRent * 2.5;
    _amount = _maxAmount;
  }

  int get _weeksRemaining {
    final now = DateTime.now();
    final diff = widget.leaseEndDate.difference(now).inDays;
    return (diff / 7).floor().clamp(1, 999);
  }

  LoanQuote get _quote => LoanQuote(
    type: widget.type,
    amount: _amount,
    weeksRemaining: _weeksRemaining,
    interestRatePct: _interestRate,
    frequency: _frequency,
  );

  String _money(double v) {
    final f = NumberFormat('#,##0.00', 'en_US');
    return '\$${f.format(v)}';
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.type == LoanType.instant ? 'Instant loan' : 'Flex loan';
    final otherType =
        widget.type == LoanType.instant ? LoanType.flex : LoanType.instant;
    final otherTitle =
        otherType == LoanType.instant ? 'Instant loan' : 'Flex loan';
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          title,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  10.verticalSpace,
                  _personalizedCard(),
                  24.verticalSpace,
                  if (widget.creditScore != null) ...[
                    _creditScoreRow(),
                    24.verticalSpace,
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: _kvLabel(
                          'Monthly rent',
                          _money(widget.monthlyRent),
                        ),
                      ),
                      Expanded(
                        child: _kvLabel(
                          'Lease end',
                          DateFormat('dd/MM/yyyy').format(widget.leaseEndDate),
                        ),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  GestureDetector(
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) =>
                                    LoanLearnMoreScreen(initialTab: otherType),
                          ),
                        ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Know more about $otherTitle',
                          style: AppTextStyleSU.semiBold16(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                        8.horizontalSpace,
                        SvgPicture.string(
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.5 2.5H17.5L17.5 7.5M17.5 2.5L10.8333 9.16667M8.33333 4.16667H6.5C5.09987 4.16667 4.3998 4.16667 3.86502 4.43915C3.39462 4.67883 3.01217 5.06129 2.77248 5.53169C2.5 6.06647 2.5 6.76654 2.5 8.16667V13.5C2.5 14.9001 2.5 15.6002 2.77248 16.135C3.01217 16.6054 3.39462 16.9878 3.86502 17.2275C4.3998 17.5 5.09987 17.5 6.5 17.5H11.8333C13.2335 17.5 13.9335 17.5 14.4683 17.2275C14.9387 16.9878 15.3212 16.6054 15.5608 16.135C15.8333 15.6002 15.8333 14.9001 15.8333 13.5V11.6667" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _bottomBar(),
        ],
      ),
    );
  }

  Widget _personalizedCard() {
    final q = _quote;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F7F8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.star_rounded,
                size: 20.w,
                color: const Color(0xFFE8B931),
              ),
              10.horizontalSpace,
              Text(
                'Personalized',
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),
          12.verticalSpace,
          Text(
            '${_money(q.amount)} for ${q.weeksRemaining} weeks\nwith installment of ${_money(q.installment)}',
            style: AppTextStyleSU.semiBold24(
              AppColors.primaryText,
            ).copyWith(height: 28 / 20),
          ),
          16.verticalSpace,
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primaryText,
                    inactiveTrackColor: AppColors.disableButtonColor,
                    thumbColor: AppColors.primaryText,
                    overlayColor: AppColors.primaryText.withValues(alpha: 0.12),
                    trackHeight: 2,
                  ),
                  child: LayoutBuilder(
                    builder: (ctx, c) {
                      const horizPad = 64.0;
                      final trackW = c.maxWidth - horizPad * 2;
                      final range = _maxAmount - _minAmount;
                      final stopFrac =
                          range <= 0
                              ? 0.0
                              : ((_stopValue - _minAmount) / range).clamp(
                                0.0,
                                1.0,
                              );
                      final stopLeft = horizPad + trackW * stopFrac - 1;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Slider(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            value: _amount,
                            min: _minAmount,
                            max: _maxAmount,
                            onChanged: (v) => setState(() => _amount = v),
                          ),
                          Positioned(
                            left: stopLeft,
                            top: 0,
                            bottom: 0,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  width: 2,
                                  height: 10.h,
                                  color: const Color(0xFFEB1C26),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              20.horizontalSpace,
              Container(
                width: 120.w,
                height: 50,
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  '\$ ${q.amount.toStringAsFixed(0)}',
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular20(AppColors.primaryText),
                ),
              ),
            ],
          ),
          16.verticalSpace,
          _freqRow(LoanFrequency.weekly, 'Weekly', q.weeklyPayment),
          26.verticalSpace,
          _freqRow(LoanFrequency.biWeekly, 'Bi-weekly', q.biWeeklyPayment),
        ],
      ),
    );
  }

  Widget _freqRow(LoanFrequency f, String label, double amount) {
    final selected = _frequency == f;
    return InkWell(
      onTap: () => setState(() => _frequency = f),
      child: Row(
        children: [
          Container(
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
                          color: AppColors.primaryText,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                    : null,
          ),
          12.horizontalSpace,
          Expanded(
            child: Text(
              label,
              style:
                  selected
                      ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                      : AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ),
          Text(
            _money(amount),
            style: AppTextStyleSU.regular16(AppColors.subTextColor),
          ),
        ],
      ),
    );
  }

  Widget _creditScoreRow() {
    final score = widget.creditScore ?? 0;
    final max = widget.creditScoreMax ?? 140;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Credit score',
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
              ),
              8.verticalSpace,
              Text(
                '$score/$max',
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 48.w,
          height: 48.w,
          child: SvgPicture.string(_creditGaugeSvg(score / max)),
        ),
      ],
    );
  }

  String _creditGaugeSvg(double frac) {
    final clamped = frac.clamp(0.0, 1.0);
    final endAngle = math.pi + math.pi * clamped;
    const cx = 24.0;
    const cy = 28.0;
    const r = 20.0;
    final endX = cx + r * math.cos(endAngle);
    final endY = cy + r * math.sin(endAngle);
    final start = 'M ${cx - r} $cy';
    final arc =
        'A $r $r 0 0 1 ${endX.toStringAsFixed(2)} ${endY.toStringAsFixed(2)}';
    return '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M 4 28 A 20 20 0 0 1 44 28" stroke="#E5E7EB" stroke-width="4" stroke-linecap="round" fill="none"/>
<path d="$start $arc" stroke="#EB5E28" stroke-width="4" stroke-linecap="round" fill="none"/>
<circle cx="${endX.toStringAsFixed(2)}" cy="${endY.toStringAsFixed(2)}" r="3" fill="#001D3D"/>
</svg>''';
  }

  Widget _kvLabel(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyleSU.regular14(AppColors.secondaryText)),
        8.verticalSpace,
        Text(value, style: AppTextStyleSU.regular18(AppColors.primaryText)),
      ],
    );
  }

  Widget _bottomBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _agreed = !_agreed),
                  child: Container(
                    width: 22.w,
                    height: 22.w,
                    margin: EdgeInsets.only(top: 2.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      border: Border.all(
                        color:
                            _agreed
                                ? AppColors.newPrimaryColor
                                : AppColors.textSecondary,
                        width: 1.5,
                      ),
                      color: _agreed ? AppColors.newPrimaryColor : Colors.white,
                    ),
                    child:
                        _agreed
                            ? Icon(Icons.check, color: Colors.white, size: 16.w)
                            : null,
                  ),
                ),
                10.horizontalSpace,
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: AppTextStyleSU.regular14(
                        AppColors.primaryText,
                      ).copyWith(height: 1.5),
                      children: [
                        const TextSpan(text: "I've read and agree to RYPM's "),
                        TextSpan(
                          text: 'Terms &\nConditions',
                          style: AppTextStyleSU.regular14(
                            AppColors.newPrimaryColor,
                          ).copyWith(decoration: TextDecoration.underline),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            12.verticalSpace,
            _SwipeToBorrow(enabled: _agreed, onConfirmed: _onConfirmed),
          ],
        ),
      ),
    );
  }

  bool get _flexIneligible =>
      widget.type == LoanType.flex &&
      widget.creditScore != null &&
      widget.creditScore! < LoanDashboardScreen.flexEligibilityThreshold;

  void _onConfirmed() {
    if (!_agreed) {
      ShowAppMessage.showToast('Please agree to Terms & Conditions');
      return;
    }
    if (_flexIneligible) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (_) => LoanDashboardScreen(
                initialTab: LoanType.flex,
                flexEligibility: FlexEligibility.ineligible,
                monthlyRent: widget.monthlyRent,
                leaseEndDate: widget.leaseEndDate,
                creditScore: widget.creditScore,
                creditScoreMax: widget.creditScoreMax,
              ),
        ),
      );
      return;
    }
    final quote = _quote;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (ctx) => AutoPayIntroScreen(
              onComplete: () {
                Navigator.pushAndRemoveUntil(
                  ctx,
                  MaterialPageRoute(
                    builder: (_) => ActiveLoanScreen(justBorrowed: quote),
                  ),
                  (route) => route.settings.name == AppRoutes.walletPage,
                );
              },
            ),
      ),
    );
  }
}

class _SwipeToBorrow extends StatefulWidget {
  final bool enabled;
  final VoidCallback onConfirmed;

  const _SwipeToBorrow({required this.enabled, required this.onConfirmed});

  @override
  State<_SwipeToBorrow> createState() => _SwipeToBorrowState();
}

class _SwipeToBorrowState extends State<_SwipeToBorrow> {
  double _dragX = 0;
  double _trackWidth = 0;
  final double _thumbSize = 48;

  void _reset() => setState(() => _dragX = 0);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        _trackWidth = c.maxWidth;
        final maxDrag = (_trackWidth - _thumbSize).clamp(0, double.infinity);
        final bg =
            widget.enabled
                ? AppColors.newPrimaryColor
                : AppColors.disableButtonColor;
        final textColor =
            widget.enabled ? Colors.white : AppColors.subTextColor;
        return Container(
          height: 56.h,
          width: getScreenWidth() - 32,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                'Swipe to borrow',
                style: AppTextStyleSU.semiBold18(textColor),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                left: _dragX,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  onHorizontalDragUpdate:
                      widget.enabled
                          ? (d) {
                            setState(() {
                              _dragX = (_dragX + d.delta.dx).clamp(
                                0.0,
                                maxDrag.toDouble(),
                              );
                            });
                          }
                          : null,
                  onHorizontalDragEnd:
                      widget.enabled
                          ? (_) {
                            if (_dragX >= maxDrag - 100) {
                              widget.onConfirmed();
                              _reset();
                            } else {
                              _reset();
                            }
                          }
                          : null,
                  child: Container(
                    width: _thumbSize.w,
                    margin: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color:
                          widget.enabled
                              ? AppColors.secondaryText
                              : AppColors.newPrimaryColor,
                      size: 28.w,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
