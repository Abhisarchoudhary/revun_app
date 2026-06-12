import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/autopay_setup_cancel_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/change_password_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/document_vault_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/emergency_in_home_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/how_to_report_harassment_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/how_to_report_maintenance_issue_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/identity_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/list_property_homeswipe_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/list_property_revun_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/maintainence_request_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/pay_rent_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/renew_lease.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/rent_recipt.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/stay_safe_meeting_roommate_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/sublet_unit_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/tenant_stops_paying_rent_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/view_financial_statement_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_pages/wallet_add_withdraw_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class HelpCenterCategoryPage extends StatelessWidget {
  const HelpCenterCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final String categoryTitle =
        args['title'] as String? ??
        AppLocalizations.of(context).helpCenterCategoryDefault;
    final List<String> topics =
        (args['topics'] as List<dynamic>? ?? []).cast<String>();

    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).helpCenterCategoryAppBarTitle,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Rich Text Title
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                children: [
                  TextSpan(
                    text:
                        AppLocalizations.of(context).helpCenterCategoryBreadcrumb,
                  ),
                  TextSpan(
                    text: categoryTitle,
                    style: AppTextStyleSU.regular14(AppColors.blueSegment),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Text(
              categoryTitle,
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryColor,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            30.verticalSpace,

            // 3. Common Topics Section – tap navigates to specific FAQ page
            ...topics.map((String topic) => _buildLinkText(context, topic)),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper for the Blue Link Questions – navigates to the correct FAQ page for each topic
  Widget _buildLinkText(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: InkWell(
        onTap: () => _navigateToTopic(context, text),
        child: Text(
          text,
          style: AppTextStyleSU.regular16(
            AppColors.blueSegment,
            textHeight: 1.4,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  void _navigateToTopic(BuildContext context, String text) {
    switch (text) {
      case 'How do I change my password or email?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordPage()));
        break;
      case 'How do I verify my identity?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const IdentityPage()));
        break;
      case 'How do I pay my rent online?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const PayRentPage()));
        break;
      case 'My maintenance request hasn\'t been answered yet.':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const MaintenanceRequestPendingPage()));
        break;
      case 'How do I report a maintenance issue in my home?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const HowToReportMaintenanceIssuePage()));
        break;
      case 'How do I renew my lease or give notice to leave?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const RenewLeasePage()));
        break;
      case 'Where can I find my rent receipts for tax season?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const RentReceiptTaxSeasonPage()));
        break;
      case 'What should I do in case of an emergency in my home?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const EmergencyInHomePage()));
        break;
      case 'How do I report harassment or inappropriate behavior?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const HowToReportHarassmentPage()));
        break;
      case 'How can I stay safe when meeting a potential roommate?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const StaySafeMeetingRoommatePage()));
        break;
      case 'What happens if my tenant stops paying rent?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const TenantStopsPayingRentPage()));
        break;
      case 'How do I view my property\'s financial statement?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ViewFinancialStatementPage()));
        break;
      case 'How do I list a new property on Revun?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ListPropertyRevunPage()));
        break;
      case 'How do I list a new property on HomeSwipe?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ListPropertyHomeSwipePage()));
        break;
      case 'Can I sublet my unit?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const SubletUnitPage()));
        break;
      case 'How do I add or withdraw money from my Wallet?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const WalletAddWithdrawPage()));
        break;
      case 'How do I set up or cancel AutoPay for my rent?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const AutoPaySetupCancelPage()));
        break;
      case 'What documents are required for the Document Vault?':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const DocumentVaultPage()));
        break;
      default:
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordPage()));
    }
  }
}
