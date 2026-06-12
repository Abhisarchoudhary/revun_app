import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/bottom_navigation_bar_view.dart';
import 'package:revun/app_pages/chat/chat_view.dart';
import 'package:revun/app_pages/properties/properties_view.dart';
import 'package:revun/app_pages/add_property/pages/property_dashboard/property_dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'dart:developer';
import 'package:revun/utils/image_path.dart';
import 'package:revun/app_pages/add_property/pages/schedule/schedule_success_dialog.dart';

class ScheduleConfirmationPage extends StatelessWidget {
  final String callType; // 'Voice Call' or 'Video Call'
  final String callImagePath; // voice-call.png or video-call.png
  final DateTime selectedDate;
  final String selectedTime;
  final String? agentId;

  const ScheduleConfirmationPage({
    super.key,
    required this.callType,
    required this.callImagePath,
    required this.selectedDate,
    required this.selectedTime,
    this.agentId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyScheduleTitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    24.verticalSpace,
                    _buildTitle(context),
                    24.verticalSpace,
                    _buildInfoRows(),
                    24.verticalSpace,
                    _buildImageCard(),
                    24.verticalSpace,
                    _buildMeetingDetails(context),
                    32.verticalSpace,
                    _buildMeetingWith(context),
                    24.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
          _buildBottomSection(context),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    // CSS: "Almost done—just check!" with "check!" in blue
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: AppLocalizations.of(context).addPropertyAlmostDonePrefix,
            style: AppTextStyleSU.semiBold24(
              AppColors.primaryColor,
              textHeight: 24 / 24,
            ),
          ),
          TextSpan(
            text: AppLocalizations.of(context).addPropertyAlmostDoneCheck,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF005CE6),
              textHeight: 24 / 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRows() {
    // Format date: "Thursday, May 14, 2025"
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Voice/Video Call row with person icon
        _buildInfoRow(icon: Icons.person_outline, text: callType),
        8.verticalSpace,
        // Date row with calendar icon
        _buildInfoRow(icon: Icons.calendar_today_outlined, text: formattedDate),
        8.verticalSpace,
        // Time row with clock icon
        _buildInfoRow(icon: Icons.access_time_outlined, text: selectedTime),
      ],
    );
  }

  Widget _buildInfoRow({required IconData icon, required String text}) {
    // CSS: 16px icon, 18px text, 8px gap, color #001D3D
    return Row(
      children: [
        Icon(icon, size: 16.r, color: AppColors.primaryColor),
        8.horizontalSpace,
        Text(
          text,
          style: AppTextStyleSU.regular18(
            AppColors.primaryColor,
            textHeight: 18 / 18,
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard() {
    // CSS: 361x256, border-radius 24px, frosted glass label at bottom
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.r),
      child: SizedBox(
        width: double.infinity,
        height: 256.h,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image — matches the selected call type
            Image.asset(
              callImagePath,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),

            // Frosted glass label at bottom
            // CSS: height 42px, background rgba(0,29,61,0.3), backdrop-filter blur(2px)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                  child: Container(
                    height: 42.h,
                    // CSS: background rgba(0, 29, 61, 0.3)
                    color: const Color(0xFF001D3D).withValues(alpha: 0.3),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          callType,
                          style: AppTextStyleSU.semiBold18(
                            Colors.white,
                            textHeight: 18 / 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeetingDetails(BuildContext context) {
    // CSS: "Meeting details:" bold 18px, then body text 16px
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).addPropertyMeetingDetailsLabel,
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
            textHeight: 18 / 18,
          ),
        ),
        12.verticalSpace,
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular16(
              AppColors.primaryColor,
              textHeight: 20 / 16,
            ),
            children: [
              TextSpan(
                text: AppLocalizations.of(
                  context,
                ).addPropertyContactThroughPrefix,
              ),
              TextSpan(
                text: AppLocalizations.of(context).addPropertyInAppChat,
                style: AppTextStyleSU.semiBold16(
                  AppColors.primaryColor,
                  textHeight: 20 / 16,
                ),
              ),
              TextSpan(
                text: AppLocalizations.of(
                  context,
                ).addPropertyAtScheduledTimeSuffix,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMeetingWith(BuildContext context) {
    // CSS: "Meeting with:" bold 18px, avatar + name + role
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).addPropertyMeetingWithLabel,
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
            textHeight: 18 / 18,
          ),
        ),
        12.verticalSpace,
        Row(
          children: [
            // Avatar with verified badge
            SizedBox(
              width: 41.w,
              height: 41.h,
              child: Stack(
                children: [
                  // Profile image — CSS: 40x40, border 1.5px white, circular
                  Container(
                    width: 40.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                      image: const DecorationImage(
                        image: AssetImage(ImagePath.profileImageRounded),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // Verified badge — star-burst shape
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Icon(
                      Icons.verified,
                      color: const Color(0xFF0086FF),
                      size: 16.r,
                    ),
                  ),
                ],
              ),
            ),
            7.horizontalSpace,
            // Name and role
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mark A.',
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryColor,
                    textHeight: 16 / 16,
                  ),
                ),
                6.verticalSpace,
                Text(
                  AppLocalizations.of(context).addPropertySalesSpecialist,
                  style: AppTextStyleSU.regular14(
                    const Color(0xFF6A7282),
                    textHeight: 14 / 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).addPropertyScheduleButton,
            height: 50.h,
            onPressed: () async {
              try {
                // Submit full property details first
                final success = await context.read<AddPropertyCubit>().submitFullProperty();

                if (success && context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => BottomNavigationBarView(
                            initialIndex: 4,
                            pages: [
                              PropertiesView(),
                              Center(
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).addPropertyPageUnderBuild,
                                ),
                              ),
                              Center(
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).addPropertyPageUnderBuild,
                                ),
                              ),
                              ChatView(),
                              PropertyDashboardPage(),
                            ],
                            onPageLoadDialog:
                                (context) => ScheduleSuccessDialog(
                                  callImagePath: callImagePath,
                                  selectedDate: selectedDate,
                                ),
                          ),
                    ),
                  );
                }
              } catch (e) {
                log("Error scheduling property: $e");
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).addPropertySubmitFailed,
                      ),
                    ),
                  );
                }
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: AppColors.primaryColor,
            textColor: Colors.white,
          ),
          12.verticalSpace,
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // CSS: 5 segments visible (6th hidden), all 5 active
    return Row(
      children: List.generate(5, (index) {
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
