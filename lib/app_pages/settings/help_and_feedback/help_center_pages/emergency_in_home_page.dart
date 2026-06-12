import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/how_to_report_harassment_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/stay_safe_meeting_roommate_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class EmergencyInHomePage extends StatelessWidget {
  const EmergencyInHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).helpCenterFaqsTitle),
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
                    text: AppLocalizations.of(context).emergencyInHomeBreadcrumb,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).emergencyInHomeTitle,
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
              AppLocalizations.of(context).emergencyInHomeTitle,
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).emergencyInHomeSafetyPriority,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            8.verticalSpace,
            // --- INTRO PARAGRAPH ---
            Text(
              AppLocalizations.of(context).emergencyInHomeIntro,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),

            // --- LIFE-THREATENING EMERGENCIES ---
            Text(
              AppLocalizations.of(context).emergencyInHomeLifeThreateningTitle,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: AppLocalizations.of(
                      context,
                    ).emergencyInHomeLifeThreateningPart1,
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).emergencyInHomeCall911,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.4, fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(
                      context,
                    ).emergencyInHomeLifeThreateningPart2,
                  ),
                ],
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                ).copyWith(height: 1.4),
              ),
            ),
            const SizedBox(height: 16),
            _buildActionLink(
              context,
              AppLocalizations.of(context).emergencyInHomeOpenCaller,
            ),

            const SizedBox(height: 28),

            // --- PROPERTY EMERGENCIES ---
            Text(
              AppLocalizations.of(context).emergencyInHomePropertyEmergenciesTitle,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).emergencyInHomePropertyEmergenciesBody,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 16),
            _buildActionLink(
              context,
              AppLocalizations.of(context).emergencyInHomeEmergencyMaintenance,
            ),

            const SizedBox(height: 28),

            // --- SMELL OF GAS ---
            Text(
              AppLocalizations.of(context).emergencyInHomeSmellOfGasTitle,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).emergencyInHomeSmellOfGasBody,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 40),

            // --- RELATED TOPICS ---
            Text(
              AppLocalizations.of(context).helpCenterRelatedTopics,
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(
              context,
              AppLocalizations.of(context).emergencyInHomeRelatedHarassment,
            ),
            const SizedBox(height: 12),
            _buildRelatedLink(
              context,
              AppLocalizations.of(context).emergencyInHomeRelatedStaySafe,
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

  Widget _buildActionLink(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        if (text == AppLocalizations.of(context).emergencyInHomeOpenCaller) {
          // launchUrl for tel:911
        }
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
        if (text ==
            AppLocalizations.of(context).emergencyInHomeRelatedHarassment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const HowToReportHarassmentPage(),
            ),
          );
        } else if (text ==
            AppLocalizations.of(context).emergencyInHomeRelatedStaySafe) {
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
          AppLocalizations.of(context).helpCenterDidNotFindAnswerWriteToUs,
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
              AppLocalizations.of(context).helpCenterRaiseATicket,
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
