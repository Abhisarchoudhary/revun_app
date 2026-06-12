import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/maintenance_service.dart';
import 'package:revun/app_pages/my_investments/multi_status_request_indicator.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_issue_details_screen.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/maintenance_request_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

import 'maintenance_request_status_screen.dart';

class MaintenanceCurrentStayScreen extends StatefulWidget {
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final String? buildingId;

  const MaintenanceCurrentStayScreen({
    super.key,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.buildingId,
  });

  static String name = "maintenance_current_stay_screen";

  static Route route({
    String? tenantId,
    String? propertyId,
    String? ownerId,
    String? buildingId,
  }) {
    return MaterialPageRoute(
      builder: (context) => MaintenanceCurrentStayScreen(
        tenantId: tenantId,
        propertyId: propertyId,
        ownerId: ownerId,
        buildingId: buildingId,
      ),
      settings: RouteSettings(name: MaintenanceCurrentStayScreen.name),
    );
  }

  @override
  State<MaintenanceCurrentStayScreen> createState() =>
      _MaintenanceCurrentStayScreenState();
}

class _MaintenanceCurrentStayScreenState
    extends State<MaintenanceCurrentStayScreen> {
  List<MaintenanceRequest> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final response = await MaintenanceService.getRequests(
        tenantId: widget.tenantId,
        propertyId: widget.propertyId,
        ownerId: widget.ownerId,
        buildingId: widget.buildingId,
      );
      final data = response?['data'];
      if (data is List) {
        _requests = data
            .whereType<Map<String, dynamic>>()
            .map(MaintenanceRequest.fromJson)
            .toList();
      }
    } catch (_) {
      _requests = [];
    }
    if (mounted) setState(() => _isLoading = false);
  }

  int get _completedCount => _requests
      .where((r) => r.timelineStatus == MaintenanceTimelineStatus.completed)
      .length;

  int get _pendingCount => _requests
      .where((r) =>
          r.timelineStatus == MaintenanceTimelineStatus.submitted ||
          r.timelineStatus == MaintenanceTimelineStatus.authorized ||
          r.timelineStatus == MaintenanceTimelineStatus.inProgress)
      .length;

  int get _canceledCount => _requests
      .where((r) => r.timelineStatus == MaintenanceTimelineStatus.declined)
      .length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).maintenanceTitle),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadRequests,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    24.verticalSpace,
                    _buildRequestStatsSection(),
                    32.verticalSpace,
                    if (_requests.isNotEmpty) ...[
                      _buildCreateRequestButton(context),
                      _buildFilterBar(),
                      16.verticalSpace,
                      ..._requests.map(
                        (r) => Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: _buildRequestCard(context, r),
                        ),
                      ),
                    ] else
                      _buildEmptyState(context),
                    32.verticalSpace,
                  ],
                ),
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
      height: 160.h,
      child: MultiStatusRequestIndicator(
        size: 160,
        data: [
          MultiStatusData(value: _completedCount.toDouble(), color: const Color(0xFF0C3A7B)),
          MultiStatusData(value: _pendingCount.toDouble(), color: AppColors.activeBorderColor),
          MultiStatusData(value: _canceledCount.toDouble(), color: const Color(0xFFFB2C36)),
        ],
        labelValue: Text(
          "${_requests.length}",
          style: AppTextStyleSU.semiBold28(AppColors.primaryText),
        ),
        label: AppLocalizations.of(context).maintenanceRequests,
      ),
    );
  }

  Widget _buildStatusChips() {
    return Column(
      children: [
        _statusChip(
          label: AppLocalizations.of(context).maintenanceCompleted,
          count: _completedCount,
          badgeColor: const Color(0xFF0C3A7B),
        ),
        12.verticalSpace,
        _statusChip(
          label: AppLocalizations.of(context).maintenancePending,
          count: _pendingCount,
          badgeColor: AppColors.activeBorderColor,
        ),
        12.verticalSpace,
        _statusChip(
          label: AppLocalizations.of(context).maintenanceCanceled,
          count: _canceledCount,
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
          Text(label, style: AppTextStyleSU.regular18(AppColors.subTextColor)),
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

  Widget _buildFilterBar() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                child: Row(
                  children: [
                    Text(
                      AppLocalizations.of(context).maintenancePriorityLevel,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                    4.horizontalSpace,
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 16.w,
                      color: AppColors.primaryText,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(8.w),
            child: SvgPicture.asset(
              ImagePath.filterIcon,
              width: 24.w,
              height: 24.h,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryText,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateRequestButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 42.h,
      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MaintenanceIssueDetailsScreen(
                tenantId: widget.tenantId,
                propertyId: widget.propertyId,
                ownerId: widget.ownerId,
                buildingId: widget.buildingId,
              ),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF176FEB), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Text(
          AppLocalizations.of(context).maintenanceCreateRequest,
          style: AppTextStyleSU.semiBold16(const Color(0xFF176FEB)),
        ),
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, MaintenanceRequest request) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaintenanceRequestStatusScreen.route(request));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            4.verticalSpace,
            _buildTimeline(
              request.timelineStatus ?? MaintenanceTimelineStatus.submitted,
            ),
            _buildImageGallery(request.imageUrls ?? []),
            _buildCardFooter(request),
            16.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(MaintenanceTimelineStatus currentStatus) {
    final steps = MaintenanceTimelineStatus.displaySteps(currentStatus);
    final currentIndex = currentStatus.stepIndex;
    final isDeclined = currentStatus == MaintenanceTimelineStatus.declined;
    final activeColor =
        isDeclined ? const Color(0xFFE7000B) : const Color(0xFF176FEB);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 46.w,
            right: 46.w,
            child: Container(
              height: 4.h,
              margin: const EdgeInsets.only(bottom: 10),
              color: const Color(0xFFF6F7F8),
              child:
                  currentIndex > 0
                      ? FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: currentIndex / 3,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                activeColor.withValues(alpha: 0.3),
                                activeColor,
                              ],
                            ),
                          ),
                        ),
                      )
                      : null,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:
                steps.map((step) {
                  final stepIdx = step.stepIndex;
                  final isCurrent = stepIdx == currentIndex;
                  final isPast = stepIdx < currentIndex;
                  return _buildTimelineStep(
                    step: step,
                    isCurrent: isCurrent,
                    isPast: isPast,
                    activeColor: activeColor,
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep({
    required MaintenanceTimelineStatus step,
    required bool isCurrent,
    required bool isPast,
    required Color activeColor,
  }) {
    Color bgColor;
    Color textColor;

    if (isCurrent) {
      bgColor = activeColor;
      textColor = activeColor;
    } else if (isPast) {
      bgColor = const Color(0xFFF6F7F8);
      textColor = AppColors.primaryText;
    } else {
      bgColor = const Color(0xFFF6F7F8);
      textColor = AppColors.activeBorderColor;
    }

    return SizedBox(
      width: 67.w,
      child: Column(
        children: [
          Container(
            width: 36.w,
            height: 36.h,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Center(child: _getTimelineIcon(step, isCurrent)),
          ),
          6.verticalSpace,
          Text(
            step.label,
            style: AppTextStyleSU.regular12(textColor),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _getTimelineIcon(MaintenanceTimelineStatus step, bool isCurrent) {
    final iconColor = isCurrent ? Colors.white : AppColors.activeBorderColor;
    final iconSize = 20.w;

    switch (step) {
      case MaintenanceTimelineStatus.submitted:
        return Icon(Icons.info_outline, size: iconSize, color: iconColor);
      case MaintenanceTimelineStatus.authorized:
        return Icon(Icons.thumb_up_outlined, size: iconSize, color: iconColor);
      case MaintenanceTimelineStatus.declined:
        return Transform.flip(
          flipX: true,
          child: Icon(
            Icons.thumb_down_outlined,
            size: iconSize,
            color: iconColor,
          ),
        );
      case MaintenanceTimelineStatus.inProgress:
        return SvgPicture.asset(
          ImagePath.maintenanceToolIcon,
          width: iconSize,
          height: iconSize,
          colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
        );
      case MaintenanceTimelineStatus.completed:
        return Icon(
          Icons.check_circle_outline,
          size: iconSize,
          color: iconColor,
        );
    }
  }

  Widget _buildImageGallery(List<String> imageUrls) {
    if (imageUrls.isEmpty) return const SizedBox.shrink();

    final mainImage = imageUrls.first;
    final sideImages = imageUrls.length > 1 ? imageUrls.sublist(1) : <String>[];
    final extraCount = imageUrls.length > 3 ? imageUrls.length - 3 : 0;

    Widget imgWidget(String url, double height, double? width) {
      final isNetwork = url.startsWith('http');
      return ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: isNetwork
            ? Image.network(url,
                height: height, width: width, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(height: height, width: width, color: AppColors.fieldBorderColor))
            : Image.asset(url, height: height, width: width, fit: BoxFit.cover),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: imgWidget(mainImage, 112.h, null),
          ),
          if (sideImages.isNotEmpty) ...[
            4.horizontalSpace,
            SizedBox(
              width: 80.w,
              child: Column(
                children: [
                  imgWidget(sideImages.first, 54.h, 80.w),
                  4.verticalSpace,
                  if (sideImages.length > 1)
                    Stack(
                      children: [
                        imgWidget(sideImages[1], 54.h, 80.w),
                        if (extraCount > 0)
                          Container(
                            height: 54.h,
                            width: 80.w,
                            decoration: BoxDecoration(
                              color: AppColors.primaryText.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Center(
                              child: Text(
                                '+$extraCount',
                                style: AppTextStyleSU.regular18(AppColors.textWhiteColor),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardFooter(MaintenanceRequest request) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.title ?? '',
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              8.verticalSpace,
              Row(
                children: [
                  SvgPicture.asset(
                    ImagePath.clockIcon,
                    width: 16.w,
                    height: 16.h,
                    colorFilter: const ColorFilter.mode(
                      AppColors.subTextColor,
                      BlendMode.srcIn,
                    ),
                  ),
                  4.horizontalSpace,
                  Text(
                    request.timeAgo ?? '',
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                ],
              ),
            ],
          ),
          if (request.priority != null) _buildPriorityPill(request.priority!),
        ],
      ),
    );
  }

  Widget _buildPriorityPill(MaintenancePriority priority) {
    Color pillColor;
    Color bgColor;
    IconData iconData;

    switch (priority) {
      case MaintenancePriority.high:
        pillColor = const Color(0xFFE7000B);
        bgColor = const Color(0xFFE7000B).withValues(alpha: 0.08);
        iconData = Icons.error_outline;
      case MaintenancePriority.medium:
        pillColor = const Color(0xFFF59E0B);
        bgColor = const Color(0xFFF59E0B).withValues(alpha: 0.08);
        iconData = Icons.warning_amber_outlined;
      case MaintenancePriority.low:
        pillColor = const Color(0xFF22C55E);
        bgColor = const Color(0xFF22C55E).withValues(alpha: 0.08);
        iconData = Icons.info_outline;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconData, size: 16.w, color: pillColor),
          4.horizontalSpace,
          Text(priority.label, style: AppTextStyleSU.semiBold14(pillColor)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        SvgPicture.string(
          '''<svg width="208" height="226" viewBox="0 0 208 226" fill="none" xmlns="http://www.w3.org/2000/svg">
<path opacity="0.2" d="M24.2537 165.352C23.2657 164.781 23.2657 163.856 24.2537 163.281L66.0663 139.143C66.6221 138.862 67.2363 138.715 67.8594 138.715C68.4824 138.715 69.0966 138.862 69.6524 139.143L164.355 193.859C168.315 196.146 168.315 199.85 164.355 202.126L133.296 220.056C129.34 222.343 122.92 222.343 118.96 220.056L24.2537 165.352Z" fill="black"/>
<path d="M153.073 147.146L155.828 145.544C155.92 145.477 156.029 145.435 156.142 145.424C156.256 145.413 156.371 145.433 156.474 145.481C156.635 145.576 156.962 145.776 157.123 145.875C157.217 145.94 157.292 146.029 157.34 146.133C157.387 146.237 157.406 146.352 157.395 146.465V153.082C157.379 153.398 157.288 153.705 157.131 153.978C156.974 154.252 156.754 154.484 156.49 154.657L153.734 156.259C153.642 156.326 153.535 156.367 153.422 156.378C153.309 156.389 153.195 156.37 153.093 156.322C152.927 156.228 152.601 156.027 152.435 155.928C152.342 155.863 152.268 155.774 152.221 155.67C152.174 155.566 152.155 155.451 152.168 155.338V148.713C152.184 148.399 152.275 148.093 152.432 147.821C152.59 147.549 152.809 147.318 153.073 147.146Z" fill="#FAFAFA"/>
<path d="M152.164 148.714V155.335C152.151 155.448 152.17 155.563 152.217 155.667C152.264 155.771 152.338 155.86 152.431 155.925C152.593 156.016 152.825 156.169 153.069 156.299C152.983 156.232 152.916 156.144 152.873 156.043C152.831 155.943 152.814 155.833 152.825 155.725V149.104C152.835 148.789 152.926 148.483 153.089 148.214L152.431 147.82C152.266 148.09 152.174 148.398 152.164 148.714Z" fill="#E0E0E0"/>
<path d="M156.486 154.646L153.73 156.248C153.226 156.539 152.821 156.303 152.821 155.724V149.103C152.837 148.788 152.928 148.48 153.086 148.206C153.244 147.933 153.465 147.7 153.73 147.529L156.486 145.927C156.986 145.635 157.395 145.872 157.395 146.45V153.067C157.379 153.384 157.288 153.691 157.13 153.966C156.972 154.24 156.751 154.473 156.486 154.646Z" fill="#F5F5F5"/>
<path d="M152.912 160.145C152.862 160.144 152.813 160.128 152.774 160.097C152.734 160.067 152.706 160.024 152.693 159.976C152.68 159.927 152.683 159.876 152.702 159.83C152.721 159.784 152.754 159.745 152.797 159.72L154.718 158.61C154.753 158.59 154.782 158.561 154.802 158.526C154.822 158.492 154.832 158.453 154.833 158.413V151.158C154.833 151.097 154.857 151.039 154.899 150.997C154.942 150.954 155 150.93 155.061 150.93C155.121 150.93 155.179 150.954 155.222 150.997C155.265 151.039 155.289 151.097 155.289 151.158V158.413C155.289 158.533 155.258 158.652 155.198 158.756C155.138 158.86 155.051 158.947 154.947 159.007L153.026 160.113C152.992 160.135 152.952 160.146 152.912 160.145Z" fill="#263238"/>
<path d="M103.478 195.903L111.28 192.305C111.28 192.305 110.67 184.98 105.529 186.727C100.388 188.475 103.478 195.903 103.478 195.903Z" fill="#37474F"/>
<path d="M107.761 194.986L106.084 191.66L110.076 189.35C111.343 188.621 113.032 188.704 114.886 189.775C118.822 192.05 122.019 197.915 122.019 202.879C122.019 205.477 121.145 207.307 119.744 208.142L119.688 208.173L115.599 210.535L113.831 207.024C110.493 204.465 107.891 199.415 107.761 194.986Z" fill="#263238"/>
<path d="M103.604 197.037C103.604 201.312 105.966 206.264 109.158 209.003C109.648 209.424 110.175 209.799 110.733 210.125C114.669 212.401 117.866 210.224 117.866 205.26C117.866 201.512 116.043 197.245 113.453 194.403C113.444 194.396 113.436 194.388 113.429 194.38C112.649 193.507 111.739 192.758 110.733 192.16C106.796 189.896 103.604 192.073 103.604 197.037Z" fill="#37474F"/>
<path d="M110.737 195.164C108.229 193.719 106.198 195.227 106.198 198.533C106.198 201.84 108.229 205.698 110.737 207.146C113.244 208.595 115.275 207.083 115.275 203.777C115.275 200.47 113.248 196.612 110.737 195.164Z" fill="#455A64"/>
<path d="M110.737 198.052C109.434 197.3 108.375 198.084 108.375 199.8C108.375 201.516 109.43 203.52 110.737 204.272C112.044 205.024 113.099 204.24 113.099 202.524C113.099 200.808 112.036 198.796 110.737 198.052Z" fill="#E0E0E0"/>
<path d="M109.985 198.017C109.824 197.92 109.649 197.848 109.466 197.805C108.816 197.982 108.379 198.694 108.379 199.793C108.424 201.086 108.888 202.329 109.702 203.335C109.793 203.405 109.887 203.469 109.985 203.528C111.143 204.193 112.079 203.501 112.079 201.973C112.079 200.446 111.143 198.683 109.985 198.017Z" fill="#F5F5F5"/>
<path d="M103.604 197.037C103.604 201.312 105.966 206.264 109.159 209.004C106.952 206.503 105.398 203.496 104.636 200.249C104.033 197.391 104.242 193.286 106.714 192.246C109.186 191.207 112.41 193.396 113.433 194.392C112.653 193.519 111.743 192.77 110.737 192.172C106.797 189.896 103.604 192.073 103.604 197.037Z" fill="#455A64"/>
<path d="M166.28 179.763V188.424C156.942 199.627 143.897 206.409 128.415 210.298L120.601 205.787V205.09C120.601 201.244 118.704 196.824 115.917 193.584C115.744 193.372 115.555 193.163 115.374 192.966C115.236 192.832 115.11 192.698 114.98 192.573C114.417 192 113.809 191.473 113.162 190.998C112.796 190.736 112.418 190.493 112.028 190.27C111.792 190.128 111.563 190.006 111.323 189.876C111.083 189.746 110.867 189.664 110.634 189.577C110.402 189.49 110.241 189.427 110.028 189.372C109.434 189.181 108.814 189.082 108.19 189.077C107.531 189.065 106.877 189.199 106.277 189.471C105.847 189.677 105.455 189.955 105.119 190.293C104.092 191.329 103.482 192.99 103.482 195.159V195.871L96.5735 191.884L84.4021 184.857V131.42L122.259 109.573L126.234 111.864C126.628 112.085 126.998 112.317 127.372 112.553C127.687 112.75 127.998 112.947 128.305 113.159L128.553 113.329L129.017 113.655L129.553 114.049C130.084 114.443 130.6 114.836 131.108 115.269C131.446 115.549 131.777 115.836 132.104 116.131L132.576 116.568C132.899 116.867 133.21 117.174 133.521 117.485C133.832 117.796 134.131 118.115 134.426 118.438C134.721 118.761 134.946 119.009 135.194 119.304L135.453 119.607C135.678 119.875 135.898 120.143 136.115 120.414L136.461 120.863C136.642 121.099 136.827 121.339 137.004 121.583C137.182 121.827 137.296 121.977 137.437 122.189C137.579 122.402 137.721 122.583 137.859 122.807L138.166 123.276C138.469 123.744 138.76 124.225 139.036 124.709C139.221 125.032 139.402 125.354 139.579 125.685L163.485 170.56L164.028 171.56L164.422 172.269C164.422 172.308 164.465 172.347 164.485 172.391C165.671 174.667 166.287 177.197 166.28 179.763Z" fill="#F0F0F0"/>
<path d="M157.147 190.026C152.49 193.231 147.587 196.064 142.484 198.497C142.321 198.579 142.142 198.625 141.959 198.632C141.777 198.639 141.595 198.607 141.426 198.538C141.256 198.469 141.104 198.365 140.978 198.232C140.853 198.1 140.757 197.942 140.697 197.769C140.261 196.592 139.918 195.382 139.67 194.152C139.627 193.741 139.708 193.327 139.902 192.963C140.095 192.599 140.392 192.3 140.756 192.105C146.646 189.137 152.363 185.838 157.879 182.224C158.537 181.791 159.104 182.075 159.092 182.858C159.05 184.522 158.879 186.18 158.58 187.818C158.372 188.698 157.866 189.478 157.147 190.026Z" fill="#263238"/>
<path d="M132.899 116.891L95.1092 138.801C93.0698 136.839 90.8019 135.129 88.3543 133.707L84.3904 131.42L122.243 109.573L126.219 111.864C128.641 113.262 130.885 114.95 132.899 116.891Z" fill="#FAFAFA"/>
<path d="M128.415 201.627V210.287L128.344 210.248L127.805 209.933L120.601 205.776V205.079C120.601 201.233 118.704 196.813 115.917 193.573C115.744 193.36 115.555 193.152 115.374 192.955C115.236 192.821 115.11 192.687 114.98 192.561C114.417 191.988 113.809 191.462 113.162 190.987C112.796 190.725 112.418 190.482 112.028 190.258C111.792 190.117 111.563 189.995 111.323 189.865C111.083 189.735 110.867 189.652 110.634 189.566C110.402 189.479 110.241 189.416 110.028 189.361C109.434 189.17 108.814 189.071 108.19 189.066C107.531 189.054 106.878 189.188 106.277 189.459C105.847 189.665 105.455 189.944 105.12 190.282C104.092 191.317 103.482 192.979 103.482 195.148V195.86L96.5736 191.872L84.4022 184.846V131.421L88.3701 133.708C94.0198 136.986 98.6447 141.773 101.726 147.533L125.632 192.408L126.549 194.116C127.781 196.428 128.422 199.008 128.415 201.627Z" fill="#E0E0E0"/>
<path d="M122.227 178.371L125.101 180.032C125.644 180.346 126.279 180.466 126.9 180.37C134.568 179.189 150.152 170.923 154.785 164.074C155.069 163.642 155.216 163.134 155.207 162.617V159.236C155.206 158.784 155.093 158.339 154.88 157.941L143.952 137.558C143.863 137.392 143.742 137.246 143.595 137.128C143.449 137.01 143.28 136.923 143.099 136.872C142.918 136.82 142.728 136.806 142.542 136.829C142.355 136.852 142.175 136.913 142.012 137.007L110.835 155.004C110.52 155.187 110.288 155.485 110.188 155.835C110.089 156.185 110.129 156.56 110.3 156.882L121.168 177.284C121.411 177.74 121.778 178.116 122.227 178.371Z" fill="#37474F"/>
<g opacity="0.1">
<path d="M142.047 138.467L141.445 137.337L129.754 144.088C131.303 149 134.635 153.154 139.095 155.732L142.047 157.44V138.467Z" fill="white"/>
<path d="M143.433 141.065V158.24L151.825 163.074C152.126 163.246 152.474 163.317 152.818 163.274C153.162 163.231 153.482 163.078 153.732 162.837C153.981 162.597 154.145 162.281 154.199 161.939C154.254 161.597 154.196 161.247 154.034 160.94L143.433 141.065Z" fill="white"/>
</g>
<path d="M154.785 164.069C155.069 163.637 155.216 163.13 155.207 162.613V159.232C155.199 158.921 155.139 158.613 155.029 158.322C151.55 160.058 145.822 163.018 139.087 166.888C131.356 171.32 124.813 175.579 121.515 177.764C121.71 178.005 121.945 178.208 122.212 178.366L125.085 180.028C125.629 180.342 126.263 180.462 126.884 180.366C134.568 179.158 150.152 170.923 154.785 164.069Z" fill="#263238"/>
<path d="M103.301 153.701L118.118 181.52C118.281 181.826 118.34 182.178 118.285 182.521C118.231 182.864 118.066 183.18 117.816 183.421C117.566 183.662 117.244 183.815 116.9 183.857C116.555 183.899 116.206 183.827 115.905 183.653L103.195 176.312C100.036 174.489 97.4173 171.861 95.6055 168.696C93.7938 165.53 92.8537 161.942 92.8812 158.295L92.9481 147.907C92.9497 147.723 92.9991 147.543 93.0916 147.384C93.1841 147.225 93.3164 147.094 93.4755 147.002C93.6345 146.91 93.8148 146.861 93.9985 146.86C94.1821 146.86 94.3628 146.907 94.5227 146.997L99.7463 150.028C101.252 150.896 102.483 152.168 103.301 153.701Z" fill="#37474F"/>
<path d="M106.147 178.009L107.529 178.808V161.641L106.147 159.039V178.009Z" fill="#263238"/>
<path d="M138.15 178.036C139.911 177.125 141.646 176.15 143.354 175.111C143.384 175.091 143.418 175.078 143.453 175.073C143.488 175.069 143.525 175.072 143.558 175.083C143.592 175.095 143.623 175.114 143.648 175.139C143.674 175.165 143.693 175.195 143.704 175.229L144.145 176.41C144.173 176.488 144.173 176.573 144.146 176.651C144.119 176.729 144.066 176.796 143.996 176.839C142.655 177.641 141.27 178.365 139.847 179.008C139.794 179.026 139.738 179.026 139.685 179.008L138.138 178.615C137.898 178.556 137.906 178.162 138.15 178.036Z" fill="#455A64"/>
<path d="M149.802 171.422L149.07 173.225C149.047 173.285 149.009 173.338 148.959 173.379C147.707 174.384 146.401 175.321 145.047 176.185C145.017 176.206 144.983 176.22 144.947 176.225C144.911 176.23 144.874 176.227 144.84 176.216C144.805 176.204 144.774 176.185 144.748 176.159C144.723 176.133 144.704 176.102 144.692 176.067L144.248 174.886C144.222 174.81 144.223 174.727 144.249 174.651C144.275 174.575 144.326 174.51 144.393 174.465C146.096 173.4 147.773 172.269 149.424 171.072C149.672 170.891 149.916 171.143 149.802 171.422Z" fill="#455A64"/>
<path d="M166.39 183.515L166.276 183.456V184.59C156.927 195.761 143.893 202.563 128.411 206.453V210.298C143.893 206.409 156.927 199.607 166.276 188.436V188.857L167.996 187.247V186.294C167.996 185.731 167.847 185.177 167.565 184.689C167.284 184.201 166.878 183.796 166.39 183.515Z" fill="#455A64"/>
<path d="M124.447 204.158L123.05 204.823V208.815L128.415 210.299V206.453L124.447 204.158Z" fill="#37474F"/>
<path d="M167.653 184.85C158.167 195.935 145.247 203.386 130.151 207.476C127.837 208.319 123.066 204.823 123.066 204.823V208.815C123.066 208.815 127.911 212.326 130.151 211.464C145.074 207.453 158.005 199.969 167.342 189.203C167.767 188.708 168 188.077 168 187.424V186.298C168 185.795 167.881 185.298 167.653 184.85Z" fill="#37474F"/>
<path d="M128.415 207.5C126.022 206.992 123.05 204.823 123.05 204.823V208.815C123.05 208.815 126.042 210.98 128.415 211.492V207.5Z" fill="#263238"/>
<path d="M132.859 195.317C131.6 195.451 130.498 195.864 130.655 197.025C130.78 198.248 131.207 199.421 131.899 200.438C132.05 200.699 132.271 200.913 132.537 201.056C132.739 201.134 132.955 201.167 133.17 201.154C134.472 201.075 135.751 200.775 136.953 200.269C137.404 200.104 137.816 199.85 138.166 199.521C138.654 198.899 138.146 197.053 137.819 196.112C137.52 195.258 136.973 195.285 135.89 195.214C134.879 195.176 133.866 195.21 132.859 195.317Z" fill="#6A7282"/>
<path opacity="0.7" d="M132.859 195.317C131.6 195.451 130.498 195.864 130.655 197.025C130.78 198.248 131.207 199.421 131.899 200.438C132.05 200.699 132.271 200.913 132.537 201.056C132.739 201.134 132.955 201.167 133.17 201.154C134.472 201.075 135.751 200.775 136.953 200.269C137.404 200.104 137.816 199.85 138.166 199.521C138.654 198.899 138.146 197.053 137.819 196.112C137.52 195.258 136.973 195.285 135.89 195.214C134.879 195.176 133.866 195.21 132.859 195.317Z" fill="white"/>
<path d="M132.742 195.947C132.522 195.99 132.317 196.089 132.146 196.232C131.975 196.376 131.842 196.561 131.761 196.769C131.696 196.987 131.673 197.216 131.694 197.443C131.678 198.162 131.91 198.866 132.352 199.434C132.824 199.962 133.694 200.186 134.269 199.765C134.471 199.608 134.634 199.406 134.745 199.175C135.017 198.67 135.106 198.088 134.997 197.525C134.773 196.51 133.789 195.691 132.742 195.947Z" fill="white"/>
<path d="M135.686 199.131C135.824 199.78 136.835 199.446 137.26 199.162C137.34 199.116 137.41 199.054 137.465 198.981C137.506 198.918 137.533 198.847 137.544 198.772C137.646 198.265 137.276 197.592 136.698 197.662C136.186 197.714 135.71 198.402 135.678 198.894C135.669 198.973 135.671 199.053 135.686 199.131Z" fill="white"/>
<path d="M161.316 180.783C160.945 181.179 160.723 181.691 160.69 182.232C160.661 183.284 160.715 184.337 160.851 185.381C161.025 186.487 162.394 185.775 163.068 185.295C163.596 184.968 164.062 184.551 164.445 184.062C165.099 182.984 165.052 180.803 165.028 179.185C165.054 178.861 164.985 178.535 164.831 178.248C164.323 177.485 163.016 178.929 162.579 179.351C162.116 179.789 161.693 180.269 161.316 180.783Z" fill="#6A7282"/>
<path opacity="0.7" d="M161.316 180.783C160.945 181.179 160.723 181.691 160.69 182.232C160.661 183.284 160.715 184.337 160.851 185.381C161.025 186.487 162.394 185.775 163.068 185.295C163.596 184.968 164.062 184.551 164.445 184.062C165.099 182.984 165.052 180.803 165.028 179.185C165.054 178.861 164.985 178.535 164.831 178.248C164.323 177.485 163.016 178.929 162.579 179.351C162.116 179.789 161.693 180.269 161.316 180.783Z" fill="white"/>
<path d="M163.186 184.157C163.119 184.361 162.993 184.541 162.824 184.673C162.593 184.844 162.337 184.977 162.064 185.066C161.092 185.409 161.332 183.374 162.229 183.193C162.345 183.171 162.464 183.175 162.579 183.202C162.693 183.23 162.8 183.282 162.894 183.354C162.987 183.426 163.064 183.517 163.12 183.621C163.175 183.724 163.209 183.839 163.217 183.956C163.215 184.024 163.205 184.092 163.186 184.157Z" fill="white"/>
<path d="M162.757 180.405C162.456 180.786 162.315 181.269 162.363 181.752C162.415 181.932 162.499 182.101 162.611 182.252C163.926 184.062 164.737 181.161 164.437 180.063C164.166 179.051 163.284 179.606 162.757 180.405Z" fill="white"/>
<path d="M106.131 173.796L108.887 172.194C108.979 172.127 109.087 172.086 109.201 172.075C109.314 172.064 109.429 172.084 109.532 172.131C109.694 172.23 110.02 172.427 110.182 172.525C110.276 172.59 110.351 172.679 110.399 172.783C110.447 172.887 110.466 173.002 110.453 173.115V179.737C110.436 180.052 110.345 180.359 110.187 180.632C110.029 180.906 109.809 181.138 109.544 181.311L106.789 182.913C106.696 182.979 106.589 183.019 106.476 183.031C106.363 183.042 106.25 183.023 106.147 182.976L105.489 182.583C105.397 182.517 105.323 182.429 105.276 182.326C105.229 182.223 105.21 182.109 105.222 181.996V175.367C105.238 175.052 105.33 174.745 105.488 174.472C105.646 174.199 105.866 173.968 106.131 173.796Z" fill="#FAFAFA"/>
<path d="M105.222 175.366V181.987C105.21 182.1 105.229 182.214 105.276 182.317C105.323 182.42 105.397 182.509 105.49 182.574C105.651 182.664 105.883 182.818 106.127 182.967C106.042 182.9 105.975 182.812 105.932 182.711C105.89 182.611 105.873 182.501 105.883 182.393V175.756C105.893 175.44 105.983 175.132 106.147 174.862L105.49 174.469C105.324 174.74 105.232 175.049 105.222 175.366Z" fill="#E0E0E0"/>
<path d="M109.544 181.299L106.789 182.901C106.285 183.189 105.88 182.953 105.88 182.378V175.757C105.896 175.441 105.986 175.134 106.145 174.86C106.303 174.586 106.524 174.354 106.789 174.182L109.544 172.58C110.048 172.293 110.454 172.525 110.454 173.104V179.725C110.436 180.04 110.345 180.347 110.187 180.621C110.029 180.894 109.809 181.127 109.544 181.299Z" fill="#F5F5F5"/>
<path d="M112.008 182.397C112.278 182.574 112.502 182.812 112.663 183.092C112.824 183.372 112.916 183.685 112.933 184.007C112.933 184.602 112.52 184.842 112.004 184.547C111.734 184.369 111.509 184.13 111.348 183.85C111.186 183.57 111.093 183.256 111.075 182.933C111.079 182.338 111.493 182.098 112.008 182.397Z" fill="#37474F"/>
<path d="M108.745 185.515C108.623 185.514 108.504 185.481 108.398 185.42C108.294 185.36 108.207 185.274 108.147 185.169C108.087 185.065 108.055 184.946 108.056 184.826V178.102C108.056 178.042 108.08 177.984 108.123 177.941C108.166 177.898 108.224 177.874 108.284 177.874C108.345 177.874 108.404 177.898 108.447 177.941C108.491 177.983 108.515 178.041 108.516 178.102V184.826C108.516 184.866 108.526 184.905 108.546 184.94C108.566 184.975 108.596 185.003 108.631 185.023C108.665 185.043 108.705 185.054 108.745 185.054C108.785 185.054 108.824 185.043 108.859 185.023L111.89 183.271C111.943 183.241 112.006 183.233 112.065 183.249C112.124 183.266 112.174 183.304 112.205 183.357C112.235 183.41 112.243 183.472 112.228 183.53C112.212 183.588 112.174 183.638 112.122 183.668L109.087 185.42C108.984 185.482 108.865 185.515 108.745 185.515Z" fill="#263238"/>
<path d="M157.73 201.143L146.834 207.441C146.534 207.615 146.286 207.441 146.286 207.028V203.627C146.29 203.423 146.342 203.222 146.437 203.041C146.532 202.86 146.668 202.703 146.834 202.584L157.73 196.286C158.029 196.108 158.273 196.286 158.273 196.679V200.08C158.273 200.288 158.224 200.492 158.129 200.677C158.035 200.862 157.898 201.022 157.73 201.143Z" fill="#F5F5F5"/>
<path d="M146.629 207.696C146.545 207.696 146.462 207.672 146.389 207.629C146.291 207.562 146.213 207.47 146.163 207.363C146.112 207.256 146.091 207.137 146.102 207.019V203.622C146.105 203.383 146.165 203.147 146.277 202.936C146.39 202.724 146.551 202.543 146.747 202.406L157.643 196.108C157.724 196.053 157.818 196.022 157.915 196.017C158.012 196.012 158.109 196.034 158.194 196.08C158.293 196.147 158.371 196.238 158.423 196.346C158.474 196.453 158.496 196.572 158.486 196.69V200.091C158.482 200.33 158.422 200.565 158.31 200.776C158.197 200.987 158.036 201.168 157.84 201.304L146.944 207.602C146.849 207.661 146.741 207.694 146.629 207.696ZM157.958 196.418C157.916 196.421 157.875 196.434 157.84 196.458L146.944 202.756C146.807 202.857 146.695 202.989 146.617 203.14C146.539 203.292 146.497 203.46 146.495 203.63V207.027C146.495 207.189 146.546 207.275 146.586 207.299C146.625 207.322 146.716 207.299 146.747 207.271L157.643 200.973C157.779 200.871 157.89 200.739 157.968 200.588C158.046 200.436 158.088 200.269 158.092 200.099V196.698C158.092 196.537 158.041 196.454 158.001 196.43C157.988 196.423 157.973 196.419 157.958 196.418Z" fill="#E0E0E0"/>
<path d="M122.247 109.573L70.0225 79.4757C68.8257 78.7847 67.4681 78.4209 66.0861 78.4209C64.7042 78.4209 63.3465 78.7847 62.1497 79.4757L32.1582 96.7801C30.9643 97.4694 29.9723 98.4601 29.2815 99.6532C28.5907 100.846 28.2252 102.2 28.2218 103.578L27.3833 147.469C27.384 148.851 27.7481 150.207 28.4391 151.403C29.13 152.599 30.1235 153.593 31.3197 154.283L84.3826 184.869V131.421L122.247 109.573Z" fill="#FAFAFA"/>
<path d="M90.1615 101.217C92.3856 102.461 94.6175 103.697 96.8731 104.886C94.712 103.532 92.543 102.217 90.3386 100.91C88.1343 99.603 85.9417 98.3316 83.7451 97.0404C81.5486 95.7493 79.3246 94.5054 77.0965 93.2654L73.7545 91.4074C72.6327 90.8052 71.5147 90.1871 70.385 89.5967C71.4635 90.2777 72.5539 90.9351 73.6404 91.6043L76.9194 93.5725C79.1081 94.8793 81.3164 96.1547 83.5129 97.442C85.7094 98.7292 87.9335 99.9731 90.1615 101.217ZM51.4666 100.52C52.5451 101.201 53.6355 101.859 54.722 102.528L58.001 104.496C60.1896 105.803 62.394 107.074 64.5945 108.366C66.7949 109.657 69.0151 110.901 71.2431 112.141C73.4711 113.38 75.6991 114.62 77.9547 115.809C75.7936 114.451 73.6246 113.14 71.4202 111.833C69.2158 110.527 67.0233 109.255 64.8267 107.964C62.6302 106.673 60.4022 105.429 58.1781 104.185L54.8361 102.331C53.7142 101.725 52.5963 101.107 51.4666 100.516V100.52ZM77.8405 100.721C80.0567 101.977 82.2651 103.256 84.4891 104.496C86.7132 105.736 88.9452 106.972 91.181 108.165C89.0199 106.807 86.851 105.492 84.6466 104.185C82.4422 102.878 80.2496 101.607 78.0531 100.316C75.8566 99.0244 73.6325 97.7844 71.4045 96.5405L68.0625 94.6865C66.9406 94.0803 65.8227 93.4662 64.6929 92.8718C65.7715 93.5567 66.8658 94.2141 67.9483 94.8833L71.2274 96.8515C73.4317 98.1544 75.6401 99.4259 77.8208 100.717L77.8405 100.721ZM76.9233 108.865C79.1474 110.105 81.3754 111.341 83.6152 112.534C81.4581 111.176 79.2852 109.861 77.0847 108.554C74.8843 107.248 72.6878 105.976 70.4912 104.685C68.2947 103.394 66.0667 102.15 63.8426 100.91L60.5006 99.0519C59.3748 98.4457 58.2608 97.8277 57.1311 97.2373C58.2096 97.9222 59.3 98.5756 60.3865 99.2488L63.6616 101.217C65.8502 102.524 68.0585 103.795 70.259 105.086C72.4594 106.378 74.6914 107.622 76.9194 108.861L76.9233 108.865Z" fill="#E0E0E0"/>
<path d="M34.646 156.204L42.4361 152.587C42.4361 152.587 41.826 145.261 36.685 147.009C31.5441 148.757 34.646 156.204 34.646 156.204Z" fill="#37474F"/>
<path d="M38.9286 155.272L37.2517 151.941L41.2432 149.635C42.5108 148.906 44.1995 148.989 46.0535 150.06C49.9899 152.335 53.1863 158.2 53.1863 163.164C53.1863 165.762 52.3124 167.593 50.9111 168.427L50.856 168.463L46.766 170.824L44.9907 167.309C41.6447 164.747 39.0585 159.696 38.9286 155.272Z" fill="#263238"/>
<path d="M34.7717 157.319C34.7717 161.598 37.1336 166.55 40.326 169.286C40.8151 169.707 41.3422 170.083 41.9006 170.408C45.837 172.687 49.0373 170.506 49.0334 165.542C49.0334 161.795 47.2108 157.528 44.6206 154.685L44.597 154.662C43.8171 153.788 42.9077 153.039 41.9006 152.442C37.9642 150.178 34.7717 152.355 34.7717 157.319Z" fill="#37474F"/>
<path d="M41.9048 155.445C39.3973 154 37.3661 155.508 37.3661 158.814C37.3661 162.121 39.3973 165.979 41.9048 167.427C44.4123 168.876 46.4435 167.364 46.4435 164.058C46.4435 160.751 44.4123 156.894 41.9048 155.445Z" fill="#455A64"/>
<path d="M41.9046 158.326C40.6016 157.578 39.5427 158.357 39.5427 160.078C39.5427 161.798 40.5977 163.794 41.9046 164.546C43.2115 165.297 44.2664 164.514 44.2664 162.798C44.2664 161.081 43.2036 159.082 41.9046 158.326Z" fill="#E0E0E0"/>
<path d="M41.1529 158.295C40.992 158.197 40.8166 158.125 40.6333 158.082C39.9838 158.259 39.5469 158.972 39.5469 160.074C39.5917 161.367 40.056 162.61 40.8695 163.617C40.9602 163.686 41.0549 163.751 41.1529 163.81C42.3102 164.475 43.2471 163.782 43.2471 162.235C43.2471 160.688 42.3102 158.964 41.1529 158.295Z" fill="#F5F5F5"/>
<path d="M34.7717 157.318C34.7717 161.597 37.1336 166.549 40.326 169.285C38.12 166.786 36.5662 163.779 35.8031 160.534C35.2008 157.673 35.4094 153.567 37.8815 152.528C40.3536 151.488 43.5736 153.677 44.601 154.673C43.821 153.799 42.9116 153.051 41.9045 152.453C37.9642 150.178 34.7717 152.354 34.7717 157.318Z" fill="#455A64"/>
<path d="M28.2218 103.716C28.2218 103.716 27.3833 128.791 27.3833 147.501C27.3848 148.878 27.7495 150.23 28.4406 151.421C29.1318 152.612 30.1249 153.599 31.3197 154.283L34.6499 156.204V155.476C34.6499 150.808 37.4448 148.528 41.1962 149.662C41.393 149.721 41.5898 149.792 41.8024 149.871C42.2782 150.059 42.7389 150.284 43.1801 150.544C47.9353 153.276 51.7654 159.909 51.7654 165.372C51.7641 165.593 51.739 165.814 51.6907 166.03L84.3629 184.881V131.421L32.2802 101.382C31.87 101.142 31.4036 101.015 30.9284 101.013C30.4531 101.011 29.9858 101.135 29.5738 101.372C29.1618 101.609 28.8198 101.95 28.5823 102.362C28.3449 102.774 28.2205 103.241 28.2218 103.716Z" fill="#E0E0E0"/>
<path d="M72.2466 134.145L86.4177 142.332C86.9141 142.656 87.3272 143.091 87.6234 143.605C87.9196 144.118 88.0904 144.693 88.1221 145.285V157.783C88.1221 158.869 87.3624 159.31 86.4177 158.767L72.2466 150.599C71.7506 150.275 71.3378 149.839 71.0417 149.326C70.7456 148.813 70.5744 148.238 70.5421 147.647V135.129C70.5421 134.042 71.3018 133.601 72.2466 134.145Z" fill="#37474F"/>
<path d="M25.73 147.245L27.3991 146.28V147.379L30.4852 149.162V153.732L29.635 154.22L25.73 151.964C25.544 151.856 25.3895 151.701 25.2818 151.515C25.174 151.328 25.1169 151.117 25.116 150.902V148.308C25.1161 148.092 25.1729 147.88 25.2807 147.694C25.3885 147.507 25.5435 147.352 25.73 147.245Z" fill="#263238"/>
<path d="M29.635 154.22L30.4853 153.728V149.162H30.4813L29.635 149.65V154.22Z" fill="#37474F"/>
<path d="M27.3992 147.379V146.28L26.0726 147.048C26.0293 147.073 25.9934 147.109 25.9685 147.153C25.9435 147.196 25.9304 147.246 25.9304 147.296C25.9304 147.346 25.9435 147.395 25.9685 147.439C25.9934 147.482 26.0293 147.519 26.0726 147.544L29.6351 149.634L30.4853 149.146L27.3992 147.379Z" fill="#455A64"/>
<path d="M122.818 198.446L117.106 195.159C114.811 191.966 111.052 188.286 106.804 189.231C93.7395 181.708 61.6892 163.25 48.451 155.633C46.16 152.39 42.4244 148.662 38.114 149.532C37.9762 149.713 37.0197 149.016 36.8937 148.981C36.567 148.78 28.021 143.891 27.4109 143.541C27.4109 141.017 27.4503 138.423 27.4857 135.821C47.707 147.457 97.5027 176.103 119.015 188.502C120.114 189.135 121.013 190.064 121.609 191.183L124.577 196.753C124.702 196.997 124.745 197.274 124.699 197.544C124.654 197.814 124.523 198.063 124.326 198.252C124.128 198.442 123.875 198.563 123.604 198.598C123.332 198.633 123.057 198.58 122.818 198.446Z" fill="#6A7282"/>
<path opacity="0.2" d="M122.818 198.447L117.106 195.16C114.811 191.967 111.052 188.287 106.805 189.231C93.7396 181.709 61.6893 163.251 48.4511 155.634C46.1404 152.367 42.3024 148.529 37.9448 149.584L36.882 148.99C36.5553 148.789 28.0093 143.9 27.3992 143.549C27.3992 141.026 27.4385 138.432 27.474 135.83C47.7071 147.458 97.5028 176.104 119.015 188.503C120.114 189.136 121.013 190.065 121.609 191.184L124.577 196.754C124.702 196.998 124.745 197.275 124.699 197.545C124.654 197.815 124.523 198.064 124.326 198.253C124.129 198.443 123.875 198.564 123.604 198.599C123.332 198.634 123.057 198.581 122.818 198.447Z" fill="black"/>
<path opacity="0.2" d="M90.5315 188.424L91.6809 189.09V135.889C91.2873 135.61 90.9173 135.338 90.5315 135.074V188.424Z" fill="black"/>
<path d="M34.1027 149.087V149.984C34.1027 150.169 33.9728 150.24 33.8114 150.15L32.2368 149.237C32.1535 149.181 32.0841 149.107 32.0342 149.02C31.9844 148.934 31.9553 148.836 31.9495 148.737V147.839C31.9495 147.654 32.0794 147.579 32.2368 147.674L33.8114 148.587C33.8955 148.642 33.9656 148.716 34.0162 148.802C34.0667 148.889 34.0964 148.987 34.1027 149.087Z" fill="white"/>
<path d="M90.5313 139.27V140.55L84.3905 137.007L28.2218 104.622C28.2218 104.031 28.2494 103.716 28.2494 103.716C28.2491 103.602 28.257 103.487 28.273 103.374L84.4023 135.731L90.5313 139.27Z" fill="#6A7282"/>
<path opacity="0.2" d="M90.5313 139.27V140.55L84.3905 137.007L28.2218 104.622C28.2218 104.031 28.2494 103.716 28.2494 103.716C28.2491 103.602 28.257 103.487 28.273 103.374L84.4023 135.731L90.5313 139.27Z" fill="black"/>
<path d="M93.8811 179.875L94.9754 180.508C95.2195 180.65 95.4202 180.508 95.4202 180.17V176.942C95.4173 176.775 95.3756 176.612 95.2984 176.464C95.2212 176.317 95.1106 176.189 94.9754 176.092L93.8811 175.462C93.637 175.32 93.4363 175.462 93.4363 175.796V179.028C93.4392 179.194 93.4809 179.357 93.5581 179.504C93.6354 179.651 93.746 179.778 93.8811 179.875Z" fill="#263238"/>
<path d="M86.9768 175.921L88.0711 176.555C88.3152 176.697 88.5159 176.555 88.5159 176.217V172.989C88.513 172.822 88.4713 172.659 88.3941 172.511C88.3169 172.363 88.2063 172.236 88.0711 172.139L86.9768 171.509C86.7327 171.367 86.532 171.509 86.532 171.843V175.075C86.5349 175.241 86.5766 175.404 86.6538 175.551C86.7311 175.698 86.8417 175.825 86.9768 175.921Z" fill="#263238"/>
<path d="M143.837 4.09072C133.318 4.93646 123.229 8.64727 114.656 14.8234C106.082 20.9996 99.3501 29.407 95.1839 39.14C91.0177 48.873 89.5755 59.5627 91.0128 70.0577C92.45 80.5526 96.7122 90.455 103.34 98.6981L97.622 114.772C97.4968 115.084 97.464 115.426 97.5276 115.756C97.5911 116.086 97.7483 116.391 97.9803 116.633C98.2122 116.876 98.5091 117.046 98.835 117.123C99.161 117.2 99.5023 117.181 99.8178 117.069L117.201 111.121C124.95 116.115 133.771 119.185 142.936 120.077C152.1 120.969 161.345 119.657 169.904 116.251C178.464 112.844 186.092 107.44 192.159 100.486C198.225 93.5326 202.555 85.2285 204.791 76.2612C207.026 67.2939 207.103 57.9212 205.014 48.9183C202.925 39.9154 198.732 31.5412 192.779 24.4885C186.827 17.4358 179.288 11.9072 170.785 8.3602C162.282 4.81319 153.06 3.34967 143.882 4.09072H143.837Z" fill="white"/>
<path d="M153.192 121.213C140.488 122.273 127.787 119.141 117.018 112.292L100.115 118.033C99.6159 118.202 99.0792 118.227 98.5667 118.104C98.0542 117.981 97.5866 117.716 97.2176 117.338C96.8486 116.96 96.5932 116.486 96.4806 115.969C96.368 115.452 96.4029 114.914 96.5812 114.416L102.151 98.8475C93.9859 88.4816 89.5054 75.6739 89.421 62.4589C89.3366 49.244 93.6531 36.3796 101.685 25.9094C109.716 15.4392 121.003 7.96366 133.751 4.67021C146.499 1.37676 159.978 2.45432 172.046 7.73172C184.114 13.0091 194.08 22.1837 200.36 33.798C206.64 45.4124 208.874 58.8004 206.707 71.8354C204.541 84.8704 198.098 96.8049 188.402 105.743C178.706 114.681 166.313 120.11 153.192 121.167V121.213ZM117.293 109.962L117.727 110.237C129.77 117.988 144.279 120.902 158.365 118.399C172.451 115.897 185.082 108.161 193.744 96.7315C202.406 85.3022 206.464 71.0175 205.11 56.7206C203.755 42.4237 197.089 29.1628 186.436 19.5775C175.783 9.99215 161.926 4.78514 147.623 4.99285C133.319 5.20056 119.618 10.8077 109.246 20.6984C98.874 30.589 92.592 44.0379 91.6502 58.3682C90.7084 72.6984 95.1759 86.8593 104.164 98.0323L104.53 98.4916L98.5597 115.186C98.5159 115.307 98.5078 115.439 98.5361 115.565C98.5645 115.691 98.6282 115.807 98.7198 115.897C98.8092 115.995 98.9255 116.063 99.0539 116.094C99.1822 116.125 99.3168 116.116 99.4403 116.07L117.293 109.962Z" fill="#E5E7EB"/>
<path d="M154.713 75.6776C154.759 75.7358 154.819 75.7826 154.886 75.8144C154.953 75.8462 155.027 75.8623 155.102 75.8614H158.064C158.233 75.8591 158.396 75.7936 158.521 75.6776C158.656 75.5671 158.749 75.4129 158.784 75.2413L159.264 72.9451H160.991C161.161 72.9428 161.324 72.8773 161.449 72.7613C161.588 72.6576 161.686 72.5067 161.723 72.3365L162.238 69.9254C162.25 69.8531 162.248 69.779 162.23 69.7079C162.212 69.6367 162.18 69.57 162.135 69.5121C162.091 69.4511 162.032 69.4022 161.964 69.3701C161.896 69.338 161.821 69.3237 161.746 69.3284H160.042L161.895 60.6369C161.905 60.5602 161.901 60.4821 161.881 60.4072C161.862 60.3324 161.827 60.2621 161.78 60.2006C161.732 60.1466 161.671 60.1042 161.604 60.0764C161.537 60.0486 161.464 60.0361 161.392 60.0399H157.538C157.378 60.0297 157.218 60.0532 157.069 60.1088C156.906 60.1957 156.756 60.3038 156.623 60.4302L148.08 68.9725C147.831 69.2369 147.664 69.5679 147.599 69.9254L147.085 72.3365C147.065 72.4088 147.062 72.4846 147.076 72.5582C147.09 72.6318 147.12 72.7013 147.165 72.7613C147.211 72.8195 147.271 72.8663 147.338 72.8981C147.405 72.9299 147.479 72.946 147.553 72.9451H155.102L154.61 75.2413C154.59 75.317 154.59 75.3962 154.608 75.4722C154.626 75.5482 154.662 75.6187 154.713 75.6776ZM152.723 69.3284L156.863 65.1606L155.982 69.3284H152.723ZM130.467 38.1217C130.252 38.2466 130.095 38.4522 130.031 38.6934C129.966 38.9345 130 39.1914 130.124 39.4076L132.171 42.9669C132.255 43.1092 132.373 43.2274 132.515 43.3099C132.658 43.3925 132.819 43.4365 132.983 43.4376C133.148 43.4405 133.311 43.3967 133.452 43.3113C133.56 43.2506 133.655 43.1689 133.73 43.0709C133.806 42.973 133.862 42.8608 133.894 42.741C133.926 42.6211 133.933 42.4961 133.917 42.3732C133.9 42.2503 133.859 42.1321 133.795 42.0254L131.748 38.4662C131.688 38.358 131.606 38.263 131.509 38.1869C131.411 38.1108 131.299 38.0551 131.18 38.023C131.061 37.9909 130.936 37.9831 130.814 38C130.691 38.017 130.574 38.0584 130.467 38.1217ZM143.779 35.171V41.4858C143.779 41.7355 143.878 41.975 144.054 42.1515C144.23 42.3281 144.469 42.4273 144.717 42.4273C144.966 42.4273 145.204 42.3281 145.38 42.1515C145.556 41.975 145.655 41.7355 145.655 41.4858V35.171C145.655 34.9213 145.556 34.6818 145.38 34.5052C145.204 34.3287 144.966 34.2295 144.717 34.2295C144.469 34.2295 144.23 34.3287 144.054 34.5052C143.878 34.6818 143.779 34.9213 143.779 35.171ZM124.909 50.3954L121.353 48.3402C121.137 48.2154 120.881 48.1816 120.641 48.2462C120.401 48.3108 120.196 48.4685 120.072 48.6847C119.95 48.9016 119.918 49.1575 119.982 49.3978C120.047 49.638 120.202 49.8436 120.415 49.9706L123.971 52.0258C124.113 52.1112 124.275 52.1549 124.44 52.1521C124.647 52.152 124.847 52.0836 125.011 51.9575C125.175 51.8313 125.293 51.6544 125.346 51.4543C125.399 51.2542 125.386 51.0419 125.307 50.8505C125.228 50.659 125.088 50.4991 124.909 50.3954ZM113.175 79.9488C113.504 79.7129 113.852 79.5055 114.216 79.3288L114.148 79.2025C110.56 72.2753 109.316 64.3642 110.602 56.6643C111.836 49.0879 115.498 42.1223 121.032 36.8243C126.497 31.6763 133.482 28.4524 140.932 27.6391C146.773 26.9551 152.691 27.8368 158.082 30.1943C163.474 32.5519 168.148 36.3013 171.627 41.061H164.148C163.914 41.0671 163.69 41.1519 163.51 41.3018C163.331 41.4516 163.206 41.6577 163.157 41.8869C163.109 42.1162 163.138 42.3552 163.241 42.5657C163.344 42.7762 163.514 42.9458 163.725 43.0473L180.754 50.7628C181.172 50.953 181.629 51.0424 182.088 51.0241C182.547 51.0057 182.995 50.88 183.397 50.657C183.799 50.434 184.144 50.1199 184.404 49.7396C184.663 49.3593 184.831 48.9234 184.894 48.4665L187.364 29.7402C187.391 29.5038 187.337 29.2651 187.211 29.0636C187.085 28.8622 186.894 28.71 186.67 28.6323C186.446 28.5547 186.202 28.5561 185.979 28.6365C185.755 28.7169 185.566 28.8713 185.442 29.0743L180.811 36.7899C177.008 31.6023 172.101 27.331 166.447 24.2865C158.328 19.9835 149.033 18.4557 139.971 19.935C131.043 21.3755 122.825 25.6961 116.561 32.2432C110.419 38.7165 106.548 47.0246 105.536 55.9065C104.494 64.6481 106.321 73.4924 110.739 81.0969C110.922 81.4069 111.117 81.7169 111.311 82.0154C111.369 81.9121 111.426 81.7973 111.494 81.6939C111.936 81.008 112.507 80.4152 113.175 79.9488ZM123.571 62.118H117.258C117.01 62.118 116.771 62.2172 116.595 62.3938C116.419 62.5703 116.32 62.8098 116.32 63.0595C116.32 63.3092 116.419 63.5487 116.595 63.7252C116.771 63.9018 117.01 64.001 117.258 64.001H123.571C123.82 64.001 124.058 63.9018 124.234 63.7252C124.41 63.5487 124.509 63.3092 124.509 63.0595C124.509 62.8098 124.41 62.5703 124.234 62.3938C124.058 62.2172 123.82 62.118 123.571 62.118ZM166.229 77.5836C166.391 77.4544 166.53 77.2992 166.641 77.1243L178.077 58.8343C178.121 58.7674 178.15 58.6916 178.162 58.6123C178.174 58.533 178.169 58.452 178.146 58.375C178.127 58.298 178.08 58.2308 178.015 58.1863C177.949 58.1417 177.87 58.1231 177.791 58.1339H174.544C174.29 58.1256 174.04 58.2023 173.834 58.3521C173.664 58.4784 173.517 58.6339 173.4 58.8113L161.963 77.1013C161.921 77.1712 161.894 77.2493 161.884 77.3305C161.874 77.4117 161.882 77.4941 161.906 77.5721C161.934 77.6476 161.986 77.7113 162.055 77.753C162.124 77.7947 162.204 77.8119 162.284 77.8017H165.474C165.751 77.8156 166.021 77.7208 166.229 77.5376V77.5836ZM190.795 60.2121C190.748 60.1539 190.689 60.1072 190.621 60.0753C190.554 60.0435 190.48 60.0275 190.406 60.0284H179.633C179.462 60.0393 179.299 60.1057 179.169 60.2175C179.039 60.3293 178.949 60.4806 178.912 60.6484L178.398 63.0365C178.38 63.1115 178.379 63.1895 178.395 63.2648C178.411 63.3402 178.443 63.4112 178.489 63.4728C178.534 63.5293 178.592 63.5744 178.657 63.6043C178.723 63.6342 178.795 63.6482 178.867 63.6451H185.351L178.032 75.1265C177.958 75.2636 177.938 75.4231 177.974 75.5743C177.974 75.758 178.157 75.8499 178.398 75.8499H181.771C181.94 75.8542 182.104 75.7924 182.229 75.6776C182.344 75.5659 182.447 75.4428 182.538 75.3102L189.834 63.8288C189.983 63.6144 190.121 63.3921 190.246 63.1628C190.335 63.0117 190.404 62.8496 190.452 62.6806L190.898 60.5795C190.906 60.5145 190.901 60.4485 190.883 60.3854C190.865 60.3223 190.835 60.2634 190.795 60.2121ZM146.41 63.3121C146.252 62.657 145.938 62.0501 145.495 61.5439C145.015 61.0002 144.421 60.569 143.757 60.281C142.971 59.9535 142.126 59.7932 141.275 59.8102C140.253 59.7885 139.234 59.9479 138.267 60.281C137.506 60.5873 136.805 61.0266 136.197 61.5784C135.659 62.0663 135.21 62.6453 134.87 63.2891C134.558 63.8892 134.32 64.5254 134.161 65.1836C134.145 65.2431 134.143 65.3059 134.157 65.3661C134.171 65.4263 134.2 65.482 134.241 65.528C134.281 65.5774 134.332 65.6167 134.389 65.6426C134.447 65.6686 134.51 65.6804 134.573 65.6773H137.341C137.536 65.6795 137.73 65.6444 137.913 65.5739C138.101 65.4913 138.255 65.3451 138.347 65.1606L138.576 64.7358C138.696 64.5306 138.846 64.3448 139.022 64.1847C139.23 63.9853 139.469 63.8223 139.731 63.7025C140.058 63.5438 140.42 63.4689 140.783 63.4843C141.12 63.4648 141.455 63.5361 141.755 63.691C141.956 63.801 142.119 63.969 142.224 64.1732C142.312 64.3477 142.359 64.5402 142.361 64.7358C142.383 64.8843 142.383 65.0351 142.361 65.1836C142.361 65.3328 142.293 65.4821 142.247 65.6543C142.199 65.8308 142.122 65.9978 142.018 66.148C141.895 66.3409 141.749 66.5182 141.584 66.6762C141.363 66.8988 141.117 67.0953 140.852 67.2617L133.212 72.0265C132.96 72.1804 132.746 72.3882 132.583 72.635C132.446 72.8573 132.349 73.1022 132.297 73.3584L131.863 75.3102C131.849 75.3843 131.852 75.4604 131.869 75.5336C131.887 75.6067 131.92 75.6754 131.966 75.7351C132.013 75.7955 132.074 75.8437 132.144 75.8756C132.213 75.9076 132.289 75.9224 132.366 75.9188H144.031C144.201 75.9188 144.365 75.853 144.489 75.7351C144.624 75.6301 144.718 75.4791 144.752 75.3102L145.266 72.9106C145.284 72.8375 145.285 72.7612 145.27 72.6875C145.254 72.6139 145.221 72.5449 145.175 72.4858C145.132 72.4257 145.076 72.3773 145.01 72.3452C144.944 72.3131 144.871 72.2982 144.797 72.3021H139.594L143.128 70.2239C143.663 69.8961 144.161 69.5112 144.614 69.0758C144.978 68.7324 145.301 68.347 145.575 67.9276C145.811 67.5392 146.006 67.1275 146.158 66.6991C146.302 66.2828 146.417 65.857 146.501 65.4247C146.659 64.7262 146.635 63.9988 146.433 63.3121H146.41ZM121.49 81.8547C121.065 81.512 120.586 81.2441 120.072 81.0625C119.481 80.849 118.858 80.744 118.23 80.7525C117.509 80.7365 116.788 80.8255 116.092 81.0165C115.526 81.1714 114.992 81.4239 114.514 81.7628C114.088 82.0694 113.73 82.4601 113.461 82.911C113.199 83.326 113.013 83.7849 112.912 84.2658C112.797 84.6613 112.764 85.0763 112.815 85.4851C112.866 85.894 113.001 86.2879 113.21 86.6425C113.78 87.3512 114.598 87.8152 115.497 87.9399L117.018 88.2843C117.378 88.3595 117.733 88.4554 118.082 88.5714C118.301 88.6389 118.504 88.7524 118.676 88.9043C118.734 88.9566 118.777 89.024 118.799 89.0989C118.821 89.1739 118.822 89.2535 118.802 89.3291C118.758 89.507 118.663 89.668 118.529 89.7924C118.395 89.9168 118.227 89.9992 118.047 90.0295C117.552 90.1677 117.04 90.2334 116.526 90.2247C116.247 90.2343 115.969 90.1954 115.703 90.1099C115.519 90.0444 115.345 89.9515 115.188 89.8343C115.08 89.7393 114.984 89.6314 114.902 89.5128C114.856 89.4349 114.803 89.3618 114.742 89.2947C114.681 89.2243 114.607 89.1659 114.525 89.1225C114.404 89.1003 114.28 89.1003 114.159 89.1225H111.883C111.783 89.1257 111.686 89.1621 111.609 89.2258C111.53 89.2958 111.474 89.3878 111.449 89.4899C111.419 89.9335 111.518 90.3762 111.734 90.7643C111.961 91.2135 112.286 91.6059 112.684 91.9125C113.129 92.2617 113.633 92.5299 114.17 92.7047C114.773 92.9163 115.408 93.0212 116.046 93.0147C117.425 93.0846 118.798 92.7749 120.014 92.1191C120.481 91.8351 120.884 91.4566 121.197 91.008C121.51 90.5593 121.726 90.0501 121.833 89.5128C121.962 89.1022 121.993 88.6669 121.923 88.2421C121.854 87.8173 121.686 87.4148 121.433 87.0673C120.778 86.3599 119.917 85.8778 118.974 85.6895C118.379 85.5747 117.887 85.4599 117.487 85.368C117.167 85.2938 116.853 85.194 116.549 85.0695C116.37 85.0072 116.211 84.8959 116.092 84.748C116.052 84.6837 116.025 84.6119 116.013 84.5369C116.001 84.4619 116.005 84.3853 116.023 84.3117C116.05 84.151 116.126 84.0027 116.24 83.8869C116.362 83.7729 116.506 83.6867 116.664 83.6343C116.839 83.5616 117.024 83.5152 117.213 83.4965C117.418 83.4851 117.624 83.4851 117.83 83.4965C118.073 83.4912 118.316 83.5221 118.551 83.5884C118.712 83.6403 118.866 83.7136 119.008 83.8065C119.103 83.8787 119.188 83.9637 119.26 84.0591C119.3 84.1168 119.346 84.1706 119.397 84.2199C119.471 84.2995 119.556 84.369 119.649 84.4265C119.763 84.4781 119.889 84.5017 120.014 84.4954H122.176C122.279 84.4928 122.376 84.4519 122.45 84.3806C122.528 84.3146 122.584 84.2265 122.611 84.128C122.63 83.7283 122.539 83.3309 122.348 82.9799C122.136 82.5529 121.845 82.1709 121.49 81.8547ZM157.412 81.0969C157.412 80.9591 157.309 80.8902 157.126 80.8902H154.839C154.658 80.8758 154.479 80.929 154.335 81.0395C154.243 81.1164 154.165 81.2098 154.107 81.3151L150.195 88.7206L149.44 81.3151C149.423 81.2139 149.38 81.1189 149.315 81.0395C149.246 80.9362 149.097 80.8902 148.869 80.8902H146.879C146.536 80.8902 146.398 81.0854 146.433 81.4873L147.634 92.0043C147.633 92.1005 147.653 92.1956 147.691 92.2835C147.73 92.3714 147.787 92.4501 147.859 92.5141C147.93 92.5782 148.014 92.6263 148.105 92.6552C148.197 92.6841 148.293 92.6931 148.388 92.6817H150.676C150.892 92.6769 151.102 92.6107 151.282 92.4908C151.462 92.3709 151.605 92.2022 151.693 92.0043L157.355 81.4873C157.407 81.3643 157.427 81.2298 157.412 81.0969ZM161.678 80.8902H159.47C159.343 80.895 159.222 80.9437 159.127 81.028C159.028 81.1096 158.959 81.2231 158.933 81.3495L156.645 92.2339C156.635 92.2882 156.637 92.344 156.651 92.3974C156.665 92.4508 156.69 92.5006 156.725 92.5432C156.76 92.5858 156.803 92.6203 156.853 92.6443C156.902 92.6682 156.956 92.681 157.011 92.6817H159.207C159.338 92.6796 159.464 92.6308 159.562 92.5439C159.658 92.466 159.723 92.356 159.745 92.2339L162.032 81.3495C162.046 81.2934 162.046 81.2348 162.032 81.1788C162.018 81.1228 161.99 81.0711 161.952 81.028C161.918 80.9894 161.875 80.9591 161.828 80.9392C161.78 80.9193 161.729 80.9104 161.678 80.9132V80.8902ZM144.157 81.9236C143.751 81.5651 143.27 81.3022 142.75 81.1543C142.16 80.9759 141.548 80.8869 140.932 80.8902H136.552C136.425 80.895 136.304 80.9437 136.208 81.028C136.109 81.1096 136.04 81.2231 136.014 81.3495L133.727 92.2339C133.717 92.2882 133.719 92.344 133.732 92.3974C133.746 92.4508 133.771 92.5006 133.806 92.5432C133.841 92.5858 133.885 92.6203 133.934 92.6443C133.984 92.6682 134.038 92.681 134.093 92.6817H136.289C136.419 92.6796 136.545 92.6308 136.643 92.5439C136.739 92.466 136.804 92.356 136.826 92.2339L137.604 88.6288H139.331L140.417 92.2339C140.459 92.3415 140.517 92.4422 140.589 92.5325C140.646 92.5904 140.717 92.634 140.794 92.6599C140.872 92.6858 140.954 92.6933 141.035 92.6817H143.15C143.251 92.6822 143.349 92.6455 143.425 92.5784C143.507 92.5116 143.564 92.4183 143.585 92.3143C143.596 92.2536 143.596 92.1913 143.585 92.1306L142.35 88.1236C143.005 87.8704 143.597 87.4788 144.088 86.9754C144.582 86.4041 144.914 85.7102 145.049 84.9662C145.2 84.3982 145.2 83.8004 145.049 83.2325C144.881 82.7268 144.571 82.2804 144.157 81.9465V81.9236ZM141.87 84.748C141.842 84.9526 141.766 85.1476 141.649 85.3173C141.532 85.4869 141.376 85.6262 141.195 85.7239C140.816 85.9157 140.395 86.0104 139.971 85.9995H138.187L138.713 83.508H140.612C141.011 83.4726 141.411 83.565 141.755 83.7721C141.885 83.899 141.972 84.064 142.003 84.2435C142.034 84.423 142.007 84.6077 141.927 84.771L141.87 84.748ZM172.542 81.9351C172.086 81.5469 171.563 81.2472 170.998 81.051C170.401 80.8338 169.77 80.7249 169.134 80.7295C168.334 80.7121 167.537 80.8325 166.778 81.0854C166.14 81.3045 165.547 81.6392 165.028 82.0728C164.567 82.4902 164.181 82.9833 163.885 83.531C163.573 84.0816 163.338 84.6727 163.187 85.2876C163.061 85.7699 162.936 86.2751 162.821 86.8032C162.707 87.3313 162.615 87.8251 162.547 88.2843C162.44 88.8742 162.479 89.4814 162.661 90.0525C162.837 90.5922 163.13 91.0862 163.519 91.4991C163.928 91.9328 164.428 92.2701 164.983 92.4865C165.612 92.7368 166.284 92.8616 166.961 92.8539C167.717 92.8606 168.47 92.7482 169.191 92.521C169.826 92.3248 170.425 92.0262 170.964 91.6369C171.949 90.9346 172.641 89.8921 172.908 88.7091C172.922 88.6639 172.924 88.6158 172.914 88.5696C172.904 88.5233 172.882 88.4804 172.851 88.4451C172.821 88.4106 172.784 88.3834 172.743 88.3655C172.701 88.3476 172.656 88.3394 172.611 88.3417H170.415C170.274 88.328 170.132 88.3646 170.015 88.4451C169.909 88.5603 169.817 88.6874 169.74 88.8239C169.654 88.9754 169.559 89.1211 169.454 89.2602C169.325 89.4282 169.171 89.5753 168.997 89.6965C168.789 89.8374 168.562 89.9458 168.322 90.018C168.012 90.1171 167.687 90.1636 167.361 90.1558C167.045 90.1649 166.73 90.1103 166.435 89.995C166.223 89.9021 166.037 89.7558 165.898 89.5702C165.76 89.3867 165.676 89.1678 165.657 88.9388C165.623 88.695 165.623 88.4477 165.657 88.2039C165.657 88.0547 165.715 87.848 165.749 87.5839C165.783 87.3199 165.852 87.0558 165.909 86.7802C165.966 86.5047 166.035 86.2406 166.103 85.9765C166.172 85.7125 166.218 85.5173 166.264 85.368C166.333 85.1101 166.437 84.8629 166.572 84.6332C166.693 84.3956 166.861 84.1848 167.064 84.0132C167.278 83.8284 167.522 83.6809 167.785 83.5769C168.104 83.4641 168.441 83.4097 168.78 83.4162C169.09 83.4052 169.401 83.4519 169.694 83.5539C169.893 83.6234 170.073 83.7373 170.221 83.8869C170.35 83.9995 170.446 84.1468 170.495 84.3117C170.541 84.455 170.579 84.6006 170.609 84.748C170.609 84.8799 170.64 85.0099 170.701 85.1269C170.701 85.2073 170.861 85.2417 171.055 85.2417H173.251C173.358 85.242 173.46 85.2009 173.537 85.1269C173.624 85.0627 173.685 84.9688 173.709 84.8628C173.821 84.3242 173.77 83.764 173.56 83.2554C173.344 82.7543 173.015 82.3102 172.599 81.958L172.542 81.9351ZM184.482 80.8902H176.659C176.533 80.895 176.411 80.9437 176.316 81.028C176.216 81.1073 176.15 81.2226 176.133 81.3495L173.846 92.2339C173.832 92.2882 173.832 92.3451 173.846 92.3992C173.86 92.4534 173.888 92.5032 173.926 92.5439C173.959 92.5883 174.002 92.624 174.052 92.648C174.102 92.672 174.157 92.6835 174.212 92.6817H182.217C182.345 92.6811 182.468 92.6319 182.56 92.5439C182.66 92.4672 182.729 92.3572 182.755 92.2339L183.132 90.4428C183.173 90.3396 183.173 90.2246 183.132 90.1213C183.099 90.077 183.056 90.0413 183.006 90.0173C182.956 89.9933 182.902 89.9817 182.846 89.9836H177.54L177.929 88.1006H182.721C182.851 88.0985 182.977 88.0497 183.075 87.9628C183.181 87.8896 183.254 87.7787 183.281 87.6528L183.658 85.8617C183.671 85.8064 183.671 85.7489 183.659 85.6934C183.648 85.6378 183.624 85.5856 183.59 85.5402C183.555 85.495 183.51 85.4588 183.458 85.4348C183.406 85.4108 183.349 85.3997 183.292 85.4025H178.501L178.878 83.5884H183.933C184.064 83.5863 184.189 83.5375 184.287 83.4506C184.394 83.373 184.467 83.2583 184.493 83.1291L184.871 81.3495C184.883 81.2941 184.884 81.2367 184.872 81.1811C184.86 81.1256 184.836 81.0734 184.802 81.028C184.768 80.9921 184.727 80.9634 184.682 80.9437C184.637 80.9239 184.588 80.9136 184.539 80.9132L184.482 80.8902ZM133.898 81.0969C133.863 81.0516 133.818 81.0155 133.766 80.9915C133.715 80.9675 133.658 80.9564 133.601 80.9591H125.79C125.663 80.9662 125.541 81.0149 125.444 81.0979C125.347 81.1808 125.28 81.2934 125.252 81.4184L122.965 92.3028C122.951 92.3571 122.952 92.4139 122.966 92.4681C122.98 92.5223 123.007 92.5721 123.045 92.6128C123.08 92.6581 123.125 92.6943 123.177 92.7182C123.229 92.7422 123.286 92.7533 123.342 92.7506H131.291C131.418 92.75 131.541 92.7008 131.634 92.6128C131.733 92.5361 131.802 92.4261 131.828 92.3028L132.217 90.5117C132.23 90.4563 132.23 90.3989 132.218 90.3434C132.206 90.2878 132.183 90.2356 132.149 90.1902C132.115 90.1459 132.072 90.1102 132.022 90.0862C131.973 90.0622 131.918 90.0506 131.863 90.0525H126.522L126.911 88.1695H131.703C131.833 88.1674 131.959 88.1186 132.057 88.0317C132.163 87.9585 132.236 87.8476 132.263 87.7217L132.652 85.9306C132.663 85.8744 132.661 85.8165 132.647 85.7609C132.634 85.7054 132.608 85.6535 132.572 85.6091C132.537 85.5639 132.492 85.5277 132.44 85.5037C132.388 85.4797 132.331 85.4686 132.274 85.4713H127.482L127.871 83.6573H133.029C133.16 83.6552 133.286 83.6063 133.384 83.5195C133.49 83.4419 133.563 83.3272 133.59 83.198L133.978 81.4184C133.995 81.3048 133.966 81.1893 133.898 81.0969Z" fill="#9AB9F0"/>
</svg>
''',
          width: 226.w,
          height: 207.h,
          errorBuilder: (context, error, stackTrace) {
            return SizedBox(width: 226.w, height: 207.h);
          },
        ),
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).maintenanceNoRequestsYet,
          style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
        ),
        8.verticalSpace,
        Text(
          AppLocalizations.of(context).maintenanceEmptyStateMessage,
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
                  builder: (_) => MaintenanceIssueDetailsScreen(
                    tenantId: widget.tenantId,
                    propertyId: widget.propertyId,
                    ownerId: widget.ownerId,
                    buildingId: widget.buildingId,
                  ),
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
              AppLocalizations.of(context).maintenanceCreateRequest,
              style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
            ),
          ),
        ),
      ],
    );
  }
}
