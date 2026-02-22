import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/help_center_detail_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class HelpSectionHomePage extends StatelessWidget {
  const HelpSectionHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Help center"),
      body: SingleChildScrollView(
        padding:  EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Rich Text Title
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.bold24(AppColors.primaryColor),
                children: [
                  const TextSpan(text: 'How can '),
                  TextSpan(
                    text: 'we help',
                    style: AppTextStyleSU.bold24(AppColors.blueSegment),
                  ),
                  const TextSpan(text: ' you today?'),
                ],
              ),
            ),
            30.verticalSpace,

            // 2. Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: AppTextStyleSU.semiBold16(
                  AppColors.buttonDisabledColor,
                ).copyWith(fontWeight: FontWeight.w400),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.buttonDisabledColor,
                  size: 22,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.backButtonBorderColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primaryColor),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            28.verticalSpace,
            // 3. Common Topics Section
            Text(
              'Common topics',
              style: AppTextStyleSU.bold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            14.verticalSpace,
            _buildLinkText('How do I change my password or email?'),
            _buildLinkText('How do I verify my identity?'),
            _buildLinkText('How do I pay my rent online?'),
            _buildLinkText('My maintenance request hasn\'t been answered yet.'),
            _buildLinkText('Where can I find my rent receipts for tax season?'),
            _buildLinkText('How do I renew my lease or give notice to leave?'),
            _buildLinkText('Can I sublet my unit?'),
            _buildLinkText('How do I view my property\'s financial statement?'),
            _buildLinkText('What happens if my tenant stops paying rent?'),
            _buildLinkText('How do I list a new property on HomeSwipe?'),

            const SizedBox(height: 20),
            Center(
              child: Text(
                'View all topics',
                style: AppTextStyleSU.bold14(
                  AppColors.subTextColor2,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 40),

            // 4. Categories Section
            Text(
              'Categories',
              style: AppTextStyleSU.bold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 10.h),

            _buildCategoryItem(
              'Getting Started & Account',
              'Onboarding, Profile, ID Verification',
            ),
            _buildCategoryItem(
              'Rent & Payments',
              'Paying rent, Receiving payouts, Tax documents',
            ),
            _buildCategoryItem(
              'Maintenance & Repairs',
              'Filing requests, Approving quotes, Vendor access',
            ),
            _buildCategoryItem(
              'Leasing & Applications',
              'Applying, Screening tenants, Signing leases',
            ),
            _buildCategoryItem(
              'Chats & Communication',
              'Messaging, Video calls, Notifications',
            ),
            _buildCategoryItem(
              'Safety & Security',
              '2FA, Harassment, Emergency procedures',
            ),
            _buildCategoryItem(
              'Legal & Compliance',
              'Evictions, RTA laws, Disputes',
            ),
            _buildCategoryItem(
              'Property Management',
              'Onboarding properties, Keys, Inspections',
            ),
            _buildCategoryItem(
              'Vendor & Services',
              'Hiring cleaners, Plumbers, Third-party tools',
            ),
            _buildCategoryItem(
              'Technical Support',
              'App bugs, Crashes, Data export',
            ),

            const SizedBox(height: 20),
            Center(
              child: Text(
                'Load all categories',
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor2,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Helper for the Blue Link Questions
  Widget _buildLinkText(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: InkWell(
        onTap: () {
          NavigationService.navigateTo(AppRoutes.helpCenterDetailPage);
        },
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

  // Helper for the Category List Items
  Widget _buildCategoryItem(String title, String subtitle) {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 16.h),
      child: InkWell(
        onTap: () {
          NavigationService.navigateTo(AppRoutes.helpCenterCategoryPage);
        },
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    subtitle,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
             Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
