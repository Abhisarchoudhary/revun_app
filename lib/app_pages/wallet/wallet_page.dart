import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/config/preferences_manager.dart';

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
        title: 'Stay on Top of Your Payments',
        description:
            'See what you owe, what’s due, and stay on track without missing a payment.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/1.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Track Your Payments',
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
        title: 'Need a Little Flexibility?',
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
        title: 'Send, Request, or Withdraw',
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
        title: 'Your Property Financial',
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
        title: 'Pay Your Way',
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
        title: 'Receipts, Always Available',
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
