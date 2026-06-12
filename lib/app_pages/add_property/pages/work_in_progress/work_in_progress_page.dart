import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// A placeholder page for features that are still under development.
/// Use this page to redirect users when a flow is not yet implemented.
class WorkInProgressPage extends StatelessWidget {
  final String title;
  final String? subtitle;

  const WorkInProgressPage({
    super.key,
    this.title = 'Work in Progress',
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: title,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Construction Icon
              Icon(
                Icons.construction_rounded,
                size: 80.r,
                color: AppColors.primaryColor.withValues(alpha: 0.6),
              ),
              32.verticalSpace,
              // Title
              Text(
                AppLocalizations.of(context).workInProgressComingSoon,
                style: AppTextStyleSU.semiBold24(
                  AppColors.primaryColor,
                  textHeight: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              16.verticalSpace,
              // Description
              Text(
                subtitle ??
                    AppLocalizations.of(context).workInProgressDescription,
                style: AppTextStyleSU.regular16(
                  const Color(0xFF6A7282),
                  textHeight: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              48.verticalSpace,
              // Back Button
              SizedBox(
                width: double.infinity,
                child: AppCommonButtonContainer(
                  text: AppLocalizations.of(context).workInProgressGoBack,
                  height: 50.h,
                  onPressed: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(16.r),
                  borderColor: Colors.transparent,
                  backgroundColor: AppColors.primaryColor,
                  textColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
