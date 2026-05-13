import 'package:flutter/material.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/help_center_pages/list_property_revun_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class ListPropertyHomeSwipePage extends StatelessWidget {
  const ListPropertyHomeSwipePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'FAQs'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(
              "Help center > Property Management > ",
              "How do I list a new property on HomeSwipe?",
            ),
            const SizedBox(height: 20),
            Text(
              "How do I list a new property on HomeSwipe?",
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor).copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),
            Text(
              "Steps",
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            _buildNumberedStep(1, const [
              TextSpan(text: "Tap the "),
              TextSpan(
                text: "Profile",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " icon in the bottom navigation bar."),
            ]),
            _buildNumberedStep(2, const [
              TextSpan(text: "Tap on "),
              TextSpan(
                text: "List a property",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: "."),
            ]),
            _buildNumberedStep(3, const [
              TextSpan(
                  text:
                      "Follow easy steps: Select type of property, add location, add basic information of your property, and select a listing option."),
            ]),
            _buildNumberedStep(4, const [
              TextSpan(text: "Tap "),
              TextSpan(
                text: "Save",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: " to save your property."),
            ]),
            const SizedBox(height: 20),
            Text(
              "It generally takes around 5 days to verify the property and onboard.",
              style: AppTextStyleSU.regular16(AppColors.primaryText)
                  .copyWith(height: 1.4),
            ),
            const SizedBox(height: 24),
            _buildActionLink("Go to My profile"),
            const SizedBox(height: 40),
            Text(
              "Related topics",
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildRelatedLink(context, "How do I list a new property on Revun?"),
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

  Widget _buildNumberedStep(int number, List<InlineSpan> spans) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$number. ",
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: spans,
                style: AppTextStyleSU.regular16(AppColors.primaryText)
                    .copyWith(height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionLink(String text) {
    return GestureDetector(
      onTap: () {},
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: AppTextStyleSU.regular16(AppColors.blueSegment)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.open_in_new, size: 18, color: AppColors.blueSegment),
        ],
      ),
    );
  }

  Widget _buildRelatedLink(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ListPropertyRevunPage(),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Text(
          text,
          style: AppTextStyleSU.regular16(AppColors.blueSegment)
              .copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildFooterSupport(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Did not find your answer? Write to us",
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
          "Could not find your answer?",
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
              "Raise a ticket",
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor)
                  .copyWith(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
