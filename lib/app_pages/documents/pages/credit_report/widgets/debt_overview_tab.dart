import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

// ---------------------------------------------------------------------------
// Debt Overview Tab
// ---------------------------------------------------------------------------

class DebtOverviewTab extends StatelessWidget {
  const DebtOverviewTab({super.key});

  static const List<_DebtItem> _items = [
    _DebtItem(
      icon: Icons.credit_card_outlined,
      title: 'Revolving credit',
      badge: '2 cards',
      subtitle: 'Public court overview',
      percentUsed: 0.50,
      balance: '\$14,966',
      limit: '\$28,000',
      monthlyPayments: '\$129',
      pastDue: '\$5,514',
      isUpToDate: false,
      statusLabel: '90+ days late',
    ),
    _DebtItem(
      icon: Icons.school_outlined,
      title: 'Student loans',
      badge: '1 loan',
      subtitle: 'Loans for education',
      percentUsed: 0.34,
      balance: '\$22,883',
      limit: '\$66,150',
      monthlyPayments: '\$322',
      pastDue: '\$0',
      isUpToDate: true,
      statusLabel: 'Up to date',
    ),
    _DebtItem(
      icon: Icons.directions_car_outlined,
      title: 'Automobile loans',
      badge: '1 loan',
      subtitle: 'Loans to purchase vehicles',
      percentUsed: 0.80,
      balance: '\$22,113',
      limit: '\$24,576',
      monthlyPayments: '\$409.5',
      pastDue: '\$0',
      isUpToDate: true,
      statusLabel: 'Up to date',
    ),
    _DebtItem(
      icon: Icons.home_outlined,
      title: 'Mortgage loans',
      badge: '1 loan',
      subtitle: 'Public to purchase property',
      percentUsed: 0.93,
      balance: '\$153,460',
      limit: '\$185,000',
      monthlyPayments: '\$628',
      pastDue: '\$10,893',
      isUpToDate: false,
      statusLabel: '90+ days late',
    ),
    _DebtItem(
      icon: Icons.attach_money,
      title: 'Other debts',
      badge: '1 loan',
      subtitle: 'Public to purchase property',
      percentUsed: 0.73,
      balance: '\$7,436',
      limit: '\$10,000',
      monthlyPayments: '\$129',
      pastDue: '\$7,436',
      isUpToDate: false,
      statusLabel: '90+ days late',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).creditReportDebtSummary,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
          24.verticalSpace,

          // ── Summary cards ───────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _SummaryCard(
                  label: AppLocalizations.of(context).creditReportMonthlyDebtPayments,
                  value: '\$1,617',
                  gap: 23,
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: _SummaryCard(
                  label: AppLocalizations.of(context).creditReportTotalDebtOwed,
                  value: '\$220,863',
                  gap: 40,
                ),
              ),
            ],
          ),

          20.verticalSpace,

          // ── Debt category cards ─────────────────────────────────────────
          for (int i = 0; i < _items.length; i++) ...[
            _DebtCard(item: _items[i]),
            if (i != _items.length - 1) 16.verticalSpace,
          ],

          32.verticalSpace,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Summary card (Monthly debt payments / Total debt owed)
// ---------------------------------------------------------------------------

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final double gap;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.gap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100.h,
      padding: EdgeInsets.only(left: 16.w, top: 12.h, right: 12.w),
      decoration: BoxDecoration(
        color: AppColors.dividerColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyleSU.regular14(
                    AppColors.primaryText,
                    textHeight: 18 / 14,
                  ),
                ),
              ),
              4.horizontalSpace,
              Icon(
                Icons.info_outline,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          gap.verticalSpace,
          Text(value, style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Debt category card (expandable)
// ---------------------------------------------------------------------------

class _DebtItem {
  final IconData icon;
  final String title;
  final String badge;
  final String subtitle;
  final double percentUsed;
  final String balance;
  final String limit;
  final String monthlyPayments;
  final String pastDue;
  final bool isUpToDate;
  final String statusLabel;

  const _DebtItem({
    required this.icon,
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.percentUsed,
    required this.balance,
    required this.limit,
    required this.monthlyPayments,
    required this.pastDue,
    required this.isUpToDate,
    required this.statusLabel,
  });
}

class _DebtCard extends StatefulWidget {
  final _DebtItem item;

  const _DebtCard({required this.item});

  @override
  State<_DebtCard> createState() => _DebtCardState();
}

class _DebtCardState extends State<_DebtCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.lightGrayBorderColor),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(item.icon, size: 22, color: AppColors.primaryText),
                16.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.title,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                          8.horizontalSpace,
                          Container(
                            height: 27.h,
                            width: 68.w,
                            // padding: EdgeInsets.symmetric(
                            //   horizontal: 8.w,
                            //   vertical: 3.h,
                            // ),
                            decoration: BoxDecoration(
                              color: AppColors.selectedBGColor,
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                            child: Center(
                              child: Text(
                                item.badge,
                                textAlign: TextAlign.center,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      12.verticalSpace,
                      Text(
                        item.subtitle,
                        style: AppTextStyleSU.regular15(
                          AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                8.horizontalSpace,
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  behavior: HitTestBehavior.opaque,
                  child: Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 24,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),

          if (_expanded) ...[
            Container(height: 1, color: AppColors.lightGrayBorderColor),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // % of credit used
                  Center(
                    child: Text(
                      '${(item.percentUsed * 100).toInt()}% of credit used',
                      style: AppTextStyleSU.regular14(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ),
                  12.verticalSpace,
                  _UsageBar(percent: item.percentUsed),
                  12.verticalSpace,

                  // Balance / limit
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${item.balance} balance',
                        style: AppTextStyleSU.regular16(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                      Text(
                        '${item.limit} limit',
                        style: AppTextStyleSU.regular16(AppColors.primaryText),
                      ),
                    ],
                  ),

                  28.verticalSpace,
                  Container(height: 1, color: AppColors.dividerColor),

                  _detailRow(
                    AppLocalizations.of(context).creditReportMonthlyPayments,
                    item.monthlyPayments,
                  ),
                  Container(height: 1, color: AppColors.dividerColor),
                  _detailRow(
                    AppLocalizations.of(context).creditReportPastDue,
                    item.pastDue,
                  ),
                  Container(height: 1, color: AppColors.dividerColor),
                  _statusRow(item),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyleSU.regular16(AppColors.textSecondary)),
          Text(value, style: AppTextStyleSU.regular16(AppColors.primaryText)),
        ],
      ),
    );
  }

  Widget _statusRow(_DebtItem item) {
    final Color color =
        item.isUpToDate ? AppColors.verifyColor : AppColors.darkYellowColor;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                AppLocalizations.of(context).creditReportPaymentStatus,
                style: AppTextStyleSU.regular16(AppColors.textSecondary),
              ),
              4.horizontalSpace,
              Icon(
                Icons.info_outline,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.isUpToDate
                    ? Icons.check_circle_outline
                    : Icons.warning_amber_rounded,
                size: 18,
                color: color,
              ),
              4.horizontalSpace,
              Text(item.statusLabel, style: AppTextStyleSU.semiBold14(color)),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Credit usage bar (non-interactive slider look)
// ---------------------------------------------------------------------------

class _UsageBar extends StatelessWidget {
  final double percent;

  const _UsageBar({required this.percent});

  @override
  Widget build(BuildContext context) {
    final double value = percent.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        const double thumbSize = 16;
        final double thumbCenter = (width - thumbSize) * value;
        return SizedBox(
          height: thumbSize,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Track (inactive)
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.lightGrayBorderColor,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              // Active fill
              FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.blueSegment,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              // Thumb
              Positioned(
                left: thumbCenter,
                child: Container(
                  width: thumbSize,
                  height: thumbSize,
                  decoration: BoxDecoration(
                    color: AppColors.blueSegment,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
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
