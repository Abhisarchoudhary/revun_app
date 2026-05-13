import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class RenewLeasePage extends StatelessWidget {
  const RenewLeasePage({super.key});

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
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: "How do I renew my lease or give notice to leave?",
                    style: AppTextStyleSU.regular14(AppColors.blueSegment).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            20.verticalSpace,

            // --- MAIN TITLE ---
            Text(
              "How do I renew my lease or give notice to leave?",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,

            // --- INTRO PARAGRAPH ---
            Text(
              "All lease actions are managed digitally.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            24.verticalSpace,

            _buildNumberedStep(1, const [
              TextSpan(
                text: "To Renew",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    ": You will receive a Renewal Offer notification 75 days before your lease expires. "
                    "You can review the terms and e‑sign directly in the app.",
              ),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(
                text: "To Give Notice",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    ": If you intend to move out, go to Lease Details and select Provide Notice. "
                    "Note that in Ontario, a 60‑day legal notice (N9 form) is typically required. "
                    "Once submitted, our team will reach out to coordinate the Move‑out Inspection.",
              ),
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
            _buildRelatedLink("Understanding N9 and N11 forms"),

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

  // --- HELPERS ---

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

  Widget _buildRelatedLink(String text) {
    return GestureDetector(
      onTap: () {
        // Wire to the N9/N11 explainer article when available.
      },
      child: Text(
        text,
        style: AppTextStyleSU.regular16(
          AppColors.blueSegment,
        ),
      ),
    );
  }
}

