import 'package:flutter/material.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/help_center_pages/emergency_in_home_page.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/help_center_pages/stay_safe_meeting_roommate_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class HowToReportHarassmentPage extends StatelessWidget {
  const HowToReportHarassmentPage({super.key});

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
                    text: "Help center > Safety & Security > ",
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text:
                        "How do I report harassment or inappropriate behavior?",
                    style: AppTextStyleSU.regular14(
                      AppColors.blueSegment,
                    ).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- MAIN TITLE ---
            Text(
              "How do I report harassment or inappropriate behavior?",
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 20),

            // --- INTRO PARAGRAPH ---
            Text(
              "Revun maintains a zero-tolerance policy for harassment, discrimination, or any behavior that makes our community members feel unsafe.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),

            // --- IN-APP REPORTING ---
            Text(
              "In-App Reporting",
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, const [
              TextSpan(text: "Go to Settings > Help & feedback."),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(text: "Select Lodge legal dispute case."),
            ]),
            _buildNumberedStep(3, const [
              TextSpan(
                text:
                    "Add all the required information and lodge the case. A mediator will be assigned to handle your case and they will be in touch with you throughout the process.",
              ),
            ]),
            const SizedBox(height: 20),
            _buildActionLink(context, "Lodge legal dispute case"),

            const SizedBox(height: 28),

            // --- OUR ACTION ---
            Text(
              "Our Action",
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            Text(
              "Our Trust & Safety team reviews all reports within 24 hours. Your report is kept confidential, and the other party will not be notified of who reported them. We may suspend or permanently ban accounts that violate our Community Standards.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 40),

            // --- RELATED TOPICS ---
            Text(
              "Related topics",
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(
              context,
              "What should I do in case of an emergency in my home?",
            ),
            const SizedBox(height: 12),
            _buildRelatedLink(
              context,
              "How can I stay safe when meeting a potential roommate?",
            ),

            const SizedBox(height: 40),

            // --- FOOTER SUPPORT SECTION ---
            _buildFooterSupport(context),
            const SizedBox(height: 30),
          ],
        ),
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

  Widget _buildActionLink(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        // Navigate to lodge dispute if needed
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

  Widget _buildRelatedLink(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        if (text.contains("emergency")) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EmergencyInHomePage(),
            ),
          );
        } else if (text.contains("stay safe")) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const StaySafeMeetingRoommatePage(),
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Text(
          text,
          style: AppTextStyleSU.regular16(
            AppColors.blueSegment,
          ).copyWith(height: 1.4),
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
