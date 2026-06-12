import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class RenewLeasePage extends StatelessWidget {
  const RenewLeasePage({super.key});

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
                    text: AppLocalizations.of(context).helpCenterStaysMaintenanceBreadcrumb,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).renewLeaseTitle,
                    style: AppTextStyleSU.regular14(AppColors.blueSegment).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            20.verticalSpace,

            // --- MAIN TITLE ---
            Text(
              AppLocalizations.of(context).renewLeaseTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,

            // --- INTRO PARAGRAPH ---
            Text(
              AppLocalizations.of(context).renewLeaseIntro,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            24.verticalSpace,

            _buildNumberedStep(1, [
              TextSpan(
                text: AppLocalizations.of(context).renewLeaseToRenewLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).renewLeaseToRenewBody,
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(
                text: AppLocalizations.of(context).renewLeaseToGiveNoticeLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).renewLeaseToGiveNoticeBody,
              ),
            ]),

            const SizedBox(height: 32),

            // --- RELATED TOPICS ---
            Text(
              AppLocalizations.of(context).relatedTopics,
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            20.verticalSpace,
            _buildRelatedLink(AppLocalizations.of(context).renewLeaseUnderstandingForms),

            40.verticalSpace,

            // --- FOOTER SUPPORT SECTION ---
            Text(
              AppLocalizations.of(context).helpCenterWriteToUs,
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
              AppLocalizations.of(context).helpCenterCouldNotFindAnswer,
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
                  AppLocalizations.of(context).helpCenterRaiseTicket,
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

