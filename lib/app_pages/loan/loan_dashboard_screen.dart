import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/loan/borrow_loan_screen.dart';
import 'package:revun/app_pages/loan/credit_check_screen.dart';
import 'package:revun/app_pages/loan/loan_learn_more_screen.dart';
import 'package:revun/app_pages/loan/loan_models.dart';
import 'package:revun/app_pages/loan/widgets/loan_feature_bullet_row.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class LoanDashboardScreen extends StatefulWidget {
  static const int flexEligibilityThreshold = 40;

  final LoanType initialTab;
  final FlexEligibility flexEligibility;
  final double monthlyRent;
  final DateTime leaseEndDate;
  final int? creditScore;
  final int? creditScoreMax;

  const LoanDashboardScreen({
    super.key,
    this.initialTab = LoanType.instant,
    this.flexEligibility = FlexEligibility.needsCheck,
    this.monthlyRent = 2000,
    required this.leaseEndDate,
    this.creditScore,
    this.creditScoreMax,
  });

  bool get isFlexIneligible =>
      flexEligibility == FlexEligibility.ineligible ||
      (creditScore != null && creditScore! < flexEligibilityThreshold);

  @override
  State<LoanDashboardScreen> createState() => _LoanDashboardScreenState();
}

class _LoanDashboardScreenState extends State<LoanDashboardScreen>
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
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  LoanType get _currentType =>
      _tabController.index == 0 ? LoanType.instant : LoanType.flex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).loanAppBarTitle,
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
                const _InstantLoanView(),
                _FlexLoanView(
                  monthlyRent: widget.monthlyRent,
                  leaseEndDate: widget.leaseEndDate,
                  isIneligible: widget.isFlexIneligible,
                ),
              ],
            ),
          ),
          _bottomBar(),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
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

  Widget _bottomBar() {
    final showInstantCta =
        _currentType == LoanType.flex && widget.isFlexIneligible;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LearnMoreLink(type: _currentType),
            16.verticalSpace,
            AppCommonButton(
              width: double.infinity,
              text: showInstantCta
                  ? AppLocalizations.of(context).loanBorrowInstantLoan
                  : AppLocalizations.of(context).loanBorrowLoan,
              onPressed: () =>
                  _openBorrow(showInstantCta ? LoanType.instant : _currentType),
            ),
          ],
        ),
      ),
    );
  }

  void _openBorrow(LoanType type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => BorrowLoanScreen(
              type: type,
              monthlyRent: widget.monthlyRent,
              leaseEndDate: widget.leaseEndDate,
            ),
      ),
    );
  }
}

class _InstantLoanView extends StatelessWidget {
  const _InstantLoanView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _EligibilityBanner.always(
            label: AppLocalizations.of(context).loanAlwaysEligibleBanner,
          ),
          16.verticalSpace,
          Center(
            child: Image.asset(
              'assets/images/instant_loan_coins.png',
              height: 282.h,
              fit: BoxFit.contain,
            ),
          ),
          24.verticalSpace,
          Text(
            AppLocalizations.of(context).loanInstantGetNowTitle,
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
          ),
          16.verticalSpace,
          LoanFeatureBulletRow(
            iconSvg: LoanBulletIcons.home,
            title: AppLocalizations.of(context).loanInstantOneXRentTitle,
            description:
                AppLocalizations.of(context).loanInstantOneXRentDescription,
          ),
          LoanFeatureBulletRow(
            iconSvg: LoanBulletIcons.warning,
            title: AppLocalizations.of(context).loanInstantNoBackgroundCheckTitle,
            description: AppLocalizations.of(
              context,
            ).loanInstantNoBackgroundCheckDescription,
          ),
          LoanFeatureBulletRow(
            iconSvg: LoanBulletIcons.shield,
            title: AppLocalizations.of(context).loanFlexibleInterestPaymentTitle,
            description: AppLocalizations.of(
              context,
            ).loanFlexibleInterestPaymentDescription,
          ),
          LoanFeatureBulletRow(
            iconSvg: LoanBulletIcons.docCheck,
            title: AppLocalizations.of(context).loanInstantTimeBoundRepaymentTitle,
            description: AppLocalizations.of(
              context,
            ).loanInstantTimeBoundRepaymentDescription,
          ),
        ],
      ),
    );
  }
}

class _FlexLoanView extends StatelessWidget {
  final double monthlyRent;
  final DateTime leaseEndDate;
  final bool isIneligible;

  const _FlexLoanView({
    required this.monthlyRent,
    required this.leaseEndDate,
    this.isIneligible = false,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isIneligible)
            const _FlexIneligibleBanner()
          else
            _FlexEligibilityBanner(
              onStartCheck: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreditCheckScreen(
                      monthlyRent: monthlyRent,
                      leaseEndDate: leaseEndDate,
                    ),
                  ),
                );
              },
            ),
          32.verticalSpace,
          Center(
            child: Image.asset(
              'assets/images/flex_loan_coins.png',
              height: 282.h,
              fit: BoxFit.contain,
            ),
          ),
          32.verticalSpace,
          Text(
            AppLocalizations.of(context).loanFlexGetInTwoMinutesTitle,
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
          ),
          16.verticalSpace,
          LoanFeatureBulletRow(
            iconSvg: LoanBulletIcons.home,
            title: AppLocalizations.of(context).loanFlexTwoPointFiveXRentTitle,
            description: AppLocalizations.of(
              context,
            ).loanFlexTwoPointFiveXRentDescription,
          ),
          LoanFeatureBulletRow(
            iconSvg: LoanBulletIcons.warning,
            title: AppLocalizations.of(context).loanFlexQuickApprovalTitle,
            description:
                AppLocalizations.of(context).loanFlexQuickApprovalDescription,
          ),
          LoanFeatureBulletRow(
            iconSvg: LoanBulletIcons.shield,
            title: AppLocalizations.of(context).loanFlexibleInterestPaymentTitle,
            description: AppLocalizations.of(
              context,
            ).loanFlexibleInterestPaymentDescription,
          ),
          LoanFeatureBulletRow(
            iconSvg: LoanBulletIcons.docCheck,
            title: AppLocalizations.of(context).loanFlexHassleFreeRepaymentTitle,
            description: AppLocalizations.of(
              context,
            ).loanFlexHassleFreeRepaymentDescription,
          ),
        ],
      ),
    );
  }
}

class _EligibilityBanner extends StatelessWidget {
  final Color bg;
  final Color fg;
  final String iconSvg;
  final String label;

  const _EligibilityBanner({
    required this.bg,
    required this.fg,
    required this.iconSvg,
    required this.label,
  });

  factory _EligibilityBanner.always({required String label}) {
    return _EligibilityBanner(
      bg: const Color(0xFFF6F7F8),
      fg: const Color(0xFF308C6A),
      iconSvg:
          '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.83312 1.08028C6.61397 1.26704 6.50439 1.36042 6.38736 1.43887C6.11907 1.61869 5.81775 1.74349 5.50089 1.80605C5.36266 1.83335 5.21913 1.8448 4.93207 1.8677C4.21083 1.92526 3.8502 1.95404 3.54934 2.06031C2.85346 2.3061 2.3061 2.85346 2.06031 3.54934C1.95404 3.8502 1.92526 4.21082 1.86771 4.93206C1.8448 5.21912 1.83335 5.36266 1.80605 5.50089C1.74349 5.81775 1.61869 6.11907 1.43887 6.38736C1.36042 6.50439 1.26703 6.61398 1.08025 6.83315C0.610958 7.38386 0.376292 7.65918 0.2387 7.94709C-0.0795668 8.613 -0.0795668 9.387 0.2387 10.0529C0.376301 10.3408 0.610949 10.6161 1.08025 11.1668C1.26699 11.386 1.36043 11.4956 1.43887 11.6126C1.61869 11.8809 1.74349 12.1822 1.80605 12.4991C1.83335 12.6374 1.8448 12.7809 1.8677 13.0679C1.92526 13.7892 1.95404 14.1498 2.06031 14.4507C2.3061 15.1465 2.85346 15.6939 3.54934 15.9397C3.85019 16.0459 4.2108 16.0747 4.932 16.1323C5.21906 16.1552 5.36266 16.1667 5.50089 16.194C5.81775 16.2565 6.11907 16.3813 6.38736 16.5612C6.5044 16.6396 6.61398 16.733 6.83316 16.9197C7.38387 17.3891 7.65918 17.6237 7.94709 17.7613C8.613 18.0796 9.387 18.0796 10.0529 17.7613C10.3408 17.6237 10.6161 17.3891 11.1668 16.9197C11.386 16.733 11.4956 16.6396 11.6126 16.5612C11.8809 16.3813 12.1822 16.2565 12.4991 16.194C12.6374 16.1667 12.7809 16.1552 13.0679 16.1323C13.7891 16.0747 14.1498 16.0459 14.4507 15.9397C15.1465 15.6939 15.6939 15.1465 15.9397 14.4507C16.0459 14.1498 16.0747 13.7892 16.1323 13.068C16.1552 12.781 16.1667 12.6374 16.194 12.4991C16.2565 12.1822 16.3813 11.8809 16.5612 11.6126C16.6396 11.4956 16.733 11.386 16.9197 11.1668C17.3891 10.6161 17.6237 10.3408 17.7613 10.0529C18.0796 9.387 18.0796 8.613 17.7613 7.94709C17.6237 7.65918 17.3891 7.38387 16.9197 6.83316C16.733 6.61398 16.6396 6.5044 16.5612 6.38736C16.3813 6.11907 16.2565 5.81775 16.194 5.50089C16.1667 5.36266 16.1552 5.21913 16.1323 4.93207C16.0747 4.21088 16.0459 3.85019 15.9397 3.54934C15.6939 2.85346 15.1465 2.3061 14.4507 2.06031C14.1498 1.95404 13.7892 1.92526 13.0679 1.86771C12.7809 1.8448 12.6374 1.83335 12.4991 1.80605C12.1822 1.74349 11.8809 1.61869 11.6126 1.43887C11.4956 1.36042 11.386 1.26703 11.1668 1.08025C10.6161 0.610949 10.3408 0.376301 10.0529 0.2387C9.387 -0.0795668 8.613 -0.0795668 7.94709 0.2387C7.65918 0.376292 7.38383 0.610985 6.83312 1.08028Z" fill="#3A9A76"/>
<path d="M13.8324 4.99608C13.6265 4.77228 13.3547 4.64795 13.0665 4.64795C12.7783 4.64795 12.5065 4.77228 12.3006 4.99608L7.25247 10.533L5.69603 8.82553C5.49015 8.60173 5.21839 8.4774 4.93016 8.4774C4.64193 8.4774 4.37017 8.60173 4.16429 8.82553C3.75253 9.27313 3.75253 10.0025 4.16429 10.4501L6.4866 13.0031C6.69248 13.2269 6.96424 13.3512 7.25247 13.3512C7.5407 13.3512 7.81246 13.2269 8.01834 13.0031L13.8324 6.62899C14.2441 6.18139 14.2441 5.45197 13.8324 4.99608Z" fill="white"/>
</svg>''',
      label: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.string(iconSvg),
          8.horizontalSpace,
          Expanded(child: Text(label, style: AppTextStyleSU.semiBold16(fg))),
        ],
      ),
    );
  }
}

class _FlexEligibilityBanner extends StatelessWidget {
  final VoidCallback? onStartCheck;

  const _FlexEligibilityBanner({this.onStartCheck});

  static const String _badgeSvg =
      '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.83312 1.08028C6.61397 1.26704 6.50439 1.36042 6.38736 1.43887C6.11907 1.61869 5.81775 1.74349 5.50089 1.80605C5.36266 1.83335 5.21913 1.8448 4.93207 1.8677C4.21083 1.92526 3.8502 1.95404 3.54934 2.06031C2.85346 2.3061 2.3061 2.85346 2.06031 3.54934C1.95404 3.8502 1.92526 4.21082 1.86771 4.93206C1.8448 5.21912 1.83335 5.36266 1.80605 5.50089C1.74349 5.81775 1.61869 6.11907 1.43887 6.38736C1.36042 6.50439 1.26703 6.61398 1.08025 6.83315C0.610958 7.38386 0.376292 7.65918 0.2387 7.94709C-0.0795668 8.613 -0.0795668 9.387 0.2387 10.0529C0.376301 10.3408 0.610949 10.6161 1.08025 11.1668C1.26699 11.386 1.36043 11.4956 1.43887 11.6126C1.61869 11.8809 1.74349 12.1822 1.80605 12.4991C1.83335 12.6374 1.8448 12.7809 1.8677 13.0679C1.92526 13.7892 1.95404 14.1498 2.06031 14.4507C2.3061 15.1465 2.85346 15.6939 3.54934 15.9397C3.85019 16.0459 4.2108 16.0747 4.932 16.1323C5.21906 16.1552 5.36266 16.1667 5.50089 16.194C5.81775 16.2565 6.11907 16.3813 6.38736 16.5612C6.5044 16.6396 6.61398 16.733 6.83316 16.9197C7.38387 17.3891 7.65918 17.6237 7.94709 17.7613C8.613 18.0796 9.387 18.0796 10.0529 17.7613C10.3408 17.6237 10.6161 17.3891 11.1668 16.9197C11.386 16.733 11.4956 16.6396 11.6126 16.5612C11.8809 16.3813 12.1822 16.2565 12.4991 16.194C12.6374 16.1667 12.7809 16.1552 13.0679 16.1323C13.7891 16.0747 14.1498 16.0459 14.4507 15.9397C15.1465 15.6939 15.6939 15.1465 15.9397 14.4507C16.0459 14.1498 16.0747 13.7892 16.1323 13.068C16.1552 12.781 16.1667 12.6374 16.194 12.4991C16.2565 12.1822 16.3813 11.8809 16.5612 11.6126C16.6396 11.4956 16.733 11.386 16.9197 11.1668C17.3891 10.6161 17.6237 10.3408 17.7613 10.0529C18.0796 9.387 18.0796 8.613 17.7613 7.94709C17.6237 7.65918 17.3891 7.38387 16.9197 6.83316C16.733 6.61398 16.6396 6.5044 16.5612 6.38736C16.3813 6.11907 16.2565 5.81775 16.194 5.50089C16.1667 5.36266 16.1552 5.21913 16.1323 4.93207C16.0747 4.21088 16.0459 3.85019 15.9397 3.54934C15.6939 2.85346 15.1465 2.3061 14.4507 2.06031C14.1498 1.95404 13.7892 1.92526 13.0679 1.86771C12.7809 1.8448 12.6374 1.83335 12.4991 1.80605C12.1822 1.74349 11.8809 1.61869 11.6126 1.43887C11.4956 1.36042 11.386 1.26703 11.1668 1.08025C10.6161 0.610949 10.3408 0.376301 10.0529 0.2387C9.387 -0.0795668 8.613 -0.0795668 7.94709 0.2387C7.65918 0.376292 7.38383 0.610985 6.83312 1.08028Z" fill="#176FEB"/>
<path d="M13.8324 4.99657C13.6265 4.77277 13.3547 4.64844 13.0665 4.64844C12.7783 4.64844 12.5065 4.77277 12.3006 4.99657L7.25247 10.5335L5.69603 8.82602C5.49015 8.60222 5.21839 8.47789 4.93016 8.47789C4.64193 8.47789 4.37017 8.60222 4.16429 8.82602C3.75253 9.27362 3.75253 10.003 4.16429 10.4506L6.4866 13.0036C6.69248 13.2274 6.96424 13.3517 7.25247 13.3517C7.5407 13.3517 7.81246 13.2274 8.01834 13.0036L13.8324 6.62947C14.2441 6.18188 14.2441 5.45246 13.8324 4.99657Z" fill="white"/>
</svg>''';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.string(_badgeSvg, width: 18.w, height: 18.w),
          9.horizontalSpace,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).loanFlexGetCreditCheckTitle,
                style: AppTextStyleSU.semiBold18(AppColors.newPrimaryColor),
              ),
              16.verticalSpace,
              GestureDetector(
                onTap: onStartCheck,
                child: Container(
                  height: 36.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.newPrimaryColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    AppLocalizations.of(context).loanFlexStartCreditCheckButton,
                    style: AppTextStyleSU.semiBold16(Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlexIneligibleBanner extends StatelessWidget {
  const _FlexIneligibleBanner();

  static const Color _red = Color(0xFFEB1C26);

  static const String _badgeSvg =
      '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.83312 1.08028C6.61397 1.26704 6.50439 1.36042 6.38736 1.43887C6.11907 1.61869 5.81775 1.74349 5.50089 1.80605C5.36266 1.83335 5.21913 1.8448 4.93207 1.8677C4.21083 1.92526 3.8502 1.95404 3.54934 2.06031C2.85346 2.3061 2.3061 2.85346 2.06031 3.54934C1.95404 3.8502 1.92526 4.21082 1.86771 4.93206C1.8448 5.21912 1.83335 5.36266 1.80605 5.50089C1.74349 5.81775 1.61869 6.11907 1.43887 6.38736C1.36042 6.50439 1.26703 6.61398 1.08025 6.83315C0.610958 7.38386 0.376292 7.65918 0.2387 7.94709C-0.0795668 8.613 -0.0795668 9.387 0.2387 10.0529C0.376301 10.3408 0.610949 10.6161 1.08025 11.1668C1.26699 11.386 1.36043 11.4956 1.43887 11.6126C1.61869 11.8809 1.74349 12.1822 1.80605 12.4991C1.83335 12.6374 1.8448 12.7809 1.8677 13.0679C1.92526 13.7892 1.95404 14.1498 2.06031 14.4507C2.3061 15.1465 2.85346 15.6939 3.54934 15.9397C3.85019 16.0459 4.2108 16.0747 4.932 16.1323C5.21906 16.1552 5.36266 16.1667 5.50089 16.194C5.81775 16.2565 6.11907 16.3813 6.38736 16.5612C6.5044 16.6396 6.61398 16.733 6.83316 16.9197C7.38387 17.3891 7.65918 17.6237 7.94709 17.7613C8.613 18.0796 9.387 18.0796 10.0529 17.7613C10.3408 17.6237 10.6161 17.3891 11.1668 16.9197C11.386 16.733 11.4956 16.6396 11.6126 16.5612C11.8809 16.3813 12.1822 16.2565 12.4991 16.194C12.6374 16.1667 12.7809 16.1552 13.0679 16.1323C13.7891 16.0747 14.1498 16.0459 14.4507 15.9397C15.1465 15.6939 15.6939 15.1465 15.9397 14.4507C16.0459 14.1498 16.0747 13.7892 16.1323 13.068C16.1552 12.781 16.1667 12.6374 16.194 12.4991C16.2565 12.1822 16.3813 11.8809 16.5612 11.6126C16.6396 11.4956 16.733 11.386 16.9197 11.1668C17.3891 10.6161 17.6237 10.3408 17.7613 10.0529C18.0796 9.387 18.0796 8.613 17.7613 7.94709C17.6237 7.65918 17.3891 7.38387 16.9197 6.83316C16.733 6.61398 16.6396 6.5044 16.5612 6.38736C16.3813 6.11907 16.2565 5.81775 16.194 5.50089C16.1667 5.36266 16.1552 5.21913 16.1323 4.93207C16.0747 4.21088 16.0459 3.85019 15.9397 3.54934C15.6939 2.85346 15.1465 2.3061 14.4507 2.06031C14.1498 1.95404 13.7892 1.92526 13.0679 1.86771C12.7809 1.8448 12.6374 1.83335 12.4991 1.80605C12.1822 1.74349 11.8809 1.61869 11.6126 1.43887C11.4956 1.36042 11.386 1.26703 11.1668 1.08025C10.6161 0.610949 10.3408 0.376301 10.0529 0.2387C9.387 -0.0795668 8.613 -0.0795668 7.94709 0.2387C7.65918 0.376292 7.38383 0.610985 6.83312 1.08028Z" fill="#EB1C26"/>
<path d="M13.8324 4.99657C13.6265 4.77277 13.3547 4.64844 13.0665 4.64844C12.7783 4.64844 12.5065 4.77277 12.3006 4.99657L7.25247 10.5335L5.69603 8.82602C5.49015 8.60222 5.21839 8.47789 4.93016 8.47789C4.64193 8.47789 4.37017 8.60222 4.16429 8.82602C3.75253 9.27362 3.75253 10.003 4.16429 10.4506L6.4866 13.0036C6.69248 13.2274 6.96424 13.3517 7.25247 13.3517C7.5407 13.3517 7.81246 13.2274 8.01834 13.0036L13.8324 6.62947C14.2441 6.18188 14.2441 5.45246 13.8324 4.99657Z" fill="white"/>
</svg>''';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F7F8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: SvgPicture.string(_badgeSvg, width: 18.w, height: 18.w),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).loanFlexNotEligibleTitle,
                  style: AppTextStyleSU.semiBold16(_red),
                ),
                4.verticalSpace,
                Text(
                  AppLocalizations.of(context).loanFlexNotEligibleSubtitle,
                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LearnMoreLink extends StatelessWidget {
  final LoanType type;

  const _LearnMoreLink({required this.type});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LoanLearnMoreScreen(initialTab: type),
            ),
          ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3.0),
            child: Text(
              AppLocalizations.of(context).loanLearnMoreLink,
              style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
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
    );
  }
}
