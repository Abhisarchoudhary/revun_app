import 'package:flutter/material.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class ViewFinancialStatementPage extends StatelessWidget {
  const ViewFinancialStatementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).helpCenterFaqsTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(
              AppLocalizations.of(context).helpCenterBreadcrumbPropertyManagement,
              AppLocalizations.of(context).financialStatementQuestion,
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).financialStatementQuestion,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).financialStatementIntro,
              style: AppTextStyleSU.regular16(AppColors.primaryText)
                  .copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),
            Text(
              AppLocalizations.of(context).financialStatementSteps,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, [
              TextSpan(
                  text: AppLocalizations.of(context).financialStatementStep1Prefix),
              TextSpan(
                text: AppLocalizations.of(context).financialStatementStep1MyFinances,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(
                  text: AppLocalizations.of(context).financialStatementStep2Prefix),
              TextSpan(
                text:
                    AppLocalizations.of(context).financialStatementStep2MyInvestment,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                  text: AppLocalizations.of(context).financialStatementStep2Suffix),
            ]),
            _buildNumberedStep(3, [
              TextSpan(text: AppLocalizations.of(context).financialStatementStep3),
            ]),
            const SizedBox(height: 24),
            _buildActionLink(
                AppLocalizations.of(context).financialStatementGoToMyFinances),
            const SizedBox(height: 40),
            _buildFooterSupport(context),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildBreadcrumb(String prefix, String current) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: prefix,
            style: AppTextStyleSU.regular14(AppColors.subTextColor2)
                .copyWith(height: 1.4),
          ),
          TextSpan(
            text: current,
            style: AppTextStyleSU.regular14(AppColors.blueSegment)
                .copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberedStep(int number, List<InlineSpan> spans) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$number. ",
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: spans,
                style: AppTextStyleSU.regular16(AppColors.primaryText)
                    .copyWith(height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionLink(String text) {
    return GestureDetector(
      onTap: () {},
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: AppTextStyleSU.regular16(AppColors.blueSegment)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.open_in_new, size: 18, color: AppColors.blueSegment),
        ],
      ),
    );
  }

  Widget _buildFooterSupport(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).helpCenterDidNotFindWriteToUs,
          style: AppTextStyleSU.semiBold20(AppColors.subTextColor2),
        ),
        const SizedBox(height: 23),
        GestureDetector(
          onTap: () {},
          child: Text(
            "support@revun.com",
            style: AppTextStyleSU.regular14(AppColors.primaryColor)
                .copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          AppLocalizations.of(context).helpCenterCouldNotFindAnswer,
          style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: () {
              NavigationService.navigateTo(AppRoutes.supportRequestsPage);
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(
                color: AppColors.primaryColor,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppLocalizations.of(context).helpCenterRaiseTicket,
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor)
                  .copyWith(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
