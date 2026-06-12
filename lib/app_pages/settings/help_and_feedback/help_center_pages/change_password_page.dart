import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).faqsTitle),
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
                    text: AppLocalizations.of(
                      context,
                    ).helpCenterPasswordBreadcrumbPrefix,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2).copyWith(height: 1.4),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(
                      context,
                    ).helpCenterPasswordBreadcrumbCurrent,
                    style: AppTextStyleSU.regular14(AppColors.blueSegment).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            // --- MAIN TITLE ---
            Text(
              AppLocalizations.of(context).helpCenterPasswordTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,

            // --- INTRO PARAGRAPHS ---
            Text(
              AppLocalizations.of(context).helpCenterPasswordIntro,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).helpCenterPasswordSecurityNote,
              style: AppTextStyleSU.regular16(AppColors.primaryText).copyWith(height: 1.4),
            ),
            const SizedBox(height: 32),

            // --- TO CHANGE PASSWORD SECTION ---
            Text(
              AppLocalizations.of(context).helpCenterToChangePassword,
              style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
            ),
            20.verticalSpace,
            Text(
              AppLocalizations.of(context).helpCenterPasswordStepsIntro,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 1.4),
            ),
            20.verticalSpace,

            // Password Steps List
            _buildNumberedStep(1, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterStepTapProfileIcon,
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterStepSelectSettings,
              ),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterAccount,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).helpCenterPeriod),
            ]),
            _buildNumberedStep(3, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterSelectPassword,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).helpCenterFromTheMenu),
            ]),
            _buildNumberedStep(4, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterTapChangePassword,
              ),
            ]),
            _buildNumberedStep(5, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterCheckEmailInboxFor,
              ),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterVerification,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterCodeEnterInApp,
              ),
            ]),
            _buildNumberedStep(6, [
              TextSpan(text: AppLocalizations.of(context).helpCenterEnterYour),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterNewPassword,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterConfirmItTapSave,
              ),
            ]),
            20.verticalSpace,

            // Change Password Link
            _buildActionLink(
              AppLocalizations.of(context).helpCenterChangePasswordLink,
            ),

            24.verticalSpace,

            // --- TO CHANGE EMAIL SECTION ---
            Text(
              AppLocalizations.of(context).helpCenterToChangeEmail,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            20.verticalSpace,
            Text(
              AppLocalizations.of(context).helpCenterEmailIntro,
              style: AppTextStyleSU.regular16(AppColors.primaryText).copyWith(height: 1.4),
            ),
            20.verticalSpace,

            // Email Steps List
            _buildNumberedStep(1, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterStepTapProfileIcon,
              ),
            ]),
            _buildNumberedStep(2, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterStepSelectSettings,
              ),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterAccount,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).helpCenterPeriod),
            ]),
            _buildNumberedStep(3, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterSelectEmail,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: AppLocalizations.of(context).helpCenterFromTheMenu),
            ]),
            _buildNumberedStep(4, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterTapChangeEmail,
              ),
            ]),
            _buildNumberedStep(5, [
              TextSpan(
                text: AppLocalizations.of(context).helpCenterEnterOtp,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterSentToCurrentEmail,
              ),
            ]),
            _buildNumberedStep(6, [
              TextSpan(text: AppLocalizations.of(context).helpCenterTypeInThe),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterNewEmailAddress,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterYouWishToUse,
              ),
            ]),
            _buildNumberedStep(7, [
              TextSpan(text: AppLocalizations.of(context).helpCenterEnterThe),
              TextSpan(
                text: AppLocalizations.of(context).helpCenterSecondOtp,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: AppLocalizations.of(
                  context,
                ).helpCenterSentToNewEmailConfirm,
              ),
            ]),
            const SizedBox(height: 16),

            // Change Email Link
            _buildActionLink(
              AppLocalizations.of(context).helpCenterChangeEmailLink,
            ),

            const SizedBox(height: 32),

            // --- RELATED TOPICS ---
            Text(
              AppLocalizations.of(context).helpCenterRelatedTopics,
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            20.verticalSpace,
            _buildRelatedLink(
              AppLocalizations.of(context).helpCenterRelatedDisplayName,
            ),
            20.verticalSpace,
            _buildRelatedLink(
              AppLocalizations.of(context).helpCenterRelatedPhoneNumber,
            ),
            20.verticalSpace,
            _buildRelatedLink(
              AppLocalizations.of(context).helpCenterRelatedStrongPassword,
            ),

            40.verticalSpace,

            // --- FOOTER SUPPORT SECTION ---
            Text(
              AppLocalizations.of(context).helpCenterWriteToUs,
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
              AppLocalizations.of(context).helpCenterCouldNotFindAnswer,
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
            ),
            16.verticalSpace,

            // Raise a ticket Button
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
                  AppLocalizations.of(context).helpCenterRaiseATicket,
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryColor,
                  ).copyWith(fontSize: 16), // Bold Navy text
                ),
              ),
            ),

            30.verticalSpace,
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  // Helper for Numbered List Items
  Widget _buildNumberedStep(int number, List<InlineSpan> spans) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 4.0,
      ), // Tight spacing between list items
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

  // Helper to create the grey highlighted words inline
  InlineSpan _highlightedText(String text) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          text,
          style: AppTextStyleSU.regular14(
            AppColors.primaryColor,
          ).copyWith(fontSize: 14),
        ),
      ),
    );
  }

  // Helper for External Links (Text + Icon)
  Widget _buildActionLink(String text) {
    return GestureDetector(
      onTap: () {},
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

  // Helper for Related Topic Links
  Widget _buildRelatedLink(String text) {
    return GestureDetector(
      onTap: () {},
      child: Text(text, style: AppTextStyleSU.regular16(AppColors.blueSegment)),
    );
  }
}
