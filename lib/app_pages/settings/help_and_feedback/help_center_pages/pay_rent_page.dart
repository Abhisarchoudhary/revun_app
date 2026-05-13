import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/help_center_pages/autopay_setup_cancel_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class PayRentPage extends StatelessWidget {
  const PayRentPage({super.key});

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
                    text: "Help center > Stays & Maintenance > ",
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: "How do I pay my rent online?",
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
              "How do I pay my rent online?",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,

            // --- INTRO PARAGRAPH ---
            Text(
              "Paying rent on HomeSwipe is designed to be seamless. Follow the simple steps below.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            20.verticalSpace,

            // --- PRIMARY ACTION LINK ---
            _buildActionLink("Go to My Finances"),
            32.verticalSpace,

            // --- DIRECT WAY SECTION ---
            Text(
              "The direct way to pay due",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,
            _buildNumberedStep(1, const [
              TextSpan(text: "Tap the "),
              TextSpan(
                text: "Profile",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " icon in the bottom navigation bar."),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(text: "Select "),
              TextSpan(
                text: "My Finances",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: "."),
            ]),
            _buildNumberedStep(3, [
              const TextSpan(text: "Find the pending dues and tap on the "),
              TextSpan(
                text: "Pay full",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    " button to pay for the rent or any dues. If you need financial help paying for the dues, you can find ",
              ),
              TextSpan(
                text: "loan",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " options on the same page."),
            ]),
            32.verticalSpace,

            // --- FINDING SPECIFIC ITEM SECTION ---
            Text(
              "Finding specific item",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,
            _buildNumberedStep(1, const [
              TextSpan(text: "Tap the "),
              TextSpan(
                text: "Profile",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " icon in the bottom navigation bar."),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(text: "Select "),
              TextSpan(
                text: "My Finances",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: "."),
            ]),
            _buildNumberedStep(3, const [
              TextSpan(text: "Switch to the "),
              TextSpan(
                text: "My Stays",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: " tab where you can find all the items to pay against.",
              ),
            ]),
            _buildNumberedStep(4, [
              const TextSpan(text: "Find the unpaid rent and tap on the "),
              TextSpan(
                text: "Pay",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(
                text:
                    " button to pay for the rent or any dues. If you need financial help paying for the dues, you can find ",
              ),
              TextSpan(
                text: "loan",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(text: " options on the same screen."),
            ]),
            const SizedBox(height: 32),

            // --- RELATED TOPICS ---
            Text(
              "Related topics",
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            20.verticalSpace,
            _buildRelatedLink("How do I set up AutoPay?", () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AutoPaySetupCancelPage(),
                ),
              );
            }),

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
              style: AppTextStyleSU.semiBold20(AppColors.subTextColor2),
            ),
            16.verticalSpace,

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
                  ).copyWith(fontSize: 16),
                ),
              ),
            ),

            30.verticalSpace,
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS (same pattern as change_password_page.dart) ---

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

  Widget _buildActionLink(String text) {
    return GestureDetector(
      onTap: () {
        // In future this can deep-link directly to the My Finances screen.
      },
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

  Widget _buildRelatedLink(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Text(text, style: AppTextStyleSU.regular16(AppColors.blueSegment)),
    );
  }
}
