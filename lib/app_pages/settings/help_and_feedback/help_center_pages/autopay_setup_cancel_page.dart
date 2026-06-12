import 'package:flutter/material.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/wallet_add_withdraw_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class AutoPaySetupCancelPage extends StatelessWidget {
  const AutoPaySetupCancelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).faqsTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(
              AppLocalizations.of(context).autopayBreadcrumbPrefix,
              AppLocalizations.of(context).autopayBreadcrumbCurrent,
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).autopayTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).autopayIntro,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),
            Text(
              AppLocalizations.of(context).autopayToSetUp,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, [
              TextSpan(text: AppLocalizations.of(context).autopayStepGoTo),
              TextSpan(
                text: AppLocalizations.of(context).autopayPathFinancesWallet,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(text: AppLocalizations.of(context).autopayStepTapOn),
              TextSpan(
                text: AppLocalizations.of(context).autopayEnable,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).autopayToStartSetup,
              ),
            ]),
            _buildNumberedStep(3, [
              TextSpan(
                text: AppLocalizations.of(context).autopayStepChooseMethod,
              ),
            ]),
            _buildNumberedStep(4, [
              TextSpan(
                text: AppLocalizations.of(context).autopaySelectItems,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).autopayYouWantToPayAgainst,
              ),
            ]),
            _buildNumberedStep(5, [
              TextSpan(text: AppLocalizations.of(context).autopayLastly),
              TextSpan(
                text: AppLocalizations.of(context).autopayAuthorizeRevun,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(
                  context,
                ).autopayMakePaymentsOnBehalf,
              ),
            ]),
            const SizedBox(height: 20),
            _buildActionLink(AppLocalizations.of(context).autopayEnableLink),
            const SizedBox(height: 28),
            Text(
              AppLocalizations.of(context).autopayToCancel,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, [
              TextSpan(text: AppLocalizations.of(context).autopayStepGoTo),
              TextSpan(
                text: AppLocalizations.of(context).autopayPathFinancesWallet,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(text: AppLocalizations.of(context).autopayStepTapOnThe),
              TextSpan(
                text: AppLocalizations.of(context).autopayDisable,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).autopayButton),
            ]),
            _buildNumberedStep(3, [
              TextSpan(
                text: AppLocalizations.of(context).autopayStepEnterPassword,
              ),
            ]),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).autopayCanEnableAgain,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 40),
            Text(
              AppLocalizations.of(context).helpCenterRelatedTopics,
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(
              context,
              AppLocalizations.of(context).autopayRelatedWallet,
            ),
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
            style: AppTextStyleSU.regular14(
              AppColors.subTextColor2,
            ).copyWith(height: 1.4),
          ),
          TextSpan(
            text: current,
            style: AppTextStyleSU.regular14(
              AppColors.blueSegment,
            ).copyWith(height: 1.4),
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
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              "$number. ",
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: spans,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                ).copyWith(height: 1.4),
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
            style: AppTextStyleSU.regular16(
              AppColors.blueSegment,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.open_in_new, size: 18, color: AppColors.blueSegment),
        ],
      ),
    );
  }

  Widget _buildRelatedLink(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const WalletAddWithdrawPage(),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Text(
          text,
          style: AppTextStyleSU.regular16(
            AppColors.blueSegment,
          ).copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildFooterSupport(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).helpCenterWriteToUs,
          style: AppTextStyleSU.semiBold20(AppColors.subTextColor2),
        ),
        const SizedBox(height: 23),
        GestureDetector(
          onTap: () {},
          child: Text(
            "support@revun.com",
            style: AppTextStyleSU.regular14(
              AppColors.primaryColor,
            ).copyWith(fontWeight: FontWeight.w500),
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
              side: const BorderSide(color: AppColors.primaryColor, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppLocalizations.of(context).helpCenterRaiseATicket,
              style: AppTextStyleSU.semiBold16(
                AppColors.primaryColor,
              ).copyWith(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
