import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/pages/pick_date_time/pick_date_time_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/schedule_tour/schedule_tour_page.dart';

class ConfirmPaymentPage extends StatelessWidget {
  final AssessmentType assessmentType;
  final DateTime selectedDate;
  final String selectedTime;
  final bool ownerPresent;
  final String? keyLocation;
  final String? doorCode;
  final String? locationAddress;

  const ConfirmPaymentPage({
    super.key,
    required this.assessmentType,
    required this.selectedDate,
    required this.selectedTime,
    required this.ownerPresent,
    this.keyLocation,
    this.doorCode,
    this.locationAddress,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyPendingPayment,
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
                    // Title: "Select payment option"
                    _buildTitleSection(context),
                    24.verticalSpace,
                    // Hero Banner with blur
                    _buildHeroBanner(context),
                    24.verticalSpace,
                    // Payment Breakdown Card
                    _buildPaymentCard(context),
                    24.verticalSpace,
                    // Spacer for bottom info
                    SizedBox(height: 80.h),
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
          textHeight: 1.2,
        ),
        children: [
          TextSpan(
            text: AppLocalizations.of(context).addPropertySelectPaymentPrefix,
          ),
          TextSpan(
            text: AppLocalizations.of(context).addPropertySelectPaymentOption,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5),
              textHeight: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 102.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          children: [
            // Background Image
            Image.asset(
              ImagePath.addPropertyTenantPlacement,
              width: double.infinity,
              height: 102.h,
              fit: BoxFit.cover,
            ),
            // Dark overlay with blur
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
              child: Container(
                width: double.infinity,
                height: 102.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF001D3D).withValues(alpha: 0.3),
                ),
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).addPropertyTenantPlacement,
                      style: AppTextStyleSU.semiBold18(
                        Colors.white,
                        textHeight: 1.2,
                      ),
                    ),
                    8.verticalSpace,
                    Text(
                      AppLocalizations.of(context)
                          .addPropertyTenantPlacementDescription,
                      style: AppTextStyleSU.regular14(
                        Colors.white,
                        textHeight: 16 / 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFF3F4F6),
          width: 1.5,
        ),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          // Header Row
          _buildPaymentRow(
            left: l10n.addPropertyPaymentDescription,
            right: l10n.addPropertyPaymentAmount,
            isHeader: true,
          ),
          _buildDivider(),
          // Listing Package Row
          _buildPaymentRow(
            left: l10n.addPropertyListingPackage,
            right: l10n.addPropertyOneMonthRent,
            isHeader: false,
          ),
          _buildDivider(),
          // Tax Row
          _buildPaymentRow(
            left: l10n.addPropertyTaxHst,
            right: l10n.addPropertyHst,
            isHeader: false,
          ),
          _buildDivider(),
          // Total Row
          _buildTotalRow(context),
        ],
      ),
    );
  }

  Widget _buildPaymentRow({
    required String left,
    required String right,
    required bool isHeader,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            left,
            style: isHeader
                ? AppTextStyleSU.semiBold14(AppColors.primaryColor, textHeight: 1.0)
                : AppTextStyleSU.regular14(AppColors.primaryColor, textHeight: 1.0),
          ),
          Text(
            right,
            style: isHeader
                ? AppTextStyleSU.semiBold14(AppColors.primaryColor, textHeight: 1.0)
                : AppTextStyleSU.regular14(AppColors.primaryColor, textHeight: 1.0),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppLocalizations.of(context).addPropertyTotal,
            style: AppTextStyleSU.semiBold14(
              AppColors.primaryColor,
              textHeight: 1.0,
            ),
          ),
          Text(
            AppLocalizations.of(context).addPropertyOneMonthRentPlusHst,
            style: AppTextStyleSU.semiBold18(
              AppColors.primaryColor,
              textHeight: 14 / 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      color: const Color(0xFFF3F4F6),
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 42.h),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Info Box
          _buildInfoBox(context),
          16.verticalSpace,
          // Confirm Button
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).confirm,
            height: 50.h,
            onPressed: () {
              // Navigate to Schedule Tour page
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ScheduleTourPage(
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
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: AppColors.primaryColor,
            textColor: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBox(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFF3F4F6),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgIcon(
            assetPath: ImagePath.payOnce,
            width: 32.w,
            height: 32.h,
            color: AppColors.primaryColor,
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.regular14(
                      AppColors.primaryColor,
                      textHeight: 1.25,
                    ),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context)
                            .addPropertyPayablePrefix,
                      ),
                      TextSpan(
                        text: AppLocalizations.of(context)
                            .addPropertyPayableOnlyOnceTenantMovesIn,
                        style: AppTextStyleSU.semiBold14(
                          AppColors.primaryColor,
                          textHeight: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                2.verticalSpace,
                Text(
                  AppLocalizations.of(context).addPropertyFeesDueAfterPlacement,
                  style: AppTextStyleSU.regular14(
                    const Color(0xFF9AA2B0),
                    textHeight: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
