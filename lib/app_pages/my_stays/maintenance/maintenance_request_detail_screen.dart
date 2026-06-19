import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/maintenance_service.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_payment_screen.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_schedule_success_sheet.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_start_date_screen.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import 'maintenance_request_submitted_sheet.dart';

class MaintenanceRequestDetailScreen extends StatefulWidget {
  final String description;
  final List<File> images;
  final String? maintenanceRequestId;
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final String? buildingId;

  const MaintenanceRequestDetailScreen({
    super.key,
    required this.description,
    required this.images,
    this.maintenanceRequestId,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.buildingId,
  });

  @override
  State<MaintenanceRequestDetailScreen> createState() =>
      _MaintenanceRequestDetailScreenState();
}

class _MaintenanceRequestDetailScreenState
    extends State<MaintenanceRequestDetailScreen> {
  final ValueNotifier<bool> _isReportedIssueExpanded = ValueNotifier<bool>(
    true,
  );
  final ValueNotifier<bool> _isAnalyzing = ValueNotifier<bool>(true);

  // AI analysis results (populated by POST /maintenance/request/:id/analyze).
  String? _serviceCategory;
  String? _priority;
  String? _scopeOfWork;
  num? _estimatedCost;

  @override
  void initState() {
    super.initState();
    _runAnalysis();
  }

  /// Calls the AI analysis endpoint, stores the results, then surfaces the
  /// "request submitted" sheet. Falls back to the static layout if the request
  /// has no id yet (e.g. the create call earlier returned without one).
  Future<void> _runAnalysis() async {
    if (widget.maintenanceRequestId != null) {
      try {
        final response = await MaintenanceService.analyzeRequest(
          widget.maintenanceRequestId!,
        );
        final data = response?['data'];
        if (data is Map<String, dynamic>) {
          _serviceCategory = data['service_category']?.toString();
          _priority = data['priority']?.toString();
          _scopeOfWork = data['scope_of_work']?.toString();
          final cost = data['estimated_cost'];
          if (cost is num) {
            _estimatedCost = cost;
          } else if (cost != null) {
            _estimatedCost = num.tryParse(cost.toString());
          }
        }
      } catch (_) {
        // Keep the fallback static layout on failure.
      }
    } else {
      // No id to analyze — give the analyzing state a brief beat for UX parity.
      await Future.delayed(const Duration(seconds: 1));
    }

    if (!mounted) return;
    _isAnalyzing.value = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showSubmittedSheet();
    });
  }

  @override
  void dispose() {
    _isReportedIssueExpanded.dispose();
    _isAnalyzing.dispose();
    super.dispose();
  }

  void _showSubmittedSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const MaintenanceRequestSubmittedSheet(),
    );
    _onSchedule(context);
  }

  void _onSchedule(BuildContext context) async {
    context.read<EventSchedulingCubit>().initializeMaintenanceFlow();
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MaintenanceStartDateScreen(
          maintenanceRequestId: widget.maintenanceRequestId,
          tenantId: widget.tenantId,
          propertyId: widget.propertyId,
          ownerId: widget.ownerId,
          buildingId: widget.buildingId,
        ),
      ),
    );
    if (result == true && context.mounted) {
      final response = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => MaintenancePaymentScreen(
            maintenanceRequestId: widget.maintenanceRequestId,
            serviceAmount: _estimatedCost ?? 150,
            tenantId: widget.tenantId,
            propertyId: widget.propertyId,
            ownerId: widget.ownerId,
            buildingId: widget.buildingId,
          ),
        ),
      );
      if (context.mounted) {
        _makeEventAndShowDialog(context, response ?? false);
      }
    } else {
      if (context.mounted) _makeEventAndShowDialog(context, true);
    }
  }

  void _makeEventAndShowDialog(BuildContext context, bool show) async {
    if (show == false) return;
    final taskId = await context.read<EventSchedulingCubit>().createEvent();
    if (taskId == null || !context.mounted) return;
    await showMaintenanceScheduleSuccessSheet(context, taskId: taskId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).maintenanceRequestDetailTitle,
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: _isAnalyzing,
        builder: (context, analyzing, _) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 12.h),
                _buildStatusStepper(context),
                SizedBox(height: 32.h),
                if (analyzing) ...[
                  _buildAnalyzingCard(context),
                  SizedBox(height: 32.h),
                  _buildAnalyzingReportedIssueCard(context),
                ] else ...[
                  _buildStatusBanner(context),
                  SizedBox(height: 24.h),
                  _buildCategoryAndPriority(context),
                  SizedBox(height: 16.h),
                  Divider(height: 1, color: AppColors.fieldBorderColor),
                  SizedBox(height: 16.h),
                  _buildScopeOfWork(context),
                  SizedBox(height: 24.h),
                  _buildReportedIssueCard(),
                ],
                SizedBox(height: 32.h),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Analyzing State
  // ---------------------------------------------------------------------------

  Widget _buildAnalyzingCard(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 300.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF0F4FF),
            Color(0xFFFFF8E1),
            Color(0xFFE8F5E9),
            Color(0xFFFCE4EC),
          ],
        ),
      ),
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    width: 2,
                    color: const Color(0xFFFFFFFF).withValues(alpha: 0.4),
                  ),
                ),
                child: SvgPicture.string(
                  '''<svg width="36" height="36" viewBox="0 0 36 36" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="36" height="36" rx="18" fill="#EBF1FF" fill-opacity="0.2"/>
<path d="M17.1078 8.65342C17.3836 7.7822 18.6164 7.78219 18.8922 8.65341L20.6315 14.1489C20.8154 14.7297 21.2703 15.1846 21.8511 15.3685L27.3466 17.1078C28.2178 17.3836 28.2178 18.6164 27.3466 18.8922L21.8511 20.6315C21.2703 20.8154 20.8154 21.2703 20.6315 21.8511L18.8922 27.3466C18.6164 28.2178 17.3836 28.2178 17.1078 27.3466L15.3685 21.8511C15.1846 21.2703 14.7297 20.8154 14.1489 20.6315L8.65342 18.8922C7.7822 18.6164 7.78219 17.3836 8.65341 17.1078L14.1489 15.3685C14.7297 15.1846 15.1846 14.7297 15.3685 14.1489L17.1078 8.65342Z" fill="#001D3D"/>
<circle cx="26" cy="26" r="2" fill="#001D3D"/>
</svg>
''',
                ),
              ),
              8.horizontalSpace,
              Text(
                AppLocalizations.of(context).maintenanceRequestAnalyzing,
                style: AppTextStyleSU.regular24(AppColors.primaryColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzingReportedIssueCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).maintenanceRequestReportedIssue,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              Icon(
                Icons.keyboard_arrow_up,
                color: AppColors.primaryText,
                size: 24.w,
              ),
            ],
          ),
          16.verticalSpace,
          // Photo grid
          if (widget.images.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: SizedBox(
                      height: 140.h,
                      child: Image.file(widget.images.first, fit: BoxFit.cover),
                    ),
                  ),
                ),
                4.horizontalSpace,
                if (widget.images.length > 1)
                  SizedBox(
                    width: 80.w,
                    height: 140.h,
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4.r),
                            child: SizedBox(
                              width: 80.w,
                              child: Image.file(
                                widget.images.length > 1
                                    ? widget.images[1]
                                    : widget.images.first,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        if (widget.images.length > 2) ...[
                          4.verticalSpace,
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4.r),
                            child: Stack(
                              children: [
                                SizedBox(
                                  height: 54.h,
                                  width: 80.w,
                                  child: Image.file(
                                    widget.images[2],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                if (widget.images.length > 3)
                                  Container(
                                    height: 54.h,
                                    width: 80.w,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryText.withValues(
                                        alpha: 0.3,
                                      ),
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      "+${widget.images.length - 3}",
                                      style: AppTextStyleSU.regular18(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
            24.verticalSpace,
          ],
          // Address + Location button
          Row(
            children: [
              Expanded(
                child: Text(
                  "704-90 King St E,\nKitchener, ON N2H 2V5, Canada",
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 22 / 16,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 8),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100.r),
                  border: Border.all(color: AppColors.primaryText),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16.w,
                      color: AppColors.primaryText,
                    ),
                    4.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).maintenanceRequestLocation,
                      style: AppTextStyleSU.regular14(AppColors.primaryText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          24.verticalSpace,
          // Description
          Text(
            widget.description,
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor,
              textHeight: 20 / 16,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          8.verticalSpace,
          Center(
            child: Text(
              AppLocalizations.of(context).maintenanceRequestReadMore,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ),
          16.verticalSpace,
          // Requested by header
          Text(
            AppLocalizations.of(context).maintenanceRequestRequestedBy,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
          16.verticalSpace,
          _buildRequesterInfo(context),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Status Stepper
  // ---------------------------------------------------------------------------

  Widget _buildStatusStepper(BuildContext context) {
    final steps = <_StepData>[
      _StepData(
        icon:
            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.0003 18.3327C14.6027 18.3327 18.3337 14.6017 18.3337 9.99935C18.3337 5.39698 14.6027 1.66602 10.0003 1.66602C5.39795 1.66602 1.66699 5.39698 1.66699 9.99935C1.66699 14.6017 5.39795 18.3327 10.0003 18.3327Z" stroke="white" stroke-width="1.33333" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10 6.66699V10.0003" stroke="white" stroke-width="1.33333" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10 13.333H10.0083" stroke="white" stroke-width="1.33333" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
        label: AppLocalizations.of(context).maintenanceRequestStepSubmitted,
        isActive: true,
      ),
      _StepData(
        icon:
            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1.6665 10.4167C1.6665 9.97464 1.8421 9.55071 2.15466 9.23815C2.46722 8.92559 2.89114 8.75 3.33317 8.75C3.99621 8.75 4.6321 9.01339 5.10094 9.48223C5.56978 9.95107 5.83317 10.587 5.83317 11.25V14.5833C5.83317 15.2464 5.56978 15.8823 5.10094 16.3511C4.6321 16.8199 3.99621 17.0833 3.33317 17.0833C2.89114 17.0833 2.46722 16.9077 2.15466 16.5952C1.8421 16.2826 1.6665 15.8587 1.6665 15.4167V10.4167ZM12.899 6.505L12.6765 7.22166C12.4948 7.80916 12.404 8.1025 12.474 8.335C12.5329 8.52364 12.657 8.6852 12.824 8.79083C13.0332 8.9225 13.349 8.9225 13.9823 8.9225H14.319C16.4607 8.9225 17.5315 8.9225 18.0373 9.55583C18.0951 9.62861 18.1465 9.70555 18.1915 9.78666C18.5807 10.4933 18.1382 11.4458 17.2532 13.3508C16.4415 15.0992 16.0348 15.9733 15.2815 16.4875C15.2082 16.5375 15.1332 16.5847 15.0565 16.6292C14.2632 17.0833 13.2798 17.0833 11.3132 17.0833H10.8873C8.504 17.0833 7.31317 17.0833 6.57317 16.3667C5.83317 15.6492 5.83317 14.495 5.83317 12.1867V11.375C5.83317 10.1625 5.83317 9.55583 6.04817 9C6.264 8.445 6.67567 7.98916 7.50067 7.07583L10.9098 3.30083C10.9957 3.20583 11.0382 3.15916 11.0765 3.12583C11.247 2.97888 11.4682 2.90453 11.6928 2.9187C11.9174 2.93288 12.1275 3.03445 12.2782 3.20166C12.3115 3.23916 12.3473 3.29166 12.4198 3.39666C12.5323 3.56 12.5882 3.64166 12.6373 3.72333C13.0773 4.44916 13.2098 5.31166 13.009 6.13166C12.9865 6.2225 12.9573 6.31666 12.899 6.505Z" stroke="#99A1AF" stroke-width="1.33" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
        label: AppLocalizations.of(context).maintenanceRequestStepAuthorized,
        isActive: false,
      ),
      _StepData(
        icon:
            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4.99984 5.00033L8.74984 8.75033M4.99984 5.00033H2.49984L1.6665 2.50033L2.49984 1.66699L4.99984 2.50033V5.00033ZM16.049 2.2845L13.8593 4.47418C13.5293 4.8042 13.3643 4.9692 13.3025 5.15948C13.2481 5.32685 13.2481 5.50714 13.3025 5.67451C13.3643 5.86478 13.5293 6.02979 13.8593 6.3598L14.057 6.55752C14.387 6.88753 14.552 7.05254 14.7423 7.11436C14.9097 7.16874 15.09 7.16874 15.2574 7.11436C15.4476 7.05254 15.6126 6.88753 15.9426 6.55752L17.9909 4.50926C18.2115 5.04606 18.3332 5.63399 18.3332 6.25033C18.3332 8.78163 16.2811 10.8337 13.7498 10.8337C13.4447 10.8337 13.1465 10.8038 12.858 10.7469C12.4528 10.667 12.2503 10.6271 12.1275 10.6393C11.9969 10.6523 11.9326 10.6719 11.8169 10.7338C11.7081 10.792 11.599 10.9012 11.3807 11.1195L5.4165 17.0836C4.72615 17.774 3.60686 17.774 2.91651 17.0836C2.22615 16.3933 2.22615 15.274 2.91651 14.5836L8.88069 8.61947C9.09898 8.40118 9.20812 8.29204 9.26635 8.18323C9.32825 8.06756 9.34783 8.00322 9.36084 7.87267C9.37307 7.74987 9.33312 7.54731 9.25322 7.14219C9.19633 6.85371 9.1665 6.5555 9.1665 6.25033C9.1665 3.71902 11.2185 1.66699 13.7498 1.66699C14.5878 1.66699 15.3732 1.89184 16.049 2.2845ZM9.99988 12.5003L14.5832 17.0836C15.2735 17.7739 16.3928 17.7739 17.0832 17.0836C17.7735 16.3932 17.7735 15.2739 17.0831 14.5836L13.3126 10.8131C13.0457 10.7878 12.7854 10.7397 12.5338 10.6706C12.2096 10.5816 11.854 10.6462 11.6162 10.8839L9.99988 12.5003Z" stroke="#99A1AF" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
        label: AppLocalizations.of(context).maintenanceRequestStepInProgress,
        isActive: false,
      ),
      _StepData(
        icon:
            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.24984 10.0003L8.74984 12.5003L13.7498 7.50033M18.3332 10.0003C18.3332 14.6027 14.6022 18.3337 9.99984 18.3337C5.39746 18.3337 1.6665 14.6027 1.6665 10.0003C1.6665 5.39795 5.39746 1.66699 9.99984 1.66699C14.6022 1.66699 18.3332 5.39795 18.3332 10.0003Z" stroke="#99A1AF" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
        label: AppLocalizations.of(context).maintenanceRequestStepCompleted,
        isActive: false,
      ),
    ];

    return Row(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          return Expanded(
            child: Container(height: 4.h, color: const Color(0xFFF6F7F8)),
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
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          padding: const EdgeInsets.all(8),
          child: SvgPicture.string(
            step.icon,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
        ),
        SizedBox(height: 4.h),
        Text(step.label, style: AppTextStyleSU.regular12(labelColor)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Status Banner
  // ---------------------------------------------------------------------------

  Widget _buildStatusBanner(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: const Color(0xFFE7B506).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(8),
          child: SvgPicture.string(
            '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.0005 22C17.5233 22 22.0005 17.5228 22.0005 12C22.0005 6.47715 17.5233 2 12.0005 2C6.47764 2 2.00049 6.47715 2.00049 12C2.00049 17.5228 6.47764 22 12.0005 22Z" stroke="#E8B931" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12 8V12" stroke="#E8B931" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12 16H12.01" stroke="#E8B931" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            AppLocalizations.of(context).maintenanceRequestAwaitingApproval,
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Category + Priority
  // ---------------------------------------------------------------------------

  Widget _buildCategoryAndPriority(BuildContext context) {
    final priorityColor = _priorityColor(_priority);
    final priorityLabel = _priorityLabel(context, _priority);
    final hex = _colorToHex(priorityColor);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            _serviceCategory ??
                AppLocalizations.of(context).maintenanceRequestCategoryPlumbing,
            style: AppTextStyleSU.semiBold20(const Color(0xFF727B8C)),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: priorityColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(100.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.string(
                '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.99967 14.6673C11.6816 14.6673 14.6663 11.6825 14.6663 8.00065C14.6663 4.31875 11.6816 1.33398 7.99967 1.33398C4.31778 1.33398 1.33301 4.31875 1.33301 8.00065C1.33301 11.6825 4.31778 14.6673 7.99967 14.6673Z" stroke="$hex" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8 5.33301V7.99967" stroke="$hex" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8 10.667H8.00667" stroke="$hex" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              SizedBox(width: 4.w),
              Text(
                priorityLabel,
                style: AppTextStyleSU.semiBold14(priorityColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _priorityColor(String? priority) {
    switch (priority?.toUpperCase()) {
      case 'LOW':
        return const Color(0xFF22C55E);
      case 'MEDIUM':
        return const Color(0xFFF59E0B);
      case 'HIGH':
      case 'URGENT':
      default:
        return AppColors.errorColor;
    }
  }

  String _priorityLabel(BuildContext context, String? priority) {
    switch (priority?.toUpperCase()) {
      case 'LOW':
        return AppLocalizations.of(context).maintenanceRequestLowPriority;
      case 'MEDIUM':
        return AppLocalizations.of(context).maintenanceRequestMediumPriority;
      case 'URGENT':
        return AppLocalizations.of(context).maintenanceRequestUrgentPriority;
      case 'HIGH':
      default:
        return AppLocalizations.of(context).maintenanceRequestHighPriority;
    }
  }

  String _colorToHex(Color color) {
    final argb = color.toARGB32();
    return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  // ---------------------------------------------------------------------------
  // Scope of Work
  // ---------------------------------------------------------------------------

  Widget _buildScopeOfWork(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).maintenanceRequestScopeOfWork,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        SizedBox(height: 12.h),
        Text(
          AppLocalizations.of(context).maintenanceRequestDescription,
          style: AppTextStyleSU.regular18(AppColors.primaryText),
        ),
        SizedBox(height: 8.h),
        Text(
          _scopeOfWork?.isNotEmpty == true ? _scopeOfWork! : widget.description,
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
            textHeight: 20 / 16,
          ),
        ),
        SizedBox(height: 16.h),
        _buildInfoCards(context),
        SizedBox(height: 12.h),
        _buildInfoNote(context),
      ],
    );
  }

  Widget _buildInfoCards(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            icon: Icons.access_time,
            label: AppLocalizations.of(context).maintenanceRequestEstimatedTime,
            value: '1.5 - 2',
            unit: AppLocalizations.of(context).maintenanceRequestHours,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildInfoCard(
            icon: Icons.attach_money,
            label: AppLocalizations.of(context).maintenanceRequestCost,
            value: _estimatedCost != null
                ? '\$${_estimatedCost!.toStringAsFixed(2)}'
                : '\$150.00',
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
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      unit,
                      style: AppTextStyleSU.regular14(const Color(0xFF727B8C)),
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

  Widget _buildInfoNote(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.info_outline, color: AppColors.subTextColor, size: 16.w),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            AppLocalizations.of(context).maintenanceRequestPriceNote,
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
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _isReportedIssueExpanded.value = !isExpanded;
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      ).maintenanceRequestReportedIssue,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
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
                16.verticalSpace,
                if (widget.images.isNotEmpty) ...[
                  _buildIssuePhotosGrid(),
                  24.verticalSpace,
                ],
                _buildIssueAddressRow(context),
                24.verticalSpace,
                Text(
                  widget.description,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                    textHeight: 20 / 16,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                8.verticalSpace,
                Center(
                  child: Text(
                    AppLocalizations.of(context).maintenanceRequestReadMore,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).maintenanceRequestRequestedBy,
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
              ],
              16.verticalSpace,
              _buildRequesterInfo(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIssuePhotosGrid() {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: SizedBox(
              height: 140.h,
              child: Image.file(widget.images.first, fit: BoxFit.cover),
            ),
          ),
        ),
        if (widget.images.length > 1) ...[
          4.horizontalSpace,
          SizedBox(
            width: 80.w,
            height: 140.h,
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: SizedBox(
                      width: 80.w,
                      child: Image.file(widget.images[1], fit: BoxFit.cover),
                    ),
                  ),
                ),
                if (widget.images.length > 2) ...[
                  4.verticalSpace,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: Stack(
                      children: [
                        SizedBox(
                          height: 54.h,
                          width: 80.w,
                          child: Image.file(
                            widget.images[2],
                            fit: BoxFit.cover,
                          ),
                        ),
                        if (widget.images.length > 3)
                          Container(
                            height: 54.h,
                            width: 80.w,
                            decoration: BoxDecoration(
                              color: AppColors.primaryText.withValues(
                                alpha: 0.3,
                              ),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "+${widget.images.length - 3}",
                              style: AppTextStyleSU.regular18(Colors.white),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIssueAddressRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            "704-90 King St E,\nKitchener, ON N2H 2V5, Canada",
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
              textHeight: 22 / 16,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          margin: EdgeInsets.only(left: 8.w),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100.r),
            border: Border.all(color: AppColors.primaryText),
          ),
          child: Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16.w,
                color: AppColors.primaryText,
              ),
              4.horizontalSpace,
              Text(
                AppLocalizations.of(context).maintenanceRequestLocation,
                style: AppTextStyleSU.regular14(AppColors.primaryText),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequesterInfo(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 32.w,
          backgroundColor: AppColors.backButtonBGColor,
          child: Stack(
            children: [
              Container(
                height: 120.h,
                width: 120.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: AssetImage(ImagePath.profileImage2),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 2,
                child: SvgIcon(
                  assetPath: ImagePath.verifiedBlueIcon,
                  height: 16.h,
                  width: 16.w,
                ),
              ),
            ],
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
                AppLocalizations.of(context).maintenanceRequestTenant,
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AppLocalizations.of(context).maintenanceRequestCreated,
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
                  AppLocalizations.of(context).maintenanceRequestOneHourAgo,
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
  final String icon;
  final String label;
  final bool isActive;

  const _StepData({
    required this.icon,
    required this.label,
    required this.isActive,
  });
}
