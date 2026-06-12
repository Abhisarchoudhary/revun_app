import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/loan/loan_models.dart';
import 'package:revun/app_pages/loan/refinance/refinance_flex_loan_screen.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ActiveLoanData {
  final LoanType type;
  final String loanNo;
  final double installmentAmount;
  final LoanFrequency frequency;
  final double penalty;
  final DateTime dueDate;
  final int installmentsPaid;
  final int installmentsTotal;
  final double creditScoreDeltaPct;
  final double remaining;
  final double percentComplete;

  const ActiveLoanData({
    required this.type,
    required this.loanNo,
    required this.installmentAmount,
    required this.frequency,
    required this.penalty,
    required this.dueDate,
    required this.installmentsPaid,
    required this.installmentsTotal,
    required this.creditScoreDeltaPct,
    required this.remaining,
    required this.percentComplete,
  });

  factory ActiveLoanData.instantSample() => ActiveLoanData(
    type: LoanType.instant,
    loanNo: '12345',
    installmentAmount: 382,
    frequency: LoanFrequency.biWeekly,
    penalty: 25,
    dueDate: DateTime(2026, 2, 2),
    installmentsPaid: 3,
    installmentsTotal: 12,
    creditScoreDeltaPct: 3.2,
    remaining: 1350,
    percentComplete: 0.25,
  );

  factory ActiveLoanData.flexSample() => ActiveLoanData(
    type: LoanType.flex,
    loanNo: '12345',
    installmentAmount: 30.76,
    frequency: LoanFrequency.weekly,
    penalty: 12.50,
    dueDate: DateTime(2026, 2, 2),
    installmentsPaid: 7,
    installmentsTotal: 52,
    creditScoreDeltaPct: 3.2,
    remaining: 4150,
    percentComplete: 0.17,
  );
}

class ActiveLoanScreen extends StatefulWidget {
  final LoanQuote justBorrowed;

  const ActiveLoanScreen({super.key, required this.justBorrowed});

  @override
  State<ActiveLoanScreen> createState() => _ActiveLoanScreenState();
}

class _ActiveLoanScreenState extends State<ActiveLoanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.justBorrowed.type == LoanType.instant ? 0 : 1,
    );
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  ActiveLoanData _data(LoanType type) {
    if (type == widget.justBorrowed.type) {
      final q = widget.justBorrowed;
      return ActiveLoanData(
        type: q.type,
        loanNo: '12345',
        installmentAmount: q.installment,
        frequency: q.frequency,
        penalty: 0,
        dueDate: DateTime.now().add(
          Duration(days: q.frequency == LoanFrequency.weekly ? 7 : 14),
        ),
        installmentsPaid: 0,
        installmentsTotal: q.weeksRemaining,
        creditScoreDeltaPct: 0,
        remaining: q.amount,
        percentComplete: 0,
      );
    }
    return type == LoanType.instant
        ? ActiveLoanData.instantSample()
        : ActiveLoanData.flexSample();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).loanTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _ActiveLoanView(data: _data(LoanType.instant)),
                _ActiveLoanView(data: _data(LoanType.flex)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final labels = [
      AppLocalizations.of(context).loanTabInstantLoanPadded,
      AppLocalizations.of(context).loanTabFlexLoanPadded,
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: SizedBox(
        height: 40.h,
        width: getScreenWidth() - 32,
        child: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: EdgeInsets.zero,
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(color: AppColors.primaryText, width: 2.h),
            insets: EdgeInsets.zero,
          ),
          dividerHeight: 0,
          indicatorSize: TabBarIndicatorSize.label,
          labelPadding: EdgeInsets.only(right: 16.w),
          labelColor: AppColors.primaryText,
          unselectedLabelColor: AppColors.secondaryText,
          tabs: List.generate(labels.length, (i) {
            final isActive = _tabController.index == i;
            return Tab(
              child: Text(
                labels[i],
                style:
                    isActive
                        ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                        : AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _ActiveLoanView extends StatelessWidget {
  final ActiveLoanData data;

  const _ActiveLoanView({required this.data});

  String _money(double v) {
    final f = NumberFormat('#,##0.00', 'en_US');
    return '\$${f.format(v)}';
  }

  String get _freqLabel =>
      data.frequency == LoanFrequency.weekly ? 'weekly' : 'bi-weekly';

  String get _typeLabel =>
      data.type == LoanType.instant ? 'Instant loan' : 'Flex loan';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(top: 16.h, bottom: 42.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          8.verticalSpace,
          _installmentCard(context),
          32.verticalSpace,
          _sectionTitle(AppLocalizations.of(context).loanRepaymentSectionTitle),
          24.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_money(data.remaining)} remaining',
                  style: AppTextStyleSU.regular20(AppColors.primaryText),
                ),
                16.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6.26),
                        child: LinearProgressIndicator(
                          value: 0.25,
                          minHeight: 4,
                          backgroundColor: AppColors.disableButtonColor,
                          valueColor: AlwaysStoppedAnimation(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                    16.horizontalSpace,
                    SizedBox(
                      width: 35.w,
                      child: Text(
                        '${(0.25 * 100).round()}%',
                        textAlign: TextAlign.right,
                        style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).loanPayOffTodaySaveFivePercent,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                16.verticalSpace,
                _payOffEarlyButton(context),
                8.verticalSpace,
                Center(
                  child: Text(
                    AppLocalizations.of(context).loanNoEarlyRepaymentPenalties,
                    style: AppTextStyleSU.semiBold14(AppColors.subTextColor),
                  ),
                ),
                16.verticalSpace,
                _refinanceButton(context),
                24.verticalSpace,
                _knowMoreLink(),
              ],
            ),
          ),
          32.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _importantInfo(context),
          ),
          32.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              AppLocalizations.of(context).loanPaymentsAutoDeductedDisclaimer,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Helvetica',
                fontWeight: FontWeight.w400,
                fontSize: 12.sp,
                color: const Color(0xFF6E7787),
                letterSpacing: 0.42,
                height: 17 / 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _installmentCard(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(16.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Loan no.: ${data.loanNo}',
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                  16.verticalSpace,
                  Text(
                    'Next $_freqLabel installment',
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                  14.verticalSpace,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _money(data.installmentAmount),
                              style: TextStyle(
                                fontFamily: 'Helvetica',
                                fontWeight: FontWeight.w400,
                                fontSize: 32.sp,
                                color: AppColors.primaryText,
                                letterSpacing: -0.32,
                                height: 28 / 32,
                              ),
                            ),
                            if (data.penalty > 0) ...[
                              12.verticalSpace,
                              Row(
                                children: [
                                  Text(
                                    '${_money(data.penalty)} penalty applied',
                                    style: AppTextStyleSU.semiBold14(
                                      const Color(0xFFFB2C36),
                                    ),
                                  ),
                                  8.horizontalSpace,
                                  Icon(
                                    Icons.info_outline,
                                    size: 18.w,
                                    color: const Color(0xFFFB2C36),
                                  ),
                                ],
                              ),
                            ],
                            12.verticalSpace,
                            Text(
                              DateFormat('dd/MM/yyyy').format(data.dueDate),
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SvgPicture.string(_lineChartSvg),
                    ],
                  ),
                ],
              ),
            ),
            16.verticalSpace,
            _autopayTile(context),
            16.verticalSpace,
            _statsRow(context),
          ],
        ),
      ),
    );
  }

  Widget _autopayTile(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context).loanAutopaymentsFromWallet,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 24.w,
            color: AppColors.primaryText,
          ),
        ],
      ),
    );
  }

  Widget _statsRow(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _twoToneNumber(
                  big: '${data.installmentsPaid}',
                  small: '/${data.installmentsTotal}',
                  bigColor: AppColors.primaryText,
                  smallColor: AppColors.subTextColor,
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).loanInstallmentsPaid,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _twoToneNumber(
                      big: data.creditScoreDeltaPct.toStringAsFixed(1),
                      small: '%',
                      bigColor: const Color(0xFF5EA500),
                      smallColor: const Color(0xFF5EA500),
                    ),
                    SvgPicture.string(_arrowUpSvg),
                  ],
                ),
                8.verticalSpace,
                Text(
                  AppLocalizations.of(context).loanCreditScore,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _twoToneNumber({
    required String big,
    required String small,
    required Color bigColor,
    required Color smallColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          big,
          style: TextStyle(
            fontFamily: 'Helvetica',
            fontWeight: FontWeight.w400,
            fontSize: 24.sp,
            color: bigColor,
            letterSpacing: -0.32,
            height: 28 / 24,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 2.h),
          child: Text(
            small,
            style: TextStyle(
              fontFamily: 'Helvetica',
              fontWeight: FontWeight.w400,
              fontSize: 14.sp,
              color: smallColor,
              letterSpacing: 0.384,
              height: 18.2 / 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _payOffEarlyButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.newPrimaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          elevation: 0,
        ),
        child: Text(
          AppLocalizations.of(context).loanPayOffEarly,
          style: AppTextStyleSU.semiBold18(Colors.white),
        ),
      ),
    );
  }

  Widget _refinanceButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (_) => RefinanceFlexLoanScreen(
                  snapshot: CurrentLoanSnapshot.sample(),
                ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        height: 50.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.newPrimaryColor, width: 1.5),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Text(
          AppLocalizations.of(context).loanRefinance,
          style: AppTextStyleSU.semiBold18(AppColors.newPrimaryColor),
        ),
      ),
    );
  }

  Widget _knowMoreLink() {
    return GestureDetector(
      onTap: () {},
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3.0),
            child: Text(
              'Know more about $_typeLabel',
              style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
            ),
          ),
          8.horizontalSpace,
          SvgPicture.string(
            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.5 2.5H17.5L17.5 7.5M17.5 2.5L10.8333 9.16667M8.33333 4.16667H6.5C5.09987 4.16667 4.3998 4.16667 3.86502 4.43915C3.39462 4.67883 3.01217 5.06129 2.77248 5.53169C2.5 6.06647 2.5 6.76654 2.5 8.16667V13.5C2.5 14.9001 2.5 15.6002 2.77248 16.135C3.01217 16.6054 3.39462 16.9878 3.86502 17.2275C4.3998 17.5 5.09987 17.5 6.5 17.5H11.8333C13.2335 17.5 13.9335 17.5 14.4683 17.2275C14.9387 16.9878 15.3212 16.6054 15.5608 16.135C15.8333 15.6002 15.8333 14.9001 15.8333 13.5V11.6667" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
          ),
        ],
      ),
    );
  }

  Widget _importantInfo(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      l10n.loanImportantInfoApr,
      l10n.loanImportantInfoInstantNoCreditCheck,
      l10n.loanImportantInfoFlexCreditVerification,
      l10n.loanImportantInfoFlexiblePaymentSchedules,
      l10n.loanImportantInfoEarlyRepaymentNoPenalties,
    ];
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.fieldBorderColor, width: 1),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.loanImportantInformationTitle,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
          12.verticalSpace,
          ...items.map(
            (item) => Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Text(
                '• $item',
                style: AppTextStyleSU.regular14(
                  const Color(0xFF4A5565),
                ).copyWith(height: 19.6 / 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Text(
        text,
        style: AppTextStyleSU.semiBold20(AppColors.primaryText),
      ),
    );
  }

  static const String _lineChartSvg =
      '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M29 29H12.6C12.0399 29 11.7599 29 11.546 28.891C11.3578 28.7951 11.2049 28.6422 11.109 28.454C11 28.2401 11 27.9601 11 27.4V11M28 16L24.0811 20.1827C23.9326 20.3412 23.8584 20.4204 23.7688 20.4614C23.6897 20.4976 23.6026 20.5125 23.516 20.5047C23.4179 20.4958 23.3215 20.4458 23.1287 20.3457L19.8713 18.6543C19.6785 18.5542 19.5821 18.5042 19.484 18.4953C19.3974 18.4875 19.3103 18.5024 19.2312 18.5386C19.1416 18.5796 19.0674 18.6588 18.9189 18.8173L15 23" stroke="#6E7787" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _arrowUpSvg =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 18.5V3M15 8L10 3L5 8" stroke="#5EA500" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';
}
