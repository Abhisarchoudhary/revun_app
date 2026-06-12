import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_investments/multi_status_request_indicator.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();

  static Route route() {
    return MaterialPageRoute(
      builder: (_) => MaintenanceScreen(),
      settings: RouteSettings(name: "/maintenance_screen"),
    );
  }
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  double requests = 0;
  int completedCount = 00;
  int pendingCount = 00;
  int cancelledCount = 00;

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.maintenanceOnboardingSeen,
      pages: _maintenanceOnboardingPages(),
      bottomPadding: 18.h,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).maintenanceTitle,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              20.verticalSpace,
              Row(
                children: [
                  // Occupancy Circle
                  SizedBox(
                    width: 160.w,
                    height: 160.h,
                    child: MultiStatusRequestIndicator(
                      data: [
                        MultiStatusData(
                          value: completedCount.toDouble(),
                          color: AppColors.primaryColor,
                        ),
                        MultiStatusData(
                          value: pendingCount.toDouble(),
                          color: AppColors.subTextColor,
                        ),
                        MultiStatusData(
                          value: cancelledCount.toDouble(),
                          color: AppColors.errorColor,
                        ),
                      ],
                      labelValue: Text(
                        (completedCount + pendingCount + cancelledCount)
                            .toInt()
                            .toString(),
                        style: AppTextStyleSU.semiBold28(AppColors.primaryText),
                      ),
                      label: AppLocalizations.of(context).maintenanceRequests,
                    ),
                  ),
                  16.horizontalSpace,
                  // Property Type Counts
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildPropertyTypeChip(
                          AppLocalizations.of(context).maintenanceCompleted,
                          completedCount,
                          isSelected: false,
                          bgColor: AppColors.primaryColor,
                        ),
                        12.verticalSpace,
                        _buildPropertyTypeChip(
                          AppLocalizations.of(context).maintenancePending,
                          pendingCount,
                          bgColor: AppColors.subTextColor,
                        ),
                        12.verticalSpace,
                        _buildPropertyTypeChip(
                          AppLocalizations.of(context).maintenanceCanceled,
                          cancelledCount,
                          bgColor: AppColors.errorColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              32.verticalSpace,
              _buildEmptyMaintenanceCard(),
              24.verticalSpace,
              _priorityLevelAndFilter(),
              56.verticalSpace,
              Center(
                child: Text(
                  AppLocalizations.of(context).maintenanceNoRequestToShow,
                  style: AppTextStyleSU.semiBold18(AppColors.activeBorderColor),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  List<OnboardingPageData> _maintenanceOnboardingPages() {
    var assetPath = 'assets/tutorial/tenant_maintenance';

    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleMaintenance,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleOverview,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).maintenanceOnboardingOverviewDesc,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleEasy,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleRequest,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleRepair,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).maintenanceOnboardingEasyRepairDesc,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleAi,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleAnalyzes,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleAllRequests,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).maintenanceOnboardingAiAnalyzesDesc,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleScope,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleOfWork,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).maintenanceOnboardingScopeOfWorkDesc,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleSchedule,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleATechnician,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).maintenanceOnboardingScheduleTechnicianDesc,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleServiceman,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleOnTheWay,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).maintenanceOnboardingServicemanOnWayDesc,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleAfterWorkIs,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).maintenanceOnboardingTitleDone,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).maintenanceOnboardingReviewPhotosDesc,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Rate',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' the Service',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).maintenanceOnboardingReviewPhotosDesc,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  Widget _buildPropertyTypeChip(
    String label,
    int count, {
    bool isSelected = false,
    required Color bgColor,
  }) {
    return Container(
      width: 169.w,
      height: 40.h,
      padding: EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color:
              isSelected ? AppColors.primaryColor : AppColors.fieldBorderColor,
          width: 1.5.w,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyleSU.regular18(
              isSelected ? Colors.white : AppColors.subTextColor,
            ),
          ),
          Spacer(),
          Container(
            width: 40.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              count > 9 ? count.toString() : "0$count",
              style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyMaintenanceCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            ImagePath.createWishlistImage,
            height: 160.h,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 0,
            width: MediaQuery.of(context).size.width,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16.r),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                child: Container(
                  height: 40.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.iconOverlayColor),
                  child: Text(
                    AppLocalizations.of(context).maintenanceAddRequest,
                    style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 60.h,
            width: 64.h,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(.5),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.textWhiteColor, width: 1.5.w),
            ),
            child: SvgPicture.asset(
              ImagePath.addIcon,
              height: 24.h,
              width: 24.h,
              fit: BoxFit.scaleDown,
              color: AppColors.textWhiteColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _priorityLevelAndFilter() => Row(
    children: [
      SizedBox(
        height: 40.h,
        child: Row(
          children: [
            Text(
              AppLocalizations.of(context).maintenancePriorityLevel,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
            4.horizontalSpace,
            SvgPicture.string(
              '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 6L8 10L4 6" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            ),
          ],
        ),
      ),
      const Spacer(),
      SizedBox(
        height: 40.h,
        width: 40.h,
        child: Center(
          child: SvgPicture.string(
            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.25 9.54113L6.895 9.54113M2.534 9.54113H0.75M2.534 9.54113C2.534 10.1193 2.76368 10.6738 3.17251 11.0826C3.58134 11.4914 4.13583 11.7211 4.714 11.7211C5.29217 11.7211 5.84666 11.4914 6.25549 11.0826C6.66432 10.6738 6.894 10.1193 6.894 9.54113C6.894 8.96295 6.66432 8.40846 6.25549 7.99963C5.84666 7.5908 5.29217 7.36112 4.714 7.36112C4.13583 7.36112 3.58134 7.5908 3.17251 7.99963C2.76368 8.40846 2.534 8.96295 2.534 9.54113ZM19.25 2.93412H13.502M13.502 2.93412C13.502 2.35582 13.2718 1.8007 12.8628 1.39178C12.4539 0.982856 11.8993 0.753124 11.321 0.753124C10.7428 0.753124 10.1883 0.983802 9.77951 1.39263C9.37068 1.80146 9.141 2.35595 9.141 2.93412M13.502 2.93412C13.502 3.51243 13.2718 4.06655 12.8628 4.47547C12.4539 4.8844 11.8993 5.11413 11.321 5.11413C10.7428 5.11413 10.1883 4.88445 9.77951 4.47562C9.37068 4.06679 9.141 3.5123 9.141 2.93412M9.141 2.93412L0.75 2.93412M19.25 16.1481L16.145 16.1481M11.784 16.1481H0.75M11.784 16.1481C11.784 16.7263 12.0137 17.2808 12.4225 17.6896C12.8313 18.0984 13.3858 18.3281 13.964 18.3281C14.2503 18.3281 14.5338 18.2717 14.7983 18.1622C15.0627 18.0526 15.3031 17.892 15.5055 17.6896C15.7079 17.4872 15.8685 17.2469 15.9781 16.9824C16.0876 16.7179 16.144 16.4344 16.144 16.1481C16.144 15.8618 16.0876 15.5784 15.9781 15.3139C15.8685 15.0494 15.7079 14.8091 15.5055 14.6066C15.3031 14.4042 15.0627 14.2436 14.7983 14.1341C14.5338 14.0245 14.2503 13.9681 13.964 13.9681C13.3858 13.9681 12.8313 14.1978 12.4225 14.6066C12.0137 15.0155 11.784 15.57 11.784 16.1481Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round"/>
</svg>
''',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
          ),
        ),
      ),
    ],
  );
}
