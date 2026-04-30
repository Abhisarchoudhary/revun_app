import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

import 'maintenance_request_submitted_sheet.dart';

class MaintenanceRequestDetailScreen extends StatefulWidget {
  final String description;
  final List<File> images;

  const MaintenanceRequestDetailScreen({
    super.key,
    required this.description,
    required this.images,
  });

  @override
  State<MaintenanceRequestDetailScreen> createState() =>
      _MaintenanceRequestDetailScreenState();
}

class _MaintenanceRequestDetailScreenState
    extends State<MaintenanceRequestDetailScreen> {
  final ValueNotifier<bool> _isReportedIssueExpanded =
      ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showSubmittedSheet();
    });
  }

  @override
  void dispose() {
    _isReportedIssueExpanded.dispose();
    super.dispose();
  }

  void _showSubmittedSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const MaintenanceRequestSubmittedSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'Request Details'),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 24.h),
            _buildStatusStepper(),
            SizedBox(height: 24.h),
            _buildStatusBanner(),
            SizedBox(height: 24.h),
            _buildCategoryAndPriority(),
            SizedBox(height: 16.h),
            Divider(height: 1, color: AppColors.fieldBorderColor),
            SizedBox(height: 16.h),
            _buildScopeOfWork(),
            SizedBox(height: 24.h),
            _buildReportedIssueCard(),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Status Stepper
  // ---------------------------------------------------------------------------

  Widget _buildStatusStepper() {
    final steps = <_StepData>[
      _StepData(
        icon: Icons.description_outlined,
        label: 'Submitted',
        isActive: true,
      ),
      _StepData(
        icon: Icons.thumb_up_outlined,
        label: 'Authorized',
        isActive: false,
      ),
      _StepData(
        icon: Icons.build_outlined,
        label: 'In Progress',
        isActive: false,
      ),
      _StepData(
        icon: Icons.check_circle_outline,
        label: 'Completed',
        isActive: false,
      ),
    ];

    return Row(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          return Expanded(
            child: Container(
              height: 4.h,
              color: const Color(0xFFF6F7F8),
            ),
          );
        }
        final step = steps[index ~/ 2];
        return _buildStepItem(step);
      }),
    );
  }

  Widget _buildStepItem(_StepData step) {
    final Color bgColor =
        step.isActive ? AppColors.blueSegment : const Color(0xFFF6F7F8);
    final Color iconColor =
        step.isActive ? AppColors.textWhiteColor : AppColors.activeBorderColor;
    final Color labelColor =
        step.isActive ? AppColors.blueSegment : AppColors.activeBorderColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(step.icon, color: iconColor, size: 20.w),
        ),
        SizedBox(height: 4.h),
        Text(
          step.label,
          style: AppTextStyleSU.regular12(labelColor),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Status Banner
  // ---------------------------------------------------------------------------

  Widget _buildStatusBanner() {
    return Row(
      children: [
        Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: const Color(0xFFE7B506).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.access_time,
            color: const Color(0xFFE7B506),
            size: 24.w,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            'Submitted \u2013 Awaiting Approval',
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Category + Priority
  // ---------------------------------------------------------------------------

  Widget _buildCategoryAndPriority() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Plumbing',
          style: AppTextStyleSU.semiBold20(const Color(0xFF727B8C)),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.errorColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(100.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.errorColor,
                size: 16.w,
              ),
              SizedBox(width: 4.w),
              Text(
                'High Priority',
                style: AppTextStyleSU.semiBold14(AppColors.errorColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Scope of Work
  // ---------------------------------------------------------------------------

  Widget _buildScopeOfWork() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Scope of Work',
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        SizedBox(height: 12.h),
        Text(
          'Description',
          style: AppTextStyleSU.regular18(AppColors.primaryText),
        ),
        SizedBox(height: 8.h),
        Text(
          widget.description,
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
            textHeight: 20 / 16,
          ),
        ),
        SizedBox(height: 16.h),
        _buildInfoCards(),
        SizedBox(height: 12.h),
        _buildInfoNote(),
      ],
    );
  }

  Widget _buildInfoCards() {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            icon: Icons.access_time,
            label: 'Estimated time',
            value: '1.5 - 2',
            unit: 'hours',
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildInfoCard(
            icon: Icons.attach_money,
            label: 'Cost',
            value: '\$150.00',
            unit: '+ HST',
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.fieldBorderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.activeBorderColor, size: 20.w),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                ),
                SizedBox(height: 4.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        style:
                            AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      unit,
                      style: AppTextStyleSU.regular14(
                        const Color(0xFF727B8C),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoNote() {
    return Row(
      children: [
        Icon(
          Icons.info_outline,
          color: AppColors.subTextColor,
          size: 16.w,
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            'Price based on similar jobs in your area',
            style: AppTextStyleSU.regular14(AppColors.subTextColor),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Reported Issue Card (collapsible)
  // ---------------------------------------------------------------------------

  Widget _buildReportedIssueCard() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isReportedIssueExpanded,
      builder: (context, isExpanded, _) {
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: AppColors.fieldBorderColor,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  _isReportedIssueExpanded.value = !isExpanded;
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Reported Issue',
                      style:
                          AppTextStyleSU.semiBold20(AppColors.primaryText),
                    ),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.primaryText,
                      size: 24.w,
                    ),
                  ],
                ),
              ),
              if (isExpanded) ...[
                SizedBox(height: 16.h),
                _buildRequesterInfo(),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequesterInfo() {
    return Row(
      children: [
        CircleAvatar(
          radius: 32.w,
          backgroundColor: AppColors.backButtonBGColor,
          child: Icon(
            Icons.person,
            color: AppColors.activeBorderColor,
            size: 32.w,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'John D',
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              SizedBox(height: 2.h),
              Text(
                'Tenant',
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Created',
              style: AppTextStyleSU.regular14(AppColors.subTextColor),
            ),
            SizedBox(height: 2.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.access_time,
                  color: AppColors.subTextColor,
                  size: 14.w,
                ),
                SizedBox(width: 4.w),
                Text(
                  '1 hr. ago',
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step data model
// ---------------------------------------------------------------------------

class _StepData {
  final IconData icon;
  final String label;
  final bool isActive;

  const _StepData({
    required this.icon,
    required this.label,
    required this.isActive,
  });
}
