import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class ProgressPreviewPage extends StatefulWidget {
  const ProgressPreviewPage({super.key});

  @override
  State<ProgressPreviewPage> createState() => _ProgressPreviewPageState();
}

class _ProgressPreviewPageState extends State<ProgressPreviewPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Progress Preview"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            24.verticalSpace,
            ProgressTile(title: "Property Address", progress: 1, onTap: () {}),
            16.verticalSpace,
            ProgressTile(title: "Property Detail", progress: 1, onTap: () {}),
            16.verticalSpace,
            ProgressTile(title: "Property Features", progress: 1, onTap: () {}),
            16.verticalSpace,
            ProgressTile(title: "Listing Info", progress: 1, onTap: () {}),
            16.verticalSpace,
            ProgressTile(
              title: "Property Photos & Video",
              progress: 1,
              onTap: () {},
            ),
            16.verticalSpace,
            Spacer(),
            16.verticalSpace,
            AppCommonButtonContainer(
              text: "Save",
              onPressed: () {
                context.read<AddPropertyCubit>().progressPreviewSaveClicked();
              },
              borderRadius: BorderRadius.circular(16.r),
            ),
            16.verticalSpace,
            PercentageStepIndicator(
              totalSteps: 6,
              currentStep: 6,
              percentageCompleted: 100,
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class ProgressTile extends StatelessWidget {
  final String title;
  final double progress;
  final VoidCallback? onTap;

  const ProgressTile({
    super.key,
    required this.title,
    required this.progress,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      radius: 24.r,
      child: Container(
        height: 72.h,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.backButtonBorderColor),
          borderRadius: BorderRadius.circular(24.r),
        ),
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                      textHeight: 20 / 16,
                    ),
                  ),
                  LinearProgressIndicator(
                    value: progress,
                    year2023: false,
                    color: AppColors.primaryColor,
                    backgroundColor: AppColors.lightText.withOpacity(0.3),
                  ),
                ],
              ),
            ),
            16.horizontalSpace,
            Container(
              height: 40.h,
              width: 40.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.backButtonBGColor,
                border: Border.all(
                  color: AppColors.backButtonBorderColor,
                  width: 1.5.w,
                ),
              ),
              child: Center(
                child: SvgIcon(assetPath: ImagePath.rightArrow, height: 17.h),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
