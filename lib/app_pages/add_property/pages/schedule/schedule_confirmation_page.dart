import 'dart:ui';
import 'package:rypm_app/app_pages/bottom_navigation_bar_view.dart';
import 'package:rypm_app/app_pages/chat/chat_view.dart';
import 'package:rypm_app/app_pages/properties/properties_view.dart';
import 'package:rypm_app/app_pages/add_property/pages/property_dashboard/property_dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class ScheduleConfirmationPage extends StatelessWidget {
  final String callType; // 'Voice Call' or 'Video Call'
  final String callImagePath; // voice-call.png or video-call.png
  final DateTime selectedDate;
  final String selectedTime;

  const ScheduleConfirmationPage({
    super.key,
    required this.callType,
    required this.callImagePath,
    required this.selectedDate,
    required this.selectedTime,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: "Schedule",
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
                    _buildTitle(),
                    24.verticalSpace,
                    _buildInfoRows(),
                    24.verticalSpace,
                    _buildImageCard(),
                    24.verticalSpace,
                    _buildMeetingDetails(),
                    32.verticalSpace,
                    _buildMeetingWith(),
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

  Widget _buildTitle() {
    // CSS: "Almost done—just check!" with "check!" in blue
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Almost done—just ',
            style: AppTextStyleSU.semiBold24(
              AppColors.primaryColor,
              textHeight: 24 / 24,
            ),
          ),
          TextSpan(
            text: 'check!',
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
        _buildInfoRow(
          icon: Icons.person_outline,
          text: callType,
        ),
        8.verticalSpace,
        // Date row with calendar icon
        _buildInfoRow(
          icon: Icons.calendar_today_outlined,
          text: formattedDate,
        ),
        8.verticalSpace,
        // Time row with clock icon
        _buildInfoRow(
          icon: Icons.access_time_outlined,
          text: selectedTime,
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
  }) {
    // CSS: 16px icon, 18px text, 8px gap, color #001D3D
    return Row(
      children: [
        Icon(
          icon,
          size: 16.r,
          color: AppColors.primaryColor,
        ),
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

  Widget _buildMeetingDetails() {
    // CSS: "Meeting details:" bold 18px, then body text 16px
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Meeting details:',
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
              const TextSpan(
                text: "We'll contact you through the ",
              ),
              TextSpan(
                text: 'in-app chat',
                style: AppTextStyleSU.semiBold16(
                  AppColors.primaryColor,
                  textHeight: 20 / 16,
                ),
              ),
              const TextSpan(
                text: ' at the scheduled time.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMeetingWith() {
    // CSS: "Meeting with:" bold 18px, avatar + name + role
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Meeting with:',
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
                      border: Border.all(
                        color: Colors.white,
                        width: 1.5,
                      ),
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
                  'Sales Specialist',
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
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          AppCommonButtonContainer(
            text: "Schedule",
            height: 50.h,
            onPressed: () {
              _showSuccessDialog(context);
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

  void _showSuccessDialog(BuildContext context) {
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(selectedDate);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title: "Woohoo!!!"
                Text(
                  'Woohoo!!!',
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryColor,
                    textHeight: 24 / 24,
                  ),
                ),
                24.verticalSpace,

                // Subtitle: "Event scheduled successfully"
                Text(
                  'Event scheduled successfully',
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold18(
                    AppColors.primaryColor,
                    textHeight: 20 / 18,
                  ),
                ),
                24.verticalSpace,

                // Image: 134x100, border-radius 16
                ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Image.asset(
                    callImagePath,
                    width: 134.w,
                    height: 100.h,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
                24.verticalSpace,

                // Body text with bold date
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                      textHeight: 20 / 16,
                    ),
                    children: [
                      const TextSpan(text: 'Starting '),
                      TextSpan(
                        text: formattedDate,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                          textHeight: 20 / 16,
                        ),
                      ),
                      const TextSpan(
                        text:
                            ", you'll receive a push notification and a text reminder, based on your app settings.",
                      ),
                    ],
                  ),
                ),
                24.verticalSpace,

                // Buttons row: Events | Done
                Row(
                  children: [
                    // Events button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  BottomNavigationBarView(
                                    initialIndex: 4,
                                    pages: [
                                      PropertiesView(),
                                      Center(child: Text("Page in under build...")),
                                      Center(child: Text("Page in under build...")),
                                      ChatView(),
                                      PropertyDashboardPage(),
                                    ],
                                  ),
                            ),
                            (route) => false,
                          );
                        },
                        child: Container(
                          height: 50.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Events',
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                              textHeight: 18 / 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                    24.horizontalSpace,
                    // Done button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  BottomNavigationBarView(
                                    initialIndex: 4,
                                    pages: [
                                      PropertiesView(),
                                      Center(child: Text("Page in under build...")),
                                      Center(child: Text("Page in under build...")),
                                      ChatView(),
                                      PropertyDashboardPage(),
                                    ],
                                  ),
                            ),
                            (route) => false,
                          );
                        },
                        child: Container(
                          height: 50.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Done',
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                              textHeight: 18 / 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
