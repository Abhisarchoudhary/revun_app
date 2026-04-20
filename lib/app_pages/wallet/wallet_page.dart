import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});
  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.walletOnboardingSeen,
      pages: _walletOnboardingPages(),
      child: Scaffold(appBar: AppBar(title: Text('Wallet'))),
    );
  }

  List<OnboardingPageData> _walletOnboardingPages() {
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Stay on Top of Your Payments',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
          ),
        ),
        description:
            "See what you owe, what's due, and stay on track without missing a payment.",
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/1.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Track',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(text: ' Your Payments', style: AppTextStyleSU.semiBold24(AppColors.primaryColor)),
            ],
          ),
        ),
        description:
            'View your payment history, balances, and unpaid items at a glance.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/2.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Need a Little ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(text: 'Flexibility', style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor)),
              TextSpan(text: '?'),
            ],
          ),
        ),
        description:
            'If eligible, manage payments with flexible options that fit your situation.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/3.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Send, Request, or Withdraw',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
          ),
        ),
        description:
            'Use your wallet to send money, request payments, or withdraw funds securely.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/4.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Your Property ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(text: 'Financials', style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor)),
            ],
          ),
        ),
        description:
            'See how much you earned, what was spent, and what remains, updated in real time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/5.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Pay',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(text: ' Your Way', style: AppTextStyleSU.semiBold24(AppColors.primaryColor)),
            ],
          ),
        ),
        description:
            'Choose the payment method that works best for you, every time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/6.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Receipts',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(text: ', Always Available', style: AppTextStyleSU.semiBold24(AppColors.primaryColor)),
            ],
          ),
        ),
        description:
            'Every payment is recorded, with clear receipts you can access anytime.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/7.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    ];
  }
}
