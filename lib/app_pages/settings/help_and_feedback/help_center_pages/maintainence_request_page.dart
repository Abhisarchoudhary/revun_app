import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/account_detail_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class MaintenanceRequestPendingPage extends StatelessWidget {
  const MaintenanceRequestPendingPage({super.key});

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
                    text: "My maintenance request hasn't been answered yet.",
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
              "My maintenance request hasn't been answered yet",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,

            // --- INTRO PARAGRAPH ---
            Text(
              "We strive to address all issues promptly. Our standard Service Level Agreement (SLA) for non‑emergencies is 24–48 business hours. "
              "If your request is overdue, please check the status bar in your Maintenance tab for updates. "
              'If the status is "In Progress", a contractor has been assigned and is coordinating the visit.',
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            12.verticalSpace,
            Text(
              "For urgent emergencies (flooding, no heat, total power loss), please use the Emergency Toggle in the app to reach our 24/7 priority line.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            28.verticalSpace,

            // --- KNOW THE PROCESS SECTION ---
            Text(
              "Know the process",
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            12.verticalSpace,
            Text(
              "These are the steps involved in the maintenance process:",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            20.verticalSpace,

            _buildNumberedStep(1, const [
              TextSpan(
                text: "Pending",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    ": When your maintenance request is pending for approval after submission.",
              ),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(
                text: "Schedule",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    ": After approval, you can schedule a service date & time.",
              ),
            ]),
            _buildNumberedStep(3, const [
              TextSpan(
                text: "In progress",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: ": When service is in progress."),
            ]),
            _buildNumberedStep(4, const [
              TextSpan(
                text: "Completed",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    ": As soon as you get the service and approve on the application, the maintenance request will be marked as Completed.",
              ),
            ]),
            24.verticalSpace,

            // Action link (copied pattern from change password screen)
            _buildActionLink("Change password", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AccountDetailPage()),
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
