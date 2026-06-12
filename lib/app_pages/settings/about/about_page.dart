import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/common_widget/common_topic_list_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final privacyPolicySections = [
      l10n.aboutSectionScope,
      l10n.aboutSectionInfoCollect,
      l10n.aboutSectionInfoUse,
      l10n.aboutSectionDataSharing,
      l10n.aboutSectionMarketing,
      l10n.aboutSectionLegalBases,
      l10n.aboutSectionAiFeatures,
      l10n.aboutSectionCommunications,
      l10n.aboutSectionDataRetention,
      l10n.aboutSectionDataSecurity,
      l10n.aboutSectionYourRights,
      l10n.aboutSectionInternationalTransfers,
      l10n.aboutSectionChildrensPrivacy,
      l10n.aboutSectionPolicyChanges,
      l10n.aboutSectionContactGovernance,
      l10n.aboutSectionBrokerageServices,
      l10n.aboutSectionRegulatoryStandards,
      l10n.aboutSectionPublicListingData,
      l10n.aboutSectionTransactionData,
      l10n.aboutSectionRecordkeeping,
      l10n.aboutSectionBrokerageRetention,
      l10n.aboutSectionLeadsReferrals,
      l10n.aboutSectionUnifiedMarketing,
      l10n.aboutSectionProfessionalDisclaimer,
      l10n.aboutSectionAppendices,
    ];
    return CommonTopicListPage(
      appBarTitle: l10n.aboutTitle,
      sectionTitle: l10n.aboutPrivacyPolicy,
      description: l10n.aboutPrivacyDescription,
      topics: privacyPolicySections,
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
            "Revun",
            style: AppTextStyleSU.regular18(AppColors.primaryColor),
          ),
          20.verticalSpace,
          Text(
            AppLocalizations.of(context).aboutVersion,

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
            AppLocalizations.of(context).aboutCopyright,
            style: AppTextStyleSU.regular14(AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
