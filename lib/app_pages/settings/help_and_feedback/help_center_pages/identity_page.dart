import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/help_center_pages/change_password_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class IdentityPage extends StatelessWidget {
  const IdentityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'FAQs'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BREADCRUMBS ---
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Help center > Getting Started & Account > ",
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: "How do I\nverify my identity?",
                    style: AppTextStyleSU.regular14(
                      AppColors.blueSegment,
                    ).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            // --- MAIN TITLE ---
            Text(
              "How do I verify my identity?",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,

            // --- INTRO PARAGRAPHS ---
            Text(
              "To ensure the security of our community and comply with Canadian financial regulations, all users must complete a Know Your Customer (KYC) verification.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            // const SizedBox(height: 16),
            // Text(
            //   "For your security, we will ask you to verify your identity using a One-Time Password (OTP) sent to your current email address before allowing any changes.",
            //   style: AppTextStyleSU.regular16(AppColors.primaryText),
            // ),
            const SizedBox(height: 32),

            // --- TO CHANGE PASSWORD SECTION ---
            Text(
              "Steps to verify your identity",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,
            // Text(
            //   "If you believe your account is compromised or you simply want to update your credentials, follow these steps:",
            //   style: AppTextStyleSU.regular16(
            //     AppColors.primaryText,
            //   ).copyWith(height: 1.4),
            // ),
            // 20.verticalSpace,

            // Password Steps List
            // _buildNumberedStep(1, [
            //   const TextSpan(
            //     text: "Tap the Profile icon in the bottom navigation bar.",
            //   ),
            // ]),
            _buildNumberedStep(1, [
              const TextSpan(text: "Go to your "),
              TextSpan(
                text: "Profile",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(text: " and select Get Verified."),
            ]),
            _buildNumberedStep(2, [
              const TextSpan(text: "Upload a clear photo of a "),
              TextSpan(
                text: "government-issued ID ",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(text: "(Driver's License, Passport, or PR Card)."),
            ]),

            _buildNumberedStep(3, [
              const TextSpan(
                text:
                    "Take your selfie and complete. Your data is encrypted and processed securely via our verification partners. Most verifications are completed within",
              ),
              TextSpan(
                text: " 30-45 minutes.",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              // const TextSpan(text: ", confirm it, and tap Save."),
            ]),
            20.verticalSpace,

            // Change Password Link
            // _buildActionLink("Change password"),

            // 20.verticalSpace,

            // // --- TO CHANGE EMAIL SECTION ---
            // Text(
            //   "To Change Your Email Address",
            //   style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            // ),
            // 20.verticalSpace,
            // Text(
            //   "This will update the email you use to log in and receive notifications.",
            //   style: AppTextStyleSU.regular14(AppColors.subTextColor2),
            // ),
            // 20.verticalSpace,

            // // Email Steps List
            // _buildNumberedStep(1, [
            //   const TextSpan(
            //     text: "Tap the Profile icon in the bottom navigation bar.",
            //   ),
            // ]),
            // _buildNumberedStep(2, [
            //   const TextSpan(text: "Select Settings (gear icon) and tap on "),
            //   _highlightedText("Account"),
            //   const TextSpan(text: "."),
            // ]),
            // _buildNumberedStep(3, [
            //   _highlightedText("Select Email"),
            //   const TextSpan(text: " from the menu."),
            // ]),
            // _buildNumberedStep(4, [const TextSpan(text: "Tap Change Email.")]),
            // _buildNumberedStep(5, [
            //   _highlightedText("Enter the OTP"),
            //   const TextSpan(text: " sent to your current email address."),
            // ]),
            // _buildNumberedStep(6, [
            //   const TextSpan(text: "Type in the "),
            //   _highlightedText("new email address"),
            //   const TextSpan(text: " you wish to use."),
            // ]),
            // _buildNumberedStep(7, [
            //   const TextSpan(text: "Enter the "),
            //   _highlightedText("second OTP"),
            //   const TextSpan(
            //     text: " sent to your new email address to confirm ownership.",
            //   ),
            // ]),
            // const SizedBox(height: 16),

            // Change Email Link
            _buildActionLink("Get verified"),

            const SizedBox(height: 32),

            // --- RELATED TOPICS ---
            Text(
              "Related topics",
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            20.verticalSpace,
            _buildRelatedLink("How do I change my password or email?", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ChangePasswordPage()),
              );
            }),

            // 20.verticalSpace,
            // _buildRelatedLink("How do I change my phone number?"),
            // 20.verticalSpace,
            // _buildRelatedLink("What type of password is considered strong?"),
            40.verticalSpace,

            // --- FOOTER SUPPORT SECTION ---
            Text(
              "Did not find your answer? Write to us",
              style: AppTextStyleSU.semiBold20(AppColors.subTextColor2),
            ),
            23.verticalSpace,
            Text(
              "support@revun.com",
              style: AppTextStyleSU.regular14(
                AppColors.primaryColor,
              ).copyWith(fontWeight: FontWeight.w500),
            ),
            24.verticalSpace,
            Text(
              "Could not find your answer?",
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
            ),
            16.verticalSpace,

            // Raise a ticket Button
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
                  "Raise a ticket",
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryColor,
                  ).copyWith(fontSize: 16), // Bold Navy text
                ),
              ),
            ),

            30.verticalSpace,
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  // Helper for Numbered List Items
  Widget _buildNumberedStep(int number, List<InlineSpan> spans) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 4.0,
      ), // Tight spacing between list items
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

  // Helper to create the grey highlighted words inline
  InlineSpan _highlightedText(String text) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          text,
          style: AppTextStyleSU.regular14(
            AppColors.primaryColor,
          ).copyWith(fontSize: 14),
        ),
      ),
    );
  }

  // Helper for External Links (Text + Icon)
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

  // Helper for Related Topic Links
  Widget _buildRelatedLink(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Text(text, style: AppTextStyleSU.regular16(AppColors.blueSegment)),
    );
  }
}
