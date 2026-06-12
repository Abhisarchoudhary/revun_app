import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/autopay_setup_cancel_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class PayRentPage extends StatelessWidget {
  const PayRentPage({super.key});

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
                    text: AppLocalizations.of(context).payRentTitle,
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
              AppLocalizations.of(context).payRentTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,

            // --- INTRO PARAGRAPH ---
            Text(
              AppLocalizations.of(context).payRentIntroParagraph,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            20.verticalSpace,

            // --- PRIMARY ACTION LINK ---
            _buildActionLink(AppLocalizations.of(context).payRentGoToMyFinances),
            32.verticalSpace,

            // --- DIRECT WAY SECTION ---
            Text(
              AppLocalizations.of(context).payRentDirectWayTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,
            _buildNumberedStep(1, [
              TextSpan(text: AppLocalizations.of(context).payRentStepTapProfilePrefix),
              TextSpan(
                text: AppLocalizations.of(context).payRentProfile,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).payRentStepTapProfileSuffix),
            ]),
            _buildNumberedStep(2, [
              TextSpan(text: AppLocalizations.of(context).payRentStepSelectPrefix),
              TextSpan(
                text: AppLocalizations.of(context).payRentMyFinances,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).payRentPeriod),
            ]),
            _buildNumberedStep(3, [
              TextSpan(text: AppLocalizations.of(context).payRentDirectStep3Prefix),
              TextSpan(
                text: AppLocalizations.of(context).payRentPayFull,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).payRentDirectStep3Middle,
              ),
              TextSpan(
                text: AppLocalizations.of(context).payRentLoan,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).payRentDirectStep3Suffix),
            ]),
            32.verticalSpace,

            // --- FINDING SPECIFIC ITEM SECTION ---
            Text(
              AppLocalizations.of(context).payRentFindingSpecificItem,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,
            _buildNumberedStep(1, [
              TextSpan(text: AppLocalizations.of(context).payRentStepTapProfilePrefix),
              TextSpan(
                text: AppLocalizations.of(context).payRentProfile,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).payRentStepTapProfileSuffix),
            ]),
            _buildNumberedStep(2, [
              TextSpan(text: AppLocalizations.of(context).payRentStepSelectPrefix),
              TextSpan(
                text: AppLocalizations.of(context).payRentMyFinances,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).payRentPeriod),
            ]),
            _buildNumberedStep(3, [
              TextSpan(text: AppLocalizations.of(context).payRentFindStep3Prefix),
              TextSpan(
                text: AppLocalizations.of(context).payRentMyStays,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).payRentFindStep3Suffix,
              ),
            ]),
            _buildNumberedStep(4, [
              TextSpan(text: AppLocalizations.of(context).payRentFindStep4Prefix),
              TextSpan(
                text: AppLocalizations.of(context).payRentPay,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).payRentFindStep4Middle,
              ),
              TextSpan(
                text: AppLocalizations.of(context).payRentLoan,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).payRentFindStep4Suffix),
            ]),
            const SizedBox(height: 32),

            // --- RELATED TOPICS ---
            Text(
              AppLocalizations.of(context).listPropertyRelatedTopics,
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            20.verticalSpace,
            _buildRelatedLink(AppLocalizations.of(context).payRentRelatedAutoPay, () {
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
