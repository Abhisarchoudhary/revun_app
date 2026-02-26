import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class PrivacyCookiesScreen extends StatelessWidget {
  const PrivacyCookiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Privacy & Cookies"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),
            // --- Large Header ---
            Text(
              "Privacy & Cookies",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            const SizedBox(height: 24),

            // --- Table of Contents ---
            _buildTocItem("1. Introduction"),
            _buildTocItem("2. Information we collect"),
            _buildTocItem("3. Where We Get Your Information"),
            _buildTocItem("4. How we use your data"),
            _buildTocItem("5. Data sharing & third parties"),
            _buildTocItem("6. Data security"),
            _buildTocItem("7. Contact us"),

            24.verticalSpace,

            // --- 1. Introduction ---
            _buildSectionTitle("1. Introduction"),
            20.verticalSpace,
            Text(
              "HomeSwipe is a product of Royal York Property Management. We believe your data belongs to you. This policy explains how we handle your information with the same care we use to manage your home.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            24.verticalSpace,

            // --- 2. Information We Collect ---
            _buildSectionTitle("2. Information We Collect"),
            20.verticalSpace,
            Text(
              "We group the data we collect into these simple categories:",
              style: AppTextStyleSU.regular16(AppColors.primaryColor).copyWith(height: 1.4),
            ),
            20.verticalSpace,
            _buildBulletPoint(
              "Personal Identifiers",
              "Your name, email, phone number, and government-issued ID (for verification).",
            ),
            _buildBulletPoint(
              "Commercial Information",
              "Your leasing history, rent payment records, and property preferences.",
            ),
            _buildBulletPoint(
              "Financial Data",
              "Bank details for payouts, credit card info, and credit reports (via third-party screening).",
            ),
            _buildBulletPoint(
              "Sensory & Usage Data",
              "Property photos, maintenance videos, chat logs, and timestamps of your app interactions.",
            ),
            _buildBulletPoint(
              "Geolocation",
              "Your precise location, but only when you’re using features like \"Find Properties Near Me\" and with your permission.",
            ),
            _buildBulletPoint(
              "Inferences",
              "We use your activity to \"infer\" your preferences—like what kind of neighborhood or price range suits you best.",
            ),
            20.verticalSpace,

            // --- 3. Where We Get Your Information ---
            _buildSectionTitle("3. Where We Get Your Information"),
            20.verticalSpace,
            _buildBulletPoint(
              "From You",
              "When you sign up, chat with us, or upload a video.",
            ),
            _buildBulletPoint(
              "Automatically",
              "Through cookies and pixels that tell us how you use the app.",
            ),
            _buildBulletPoint(
              "From Third Parties",
              "Like credit bureaus, background check providers, or your bank (via Plaid/Stripe).",
            ),
            20.verticalSpace,

            // --- 4. How We Use Your Data ---
            _buildSectionTitle("4. How We Use Your Data"),
            20.verticalSpace,
            _buildBulletPoint(
              "Get things done",
              "Process rent, send payouts, and fix toilets (maintenance).",
            ),
            _buildBulletPoint(
              "Keep you safe",
              "Verify identities to prevent \"ghost\" listings or fraud.",
            ),
            _buildBulletPoint(
              "Smart Matching",
              "Our system analyzes your behavior to suggest the perfect tenant or the perfect home.",
            ),
            _buildBulletPoint(
              "Legal Duty",
              "Tax reporting and complying with the Landlord and Tenant Board (LTB).",
            ),
            20.verticalSpace,

            // --- 5. Data Sharing & Third Parties ---
            _buildSectionTitle("5. Data Sharing & Third Parties"),
            20.verticalSpace,
            Text(
              "We only share it when it's necessary:",
              style: AppTextStyleSU.regular16(AppColors.primaryColor).copyWith(height: 1.4),
            ),
            4.verticalSpace,
            _buildBulletPoint(
              "Service Providers",
              "Plumbers, electricians, or payment processors who help us run our service.",
            ),
            _buildBulletPoint(
              "The Other Side",
              "If you sign a lease, we share required info with your landlord or tenant.",
            ),
            _buildBulletPoint(
              "Business Transfers",
              "If HomeSwipe is ever sold, your data moves with the service to the new owner under these same protections.",
            ),
            20.verticalSpace,

            // --- 6. Data Security ---
            _buildSectionTitle("6. Data Security"),
            20.verticalSpace,
            Text(
              "We use bank-level AES-256 encryption. Your financial data is \"walled off\" and only accessible by people who absolutely need it to process your money.",
              style: AppTextStyleSU.regular16(AppColors.primaryColor).copyWith(height: 1.4),
            ),
                24.verticalSpace,

            // --- 7. Contact Us ---
            _buildSectionTitle("7. Contact Us"),
              20.verticalSpace,
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(AppColors.primaryColor).copyWith(height: 1.4),
                children: [
                  const TextSpan(
                    text:
                        "If you have questions about this policy, please contact our Privacy Officer at\n ",
                  ),
                  TextSpan(
                    text: "privacy@royalyorkpm.com",
                    style: AppTextStyleSU.regular14(AppColors.blueSegment),
                  ),
                  const TextSpan(text: "."),
                ],
              ),
            ),
              24.verticalSpace,
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildTocItem(String text) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: 16.sp,
      ), // Default line height handles spacing
      child: Text(
        text,
        style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(text, style: AppTextStyleSU.semiBold18(AppColors.primaryColor));
  }

  Widget _buildBulletPoint(String boldText, String normalText) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        
        children: [
          // Bullet Dot
          Padding(
            padding:  EdgeInsets.only(
              top: 10.sp,
              right: 10.sp,
            ), // Align dot with text cap height
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Text Content
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular16(AppColors.primaryColor).copyWith(height: 1.4),
                children: [
                  TextSpan(
                    text: "$boldText: ",
                    style: AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.4),
                  ),
                  TextSpan(text: normalText),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
