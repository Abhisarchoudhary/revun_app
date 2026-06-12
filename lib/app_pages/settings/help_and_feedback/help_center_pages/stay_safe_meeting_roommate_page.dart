import 'package:flutter/material.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/emergency_in_home_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/how_to_report_harassment_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class StaySafeMeetingRoommatePage extends StatelessWidget {
  const StaySafeMeetingRoommatePage({super.key});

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
                    text: AppLocalizations.of(context).helpCenterSafetySecurityBreadcrumb,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).staySafeRoommateTitle,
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
              AppLocalizations.of(context).staySafeRoommateTitle,
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 20),

            // --- INTRO PARAGRAPH ---
            Text(
              AppLocalizations.of(context).staySafeRoommateIntro,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),

            // --- NUMBERED STEPS ---
            _buildNumberedStep(
              1,
              AppLocalizations.of(context).staySafeStep1Title,
              AppLocalizations.of(context).staySafeStep1Body,
            ),
            _buildNumberedStep(
              2,
              AppLocalizations.of(context).staySafeStep2Title,
              AppLocalizations.of(context).staySafeStep2Body,
            ),
            _buildNumberedStep(
              3,
              AppLocalizations.of(context).staySafeStep3Title,
              AppLocalizations.of(context).staySafeStep3Body,
            ),
            _buildNumberedStep(
              4,
              AppLocalizations.of(context).staySafeStep4Title,
              AppLocalizations.of(context).staySafeStep4Body,
            ),
            const SizedBox(height: 24),

            _buildActionLink(context, AppLocalizations.of(context).staySafeLodgeDispute),

            const SizedBox(height: 40),

            // --- RELATED TOPICS ---
            Text(
              AppLocalizations.of(context).relatedTopics,
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(
              context,
              AppLocalizations.of(context).staySafeRelatedEmergency,
              _RelatedDestination.emergency,
            ),
            const SizedBox(height: 12),
            _buildRelatedLink(
              context,
              AppLocalizations.of(context).staySafeRelatedHarassment,
              _RelatedDestination.harassment,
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

  Widget _buildNumberedStep(int number, String boldTitle, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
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
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "$boldTitle: ",
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.4, fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: description,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.4),
                  ),
                ],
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

  Widget _buildRelatedLink(
    BuildContext context,
    String text,
    _RelatedDestination destination,
  ) {
    return GestureDetector(
      onTap: () {
        if (destination == _RelatedDestination.emergency) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EmergencyInHomePage(),
            ),
          );
        } else if (destination == _RelatedDestination.harassment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const HowToReportHarassmentPage(),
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
          AppLocalizations.of(context).helpCenterWriteToUs,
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
              side: const BorderSide(color: AppColors.primaryColor, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppLocalizations.of(context).helpCenterRaiseTicket,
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

enum _RelatedDestination { emergency, harassment }
