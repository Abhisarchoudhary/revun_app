import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/loan/loan_models.dart';
import 'package:revun/app_pages/loan/refinance/refinance_success_screen.dart';
import 'package:revun/app_pages/loan/refinance/widgets/swipe_to_refinance.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class CurrentLoanSnapshot {
  final double loanAmount;
  final double repaid;
  final double repaidPct;
  final double weeklyInstallment;
  final int installmentsPaid;
  final int creditScore;
  final double creditScoreDeltaPct;

  const CurrentLoanSnapshot({
    required this.loanAmount,
    required this.repaid,
    required this.repaidPct,
    required this.weeklyInstallment,
    required this.installmentsPaid,
    required this.creditScore,
    required this.creditScoreDeltaPct,
  });

  factory CurrentLoanSnapshot.sample() => const CurrentLoanSnapshot(
    loanAmount: 4500,
    repaid: 700,
    repaidPct: 24,
    weeklyInstallment: 13.88,
    installmentsPaid: 3,
    creditScore: 132,
    creditScoreDeltaPct: 3.12,
  );
}

class RefinanceFlexLoanScreen extends StatefulWidget {
  final CurrentLoanSnapshot snapshot;
  final double minAmount;
  final double maxAmount;
  final double stopAmount;

  const RefinanceFlexLoanScreen({
    super.key,
    required this.snapshot,
    this.minAmount = 3800,
    this.maxAmount = 5000,
    this.stopAmount = 4250,
  });

  @override
  State<RefinanceFlexLoanScreen> createState() =>
      _RefinanceFlexLoanScreenState();
}

class _RefinanceFlexLoanScreenState extends State<RefinanceFlexLoanScreen> {
  late double _amount = widget.maxAmount;
  LoanFrequency _frequency = LoanFrequency.weekly;
  bool _agreed = false;

  // Weekly factor reverse-engineered from Figma values:
  //  $5000 → $18.26 ; $4250 → $15.52 ; $3800 → $13.88
  //  ratio ≈ amount * 0.003652
  static const double _weeklyFactor = 0.003652;

  double get _weeklyInstallment => _amount * _weeklyFactor;
  double get _biWeeklyInstallment => _weeklyInstallment * 2;

  String _money(double v) {
    final f = NumberFormat('#,##0.00', 'en_US');
    return '\$${f.format(v)}';
  }

  bool get _canRefinance => _agreed;

  void _onRefinanceComplete() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RefinanceSuccessScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          'Refinance Flex loan',
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Refinance',
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  10.verticalSpace,
                  Text(
                    'By refinancing, you can adjust your loan terms to better '
                    'fit your needs, and installments will be recalculated '
                    'accordingly.',
                    style: AppTextStyleSU.regular14(AppColors.subTextColor)
                        .copyWith(height: 1.4),
                  ),
                  20.verticalSpace,
                  _sliderRow(),
                  20.verticalSpace,
                  _freqRow(LoanFrequency.weekly, 'Weekly', _weeklyInstallment),
                  18.verticalSpace,
                  _freqRow(
                    LoanFrequency.biWeekly,
                    'Bi-weekly',
                    _biWeeklyInstallment,
                  ),
                  20.verticalSpace,
                  _currentLoanCard(),
                  16.verticalSpace,
                  _importantInfoCard(),
                  20.verticalSpace,
                  _termsRow(),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
            child: SafeArea(
              top: false,
              child: SwipeToRefinance(
                enabled: _canRefinance,
                onComplete: _onRefinanceComplete,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderRow() {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: AppColors.primaryText,
        inactiveTrackColor: AppColors.disableButtonColor,
        thumbColor: AppColors.primaryText,
        overlayColor: AppColors.primaryText.withValues(alpha: 0.12),
        trackHeight: 2,
      ),
      child: LayoutBuilder(
        builder: (ctx, c) {
          const horizPad = 12.0;
          final trackW = c.maxWidth - 130.w - horizPad * 2;
          final range = widget.maxAmount - widget.minAmount;
          final stopFrac =
              range <= 0
                  ? 0.0
                  : ((widget.stopAmount - widget.minAmount) / range).clamp(
                    0.0,
                    1.0,
                  );
          final stopLeft = horizPad + trackW * stopFrac - 1;
          return Row(
            children: [
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Slider(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      value: _amount,
                      min: widget.minAmount,
                      max: widget.maxAmount,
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
                ),
              ),
              12.horizontalSpace,
              Container(
                width: 110.w,
                height: 44.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F4F8),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  '\$ ${_amount.toStringAsFixed(0)}',
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _freqRow(LoanFrequency value, String label, double amount) {
    final selected = _frequency == value;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _frequency = value),
      child: Row(
        children: [
          Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? AppColors.primaryText
                    : const Color(0xFFCBD2DC),
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: selected
                ? Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF001D3D),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          12.horizontalSpace,
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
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

  Widget _currentLoanCard() {
    final s = widget.snapshot;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FB),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You current loan details',
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
          14.verticalSpace,
          _summaryRow('Loan amount', _money(s.loanAmount)),
          _summaryRow(
            'Repaid',
            '${_money(s.repaid)}  (${s.repaidPct.toStringAsFixed(0)}%)',
          ),
          _summaryRow('Weekly installment', _money(s.weeklyInstallment)),
          _summaryRow('Installments paid', '${s.installmentsPaid}'),
          _summaryRow(
            'Credit score',
            '${s.creditScore}',
            trailing: Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${s.creditScoreDeltaPct.toStringAsFixed(2)}%',
                    style: AppTextStyleSU.semiBold14(const Color(0xFF5EA500)),
                  ),
                  Icon(
                    Icons.arrow_upward_rounded,
                    size: 14.w,
                    color: const Color(0xFF5EA500),
                  ),
                ],
              ),
            ),
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    Widget? trailing,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular14(AppColors.subTextColor),
            ),
          ),
          Text(value, style: AppTextStyleSU.regular14(AppColors.primaryText)),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _importantInfoCard() {
    final bullets = [
      'Refinance can be done once in a month.',
      'Eligibility for the loan amount increase in refinancing depends on '
          'your Punctuality Score.',
      'Flexible payment schedules available to match your pay frequency',
      'Early repayment accepted with no penalties',
    ];
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Important information',
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
          14.verticalSpace,
          for (final b in bullets)
            Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '•  ',
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                  Expanded(
                    child: Text(
                      b,
                      style: AppTextStyleSU.regular14(AppColors.primaryText)
                          .copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _termsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _agreed = !_agreed),
          child: Container(
            width: 20.w,
            height: 20.w,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              color: _agreed ? AppColors.newPrimaryColor : Colors.white,
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(
                color: _agreed
                    ? AppColors.newPrimaryColor
                    : const Color(0xFF9AA2B0),
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: _agreed
                ? Icon(Icons.check, size: 14.w, color: Colors.white)
                : null,
          ),
        ),
        10.horizontalSpace,
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular14(AppColors.primaryText)
                  .copyWith(height: 1.4),
              children: [
                const TextSpan(text: "I've read and agree to RYPM's "),
                TextSpan(
                  text: 'Terms & Conditions',
                  style: AppTextStyleSU.regular14(AppColors.newPrimaryColor)
                      .copyWith(decoration: TextDecoration.underline),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
