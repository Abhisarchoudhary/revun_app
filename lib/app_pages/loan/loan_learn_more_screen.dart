import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/loan/loan_models.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class LoanLearnMoreScreen extends StatefulWidget {
  final LoanType initialTab;

  const LoanLearnMoreScreen({super.key, this.initialTab = LoanType.instant});

  @override
  State<LoanLearnMoreScreen> createState() => _LoanLearnMoreScreenState();
}

class _LoanLearnMoreScreenState extends State<LoanLearnMoreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab == LoanType.instant ? 0 : 1,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          'Learn more',
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Column(
        children: [
          _tabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                _LearnMoreContent(type: LoanType.instant),
                _LearnMoreContent(type: LoanType.flex),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabBar() {
    const labels = ['   Instant loan   ', '   Flex loan   '];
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
          onTap: (_) => setState(() {}),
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

class _LearnMoreContent extends StatelessWidget {
  final LoanType type;

  const _LearnMoreContent({required this.type});

  @override
  Widget build(BuildContext context) {
    final isInstant = type == LoanType.instant;
    final whatIs =
        isInstant
            ? "An instant cash advance based on your Last Month's Rent (LMR) deposit."
            : 'A flexible credit line tailored to your rent history. Borrow more, repay on your terms.';
    final howIntro =
        isInstant
            ? "Get a loan instantly of up to the amount of your rent at an interest rate of 19% which needs to be repaid by the lease end date. Here's an example:"
            : "Borrow up to 2.5x your rent at an interest rate set by your credit profile. Repay weekly or bi-weekly with no fixed term. Here's an example:";

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          14.verticalSpace,
          _sectionTitle('What is it?'),
          16.verticalSpace,
          Text(
            whatIs,
            style: AppTextStyleSU.regular16(
              AppColors.secondaryText,
            ).copyWith(height: 22 / 16),
          ),
          24.verticalSpace,
          _sectionTitle('How it works'),
          16.verticalSpace,
          Text(
            howIntro,
            style: AppTextStyleSU.regular16(
              AppColors.secondaryText,
            ).copyWith(height: 22 / 16),
          ),
          16.verticalSpace,
          _exampleTable(isInstant),
          24.verticalSpace,
          _sectionTitle('Why it helps'),
          16.verticalSpace,
          Text(
            'It helps you use the funding for:',
            style: AppTextStyleSU.regular16(AppColors.secondaryText),
          ),
          16.verticalSpace,
          _bulletGrid(const [
            'Rent payments',
            'Property upgrades',
            'Moving costs',
            'Maintenance costs',
            'And more...',
          ]),
          32.verticalSpace,
          GestureDetector(
            onTap: () {},
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Contact customer care',
                  style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
                ),
                10.horizontalSpace,
                SvgPicture.string(
                  '''<svg width="17" height="17" viewBox="0 0 17 17" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11 1H16L16 6M16 1L9.33333 7.66667M6.83333 2.66667H5C3.59987 2.66667 2.8998 2.66667 2.36502 2.93915C1.89462 3.17883 1.51217 3.56129 1.27248 4.03169C1 4.56647 1 5.26654 1 6.66667V12C1 13.4001 1 14.1002 1.27248 14.635C1.51217 15.1054 1.89462 15.4878 2.36502 15.7275C2.8998 16 3.59987 16 5 16H10.3333C11.7335 16 12.4335 16 12.9683 15.7275C13.4387 15.4878 13.8212 15.1054 14.0608 14.635C14.3333 14.1002 14.3333 13.4001 14.3333 12V10.1667" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                ),
              ],
            ),
          ),
          50.verticalSpace,
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(text, style: AppTextStyleSU.semiBold20(AppColors.primaryText));
  }

  Widget _exampleTable(bool isInstant) {
    final rows =
        isInstant
            ? const [
              ['Rent amount', '\$2,000'],
              ['Loan amount', '\$1,500 (up to \$2,000)'],
              ['Interest rate', '19%'],
              ['Lease ends in', '12 weeks'],
              ['Weekly payment', '\$148.75'],
              ['Bi-weekly payment', '\$297.50'],
              ['Repay by', 'Lease end date'],
            ]
            : const [
              ['Rent amount', '\$2,000'],
              ['Loan amount', '\$3,500 (up to \$5,000)'],
              ['Interest rate', '14%'],
              ['Min payment', '\$50/week'],
              ['Bi-weekly payment', '\$100'],
              ['Repay by', 'Any time'],
            ];
    return Column(children: rows.map((r) => _exampleRow(r[0], r[1])).toList());
  }

  Widget _exampleRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular18(AppColors.secondaryText),
            ),
          ),
          Text(value, style: AppTextStyleSU.regular16(AppColors.primaryText)),
        ],
      ),
    );
  }

  Widget _bulletGrid(List<String> items) {
    final pairs = <List<String>>[];
    for (var i = 0; i < items.length; i += 2) {
      pairs.add(items.sublist(i, (i + 2).clamp(0, items.length)));
    }
    return Column(
      children:
          pairs
              .map(
                (row) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Row(
                    children: [
                      Expanded(child: _bullet(row[0])),
                      if (row.length > 1) Expanded(child: _bullet(row[1])),
                    ],
                  ),
                ),
              )
              .toList(),
    );
  }

  Widget _bullet(String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check, color: const Color(0xFF5EA500), size: 18.w),
        8.horizontalSpace,
        Flexible(
          child: Text(
            label,
            style: AppTextStyleSU.regular16(AppColors.secondaryText),
          ),
        ),
      ],
    );
  }
}
