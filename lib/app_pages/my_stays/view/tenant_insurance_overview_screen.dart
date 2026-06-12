import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class TenantInsuranceOverviewScreen extends StatelessWidget {
  const TenantInsuranceOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).tenantInsuranceOverviewTitle,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Insurance Overview
            Text(
              AppLocalizations.of(context).tenantInsuranceOverviewHeading,
              style: AppTextStyleSU.semiBold20(
                AppColors.primaryText,
                textHeight: 24 / 20,
              ),
            ),
            16.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsuranceCoverageAmounts,
              "\$10k",
            ),
            24.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsurancePersonalLiability,
              "\$1M",
            ),
            24.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsuranceSewerBackupCoverage,
              "\$10k",
            ),
            24.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsuranceDeductible,
              "\$500",
            ),
            24.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsuranceEffective,
              "Mar 3, 2025",
            ),
            24.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsuranceRenewal,
              "Mar 1, 2026",
            ),
            32.verticalSpace,

            // Monthly Price Breakdown
            Text(
              AppLocalizations.of(context).tenantInsuranceMonthlyBreakdown,
              style: AppTextStyleSU.semiBold18(
                AppColors.primaryText,
                textHeight: 40 / 18,
              ),
            ),
            16.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsuranceBaseCoverage,
              "\$21.00",
            ),
            24.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsuranceSewerBackupCoverage,
              "\$7.99",
            ),
            24.verticalSpace,
            _detailRow(
              AppLocalizations.of(context).tenantInsuranceTaxHst,
              "\$1.99",
            ),
            24.verticalSpace,
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).tenantInsuranceTotal,
                    style: AppTextStyleSU.regular18(
                      AppColors.primaryText,
                      textHeight: 20 / 18,
                    ),
                  ),
                ),
                Text(
                  "\$28.99",
                  style: AppTextStyleSU.semiBold20(
                    AppColors.primaryText,
                    textHeight: 24 / 20,
                  ),
                ),
              ],
            ),
            32.verticalSpace,

            // Documents
            Text(
              AppLocalizations.of(context).tenantInsuranceDocuments,
              style: AppTextStyleSU.semiBold20(
                AppColors.primaryText,
                textHeight: 24 / 20,
              ),
            ),
            16.verticalSpace,
            _documentRow(
              title: AppLocalizations.of(context).tenantInsuranceInsurancePolicy,
              onTap: () {},
            ),
            16.verticalSpace,
            _documentRow(
              title:
                  AppLocalizations.of(
                    context,
                  ).tenantInsuranceInsuranceCertificate,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyleSU.regular18(
              AppColors.subTextColor,
              textHeight: 20 / 18,
            ),
          ),
        ),
        Text(
          value,
          style: AppTextStyleSU.regular16(
            AppColors.primaryText,
            textHeight: 24 / 16,
          ),
        ),
      ],
    );
  }

  Widget _documentRow({required String title, required VoidCallback onTap}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Container(
            height: 40.h,
            width: 40.w,
            child: Center(
              child: SvgPicture.string(
                '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.5469 24.181C10.5469 24.181 11.458 19.6344 12.3655 19.6344C13.273 19.6344 14.3115 24.181 15.0935 24.181C15.8755 24.181 16.0665 22.3624 16.9122 22.3624C17.7578 22.3624 17.9379 24.181 18.7308 24.181C19.5238 24.181 21.4588 22.3624 21.4588 22.3624M10.5469 6.97656H21.4588M10.5469 10.9958H21.4588M10.5469 15.0878H21.4588" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M23.2772 2.35938H8.72798C7.22136 2.35938 6 3.58073 6 5.08736V26.9112C6 28.4178 7.22136 29.6392 8.72798 29.6392H23.2772C24.7838 29.6392 26.0052 28.4178 26.0052 26.9112V5.08736C26.0052 3.58073 24.7838 2.35938 23.2772 2.35938Z" stroke="#001D3D" stroke-width="1.75"/>
</svg>
''',
                height: 20.h,
                width: 20.w,
              ),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Text(
              title,
              style: AppTextStyleSU.regular18(
                AppColors.primaryText,
                textHeight: 20 / 18,
              ),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.42012 12.7132C2.28394 12.4975 2.21584 12.3897 2.17772 12.2234C2.14909 12.0985 2.14909 11.9015 2.17772 11.7766C2.21584 11.6103 2.28394 11.5025 2.42012 11.2868C3.54553 9.50484 6.8954 5 12.0004 5C17.1054 5 20.4553 9.50484 21.5807 11.2868C21.7169 11.5025 21.785 11.6103 21.8231 11.7766C21.8517 11.9015 21.8517 12.0985 21.8231 12.2234C21.785 12.3897 21.7169 12.4975 21.5807 12.7132C20.4553 14.4952 17.1054 19 12.0004 19C6.8954 19 3.54553 14.4952 2.42012 12.7132Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.0004 15C13.6573 15 15.0004 13.6569 15.0004 12C15.0004 10.3431 13.6573 9 12.0004 9C10.3435 9 9.0004 10.3431 9.0004 12C9.0004 13.6569 10.3435 15 12.0004 15Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                height: 24.h,
                width: 24.w,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
