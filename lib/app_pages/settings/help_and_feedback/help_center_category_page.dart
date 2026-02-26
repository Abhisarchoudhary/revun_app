import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class HelpCenterCategoryPage extends StatelessWidget {
  const HelpCenterCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final String categoryTitle = args['title'] as String? ?? 'Category';
    final List<String> topics =
        (args['topics'] as List<dynamic>? ?? []).cast<String>();

    return Scaffold(
      appBar: CommonAppbar(title: "Help center"),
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
                  const TextSpan(text: 'Help center > '),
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

            // 3. Common Topics Section
            ...topics.map(_buildLinkText).toList(),

            const SizedBox(height: 20),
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
          // Reuse the same navigation mapping as the home page
          switch (text) {
            case 'How do I change my password or email?':
              // NavigationService.navigateTo(AppRoutes.helpCenterChangePasswordPage);
              break;
            case 'How do I verify my identity?':
              // NavigationService.navigateTo(AppRoutes.helpCenterIdentityPage);
              break;
            default:
              NavigationService.navigateTo(AppRoutes.helpCenterDetailPage);
          }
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
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: InkWell(
        onTap: () {},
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
