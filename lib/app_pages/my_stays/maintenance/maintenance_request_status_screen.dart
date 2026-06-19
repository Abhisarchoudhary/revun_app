import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/maintenance_service.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_rating_view.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_schedule_success_sheet.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/maintenance_request_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import 'maintenance_payment_screen.dart';
import 'maintenance_start_date_screen.dart';

class MaintenanceRequestStatusScreen extends StatefulWidget {
  final MaintenanceRequest request;

  static String name = "maintenance_request_status_screen";

  static Route route(MaintenanceRequest request) => MaterialPageRoute(
    builder: (_) => MaintenanceRequestStatusScreen(request: request),
    settings: RouteSettings(name: MaintenanceRequestStatusScreen.name),
  );

  const MaintenanceRequestStatusScreen({super.key, required this.request});

  @override
  State<MaintenanceRequestStatusScreen> createState() =>
      _MaintenanceRequestStatusScreenState();
}

class _MaintenanceRequestStatusScreenState
    extends State<MaintenanceRequestStatusScreen> {
  MaintenanceTimelineStatus get _status =>
      widget.request.timelineStatus ?? MaintenanceTimelineStatus.submitted;

  final ValueNotifier<int> _rating = ValueNotifier<int>(0);
  final ValueNotifier<bool> _isReportedIssueExpanded = ValueNotifier<bool>(
    false,
  );

  final images = [
    ImagePath.bathroomImage,
    ImagePath.bathroomImage2,
    ImagePath.bathroomImage3,
    ImagePath.tempBathroomImage1,
  ];

  final beforePhotos = [
    ImagePath.bathroomImage,
    ImagePath.bathroomImage2,
    ImagePath.bathroomImage3,
    ImagePath.tempBathroomImage1,
  ];

  final afterPhotos = [
    ImagePath.bathroomImage,
    ImagePath.bathroomImage2,
    ImagePath.bathroomImage3,
    ImagePath.tempBathroomImage1,
  ];

  @override
  void dispose() {
    _rating.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).maintenanceRequestTitle,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  12.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: _buildTimeline(
                      widget.request.timelineStatus ??
                          MaintenanceTimelineStatus.submitted,
                    ),
                  ),
                  32.verticalSpace,
                  if (_status == MaintenanceTimelineStatus.authorized ||
                      _status == MaintenanceTimelineStatus.declined ||
                      _status == MaintenanceTimelineStatus.inProgress)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _buildStatusBanner(),
                    ),
                  if (_status == MaintenanceTimelineStatus.authorized ||
                      _status == MaintenanceTimelineStatus.declined ||
                      _status == MaintenanceTimelineStatus.inProgress)
                    31.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: _buildCategoryAndPriority(),
                  ),
                  31.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Divider(
                      height: 1,
                      color: AppColors.fieldBorderColor,
                    ),
                  ),
                  24.verticalSpace,
                  if (_status == MaintenanceTimelineStatus.declined) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _buildWorkOrderUpdateCard(),
                    ),
                    24.verticalSpace,
                  ],
                  if (_status == MaintenanceTimelineStatus.inProgress)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 0, 16, 24),
                      child: _inProgressStatusCard(),
                    ),
                  if (_status != MaintenanceTimelineStatus.completed)
                    _buildScopeOfWork(),
                  if (_status == MaintenanceTimelineStatus.completed) ...[
                    16.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _buildRateService(),
                    ),
                    32.verticalSpace,
                    _buildCompletedScopeOfWork(),
                    28.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _buildClosingNotes(),
                    ),
                  ],
                  32.verticalSpace,
                  if (_status == MaintenanceTimelineStatus.inProgress ||
                      _status == MaintenanceTimelineStatus.completed) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        AppLocalizations.of(context).maintenanceTheTechnician,
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ),
                    16.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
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
                                      image: AssetImage(ImagePath.person7),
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
                          16.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Morgan J',
                                  style: AppTextStyleSU.semiBold20(
                                    AppColors.primaryText,
                                  ),
                                ),
                                2.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).maintenancePlumber,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.subTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    32.verticalSpace,
                  ],
                  if (_status == MaintenanceTimelineStatus.submitted ||
                      _status == MaintenanceTimelineStatus.declined) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _buildEstimatedTimeAndCost(),
                    ),
                    40.verticalSpace,
                  ],
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: _buildReportedIssueCard(),
                  ),
                  32.verticalSpace,
                ],
              ),
            ),
          ),
          _buildBottomCTA(context),
        ],
      ),
    );
  }

  Widget _inProgressStatusCard() => Container(
    width: 361,
    padding: const EdgeInsets.all(16),
    decoration: ShapeDecoration(
      color: const Color(0x0A005CE6),
      shape: RoundedRectangleBorder(
        side: BorderSide(width: 1.50, color: const Color(0x33005CE6)),
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        SizedBox(
          width: 329,
          child: Text(
            AppLocalizations.of(context).maintenanceWaitingForOwnerApproval,
            style: TextStyle(
              color: const Color(0xFF001D3D) /* Primary */,
              fontSize: 18,
              fontFamily: 'Helvetica',
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
          ),
        ),
        SizedBox(
          width: 329,
          child: Text(
            AppLocalizations.of(context).maintenanceInspectionSubmittedNote,
            style: TextStyle(
              color: const Color(0xFF6A7282) /* Subtext */,
              fontSize: 16,
              fontFamily: 'Helvetica',
              fontWeight: FontWeight.w400,
              height: 1.25,
            ),
          ),
        ),
        SizedBox(
          width: 329,
          child: Text(
            AppLocalizations.of(context).maintenanceAllow15MinutesNote,
            style: TextStyle(
              color: const Color(0xFF6A7282) /* Subtext */,
              fontSize: 16,
              fontFamily: 'Helvetica',
              fontWeight: FontWeight.w400,
              height: 1.25,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          height: 29,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 61.10,
            children: [
              Expanded(
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: ShapeDecoration(
                    color: Colors.white /* White */,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 10,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).maintenanceTechnicianOnSiteFor,
                              style: TextStyle(
                                color: const Color(0xFF001D3D) /* Primary */,
                                fontSize: 16,
                                fontFamily: 'Helvetica',
                                fontWeight: FontWeight.w400,
                                height: 1.38,
                              ),
                            ),
                            TextSpan(
                              text: '14:58',
                              style: TextStyle(
                                color: const Color(0xFF001D3D) /* Primary */,
                                fontSize: 16,
                                fontFamily: 'Helvetica',
                                fontWeight: FontWeight.w700,
                                height: 1.38,
                              ),
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).maintenanceMoreMinutes,
                              style: TextStyle(
                                color: const Color(0xFF001D3D) /* Primary */,
                                fontSize: 16,
                                fontFamily: 'Helvetica',
                                fontWeight: FontWeight.w400,
                                height: 1.38,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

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

  // ---------------------------------------------------------------------------
  Widget _buildStatusBanner() {
    Color statusColor = const Color(0xFF5EA500);
    String statusIcon = "";
    String statusText = "";
    switch (_status) {
      case MaintenanceTimelineStatus.authorized:
        statusColor = const Color(0xFF5EA500);
        statusIcon =
            '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.5 12L10.5 15L16.5 9M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12Z" stroke="#5EA500" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
        statusText =
            AppLocalizations.of(context).maintenanceWorkApprovedForRepair;
        break;
      case MaintenanceTimelineStatus.declined:
        statusColor = const Color(0xFFE7000B);
        statusIcon =
            '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 9L9 15M9 9L15 15M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12Z" stroke="#EB1C26" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
        statusText =
            AppLocalizations.of(context).maintenanceWorkDeclinedForRepair;
        break;
      case MaintenanceTimelineStatus.inProgress:
        statusColor = const Color(0xFFE7B506).withValues(alpha: 0.1);
        statusIcon =
            '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 22C17.5228 22 22 17.5228 22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22Z" stroke="#E8B931" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12 8V12" stroke="#E8B931" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12 16H12.01" stroke="#E8B931" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
        statusText =
            AppLocalizations.of(context).maintenanceSubmittedAwaitingApproval;
        break;
      default:
        break;
    }

    return Row(
      children: [
        Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          padding: EdgeInsets.all(8.w),
          child: SvgPicture.string(statusIcon),
        ),
        12.horizontalSpace,
        Expanded(
          child: Text(
            statusText,
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildCategoryAndPriority() {
    final priority = widget.request.priority ?? MaintenancePriority.low;
    final Color priorityColor = _getPriorityColor(priority);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          widget.request.title ?? AppLocalizations.of(context).maintenancePlumbing,
          style: AppTextStyleSU.semiBold20(AppColors.subTextColor2),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          decoration: BoxDecoration(
            color:
                widget.request.timelineStatus ==
                        MaintenanceTimelineStatus.completed
                    ? AppColors.dividerColor
                    : priorityColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(100.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.info_outline,
                color:
                    widget.request.timelineStatus ==
                            MaintenanceTimelineStatus.completed
                        ? AppColors.dividerColor
                        : priorityColor,
                size: 16.w,
              ),
              4.horizontalSpace,
              Text(
                priority.label,
                style: AppTextStyleSU.semiBold14(
                  widget.request.timelineStatus ==
                          MaintenanceTimelineStatus.completed
                      ? AppColors.activeBorderColor
                      : priorityColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getPriorityColor(MaintenancePriority priority) {
    switch (priority) {
      case MaintenancePriority.high:
        return const Color(0xFFE7000B);
      case MaintenancePriority.medium:
        return const Color(0xFFF59E0B);
      case MaintenancePriority.low:
        return const Color(0xFF22C55E);
    }
  }

  // ---------------------------------------------------------------------------
  Widget _buildWorkOrderUpdateCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).maintenanceWorkOrderUpdate,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
          ),
          12.verticalSpace,
          SizedBox(
            width: 329,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).maintenanceWorkOrderUpdatePrefix,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor,
                      textHeight: 22 / 16,
                    ),
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).maintenanceNotToApprove,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.subTextColor,
                      textHeight: 22 / 16,
                    ),
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).maintenanceWorkOrderUpdateSuffix,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor,
                      textHeight: 22 / 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
          16.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.primaryText, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                backgroundColor: Colors.white,
              ),
              child: Text(
                AppLocalizations.of(context).maintenanceRaiseDisputeTicket,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildScopeOfWork() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            AppLocalizations.of(context).maintenanceScopeOfWork,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        16.verticalSpace,
        if (_status == MaintenanceTimelineStatus.inProgress) ...[
          16.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              AppLocalizations.of(context).maintenancePlumberPhotos,
              style: AppTextStyleSU.regular18(AppColors.primaryText),
            ),
          ),
          18.verticalSpace,
          _buildPhotoRow(
              widget.request.imageUrls?.isNotEmpty == true
                  ? widget.request.imageUrls!
                  : beforePhotos),
          32.verticalSpace,
        ],
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            _status == MaintenanceTimelineStatus.submitted ||
                    _status == MaintenanceTimelineStatus.authorized ||
                    _status == MaintenanceTimelineStatus.declined
                ? AppLocalizations.of(context).maintenanceDescription
                : AppLocalizations.of(context).maintenanceIssue,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
          ),
        ),
        8.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            widget.request.description ??
                AppLocalizations.of(context).maintenanceSampleDescription,
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor,
              textHeight: 20 / 16,
            ),
          ),
        ),
        if (_status == MaintenanceTimelineStatus.inProgress) ...[
          32.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              AppLocalizations.of(context).maintenanceResolution,
              style: AppTextStyleSU.regular18(AppColors.primaryText),
            ),
          ),
          8.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              widget.request.description ??
                  AppLocalizations.of(context).maintenanceSampleResolution,
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
                textHeight: 20 / 16,
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildEstimatedTimeAndCost() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                icon:
                    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.99996 4.99935V9.99935L13.3333 11.666M18.3333 9.99935C18.3333 14.6017 14.6023 18.3327 9.99996 18.3327C5.39759 18.3327 1.66663 14.6017 1.66663 9.99935C1.66663 5.39698 5.39759 1.66602 9.99996 1.66602C14.6023 1.66602 18.3333 5.39698 18.3333 9.99935Z" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                label: AppLocalizations.of(context).maintenanceEstimatedTime,
                value: '1.5 - 2',
                unit: AppLocalizations.of(context).maintenanceHours,
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: _buildInfoCard(
                icon:
                    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30760_207956)">
<path d="M9.99805 1.66602V18.3302" stroke="#6A7282" stroke-width="1.66641" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M14.1645 4.16602H7.91549C7.14206 4.16602 6.40031 4.47326 5.85341 5.02016C5.30651 5.56706 4.99927 6.30881 4.99927 7.08224C4.99927 7.85567 5.30651 8.59743 5.85341 9.14432C6.40031 9.69122 7.14206 9.99847 7.91549 9.99847H12.0815C12.855 9.99847 13.5967 10.3057 14.1436 10.8526C14.6905 11.3995 14.9978 12.1413 14.9978 12.9147C14.9978 13.6881 14.6905 14.4299 14.1436 14.9768C13.5967 15.5237 12.855 15.8309 12.0815 15.8309H4.99927" stroke="#6A7282" stroke-width="1.66641" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30760_207956">
<rect width="19.997" height="19.997" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                label: AppLocalizations.of(context).maintenanceCost,
                value: '\$150.00',
                unit: AppLocalizations.of(context).maintenancePlusHst,
              ),
            ),
          ],
        ),
        16.verticalSpace,
        Row(
          children: [
            SvgPicture.string(
              '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30760_207965)">
<path d="M14.6644 4.66602L8.99864 10.3318L5.66581 6.999L1.33313 11.3317" stroke="#176FEB" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10.665 4.66602H14.6644V8.66541" stroke="#176FEB" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30760_207965">
<rect width="15.9976" height="15.9976" fill="white"/>
</clipPath>
</defs>
</svg>
''',
            ),
            8.horizontalSpace,
            Expanded(
              child: Text(
                AppLocalizations.of(context).maintenancePriceBasedOnArea,
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String icon,
    required String label,
    required String value,
    required String unit,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 18.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.fieldBorderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.string(icon),
          10.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                ),
                8.verticalSpace,
                Text(
                  value,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                6.horizontalSpace,
                Text(
                  unit,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
                      AppLocalizations.of(context).maintenanceReportedIssue,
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
                if ((widget.request.imageUrls?.isNotEmpty == true) || images.isNotEmpty) ...[
                  _buildIssuePhotosGrid(),
                  24.verticalSpace,
                ],
                _buildIssueAddressRow(),
                24.verticalSpace,
                Text(
                  widget.request.description ?? '',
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
                    AppLocalizations.of(context).maintenanceReadMore,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).maintenanceRequestedBy,
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
              ],
              16.verticalSpace,
              _buildRequesterInfo(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIssuePhotosGrid() {
    final photos = widget.request.imageUrls?.isNotEmpty == true
        ? widget.request.imageUrls!
        : images;
    if (photos.isEmpty) return const SizedBox.shrink();

    Widget photoWidget(String url, double height, double? width) {
      final isNetwork = url.startsWith('http');
      return ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: SizedBox(
          height: height,
          width: width,
          child: isNetwork
              ? Image.network(url, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.fieldBorderColor))
              : Image.asset(url, fit: BoxFit.cover),
        ),
      );
    }

    return Row(
      children: [
        Expanded(child: photoWidget(photos.first, 140.h, null)),
        if (photos.length > 1) ...[
          4.horizontalSpace,
          SizedBox(
            width: 80.w,
            height: 140.h,
            child: Column(
              children: [
                Expanded(child: photoWidget(photos[1], double.infinity, 80.w)),
                if (photos.length > 2) ...[
                  4.verticalSpace,
                  Stack(
                    children: [
                      photoWidget(photos[2], 54.h, 80.w),
                      if (photos.length > 3)
                        Container(
                          height: 54.h,
                          width: 80.w,
                          decoration: BoxDecoration(
                            color: AppColors.primaryText.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "+${photos.length - 3}",
                            style: AppTextStyleSU.regular18(Colors.white),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIssueAddressRow() {
    final address = widget.request.propertyAddress ?? '';
    return Row(
      children: [
        Expanded(
          child: Text(
            address,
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
                AppLocalizations.of(context).maintenanceLocation,
                style: AppTextStyleSU.regular14(AppColors.primaryText),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequesterInfo() {
    final photoUrl = widget.request.tenantProfilePhoto;
    final name = widget.request.tenantName ?? 'Tenant';
    final timeAgo = widget.request.timeAgo ?? '';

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
                    image: photoUrl != null && photoUrl.isNotEmpty
                        ? NetworkImage(photoUrl) as ImageProvider
                        : AssetImage(ImagePath.profileImage2),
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
                name,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              SizedBox(height: 2.h),
              Text(
                AppLocalizations.of(context).maintenanceTenant,
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AppLocalizations.of(context).maintenanceCreated,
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
                  timeAgo,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildCompletedScopeOfWork() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            AppLocalizations.of(context).maintenanceScopeOfWork,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
        24.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            AppLocalizations.of(context).maintenanceBefore,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
          ),
        ),
        12.verticalSpace,
        _buildPhotoRow(
            widget.request.beforePhotos?.isNotEmpty == true
                ? widget.request.beforePhotos!
                : beforePhotos),
        24.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            AppLocalizations.of(context).maintenanceAfter,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
          ),
        ),
        12.verticalSpace,
        _buildPhotoRow(
            widget.request.afterPhotos?.isNotEmpty == true
                ? widget.request.afterPhotos!
                : afterPhotos),
      ],
    );
  }

  Widget _buildPhotoRow(List<String> photos) {
    if (photos.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 112.w,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        separatorBuilder: (_, __) => 8.horizontalSpace,
        itemBuilder: (_, index) {
          final url = photos[index];
          final isNetwork = url.startsWith('http');
          return ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: SizedBox(
              width: 112.w,
              height: 112.w,
              child: isNetwork
                  ? Image.network(url, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.fieldBorderColor,
                        child: Icon(Icons.image_outlined,
                            color: AppColors.activeBorderColor, size: 32.w),
                      ))
                  : Image.asset(url, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.fieldBorderColor,
                        child: Icon(Icons.image_outlined,
                            color: AppColors.activeBorderColor, size: 32.w),
                      )),
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildClosingNotes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).maintenanceClosingNotes,
          style: AppTextStyleSU.regular18(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          widget.request.closingNotes ??
              AppLocalizations.of(context).maintenanceSampleClosingNotes,
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
            textHeight: 20 / 16,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildRateService() {
    return GestureDetector(
      onTap: () async {
        int? result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MaintenanceRatingView()),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).maintenanceRateThisService,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
          16.verticalSpace,
          ValueListenableBuilder<int>(
            valueListenable: _rating,
            builder: (context, rating, _) {
              return Row(
                children: List.generate(5, (index) {
                  return Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: SvgPicture.string(
                      index < rating
                          ? '''<svg width="46" height="44" viewBox="0 0 46 44" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M23 36.8487L34.1547 43.601C36.1974 44.8385 38.6972 43.0092 38.1596 40.6956L35.2029 27.998L45.0674 19.4432C46.8683 17.8829 45.9007 14.9237 43.5353 14.7354L30.5529 13.6325L25.4728 1.63428C24.559 -0.54476 21.441 -0.54476 20.5272 1.63428L15.4471 13.6056L2.46466 14.7085C0.099337 14.8968 -0.868297 17.856 0.932577 19.4163L10.7971 27.9711L7.84041 40.6687C7.30283 42.9823 9.80255 44.8116 11.8453 43.5741L23 36.8487Z" fill="#176FEB"/>
</svg>
'''
                          : '''<svg width="46" height="44" viewBox="0 0 46 44" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.6338 2.09863C22.1362 0.900779 23.8638 0.900779 24.3662 2.09863L24.3682 2.10254L29.4482 14.1006L29.7305 14.7666L30.4512 14.8281L43.4336 15.9307L43.4404 15.9316C44.7358 16.035 45.284 17.6673 44.2812 18.5361V18.5371L34.417 27.0918L33.8701 27.5654L34.0342 28.2705L36.9912 40.9678C37.2897 42.2546 35.9037 43.2572 34.7764 42.5742L23.6211 35.8223L23.001 35.4463L22.3809 35.8213L11.2256 42.5469L11.2236 42.5479C10.1314 43.2095 8.79712 42.2888 8.98633 41.0605L9.00879 40.9404L11.9658 28.2432L12.1299 27.5381L11.583 27.0645L1.71875 18.5098C0.715941 17.6409 1.26415 16.0077 2.55957 15.9043H2.56641L15.5488 14.8008L16.2695 14.7402L16.5518 14.0742L21.6318 2.10352L21.6338 2.09863Z" stroke="#99A1AF" stroke-width="2.4"/>
</svg>
''',
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildBottomCTA(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(color: Colors.white),
      child: SafeArea(top: false, child: _buildCTAContent(context)),
    );
  }

  /// Owner declines the request — `PATCH /maintenance/request/:id/reject`.
  Future<void> _onDecline(BuildContext context) async {
    final id = widget.request.id;
    if (id != null && id.isNotEmpty) {
      await MaintenanceService.rejectRequest(id);
    }
    if (context.mounted) Navigator.of(context).pop(true);
  }

  /// Owner approves the request — `PATCH /maintenance/request/:id/approve` —
  /// then proceeds into the scheduling + payment flow.
  Future<void> _onApproveAndSchedule(BuildContext context) async {
    final id = widget.request.id;
    if (id != null && id.isNotEmpty) {
      await MaintenanceService.approveRequest(id);
    }
    if (context.mounted) _onSchedule(context);
  }

  void _onSchedule(BuildContext context) async {
    context.read<EventSchedulingCubit>().initializeMaintenanceFlow();
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const MaintenanceStartDateScreen()),
    );
    if (result == true && context.mounted) {
      if (_status == MaintenanceTimelineStatus.submitted ||
          _status == MaintenanceTimelineStatus.declined) {
        final response = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => MaintenancePaymentScreen(
              maintenanceRequestId: widget.request.id,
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
  }

  void _makeEventAndShowDialog(BuildContext context, bool show) async {
    if (show == false) return;
    final taskId = await context.read<EventSchedulingCubit>().createEvent();
    if (taskId == null || !context.mounted) return;
    await showMaintenanceScheduleSuccessSheet(context, taskId: taskId);
  }

  Widget _buildCTAContent(BuildContext context) {
    switch (_status) {
      case MaintenanceTimelineStatus.submitted:
        return Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => _onDecline(context),
                child: Text(
                  AppLocalizations.of(context).maintenanceDecline,
                  style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
                ),
              ),
            ),
            16.horizontalSpace,
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 50.h,
                child: ElevatedButton(
                  onPressed: () => _onApproveAndSchedule(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF176FEB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    AppLocalizations.of(context).maintenanceApproveAndPay,
                    style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
                  ),
                ),
              ),
            ),
          ],
        );
      case MaintenanceTimelineStatus.authorized:
        return SizedBox(
          width: double.infinity,
          height: 50.h,
          child: ElevatedButton(
            onPressed: () => _onSchedule(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF176FEB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              elevation: 0,
            ),
            child: Text(
              AppLocalizations.of(context).maintenanceScheduleService,
              style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
            ),
          ),
        );
      case MaintenanceTimelineStatus.declined:
        return SizedBox(
          width: double.infinity,
          height: 50.h,
          child: ElevatedButton(
            onPressed: () => _onSchedule(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF176FEB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              elevation: 0,
            ),
            child: Text(
              AppLocalizations.of(context).maintenanceScheduleAndPay,
              style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
            ),
          ),
        );
      case MaintenanceTimelineStatus.inProgress:
      case MaintenanceTimelineStatus.completed:
        return SizedBox(
          width: double.infinity,
          height: 50.h,
          child: AppCommonButton(
            borderColor: AppColors.primaryColor,
            backgroundColor: Colors.transparent,
            onPressed: () {
              //todo: replace dummy id with actual after api integration
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => TaskDetailsView(
                        taskId: "d8961913-0fdc-44e0-b412-b631a3b87749",
                      ),
                ),
              );
            },
            text: AppLocalizations.of(context).maintenanceEventDetails,
            fontStyle: AppTextStyleSU.semiBold18(AppColors.primaryColor),
          ),
        );
    }
  }
}
