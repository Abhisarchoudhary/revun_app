import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/pages/property_dashboard/edit_property_details_page.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class PropertyListedDialog extends StatelessWidget {
  const PropertyListedDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        width: 361.w,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              "Congratulations!",
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            24.verticalSpace,
            // Subtitle
            Text(
              "Your property has been listed!",
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
            ),
            24.verticalSpace,
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.asset(
                ImagePath.livingSpaceImage,
                width: 321.w,
                height: 248.h,
                fit: BoxFit.cover,
              ),
            ),
            24.verticalSpace,
            // Body Text
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Next step: Fill your ",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryColor,
                        textHeight: 1.5,
                      ),
                    ),
                    TextSpan(
                      text: "unit details & add photos",
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryColor,
                        textHeight: 1.5,
                      ),
                    ),
                    TextSpan(
                      text:
                          " to attract the right tenants and reduce follow-up questions.",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryColor,
                        textHeight: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,
            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Later button
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 50.h,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Center(
                        child: Text(
                          "Later",
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                10.horizontalSpace,
                // Fill Now! button
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EditPropertyDetailsPage(),
                        ),
                      );
                    },
                    child: Container(
                      height: 50.h,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Center(
                        child: Text(
                          "Fill Now!",
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryColor,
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
    );
  }
}
