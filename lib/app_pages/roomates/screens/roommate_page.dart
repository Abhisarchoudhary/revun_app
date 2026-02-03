import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:rypm_app/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_dashboard_page.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'roommate_profile_page.dart';

class FindARoomate extends StatelessWidget {
  const FindARoomate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Find a roommate"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Text(
              "Find your perfect roommate",
              style: AppTextStyleSU.semiBold24(AppColors.primaryText),
            ),
            24.verticalSpace,
            Text(
              "Answer a few quick questions so we can match you with the best roommates.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
                textHeight: 20 / 16,
              ),
            ),
            50.verticalSpace,
            // Center(child: OverlappingProfileImages()),
            Image.asset(
              ImagePath.roommate,
              height: 242.h,
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
            // SvgIcon(height: 400.h, width: 400.w, assetPath: ImagePath.roommate),
            50.verticalSpace,
            Row(
              children: [
                SvgIcon(assetPath: ImagePath.findAroomate),
                8.horizontalSpace,
                Text(
                  "Match with tenants who share your lifestyle",
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
            16.verticalSpace,
            Row(
              children: [
                SvgIcon(assetPath: ImagePath.message),
                8.horizontalSpace,
                Text(
                  "Send & receive roommate invites",
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
            16.verticalSpace,
            Row(
              children: [
                SvgIcon(assetPath: ImagePath.bookmark),
                8.horizontalSpace,
                Text(
                  "Save potential matches",
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),

            110.verticalSpace,
            AppCommonButton(
              width: double.infinity,
              height: 50.h,
              text: "Get started",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => BlocProvider(
                          create: (context) => RoommateProfileCubit(),
                          child: const RoommateProfilePage(),
                        ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
