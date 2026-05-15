import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
<<<<<<< HEAD
import 'package:rypm_app/common_widget/common_topic_list_page.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
=======
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
>>>>>>> 315ac987073f05254ff7614ad9a2027b3352a9df

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _privacyPolicySections = [
    'Scope and Who This Policy Applies To',
    'The Information We Collect',
    'How We Use Your Information',
    'Data Sharing Within the Revun Ecosystem',
    'Marketing, Upselling, and Partner Offers',
    'Our Legal Bases for Processing Data',
    'AI-Assisted Features and Automated Insights',
    'Communications, Calls, and Recordings',
    'Data Retention and Deletion',
    'Data Security and Safeguards',
    'Your Rights and Choices',
    'International Data Transfers',
    'Children\'s Privacy',
    'Changes to This Policy',
    'Contact and Privacy Governance',
    'Real Estate Brokerage and Regulated Services',
    'Professional Regulatory Standards (RECO & Provincial Compliance)',
    'Public Listing Data (IDX, MLS, and Property Information)',
    'Real Estate Transaction and Client Data',
    'Recordkeeping, Audits, and Regulatory Requests',
    'Data Retention for Brokerage Records',
    'Connecting You with Experts: Leads and Referrals',
    'Unified Marketing and the Revun Ecosystem',
    'Understanding Our Role: Professional Disclaimer',
    'Appendices',
  ];

  static const _privacyDescription =
      'At Revun, we believe that finding, managing, and living in a home should be '
      'built on a foundation of trust. This Privacy Policy describes how Revun collects, '
      'uses, and shares your personal information through our multi-service ecosystem, '
      'which includes our SaaS platform, marketplace, payment services, and AI-assisted '
      'workflows. Whether you are a tenant looking for a home, a property owner managing '
      'an investment, or a professional partner using our software to run your business, '
      'this policy is designed to give you a clear map of how your data moves through '
      'our platform.';

  @override
  Widget build(BuildContext context) {
    return CommonTopicListPage(
      appBarTitle: 'About',
      sectionTitle: 'Privacy policy',
      description: _privacyDescription,
      topics: _privacyPolicySections,
      onTopicTap: (section) {
        NavigationService.navigateTo(
          AppRoutes.privacyDetailPage,
          arguments: section,
        );
      },
      headerWidget: _AppInfoHeader(),
    );
  }
}

class _AppInfoHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
      child: Column(
        children: [
          SvgPicture.asset(ImagePath.logoIcon, width: 64.sp, height: 64.sp),
          16.verticalSpace,
          Text(
<<<<<<< HEAD
            'Revun',
            style: AppTextStyleSU.regular18(AppColors.primaryColor),
            textAlign: TextAlign.center,
=======
            "Revun",
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
>>>>>>> 315ac987073f05254ff7614ad9a2027b3352a9df
          ),
          20.verticalSpace,
          Text(
            'Version: 1.1.0',
            style: AppTextStyleSU.regular14(AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          4.verticalSpace,
          Text(
            'Revun Corporation',
            style: AppTextStyleSU.regular14(AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          4.verticalSpace,
          Text(
            'Copyright ® 2025',
            style: AppTextStyleSU.regular14(AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
