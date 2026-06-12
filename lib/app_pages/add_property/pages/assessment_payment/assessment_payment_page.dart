import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/pages/pick_date_time/pick_date_time_page.dart';
import 'package:revun/app_pages/add_property/pages/payment_success/payment_success_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

enum PaymentMethod { googlePay, wallet }

class AssessmentPaymentPage extends StatefulWidget {
  final AssessmentType assessmentType;
  final DateTime selectedDate;
  final String selectedTime;
  final bool ownerPresent;
  final String? keyLocation;
  final String? doorCode;
  final String? locationAddress;

  const AssessmentPaymentPage({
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
  State<AssessmentPaymentPage> createState() => _AssessmentPaymentPageState();
}

class _AssessmentPaymentPageState extends State<AssessmentPaymentPage> {
  PaymentMethod _selectedPaymentMethod = PaymentMethod.googlePay;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).assessmentPaymentTitle,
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
                    _buildTitleSection(),
                    24.verticalSpace,
                    // Hero Banner
                    _buildHeroBanner(),
                    24.verticalSpace,
                    // Payment Breakdown Card
                    _buildPaymentBreakdownCard(),
                    24.verticalSpace,
                    // Payment Method Selection
                    _buildPaymentMethodCard(),
                    24.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 1.2,
        ),
        children: [
          TextSpan(
            text: AppLocalizations.of(context).assessmentPaymentSelectPaymentPrefix,
          ),
          TextSpan(
            text: AppLocalizations.of(context).assessmentPaymentSelectPaymentOption,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5),
              textHeight: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner() {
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
            // Background Image with blur
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
              child: Image.asset(
                ImagePath.addPropertyAssessment,
                width: double.infinity,
                height: 102.h,
                fit: BoxFit.cover,
              ),
            ),
            // Dark overlay
            Container(
              width: double.infinity,
              height: 102.h,
              decoration: BoxDecoration(
                color: const Color(0xFF001D3D).withValues(alpha: 0.3),
              ),
            ),
            // Text content
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).assessmentPaymentPropertyAssessment,
                    style: AppTextStyleSU.semiBold18(
                      Colors.white,
                      textHeight: 22 / 18,
                    ),
                  ),
                  8.verticalSpace,
                  Text(
                    AppLocalizations.of(context).assessmentPaymentHeroDescription,
                    style: AppTextStyleSU.regular14(
                      Colors.white,
                      textHeight: 16 / 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentBreakdownCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFF3F4F6),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).assessmentPaymentDescription,
                style: AppTextStyleSU.semiBold14(
                  AppColors.primaryColor,
                  textHeight: 1.0,
                ),
              ),
              Text(
                AppLocalizations.of(context).assessmentPaymentAmount,
                style: AppTextStyleSU.semiBold14(
                  AppColors.primaryColor,
                  textHeight: 1.0,
                ),
              ),
            ],
          ),
          12.verticalSpace,
          _buildDivider(),
          12.verticalSpace,
          // Property Assessment Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).assessmentPaymentPropertyAssessment,
                style: AppTextStyleSU.regular14(
                  AppColors.primaryColor,
                  textHeight: 1.0,
                ),
              ),
              Text(
                "\$149.00",
                style: AppTextStyleSU.regular14(
                  AppColors.primaryColor,
                  textHeight: 1.0,
                ),
              ),
            ],
          ),
          12.verticalSpace,
          _buildDivider(),
          12.verticalSpace,
          // Tax Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).assessmentPaymentTaxLabel,
                style: AppTextStyleSU.regular14(
                  AppColors.primaryColor,
                  textHeight: 1.0,
                ),
              ),
              Text(
                "\$19.37",
                style: AppTextStyleSU.regular14(
                  AppColors.primaryColor,
                  textHeight: 1.0,
                ),
              ),
            ],
          ),
          12.verticalSpace,
          _buildDivider(),
          12.verticalSpace,
          // Total Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).assessmentPaymentTotal,
                style: AppTextStyleSU.semiBold14(
                  AppColors.primaryColor,
                  textHeight: 1.0,
                ),
              ),
              Text(
                "\$168.37",
                style: AppTextStyleSU.semiBold18(
                  AppColors.primaryColor,
                  textHeight: 14 / 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: double.infinity,
      height: 1,
      color: const Color(0xFFF3F4F6),
    );
  }

  Widget _buildPaymentMethodCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFF3F4F6),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            AppLocalizations.of(context).assessmentPaymentChooseMethod,
            style: AppTextStyleSU.semiBold14(
              AppColors.primaryColor,
              textHeight: 1.0,
            ),
          ),
          12.verticalSpace,
          _buildDivider(),
          12.verticalSpace,
          // Google Pay Option
          _buildPaymentOption(
            method: PaymentMethod.googlePay,
            child: Row(
              children: [
                SvgIcon(
                  assetPath: ImagePath.googlePaySvg,
                  height: 24.h,
                ),
                const Spacer(),
                Text(
                  AppLocalizations.of(context).assessmentPaymentRecommended,
                  style: AppTextStyleSU.regular12(
                    AppColors.primaryColor,
                    textHeight: 14 / 12,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          12.verticalSpace,
          _buildDivider(),
          12.verticalSpace,
          // Wallet Option
          _buildPaymentOption(
            method: PaymentMethod.wallet,
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 24.sp,
                  color: AppColors.primaryColor,
                ),
                8.horizontalSpace,
                Text(
                  AppLocalizations.of(context).assessmentPaymentWallet,
                  style: AppTextStyleSU.regular18(
                    AppColors.primaryColor,
                    textHeight: 20 / 18,
                  ),
                ),
                const Spacer(),
                // Card logos
                _buildCardLogos(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required PaymentMethod method,
    required Widget child,
  }) {
    final isSelected = _selectedPaymentMethod == method;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = method;
        });
      },
      child: Row(
        children: [
          // Radio button
          Container(
            width: 20.w,
            height: 20.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF99A1AF),
                width: 1.5,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 10.w,
                      height: 10.h,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  )
                : null,
          ),
          12.horizontalSpace,
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildCardLogos() {
    return Row(
      children: [
        SvgIcon(
          assetPath: ImagePath.visaCardSvg,
          height: 24.h,
        ),
        // Other card logos removed - can be added when assets are available
      ],
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: AppCommonButtonContainer(
        text: AppLocalizations.of(context).assessmentPaymentCompletePayment,
        height: 50.h,
        onPressed: () {
          // Navigate to Payment Success page (auto-redirects to Schedule Tour after 3 seconds)
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentSuccessPage(
                assessmentType: widget.assessmentType,
                selectedDate: widget.selectedDate,
                selectedTime: widget.selectedTime,
                ownerPresent: widget.ownerPresent,
                keyLocation: widget.keyLocation,
                doorCode: widget.doorCode,
                locationAddress: widget.locationAddress,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16.r),
        borderColor: Colors.transparent,
        backgroundColor: AppColors.primaryColor,
        textColor: Colors.white,
      ),
    );
  }
}
