import 'package:flutter/material.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class TenantStopsPayingRentPage extends StatelessWidget {
  const TenantStopsPayingRentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).helpCenterFaqsTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(
              AppLocalizations.of(context).helpCenterBreadcrumbPropertyManagement,
              AppLocalizations.of(context).tenantStopsPayingRentQuestion,
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).tenantStopsPayingRentQuestion,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).tenantStopsPayingRentBody,
              style: AppTextStyleSU.regular16(AppColors.primaryText)
                  .copyWith(height: 1.4),
            ),
            const SizedBox(height: 40),
            _buildFooterSupport(context),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildBreadcrumb(String prefix, String current) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: prefix,
            style: AppTextStyleSU.regular14(AppColors.subTextColor2)
                .copyWith(height: 1.4),
          ),
          TextSpan(
            text: current,
            style: AppTextStyleSU.regular14(AppColors.blueSegment)
                .copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterSupport(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).helpCenterDidNotFindWriteToUs,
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
              AppLocalizations.of(context).helpCenterRaiseTicket,
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor)
                  .copyWith(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
