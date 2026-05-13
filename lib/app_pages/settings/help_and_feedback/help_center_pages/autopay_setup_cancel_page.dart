import 'package:flutter/material.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/help_center_pages/wallet_add_withdraw_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class AutoPaySetupCancelPage extends StatelessWidget {
  const AutoPaySetupCancelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'FAQs'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(
              "Help center > Wallet & Payments > ",
              "How do I set up or cancel AutoPay for my rent?",
            ),
            const SizedBox(height: 20),
            Text(
              "How do I set up or cancel AutoPay for my rent?",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              "AutoPay ensures you never miss a payment and helps protect your credit score.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),
            Text(
              "To set up AutoPay",
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, const [
              TextSpan(text: "Go to "),
              TextSpan(
                text: "My Finances > Wallet > AutoPay.",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(text: "Tap on "),
              TextSpan(
                text: "Enable",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " to start the set up."),
            ]),
            _buildNumberedStep(3, const [
              TextSpan(
                text:
                    "Choose AutoPay instantly or manual method. If you haven't added bank details, you'll be prompted to add them. Complete the AutoPayment setup with your preferred method.",
              ),
            ]),
            _buildNumberedStep(4, const [
              TextSpan(
                text: "Select the items",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " you want to AutoPay against."),
            ]),
            _buildNumberedStep(5, const [
              TextSpan(text: "Lastly, "),
              TextSpan(
                text: "authorize Revun",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    " to make payments on your behalf based on the AutoPay settings you make.",
              ),
            ]),
            const SizedBox(height: 20),
            _buildActionLink("Enable AutoPay"),
            const SizedBox(height: 28),
            Text(
              "To cancel AutoPay",
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, const [
              TextSpan(text: "Go to "),
              TextSpan(
                text: "My Finances > Wallet > AutoPay.",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(text: "Tap on the "),
              TextSpan(
                text: "Disable AutoPay",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " button."),
            ]),
            _buildNumberedStep(3, const [
              TextSpan(
                text:
                    "Enter password for verification, and your AutoPay will be disabled.",
              ),
            ]),
            const SizedBox(height: 16),
            Text(
              "You can always enable AutoPay again.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 40),
            Text(
              "Related topics",
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(
              context,
              "How do I add or withdraw money from my Wallet?",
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
          "Did not find your answer? Write to us",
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
          "Could not find your answer?",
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
              "Raise a ticket",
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
