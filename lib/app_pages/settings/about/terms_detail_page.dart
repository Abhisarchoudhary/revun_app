import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Terms of use"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),
            // --- Large Header ---
            Text(
              "Terms of use",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            24.verticalSpace,

            // --- Table of Contents ---
            _buildTocItem("1. The Agreement"),
            _buildTocItem("2. How HomeSwipe Works"),
            _buildTocItem("3. Your account"),
            _buildTocItem("4. Payments & The \"No Surprises\" Rule"),
            _buildTocItem("5. Our Community Rules (User Conduct)"),
            _buildTocItem("6. What We Aren’t Responsible For"),

            24.verticalSpace,

            // --- 1. The Agreement ---
            _buildSectionTitle("1. The Agreement"),
            20.verticalSpace,
            Text(
              "By using HomeSwipe, you’re joining the Royal York community. If you don’t agree to these rules, please don’t use the app.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            24.verticalSpace,

            // --- 2. How HomeSwipe Works ---
            _buildSectionTitle("2. How HomeSwipe Works"),
            20.verticalSpace,
            Text(
              "We provide the technology to help Tenants, Owners, and Agents connect.:",
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            8.verticalSpace,
            _buildBoldBulletPoint(
              "Important",
              "While we facilitate the paperwork, the Lease is a legal contract between the Owner and Tenant. HomeSwipe is the platform, not the landlord (unless we are the property manager of record).",
            ),
            20.verticalSpace,

            // --- 3. Your account ---
            _buildSectionTitle("3. Your account"),
            20.verticalSpace,
            _buildBoldBulletPoint("Be Honest", "Use your real name and info."),
            _buildBoldBulletPoint(
              "Be Secure",
              "Don’t share your password. You are responsible for what happens on your account.",
            ),
            _buildBoldBulletPoint(
              "Verification",
              "We may pause your account if we can’t verify your ID. Safety first.",
            ),
            20.verticalSpace,

            // --- 4. Payments & The "No Surprises" Rule ---
            _buildSectionTitle("4. Payments & The \"No Surprises\" Rule"),
            20.verticalSpace,
            _buildBoldBulletPoint(
              "Tools",
              "We use Stripe and Plaid. By linking your bank, you’re giving us the \"thumbs up\" to move money for rent or repairs.",
            ),
            _buildBoldBulletPoint(
              "Fees",
              "Any fees will be shown clearly before you hit \"Pay.\"",
            ),
            _buildBoldBulletPoint(
              "Failed Payments",
              "If a payment bounces (NSF), you'll be responsible for the bank fee and a small administrative fee.",
            ),
            20.verticalSpace,

            // --- 5. Our Community Rules (User Conduct) ---
            _buildSectionTitle("5. Our Community Rules (User Conduct)"),
            20.verticalSpace,
            Text(
              "To keep HomeSwipe a professional space, you agree not to:",
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            20.verticalSpace,
            // These bullets in the image do not have bold headers, they are plain text bullets.
            _buildStandardBulletPoint(
              "Discriminate against anyone based on race, religion, or family status.",
            ),
            _buildStandardBulletPoint(
              "Use the \"Whisper\" or Chat features to harass or threaten.",
            ),
            _buildStandardBulletPoint(
              "Upload fake property videos or misleading listing data.",
            ),
            _buildStandardBulletPoint(
              "Try to \"go around\" the app to avoid management fees.",
            ),
            20.verticalSpace,

            // --- 6. What We Aren’t Responsible For ---
            _buildSectionTitle("6. What We Aren’t Responsible For"),
            20.verticalSpace,
            Text(
              "Technology isn't perfect. We aren't liable for:",
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            20.verticalSpace,
            _buildStandardBulletPoint(
              "Disputes between a landlord and tenant (those go to the LTB).",
            ),
            _buildStandardBulletPoint(
              "Minor app glitches or temporary maintenance downtime.",
            ),
            _buildStandardBulletPoint(
              "The quality of work done by an independent plumber (though we do our best to screen them!).",
            ),

            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildTocItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp),
      child: Text(
        text,
        style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(text, style: AppTextStyleSU.semiBold18(AppColors.primaryColor));
  }

  // Used for bullets that start with Bold text (e.g., "Important: ...")
  Widget _buildBoldBulletPoint(String boldText, String normalText) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6.0, right: 10.0),
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ).copyWith(height: 1.4),
                children: [
                  TextSpan(
                    text: "$boldText: ",
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryColor,
                    ).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: normalText,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                    ).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Used for bullets that are just plain text sentences
  Widget _buildStandardBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 10.sp, right: 10.sp),
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
