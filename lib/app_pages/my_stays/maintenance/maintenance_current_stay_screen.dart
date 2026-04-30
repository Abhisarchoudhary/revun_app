import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/my_stays/maintenance/maintenance_issue_details_screen.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MaintenanceCurrentStayScreen extends StatelessWidget {
  const MaintenanceCurrentStayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "Maintenance"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            24.verticalSpace,
            _buildRequestStatsSection(),
            32.verticalSpace,
            _buildEmptyState(context),
            32.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildRequestStatsSection() {
    return Row(
      children: [
        _buildProgressRing(),
        24.horizontalSpace,
        Expanded(child: _buildStatusChips()),
      ],
    );
  }

  Widget _buildProgressRing() {
    return SizedBox(
      width: 160.w,
      height: 160.w,
      child: CustomPaint(
        painter: _CircularProgressPainter(
          value: 0,
          trackColor: AppColors.fieldBorderColor,
          strokeWidth: 10.w,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "0",
                style: AppTextStyleSU.semiBold28(AppColors.primaryText),
              ),
              4.verticalSpace,
              Text(
                "Requests",
                style: AppTextStyleSU.regular18(AppColors.subTextColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChips() {
    return Column(
      children: [
        _statusChip(
          label: "Completed",
          count: 0,
          badgeColor: const Color(0xFF0C3A7B),
        ),
        12.verticalSpace,
        _statusChip(
          label: "Pending",
          count: 0,
          badgeColor: AppColors.activeBorderColor,
        ),
        12.verticalSpace,
        _statusChip(
          label: "Canceled",
          count: 0,
          badgeColor: const Color(0xFFFB2C36),
        ),
      ],
    );
  }

  Widget _statusChip({
    required String label,
    required int count,
    required Color badgeColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF001D3D).withValues(alpha: 0.16),
            blurRadius: 1,
            spreadRadius: 0,
            offset: Offset.zero,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyleSU.regular18(AppColors.subTextColor),
          ),
          Container(
            width: 40.w,
            height: 32.h,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Center(
              child: Text(
                "$count",
                style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          "assets/images/maintenance_empty.png",
          width: 226.w,
          height: 207.h,
          errorBuilder: (context, error, stackTrace) {
            return SizedBox(width: 226.w, height: 207.h);
          },
        ),
        24.verticalSpace,
        Text(
          "No Requests Yet",
          style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
        ),
        8.verticalSpace,
        Text(
          "Maintenance made easy. Track your repairs and service history all in one place.\nStart your first request.",
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
            textHeight: 24 / 16,
          ),
          textAlign: TextAlign.center,
        ),
        24.verticalSpace,
        SizedBox(
          width: double.infinity,
          height: 42.h,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MaintenanceIssueDetailsScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF176FEB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 0,
            ),
            child: Text(
              "Create Request",
              style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
            ),
          ),
        ),
      ],
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double value;
  final Color trackColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.value,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Draw track
    final trackPaint =
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Draw progress
    if (value > 0) {
      final progressPaint =
          Paint()
            ..color = AppColors.primaryColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * value,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
