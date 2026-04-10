import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class FeedbackListPage extends StatelessWidget {
  const FeedbackListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Send feedback"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header Section ---
            Text(
              "We are working on your response",
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryColor,
              ).copyWith(height: 1.2),
            ),
            12.verticalSpace,
            Text(
              "Every answer counts! We appreciate your efforts in answering our survey questions.",
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor2,
              ).copyWith(height: 1.4),
            ),
            40.verticalSpace,

            // --- Survey Items ---

            // 1. Winter Survey (Active/New)
            _buildSurveyItem(
              iconPath: ImagePath.fallSurveyIcon,
              // Snowflake
              title: "Winter Survey (2026)",
              date: "11/01/2026",
              metaText: "4 questions",
              isNew: true,
              showStartButton: true,
            ),
            24.verticalSpace,

            // 2. Fall Survey (Completed)
            _buildSurveyItem(
              iconPath: ImagePath.fallSurveyIcon,
              // Leaf
              title: "Fall Survey (2025)",
              date: "02/11/2025",
              statusText: "5/5 answered",
              statusColor: AppColors.verifyColor,
            ),
            24.verticalSpace,

            // 3. Early Fall Survey (Missed)
            _buildSurveyItem(
              iconPath: ImagePath.fallSurveyIcon,
              // Leaf
              title: "Early Fall Survey (2025)",
              date: "09/09/2025",
              statusText: "0/5 answered",
              statusColor: AppColors.errorColor,
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widget for Survey List Items
  Widget _buildSurveyItem({
    required String iconPath,
    required String title,
    required String date,
    String? metaText, // Used for "4 questions"
    String? statusText, // Used for "5/5 answered"
    Color? statusColor, // Color for statusText
    bool isNew = false,
    bool showStartButton = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start, // Align to top
      children: [
        // 1. Icon Circle
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.selectedBGColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: SvgPicture.asset(
              iconPath,
              color: AppColors.primaryColor,
              height: 24.h,
              width: 24.w,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: 16),

        // 2. Main Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge (Optional)
              if (isNew)
                Container(
                  margin: EdgeInsets.only(bottom: 14.h),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.yellowColor.withValues(alpha: 0.1),
                    border: Border.all(color: AppColors.darkYellowColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "New survey",
                    style: AppTextStyleSU.semiBold12(AppColors.darkYellowColor),
                  ),
                )
              else
                // Add top padding if no badge to align vertically with icon center better
                2.verticalSpace,

              // Title
              Text(
                title,
                style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
              ),
              6.verticalSpace,

              // Subtitle Row (Status + Date)
              RichText(
                text: TextSpan(
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryColor,
                  ), // Default grey
                  children: [
                    // Status part (e.g. "5/5 answered" or "4 questions")
                    TextSpan(
                      text: statusText ?? metaText,
                      style: AppTextStyleSU.regular16(
                        statusColor ?? AppColors.primaryColor,
                        textHeight: 1.4,
                      ),
                    ),
                    // Spacing
                    const TextSpan(text: "    "),
                    // Date part
                    TextSpan(
                      text: date,
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // 3. Action (Start Button or Arrow)
        if (showStartButton)
          Padding(
            padding: EdgeInsets.only(top: 64.h), // Align visual center
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    NavigationService.navigateTo(AppRoutes.userFeedbackPage);
                  },
                  child: Text(
                    "Start",
                    style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 14,

                  color: AppColors.blueSegment,
                ),
              ],
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.only(top: 12.0),
            child: Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ),
      ],
    );
  }
}
