import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class OccupantInfoDetailView extends StatelessWidget {
  final String name;
  final String gender;
  final String maritalStatus;
  final String age;
  final String relationship;

  const OccupantInfoDetailView({
    super.key,
    required this.name,
    this.gender = "",
    this.maritalStatus = "",
    this.age = "",
    this.relationship = "",
  });

  @override
  Widget build(BuildContext context) {
    final infoRows = <Map<String, String>>[
      {"label": "Name", "value": name},
      if (gender.isNotEmpty) {"label": "Gender", "value": gender},
      if (maritalStatus.isNotEmpty)
        {"label": "Marital Status", "value": maritalStatus},
      if (age.isNotEmpty) {"label": "Age", "value": age},
      if (relationship.isNotEmpty)
        {"label": "Relationship", "value": relationship},
    ];

    return Scaffold(
      appBar: CommonAppbar(
        title: name,
        actions: [
          GestureDetector(
            onTap: () => _showRemoveDialog(context),
            child: SizedBox(
              height: 40.h,
              width: 40.w,
              child: Center(
                child: SvgPicture.string(
                  '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9 3H15M3 6H21M19 6L18.2987 16.5193C18.1935 18.0975 18.1409 18.8867 17.8 19.485C17.4999 20.0118 17.0472 20.4353 16.5017 20.6997C15.882 21 15.0911 21 13.5093 21H10.4907C8.90891 21 8.11803 21 7.49834 20.6997C6.95276 20.4353 6.50009 20.0118 6.19998 19.485C5.85911 18.8867 5.8065 18.0975 5.70129 16.5193L5 6M10 10.5V15.5M14 10.5V15.5" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  height: 24.h,
                  width: 24.w,
                ),
              ),
            ),
          ),
          16.horizontalSpace,
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            32.verticalSpace,
            Text(
              "Occupants Info",
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Column(
                children: List.generate(infoRows.length, (index) {
                  final row = infoRows[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < infoRows.length - 1 ? 24.h : 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          row["label"]!,
                          style: AppTextStyleSU.regular18(
                            AppColors.subTextColor,
                          ),
                        ),
                        Text(
                          row["value"]!,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRemoveDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Remove Occupant",
      barrierColor: AppColors.primaryColor.withValues(alpha: 0.3),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 355.w,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Remove Occupant",
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ).copyWith(height: 20 / 16),
                        children: [
                          TextSpan(
                            text:
                                "If you continue, this person will be removed from this ",
                          ),
                          TextSpan(
                            text: "Offer to Lease",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ).copyWith(height: 20 / 16),
                          ),
                          TextSpan(text: "."),
                        ],
                      ),
                    ),
                    16.verticalSpace,
                    Text(
                      "The owner will no longer see their name or information on the offer/lease.",
                      style: AppTextStyleSU.regular16(
                        AppColors.subTextColor,
                      ).copyWith(height: 20 / 16),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: SizedBox(
                              height: 50.h,
                              child: Center(
                                child: Text(
                                  "Cancel",
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        15.horizontalSpace,
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            child: SizedBox(
                              height: 50.h,
                              child: Center(
                                child: Text(
                                  "Remove",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.errorTextColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim, _, child) {
        return FadeTransition(opacity: anim, child: child);
      },
    );
  }
}
