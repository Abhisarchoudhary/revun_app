import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/loan/loan_models.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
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
          AppLocalizations.of(context).loanLearnMoreAppBarTitle,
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
    final labels = [
      AppLocalizations.of(context).loanTabInstant,
      AppLocalizations.of(context).loanTabFlex,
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
            ? AppLocalizations.of(context).loanLearnMoreInstantWhatIs
            : AppLocalizations.of(context).loanLearnMoreFlexWhatIs;
    final howIntro =
        isInstant
            ? AppLocalizations.of(context).loanLearnMoreInstantHowIntro
            : AppLocalizations.of(context).loanLearnMoreFlexHowIntro;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          14.verticalSpace,
          _sectionTitle(AppLocalizations.of(context).loanLearnMoreWhatIsTitle),
          16.verticalSpace,
          Text(
            whatIs,
            style: AppTextStyleSU.regular16(
              AppColors.secondaryText,
            ).copyWith(height: 22 / 16),
          ),
          24.verticalSpace,
          _sectionTitle(
            AppLocalizations.of(context).loanLearnMoreHowItWorksTitle,
          ),
          16.verticalSpace,
          Text(
            howIntro,
            style: AppTextStyleSU.regular16(
              AppColors.secondaryText,
            ).copyWith(height: 22 / 16),
          ),
          16.verticalSpace,
          _exampleTable(context, isInstant),
          24.verticalSpace,
          _sectionTitle(
            AppLocalizations.of(context).loanLearnMoreWhyItHelpsTitle,
          ),
          16.verticalSpace,
          Text(
            AppLocalizations.of(context).loanLearnMoreUseFundingFor,
            style: AppTextStyleSU.regular16(AppColors.secondaryText),
          ),
          16.verticalSpace,
          _bulletGrid([
            AppLocalizations.of(context).loanLearnMoreBulletRentPayments,
            AppLocalizations.of(context).loanLearnMoreBulletPropertyUpgrades,
            AppLocalizations.of(context).loanLearnMoreBulletMovingCosts,
            AppLocalizations.of(context).loanLearnMoreBulletMaintenanceCosts,
            AppLocalizations.of(context).loanLearnMoreBulletAndMore,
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
                  AppLocalizations.of(context).loanLearnMoreContactCustomerCare,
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

  Widget _exampleTable(BuildContext context, bool isInstant) {
    final l10n = AppLocalizations.of(context);
    final rows =
        isInstant
            ? [
              [l10n.loanLearnMoreRowRentAmountLabel, l10n.loanLearnMoreInstantRentAmountValue],
              [l10n.loanLearnMoreRowLoanAmountLabel, l10n.loanLearnMoreInstantLoanAmountValue],
              [l10n.loanLearnMoreRowInterestRateLabel, l10n.loanLearnMoreInstantInterestRateValue],
              [l10n.loanLearnMoreRowLeaseEndsInLabel, l10n.loanLearnMoreInstantLeaseEndsInValue],
              [l10n.loanLearnMoreRowWeeklyPaymentLabel, l10n.loanLearnMoreInstantWeeklyPaymentValue],
              [l10n.loanLearnMoreRowBiWeeklyPaymentLabel, l10n.loanLearnMoreInstantBiWeeklyPaymentValue],
              [l10n.loanLearnMoreRowRepayByLabel, l10n.loanLearnMoreInstantRepayByValue],
            ]
            : [
              [l10n.loanLearnMoreRowRentAmountLabel, l10n.loanLearnMoreFlexRentAmountValue],
              [l10n.loanLearnMoreRowLoanAmountLabel, l10n.loanLearnMoreFlexLoanAmountValue],
              [l10n.loanLearnMoreRowInterestRateLabel, l10n.loanLearnMoreFlexInterestRateValue],
              [l10n.loanLearnMoreRowMinPaymentLabel, l10n.loanLearnMoreFlexMinPaymentValue],
              [l10n.loanLearnMoreRowBiWeeklyPaymentLabel, l10n.loanLearnMoreFlexBiWeeklyPaymentValue],
              [l10n.loanLearnMoreRowRepayByLabel, l10n.loanLearnMoreFlexRepayByValue],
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
