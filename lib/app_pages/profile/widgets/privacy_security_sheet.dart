import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class PrivacySecurityPage extends StatelessWidget {
  const PrivacySecurityPage({super.key});

  static void show(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrivacySecurityPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).privacySecurityTitle,
        leading: SizedBox(width: 40.w), // Placeholder to center the title
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close, size: 22.sp, color: AppColors.primaryText),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 40.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroBanner(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  _buildSecureWaySection(),
                  24.verticalSpace,
                  _buildDivider(),
                  24.verticalSpace,
                  _buildOneSecurePlaceSection(),
                  // 24.verticalSpace,
                  // _buildDivider(),
                  24.verticalSpace,
                  _buildPrivacyFirstSection(),
                  // 24.verticalSpace,
                  // _buildDivider(),
                  24.verticalSpace,
                  _buildEveryoneVerifiedSection(),
                  32.verticalSpace,
                  // _buildDivider(),
                  // 24.verticalSpace,
                  _buildSensitiveDocumentsSection(),
                  24.verticalSpace,
                  // _buildDivider(),
                  24.verticalSpace,
                  _buildWhyStayInsideSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      color: AppColors.lightGrayBorderColor,
      thickness: 1.h,
      height: 1.h,
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.93, 0.37),
          end: Alignment(0.93, -0.37),
          colors: [const Color(0x66E8F6FF), const Color(0x66809DE5)],
          stops: const [0.1682, 0.988],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64.w,
            height: 64.h,
            decoration: BoxDecoration(
              color: const Color(0x29005CE6),
              borderRadius: BorderRadius.circular(80.r),
            ),
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.secureMessagingIcon,
                height: 32.h,
                width: 32.w,
              ),
            ),
          ),
          20.verticalSpace,
          Text(
            "Everything secure.\nEverything documented.",
            style: AppTextStyleSU.bold22(
              AppColors.primaryText,
              textHeight: 30 / 22,
            ),
            textAlign: TextAlign.center,
          ),
          12.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w),
            child: Text(
              "Rest easy knowing every interaction is encrypted, verified, and available for your records whenever you need it.",
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
                textHeight: 22 / 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecureWaySection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.shield_outlined, size: 24.sp, color: AppColors.primaryColor),
        16.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Renting, done the secure way",
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
              8.verticalSpace,
              Text(
                "Your privacy is protected at every step. All communication is verified, encrypted, and designed to keep your personal \ninformation safe.",
                style: AppTextStyleSU.regular16(
                  AppColors.subTextColor,
                  textHeight: 22 / 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOneSecurePlaceSection() {
    final items = [
      (
        ImagePath.secureOffersIcon,
        "Messaging with verified landlords & agents",
      ),
      (ImagePath.secureDocumentIcon, "Documents stored safely and privately"),
      (ImagePath.secureCalendarIcon, "Showings scheduled and confirmed"),
      (ImagePath.secureIdentityIcon, "Offers submitted and tracked"),
      (ImagePath.securePaymentsIcon, "Payments processed securely"),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "One secure place for everything",
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        16.verticalSpace,
        ...items.map(
          (item) => Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Row(
              children: [
                SvgIcon(assetPath: item.$1, width: 24.w, height: 24.h),
                16.horizontalSpace,
                Expanded(
                  child: Text(
                    item.$2,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyFirstSection() {
    final items = [
      "Last names hidden until you're ready to share",
      "Documents private by default",
      "You control who sees what and when",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Your privacy comes first",
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        16.verticalSpace,
        ...items.map(
          (item) => Padding(
            padding: EdgeInsets.only(bottom: 14.h, right: 8.w, left: 8.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_rounded,
                  size: 20.sp,
                  color: AppColors.primaryColor,
                ),
                8.horizontalSpace,
                Expanded(
                  child: Text(
                    item,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 22 / 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEveryoneVerifiedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Everyone is verified",
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        16.verticalSpace,
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: AppColors.lightGrayBorderColor,
              width: 1.w,
            ),
          ),
          child: Column(
            children: [
              Text(
                "All agents and landlords on the platform go through verification before they can contact renters or list properties.",
                style: AppTextStyleSU.regular16(
                  AppColors.subTextColor,
                  textHeight: 22 / 14,
                ),
              ),
              20.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildVerifiedBadge(
                    ImagePath.verifiedIdentityBadge,
                    "Identity verified",
                  ),
                  _buildVerifiedBadge(
                    ImagePath.verifiedBackgroundBadge,
                    "Background check",
                  ),
                  _buildVerifiedBadge(
                    ImagePath.verifiedCreditBadge,
                    "Credit verified",
                  ),
                ],
              ),
            ],
          ),
        ),
        // 18.verticalSpace,
      ],
    );
  }

  Widget _buildSensitiveDocumentsSection() {
    // (iconPath, label, iconSize)
    final items = [
      (ImagePath.governmentIdIcon, "Government ID", 24.0),
      (ImagePath.creditReportIcon, "Credit report", 24.0),
      (
        ImagePath.incomeVerificationLetterIcon,
        "Income verification letter",
        24.0,
      ),
      (ImagePath.payStubs, "Pay stubs", 24.0),
      (ImagePath.ownershipVehicle, "Ownership of vehicle", 20.0),
      (ImagePath.bankDetailsIcon, "Bank statements", 20.0),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Sensitive documents are protected",
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        24.verticalSpace,
        ...items.map(
          (item) => Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Row(
              children: [
                SvgIcon(
                  assetPath: item.$1,
                  width: item.$3.w,
                  height: item.$3.h,
                ),
                16.horizontalSpace,
                Expanded(
                  child: Text(
                    item.$2,
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                ),
              ],
            ),
          ),
        ),
        12.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Text(
            "These documents are only visible to landlords if they intentionally ask you to share them during an offer.",
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor,
              textHeight: 22 / 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWhyStayInsideSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Why staying inside the app matters",
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        16.verticalSpace,
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(top: 14.h, bottom: 12.h, left: 14.w),
          // padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: AppColors.searchFieldBGColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20.sp,
                color: AppColors.primaryColor,
              ),
              8.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "When you move conversations or transactions outside the app, you lose important protections.",
                      style: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                        textHeight: 22 / 16,
                      ),
                    ),
                    8.verticalSpace,
                    Text(
                      "We can't verify external messages, protect your payments, or help resolve issues if something goes wrong.",
                      style: AppTextStyleSU.regular16(
                        AppColors.subTextColor,
                        textHeight: 22 / 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerifiedBadge(String imagePath, String label) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(1000.r),
          child: Image.asset(
            imagePath,
            width: 56.w,
            height: 56.h,
            fit: BoxFit.cover,
          ),
        ),
        8.verticalSpace,
        Text(
          label,
          style: AppTextStyleSU.regular12(
            AppColors.subTextColor,
            textHeight: 18 / 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
