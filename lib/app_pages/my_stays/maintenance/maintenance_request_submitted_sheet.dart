import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MaintenanceRequestSubmittedSheet extends StatelessWidget {
  const MaintenanceRequestSubmittedSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          _buildDragHandle(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                Text(
                  'Request Submitted',
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryText,
                    textHeight: 32 / 24,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Your maintenance request has been successfully submitted and is now awaiting the owner\'s approval before a technician is scheduled.\n\nIf you prefer not to wait, you can choose to schedule a technician immediately at your own expense. In that case, you will be responsible for the service charges.',
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                    textHeight: 20 / 16,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'What would you like to do next?',
                  style: AppTextStyleSU.semiBold16(AppColors.subTextColor),
                ),
              ],
            ),
          ),
          SizedBox(height: 32.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                _buildOutlinedButton(
                  context,
                  label: 'Wait for Owner Approval',
                  borderColor: AppColors.primaryText,
                  textColor: AppColors.primaryText,
                  onPressed: () => Navigator.pop(context),
                ),
                SizedBox(height: 16.h),
                _buildOutlinedButton(
                  context,
                  label: 'Schedule & Pay Now',
                  borderColor: AppColors.blueSegment,
                  textColor: AppColors.blueSegment,
                  onPressed: () {
                    Navigator.of(context).pop(true);
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 42.h),
        ],
      ),
    );
  }
}

Widget _buildDragHandle() {
  return Center(
    child: Container(
      width: 70.w,
      height: 3.h,
      decoration: BoxDecoration(
        color: AppColors.textClayColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
    ),
  );
}

Widget _buildOutlinedButton(
  BuildContext context, {
  required String label,
  required Color borderColor,
  required Color textColor,
  required VoidCallback onPressed,
}) {
  return SizedBox(
    width: double.infinity,
    height: 50.h,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: borderColor, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
      child: Text(label, style: AppTextStyleSU.semiBold18(textColor)),
    ),
  );
}
