import 'package:flutter/material.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/help_center_pages/maintainence_request_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class HowToReportMaintenanceIssuePage extends StatelessWidget {
  const HowToReportMaintenanceIssuePage({super.key});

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
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2)
                        .copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: "How do I report a maintenance issue in my home?",
                    style: AppTextStyleSU.regular14(AppColors.blueSegment)
                        .copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- MAIN TITLE ---
            Text(
              "How do I report a maintenance issue in my home?",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),

            // --- INTRO PARAGRAPH ---
            Text(
              "If something in your home needs fixing, Revun makes it easy to notify your property manager.",
              style: AppTextStyleSU.regular16(AppColors.primaryText)
                  .copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),

            // --- STEPS TO TAKE ---
            Text(
              "Steps to take",
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            Text(
              "Follow these steps to report a maintenance issue:",
              style: AppTextStyleSU.regular16(AppColors.primaryText)
                  .copyWith(height: 1.4),
            ),
            const SizedBox(height: 20),

            _buildNumberedStep(1, const [
              TextSpan(
                  text:
                      "Find the property details screen where you are living."),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(text: "Tap on Maintenance."),
            ]),
            _buildNumberedStep(3, const [
              TextSpan(text: "Tap on "),
              TextSpan(
                text: "Create Request",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " button to start creating the maintenance request."),
            ]),
            _buildNumberedStep(4, const [
              TextSpan(
                  text:
                      "Add issue details, upload photos/videos, and submit the request."),
            ]),
            const SizedBox(height: 24),

            _buildActionLink(context, "Go to property details"),

            const SizedBox(height: 40),

            // --- RELATED TOPICS ---
            Text(
              "Related topics",
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(context, "My maintenance request hasn't been answered yet"),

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
          Text(
            "$number. ",
            style: AppTextStyleSU.regular16(AppColors.primaryText),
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

  Widget _buildActionLink(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        // Navigate to property details if needed
      },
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

  Widget _buildRelatedLink(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const MaintenanceRequestPendingPage(),
          ),
        );
      },
      child: Text(
        text,
        style: AppTextStyleSU.regular16(AppColors.blueSegment)
            .copyWith(fontWeight: FontWeight.w500),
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
            style: AppTextStyleSU.regular14(AppColors.primaryColor)
                .copyWith(fontWeight: FontWeight.w500),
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
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor)
                  .copyWith(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
