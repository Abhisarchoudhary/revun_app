import 'package:flutter/material.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/maintainence_request_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class HowToReportMaintenanceIssuePage extends StatelessWidget {
  const HowToReportMaintenanceIssuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).faqs),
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
                    text: AppLocalizations.of(context)
                        .maintenanceIssueBreadcrumbPrefix,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2)
                        .copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).maintenanceIssueTitle,
                    style: AppTextStyleSU.regular14(AppColors.blueSegment)
                        .copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- MAIN TITLE ---
            Text(
              AppLocalizations.of(context).maintenanceIssueTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),

            // --- INTRO PARAGRAPH ---
            Text(
              AppLocalizations.of(context).maintenanceIssueIntro,
              style: AppTextStyleSU.regular16(AppColors.primaryText)
                  .copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),

            // --- STEPS TO TAKE ---
            Text(
              AppLocalizations.of(context).maintenanceIssueStepsToTake,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).maintenanceIssueFollowSteps,
              style: AppTextStyleSU.regular16(AppColors.primaryText)
                  .copyWith(height: 1.4),
            ),
            const SizedBox(height: 20),

            _buildNumberedStep(1, [
              TextSpan(
                  text: AppLocalizations.of(context).maintenanceIssueStep1),
            ]),
            _buildNumberedStep(2, [
              TextSpan(text: AppLocalizations.of(context).maintenanceIssueStep2),
            ]),
            _buildNumberedStep(3, [
              TextSpan(
                  text: AppLocalizations.of(context).maintenanceIssueStep3Part1),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceIssueCreateRequest,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                  text: AppLocalizations.of(context).maintenanceIssueStep3Part2),
            ]),
            _buildNumberedStep(4, [
              TextSpan(
                  text: AppLocalizations.of(context).maintenanceIssueStep4),
            ]),
            const SizedBox(height: 24),

            _buildActionLink(
                context, AppLocalizations.of(context).maintenanceIssueGoToProperty),

            const SizedBox(height: 40),

            // --- RELATED TOPICS ---
            Text(
              AppLocalizations.of(context).relatedTopics,
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(
                context, AppLocalizations.of(context).maintenanceIssueRelatedUnanswered),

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
          AppLocalizations.of(context).helpCenterDidNotFindAnswerWriteToUs,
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
          AppLocalizations.of(context).helpCenterCouldNotFindAnswer,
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
              AppLocalizations.of(context).helpCenterRaiseATicket,
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor)
                  .copyWith(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
