import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/pages/pick_date_time/pick_date_time_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/assessment_payment/assessment_payment_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class ScheduleTourPage extends StatelessWidget {
  final AssessmentType assessmentType;
  final DateTime selectedDate;
  final String selectedTime;
  final bool ownerPresent;
  final String? keyLocation;
  final String? doorCode;
  final bool isPaid; // Whether payment has been completed
  final String? locationAddress; // Address from Pin Your Property page

  const ScheduleTourPage({
    super.key,
    required this.assessmentType,
    required this.selectedDate,
    required this.selectedTime,
    required this.ownerPresent,
    this.keyLocation,
    this.doorCode,
    this.isPaid = false,
    this.locationAddress,
  });

  String _appBarTitle(BuildContext context) {
    // After payment or for tenant placement, show 'Schedule'
    return AppLocalizations.of(context).scheduleTourPropertyAssessment;
  }

  String _buttonText(BuildContext context) {
    // After payment or for tenant placement, show 'Schedule'
    if (isPaid || assessmentType == AssessmentType.tenantPlacement) {
      return AppLocalizations.of(context).scheduleTourSchedule;
    }
    return AppLocalizations.of(context).scheduleTourPayAndSchedule;
  }

  String _assessmentLabel(BuildContext context) {
    return assessmentType == AssessmentType.tenantPlacement
        ? AppLocalizations.of(context).scheduleTourTenantPlacement
        : AppLocalizations.of(context).scheduleTourPropertyAssessment;
  }

  String get _heroImage {
    return assessmentType == AssessmentType.tenantPlacement
        ? ImagePath.addPropertyTenantPlacement
        : ImagePath.addPropertyAssessment;
  }

  String get _formattedDate {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['January', 'February', 'March', 'April', 'May', 'June', 
                    'July', 'August', 'September', 'October', 'November', 'December'];
    final dayName = days[selectedDate.weekday - 1];
    final monthName = months[selectedDate.month - 1];
    return '$dayName, $monthName ${selectedDate.day}, ${selectedDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: _appBarTitle(context),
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
                    // Title
                    _buildTitleSection(context),
                    24.verticalSpace,
                    // Appointment Details
                    _buildAppointmentDetails(context),
                    24.verticalSpace,
                    // Hero Image
                    _buildHeroImage(context),
                    24.verticalSpace,
                    // Location Details
                    _buildLocationSection(context),
                    24.verticalSpace,
                    // Meeting With
                    _buildMeetingSection(context),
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

  Widget _buildTitleSection(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 1.0,
        ),
        children: [
          TextSpan(
              text: AppLocalizations.of(context).scheduleTourTitlePrefix),
          TextSpan(
            text: AppLocalizations.of(context).scheduleTourTitleHighlight,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5),
              textHeight: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // In Person - Consultation
        _buildInfoRow(
          icon: ImagePath.personIcon,
          text: AppLocalizations.of(context).scheduleTourInPersonConsultation,
        ),
        8.verticalSpace,
        // Date
        _buildInfoRow(
          icon: ImagePath.newCalendar,
          isPng: true,
          text: _formattedDate,
        ),
        8.verticalSpace,
        // Time
        _buildInfoRow(
          icon: ImagePath.clockIcon,
          text: selectedTime,
        ),
      ],
    );
  }

  Widget _buildInfoRow({required String icon, required String text, bool isPng = false}) {
    return Row(
      children: [
        isPng
            ? Image.asset(
                icon,
                width: 16.w,
                height: 16.h,
                color: AppColors.primaryColor,
              )
            : SvgIcon(
                assetPath: icon,
                width: 16.w,
                height: 16.h,
                color: AppColors.primaryColor,
              ),
        8.horizontalSpace,
        Text(
          text,
          style: AppTextStyleSU.regular18(
            AppColors.primaryColor,
            textHeight: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 256.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Stack(
          children: [
            // Background Image
            Image.asset(
              _heroImage,
              width: double.infinity,
              height: 256.h,
              fit: BoxFit.cover,
            ),
            // Bottom label with blur
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                  child: Container(
                    height: 42.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF001D3D).withValues(alpha: 0.3),
                    ),
                    child: Center(
                      child: Text(
                        _assessmentLabel(context),
                        style: AppTextStyleSU.semiBold18(
                          Colors.white,
                          textHeight: 1.0,
                        ),
                      ),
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

  Widget _buildLocationSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourLocationDetails,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        12.verticalSpace,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgIcon(
              assetPath: ImagePath.ionLocationOutline,
              width: 16.w,
              height: 16.h,
              color: AppColors.primaryColor,
            ),
            8.horizontalSpace,
            Expanded(
              child: Text(
                locationAddress ??
                    AppLocalizations.of(context).scheduleTourLocationNotSet,
                style: AppTextStyleSU.regular18(
                  AppColors.primaryColor,
                  textHeight: 24 / 18,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMeetingSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourMeetingWith,
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
            textHeight: 1.0,
          ),
        ),
        12.verticalSpace,
        Row(
          children: [
            // Avatar with verified badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                    image: const DecorationImage(
                      image: AssetImage(ImagePath.profileImage1),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: SvgIcon(
                    assetPath: ImagePath.verifiedProfileTick,
                    width: 20.w,
                    height: 20.h,
                  ),
                ),
              ],
            ),
            16.horizontalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Mark A.",
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryColor,
                    textHeight: 1.0,
                  ),
                ),
                4.verticalSpace,
                Text(
                  AppLocalizations.of(context).scheduleTourSpecialist,
                  style: AppTextStyleSU.regular14(
                    const Color(0xFF6A7282),
                    textHeight: 1.0,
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
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: AppCommonButtonContainer(
        text: _buttonText(context),
        height: 50.h,
        onPressed: () {
          if (assessmentType == AssessmentType.propertyAssessment && !isPaid) {
            // Property Assessment (unpaid) -> Go to Payment page
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AssessmentPaymentPage(
                  assessmentType: assessmentType,
                  selectedDate: selectedDate,
                  selectedTime: selectedTime,
                  ownerPresent: ownerPresent,
                  keyLocation: keyLocation,
                  doorCode: doorCode,
                  locationAddress: locationAddress,
                ),
              ),
            );
          } else {
            // Tenant Placement OR Property Assessment (already paid) -> Show success dialog
            _showSuccessDialog(context);
          }
        },
        borderRadius: BorderRadius.circular(16.r),
        borderColor: Colors.transparent,
        backgroundColor: AppColors.primaryColor,
        textColor: Colors.white,
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.4), // Lighter than default 54%
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Container(
            width: 361.w,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title: Woohoo!!!
                Text(
                  AppLocalizations.of(context).scheduleSuccessTitle,
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryColor,
                    textHeight: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
                10.verticalSpace,
                // Subtitle: Event scheduled successfully
                Text(
                  AppLocalizations.of(context).scheduleSuccessSubtitle,
                  style: AppTextStyleSU.semiBold18(
                    AppColors.primaryColor,
                    textHeight: 20 / 18,
                  ),
                  textAlign: TextAlign.center,
                ),
                12.verticalSpace,
                // House Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Image.asset(
                    _heroImage,
                    width: 120.w,
                    height: 80.h,
                    fit: BoxFit.cover,
                  ),
                ),
                16.verticalSpace,
                // Confirmation Text (bold)
                Text(
                  AppLocalizations.of(context).scheduleTourConfirmWithin24Hours,
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryColor,
                    textHeight: 20 / 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                10.verticalSpace,
                // Reminder Text with underlined date
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                      textHeight: 20 / 16,
                    ),
                    children: [
                      TextSpan(
                          text: AppLocalizations.of(context)
                              .scheduleSuccessStarting),
                      TextSpan(
                        text: _formattedDate,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                          textHeight: 20 / 16,
                        ),
                      ),
                      TextSpan(
                        text: AppLocalizations.of(context)
                            .scheduleTourReminderSuffix,
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                // Done Button
                SizedBox(
                  width: double.infinity,
                  child: AppCommonTextButton(
                    text: AppLocalizations.of(context).done,
                    height: 44.h,
                    onPressed: () {
                      // Close dialog and navigate back to home
                      Navigator.of(context).pop();
                      // TODO: Navigate to home or property list
                    },
                    borderRadius: BorderRadius.circular(16.r),
                    // borderColor: Colors.transparent,
                    // backgroundColor: Colors.white,
                    textColor: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
