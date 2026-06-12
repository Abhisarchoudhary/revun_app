import 'package:flutter/material.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class WalletAddWithdrawPage extends StatelessWidget {
  const WalletAddWithdrawPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: CommonAppbar(title: l10n.walletWithdrawFaqsTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(
              l10n.walletWithdrawBreadcrumbPrefix,
              l10n.walletWithdrawTitle,
            ),
            const SizedBox(height: 20),
            Text(
              l10n.walletWithdrawTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            const SizedBox(height: 28),
            Text(
              l10n.walletWithdrawAddHeading,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, [
              TextSpan(text: l10n.walletWithdrawNavigateTo),
              TextSpan(
                text: l10n.walletWithdrawMyFinancesBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(text: l10n.walletWithdrawScrollDownTo),
              TextSpan(
                text: l10n.walletWithdrawWalletBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: l10n.walletWithdrawSectionSuffix),
            ]),
            _buildNumberedStep(3, [
              TextSpan(text: l10n.walletWithdrawTapOnThe),
              TextSpan(
                text: l10n.walletWithdrawAddBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: l10n.walletWithdrawAddButtonSuffix),
            ]),
            _buildNumberedStep(4, [
              TextSpan(text: l10n.walletWithdrawAddStep4),
            ]),
            const SizedBox(height: 20),
            _buildActionLink(l10n.walletWithdrawGoToMyFinances),
            const SizedBox(height: 28),
            Text(
              l10n.walletWithdrawWithdrawHeading,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, [
              TextSpan(text: l10n.walletWithdrawNavigateTo),
              TextSpan(
                text: l10n.walletWithdrawMyFinancesBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(text: l10n.walletWithdrawScrollDownTo),
              TextSpan(
                text: l10n.walletWithdrawWalletBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: l10n.walletWithdrawSectionSuffix),
            ]),
            _buildNumberedStep(3, [
              TextSpan(text: l10n.walletWithdrawTapOnThe),
              TextSpan(
                text: l10n.walletWithdrawWithdrawBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: l10n.walletWithdrawWithdrawButtonSuffix),
            ]),
            _buildNumberedStep(4, [
              TextSpan(text: l10n.walletWithdrawWithdrawStep4),
            ]),
            _buildNumberedStep(5, [
              TextSpan(text: l10n.walletWithdrawLastlyEnter),
              TextSpan(
                text: l10n.walletWithdrawPasswordBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: l10n.walletWithdrawVerificationSuffix),
            ]),
            const SizedBox(height: 20),
            _buildActionLink(l10n.walletWithdrawGoToMyFinances),
            const SizedBox(height: 40),
            Text(
              l10n.walletWithdrawRelatedTopics,
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(l10n.walletWithdrawAutopayRelatedLink),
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

  Widget _buildRelatedLink(String text) {
    return GestureDetector(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Text(
          text,
          style: AppTextStyleSU.regular16(AppColors.blueSegment)
              .copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildFooterSupport(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.walletWithdrawWriteToUs,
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
          l10n.walletWithdrawCouldNotFindAnswer,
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
              l10n.walletWithdrawRaiseTicket,
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor)
                  .copyWith(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
