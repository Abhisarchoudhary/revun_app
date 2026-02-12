import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "About"),
      body: Column(
        children: [
          40.verticalSpace,

          // --- LOGO SECTION ---
          // Using a Container/Icon placeholder for the RYPM Lion logo.
          // Replace `Icon` with `Image.asset('assets/rypm_logo.png')` in your real project.
          SvgPicture.asset(
            ImagePath.logoIcon,
            width: 100.sp,
            height: 100.sp,
            // colorFilter: ColorFilter.mode(Color(0xFF0A2342), BlendMode.srcIn),
          ),

          const SizedBox(height: 20),

          // --- APP NAME ---
          Text(
            "RYPM",
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
          ),

          const SizedBox(height: 12),

          // --- VERSION INFO BLOCK ---
          Column(
            children: [
              Text(
                "Version: 1.1.0",
                style: AppTextStyleSU.regular18(AppColors.subTextColor2),
              ),
              20.verticalSpace,
              Text(
                "Royal York Property Management Corporation",
                style: AppTextStyleSU.regular14(AppColors.subTextColor2),
              ),
              8.verticalSpace,
              Text(
                "Copyright © 2025",
                style: AppTextStyleSU.regular14(AppColors.subTextColor2),
              ),
            ],
          ),

          40.verticalSpace, // Spacing before list items
          // --- NAVIGATION ITEMS ---
          _buildListItem(
            title: "Privacy & cookies",
            onTap: () {
              NavigationService.navigateTo(AppRoutes.privacyDetailPage);
              // Navigate to Privacy Policy
            },
          ),

          _buildListItem(
            title: "Terms of use",
            onTap: () {
              NavigationService.navigateTo(AppRoutes.termsDetailPage);
              // Navigate to Terms of Use
            },
          ),
        ],
      ),
    );
  }

  // Helper Widget for List Items (Text + Arrow)
  Widget _buildListItem({required String title, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTextStyleSU.regular18(AppColors.primaryColor),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color:
                  AppColors.primaryColor, // Arrow color matches text in image
            ),
          ],
        ),
      ),
    );
  }
}
