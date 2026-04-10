import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/safety/widgets/safety_confirmation_sheet.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class ReportSafetyIssueView extends StatelessWidget {
  const ReportSafetyIssueView({super.key});

  static const List<String> _reportItems = [
    "Report a serious incident during meet",
    "I felt unsafe during meet",
    "Behaved inappropriately",
    "Threatening, violent, or Suicidal",
    "I was discriminated against",
    "There was unauthorized entry",
    "I was injured or involved in an accident",
    "The property location didn't match",
    "Representative was different",
    "Safety Incident Reporting Line",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            height: 40.h,
            width: 40.w,
            decoration: BoxDecoration(
              color: AppColors.dividerColor,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.fieldBorderColor, width: 1),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Report",
          style: AppTextStyleSU.bold18(AppColors.primaryText),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Report safety ",
                    style: AppTextStyleSU.bold24(AppColors.primaryText),
                  ),
                  TextSpan(
                    text: "issue",
                    style: AppTextStyleSU.bold24(AppColors.errorTextColor),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              "Your safety is our priority.\nDon't hesitate to act if something feels wrong.",
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
                textHeight: 1.5,
              ),
            ),
            SizedBox(height: 16.h),
            Divider(height: 2.h, color: AppColors.fieldBorderColor),
            SizedBox(height: 8.h),
            ..._reportItems.map((item) => _buildReportItem(context, item)),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildReportItem(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        SafetyConfirmationSheet.showSafetyConfirmationSheet(context);
      },
      child: Container(
        height: 40.h,
        color: Colors.transparent,
        child: Row(
          children: [
            Icon(Icons.chevron_right, size: 24, color: AppColors.subTextColor),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                text,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
