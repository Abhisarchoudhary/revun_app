import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class WalletUserAgreementDialog extends StatefulWidget {
  const WalletUserAgreementDialog({super.key});

  static Future<bool?> show(BuildContext context) async {
    if (PreferencesManager.getBool(PreferencesKeys.walletAgreementAccepted)) {
      return true;
    }
    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      barrierDismissible: false,
      builder: (_) => const WalletUserAgreementDialog(),
    );
    if (result == true) {
      await PreferencesManager.setBool(
        PreferencesKeys.walletAgreementAccepted,
        true,
      );
    }
    return result;
  }

  @override
  State<WalletUserAgreementDialog> createState() =>
      _WalletUserAgreementDialogState();
}

class _WalletUserAgreementDialogState extends State<WalletUserAgreementDialog> {
  bool _agreed = false;

  static const String _legal =
      '''By tapping "I Agree", you confirm that you have read, understood, and agree to be bound by this User Agreement ("Agreement"). If you do not agree, do not use the app.

1. About the Platform
This app ("Platform") provides technology that allows users to:
Hold funds in a digital wallet ("Wallet")
Send and receive money
Request money from other users
Pay bills or obligations
Withdraw funds to external accounts (where supported)
The Platform provides technology services only. It is not a bank, lender, escrow service, debt collector, or financial advisor.

2. Eligibility
You must:
Be at least 18 years old (or the age of majority where you live)
Have legal capacity to enter into this Agreement
Provide accurate and truthful information
You may only create and use one account, unless explicitly permitted.

3. Wallet & Currency (CAD-Only)
All Wallet balances, payments, requests, and withdrawals are processed only in Canadian dollars (CAD).
The Platform does not support holding, sending, receiving, or converting funds in any other currency.
You may access the Platform from anywhere in the world, but all transactions remain CAD-denominated.
Any currency conversion applied by your bank or card provider is handled by them, not the Platform.

4. Wallet Balances
Your Wallet balance reflects a ledger balance, not a bank deposit.
Wallet balances may be subject to:
Processing delays
Holds
Reversals
Chargebacks
Compliance reviews
Wallet balances do not earn interest.

5. Adding Money (Top-Ups)
You may add funds using supported payment methods.
You authorize the Platform and its partners to initiate debits and credits to complete top-ups.
Top-ups may be reversed if:
A payment is disputed or charged back
A payment fails or is returned
Fraud or unauthorized activity is suspected
Required by law or network rules

6. Sending Money
You may send money to other users voluntarily.
You are responsible for selecting the correct recipient.
Payments may be final and irreversible, except where required by law.
Only send money to people you trust.
The Platform does not verify the purpose of payments between users.

7. Requesting Money
Payment requests are informal requests only.
The Platform does not guarantee, enforce, collect, or ensure repayment.
Any repayment arrangement is solely between users.
Failure or refusal to repay is not the Platform's responsibility.
If a request is paid, funds will be added to your Wallet in CAD.

8. No Responsibility for Repayment
You acknowledge and agree that:
The Platform is not a party to any agreement between users
The Platform has zero responsibility for repayment outcomes
The Platform does not act as a collection agent or mediator
All repayment disputes must be resolved directly between users.

9. Withdrawals
Withdrawals are processed in CAD only.
Withdrawal timing depends on banking networks and compliance checks.
The Platform does not guarantee deposit timing.
Failed or returned withdrawals may be credited back to your Wallet, minus applicable fees.

10. Fees
Certain actions may incur fees.
All applicable fees will be shown before completion.
Fees may change with notice where required by law.

11. Holds, Reviews, Reversals & Negative Balances
The Platform may:
Place holds on transactions
Delay processing
Reverse transactions
Restrict account activity
If your Wallet balance becomes negative for any reason (including chargebacks or reversals), you are responsible for restoring the balance promptly.

12. Verification, Compliance & Sanctions
To comply with laws, the Platform may:
Verify your identity (KYC)
Request documents or information
Monitor activity for fraud and compliance
You may not use the Platform if you are subject to sanctions or legal restrictions.
Failure to complete verification may result in account limits or closure.

13. Errors & Unauthorized Activity
You must notify the Platform immediately if you believe:
A transaction is incorrect
Your account was accessed without authorization
Delays in reporting may limit your rights.

14. Prohibited Use
You may not use the Platform for:
Fraud or scams
Harassment, coercion, or threats
Money laundering or illegal activity
Sanctions evasion
Misrepresentation of payment requests
Abuse of the Platform or other users
Violation may result in suspension or termination.

15. Communications & Electronic Consent
You consent to receive communications electronically, including:
In-app notifications
Emails
SMS or push notifications
Electronic acceptance and records are legally binding.

16. Account Suspension or Closure
The Platform may suspend or close your account if:
You violate this Agreement
Risk or fraud is suspected
Required by law or regulation
You may close your account subject to:
Resolving negative balances
Completing compliance checks
Pending holds or reviews

17. Dormant Accounts
If your account remains inactive for a legally defined period, funds may be treated as unclaimed property and handled as required by law.

18. Disclaimers
To the maximum extent permitted by law:
The Platform is provided "as is" and "as available"
The Platform does not guarantee uninterrupted service
Processing and settlement times are not guaranteed

19. Limitation of Liability
The Platform is not liable for:
Unpaid or disputed payment requests
User-to-user disputes
Indirect, incidental, or consequential damages
Total liability is limited to the maximum extent permitted by law.

20. Indemnification
You agree to indemnify and hold harmless the Platform from claims arising from:
Your use of the Platform
Your interactions with other users
Your violation of this Agreement

21. Governing Law
This Agreement is governed by the laws of [JURISDICTION], subject to mandatory consumer protections.

22. Changes to This Agreement
The Platform may update this Agreement. Continued use after updates means you accept the revised terms.

23. Contact
Support: [SUPPORT EMAIL] Company: [COMPANY LEGAL NAME] Address: [COMPANY ADDRESS]''';

  static final RegExp _headingPattern = RegExp(r'^\d+\.\s');

  List<TextSpan> _buildLegalSpans() {
    final lines = _legal.split('\n');
    final headingStyle = AppTextStyleSU.semiBold16(
      AppColors.primaryText,
      textHeight: 1.5,
    );
    final bodyStyle = AppTextStyleSU.regular16(
      AppColors.primaryText,
      textHeight: 1.5,
    );
    return [
      for (var i = 0; i < lines.length; i++)
        TextSpan(
          text: '${lines[i]}${i == lines.length - 1 ? '' : '\n'}',
          style: _headingPattern.hasMatch(lines[i]) ? headingStyle : bodyStyle,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: const SizedBox.expand(),
            ),
          ),
          Center(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 24.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Text(
                      AppLocalizations.of(context).walletAgreementTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyleSU.semiBold18(
                        AppColors.primaryText,
                        textHeight: 1.3,
                      ),
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).walletAgreementLastUpdated,
                    style: AppTextStyleSU.regular16(AppColors.secondaryText),
                  ),
                  16.verticalSpace,
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 320.h),
                    child: SingleChildScrollView(
                      child: Text.rich(TextSpan(children: _buildLegalSpans())),
                    ),
                  ),
                  20.verticalSpace,
                  InkWell(
                    onTap: () => setState(() => _agreed = !_agreed),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: Row(
                        children: [
                          Container(
                            width: 22.w,
                            height: 22.w,
                            decoration: BoxDecoration(
                              color:
                                  _agreed
                                      ? AppColors.primaryText
                                      : Colors.white,
                              border: Border.all(
                                color:
                                    _agreed
                                        ? AppColors.primaryText
                                        : AppColors.lightGrayBorderColor,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child:
                                _agreed
                                    ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 16.r,
                                    )
                                    : null,
                          ),
                          12.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).walletAgreementIAgree,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  12.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(
                          AppLocalizations.of(context).cancel,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed:
                            _agreed
                                ? () => Navigator.of(context).pop(true)
                                : null,
                        child: Text(
                          AppLocalizations.of(context).walletAgreementProceed,
                          style: AppTextStyleSU.semiBold16(
                            _agreed
                                ? AppColors.primaryText
                                : AppColors.disableButtonTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
