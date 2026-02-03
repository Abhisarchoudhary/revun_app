import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';

class CallsTab extends StatelessWidget {
  const CallsTab({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Implement call history with Stream Video
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.phone_outlined, size: 64.sp, color: AppColors.lightText),
          SizedBox(height: 16.h),
          Text(
            'No call history yet',
            style: TextStyle(fontSize: 16.sp, color: AppColors.secondaryText),
          ),
          SizedBox(height: 8.h),
          Text(
            'Your call history will appear here',
            style: TextStyle(fontSize: 14.sp, color: AppColors.lightText),
          ),
        ],
      ),
    );
  }
}
