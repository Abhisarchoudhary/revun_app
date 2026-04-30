import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

import 'maintenance_upload_photos_screen.dart';

class MaintenanceIssueDetailsScreen extends StatefulWidget {
  const MaintenanceIssueDetailsScreen({super.key});

  @override
  State<MaintenanceIssueDetailsScreen> createState() =>
      _MaintenanceIssueDetailsScreenState();
}

class _MaintenanceIssueDetailsScreenState
    extends State<MaintenanceIssueDetailsScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final ValueNotifier<int> _charCount = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(() {
      _charCount.value = _descriptionController.text.length;
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _charCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "New Request"),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 42.h),
        child: ValueListenableBuilder<int>(
          valueListenable: _charCount,
          builder: (context, count, _) {
            return AppCommonButton(
              text: "Next",
              isDisabled: count == 0,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MaintenanceUploadPhotosScreen(
                      description: _descriptionController.text,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            _buildTitle(),
            24.verticalSpace,
            _buildHeroImage(),
            24.verticalSpace,
            _buildDescriptionSection(),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        text: "Issue ",
        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
        children: [
          TextSpan(
            text: "Details",
            style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Image.asset(
        ImagePath.insuranceImage,
        height: 200.h,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return SizedBox(height: 200.h, width: double.infinity);
        },
      ),
    );
  }

  Widget _buildDescriptionSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF001D3D).withValues(alpha: 0.08),
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Description",
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
          12.verticalSpace,
          Text(
            "Please submit one issue per request so we can send the right technician.",
            style: AppTextStyleSU.semiBold16(
              const Color(0xFF6E7787),
              textHeight: 22 / 16,
            ),
          ),
          16.verticalSpace,
          Text(
            "Describe what's going on. We'll take care of the rest.",
            style: AppTextStyleSU.regular14(const Color(0xFF6E7787)),
          ),
          4.verticalSpace,
          TextField(
            controller: _descriptionController,
            maxLines: 5,
            maxLength: 500,
            buildCounter:
                (context, {required currentLength, required isFocused, maxLength}) =>
                    const SizedBox.shrink(),
            decoration: InputDecoration(
              hintText:
                  " \u2022 Heat or AC not working\n \u2022 Electrical or appliance issue\n \u2022 Repair, damage, or cleaning needed",
              hintStyle: AppTextStyleSU.regular16(const Color(0xFF9AA2B0)),
              contentPadding: EdgeInsets.all(16.w),
              constraints: BoxConstraints(minHeight: 120.h),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: AppColors.fieldBorderColor,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: AppColors.blueSegment,
                  width: 1.5,
                ),
              ),
            ),
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          ),
          4.verticalSpace,
          ValueListenableBuilder<int>(
            valueListenable: _charCount,
            builder: (context, count, _) {
              return Text(
                "$count/500 characters",
                style: AppTextStyleSU.regular14(const Color(0xFF6E7787)),
              );
            },
          ),
        ],
      ),
    );
  }
}
