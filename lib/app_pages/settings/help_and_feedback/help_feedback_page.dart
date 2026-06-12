import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/feature_guides_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/lodge_dispute_intro_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/raise_ticket_home_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class HelpFeedbackPage extends StatelessWidget {
  const HelpFeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).helpFeedbackPageTitle,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
        child: Column(
          children: [
            _buildNavItem2(
              title: AppLocalizations.of(context).helpFeedbackHelpCenter,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FeatureGuidesPage(),
                  ),
                );
              },
            ),
            _buildNavItem2(
              title: AppLocalizations.of(context).helpFeedbackFaqs,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.helpSectionHomePage);
              },
            ),
            _buildNavItem2(
              title: AppLocalizations.of(context).helpFeedbackSendFeedback,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.feedbackListPage);
              },
            ),
            _buildNavItem2(
              title: AppLocalizations.of(context).helpFeedbackLodgeDispute,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DisputeCaseScreen(),
                  ),
                );
              },
            ),
            _buildNavItem2(
              title: AppLocalizations.of(context).helpFeedbackSupportRequests,
              onTap: () {
                NavigationService.navigateTo(AppRoutes.supportRequestsPage);
              },
            ),
            // _buildNavItem2(
            //   title: 'Feature guides',
            //   subtitle: 'Learn how to use app features',
            //   onTap: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //         builder: (context) => const FeatureGuidesPage(),
            //       ),
            //     );
            //   },
            // ),
          ],
        ),
      ),
    );
  }
}

Widget _buildNavItem2({
  required String title,
  String? subtitle,
  VoidCallback? onTap,
}) {
  return InkWell(
    enableFeedback: false,
    onTap: () {
      onTap?.call();
      // Navigate
    },
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
              if (subtitle != null) ...[
                8.verticalSpace,
                Text(
                  subtitle,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                ),
              ],
            ],
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: AppColors.primaryColor,
          ),
        ],
      ),
    ),
  );
}
