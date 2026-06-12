import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/accounts_detail/account_detail_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class MaintenanceRequestPendingPage extends StatelessWidget {
  const MaintenanceRequestPendingPage({super.key});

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
                    text: AppLocalizations.of(context).maintenanceBreadcrumbPrefix,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).maintenanceBreadcrumbCurrent,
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
              AppLocalizations.of(context).maintenanceTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,

            // --- INTRO PARAGRAPH ---
            Text(
              AppLocalizations.of(context).maintenanceIntroParagraph,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            12.verticalSpace,
            Text(
              AppLocalizations.of(context).maintenanceEmergencyNote,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            28.verticalSpace,

            // --- KNOW THE PROCESS SECTION ---
            Text(
              AppLocalizations.of(context).maintenanceKnowTheProcess,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            12.verticalSpace,
            Text(
              AppLocalizations.of(context).maintenanceProcessStepsIntro,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            20.verticalSpace,

            _buildNumberedStep(1, [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceStatusPending,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceStatusPendingDesc,
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceStatusSchedule,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceStatusScheduleDesc,
              ),
            ]),
            _buildNumberedStep(3, [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceStatusInProgress,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).maintenanceStatusInProgressDesc),
            ]),
            _buildNumberedStep(4, [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceStatusCompleted,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceStatusCompletedDesc,
              ),
            ]),
            24.verticalSpace,

            // Action link (copied pattern from change password screen)
            _buildActionLink(AppLocalizations.of(context).maintenanceChangePassword, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AccountDetailPage()),
              );
            }),

            40.verticalSpace,

            // --- FOOTER SUPPORT SECTION ---
            Text(
              AppLocalizations.of(context).helpWriteToUs,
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
              AppLocalizations.of(context).helpCouldNotFindAnswer,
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
                  AppLocalizations.of(context).helpRaiseATicket,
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

  Widget _buildActionLink(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        onTap();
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
}
