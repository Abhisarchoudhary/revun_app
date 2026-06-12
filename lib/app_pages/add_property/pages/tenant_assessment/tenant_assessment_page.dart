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
import 'package:revun/app_pages/add_property/pages/set_price/set_price_page.dart';

class TenantAssessmentPage extends StatefulWidget {
  const TenantAssessmentPage({super.key});

  @override
  State<TenantAssessmentPage> createState() => _TenantAssessmentPageState();
}

class _TenantAssessmentPageState extends State<TenantAssessmentPage> {
  // 0 = Tenant Placement, 1 = Property Assessment
  int _selectedOption = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).tenantAssessmentListingOption,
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
                    // Tenant Placement Card
                    _buildOptionCard(
                      index: 0,
                      title: AppLocalizations.of(context).tenantAssessmentTenantPlacement,
                      imagePath: ImagePath.addPropertyTenantPlacement,
                      hirePro: AppLocalizations.of(context).tenantAssessmentHireAPro,
                      priceLabel: AppLocalizations.of(context).tenantAssessmentRecommended,
                      showRecommended: true,
                      price: AppLocalizations.of(context).tenantAssessmentOneMonthsRent,
                      feature1Icon: ImagePath.mobileCamera,
                      feature1Text: AppLocalizations.of(context).tenantAssessmentPhotosVirtualToursCma,
                      feature2Icon: ImagePath.payOnce,
                      feature2Text: AppLocalizations.of(context).tenantAssessmentPayOnceTenantMovesIn,
                      feature2Bold: true,
                    ),
                    14.verticalSpace,
                    // Property Assessment Card
                    _buildOptionCard(
                      index: 1,
                      title: AppLocalizations.of(context).tenantAssessmentPropertyAssessment,
                      imagePath: ImagePath.addPropertyAssessment,
                      hirePro: AppLocalizations.of(context).tenantAssessmentHireAPro,
                      priceLabel: "",
                      showRecommended: false,
                      price: "\$149",
                      feature1Icon: ImagePath.camera,
                      feature1Text: AppLocalizations.of(context).tenantAssessmentProfessionalPhotosVideo,
                      feature2Icon: ImagePath.marketAnalysis,
                      feature2Text: AppLocalizations.of(context).tenantAssessmentComparativeMarketAnalysis,
                      feature2Bold: false,
                    ),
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

  Widget _buildOptionCard({
    required int index,
    required String title,
    required String imagePath,
    required String hirePro,
    required String priceLabel,
    required bool showRecommended,
    required String price,
    required String feature1Icon,
    required String feature1Text,
    required String feature2Icon,
    required String feature2Text,
    required bool feature2Bold,
  }) {
    final isSelected = _selectedOption == index;

    // CSS: width: 361px, height: 292px, border: 3px solid #001D3D, border-radius: 16px
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = index;
        });
      },
      child: Container(
        width: double.infinity,
        height: 292.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : const Color(0xFFF3F4F6),
            width: isSelected ? 3 : 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13.r),
          child: Stack(
            children: [
              // Background Image
              Positioned.fill(
                child: ColorFiltered(
                  colorFilter: isSelected
                      ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                      : ColorFilter.mode(
                          const Color(0xFF99A1AF).withValues(alpha: 0.5),
                          BlendMode.color,
                        ),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              
              // Grey overlay for unselected state
              if (!isSelected)
                Positioned.fill(
                  child: Container(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),

              // Title Pill at top-left - CSS: 12px from left and top
              Positioned(
                left: 12.w,
                top: 12.h,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Radio Button
                          _buildRadioButton(isSelected),
                          8.horizontalSpace,
                          // Title - CSS: font-size 18px, font-weight 700
                          Text(
                            title,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                              textHeight: 22 / 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom Info Section with blur - CSS: height 90px, backdrop-filter blur(7.5px), border-radius: 12px 12px 0px 0px
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.r),
                    topRight: Radius.circular(12.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                    child: Container(
                      height: 90.h,
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF001D3D).withValues(alpha: 0.3)
                            : const Color(0xFF001D3D).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12.r),
                          topRight: Radius.circular(12.r),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hire a Pro Row - CSS: font-size 18px, font-weight 700
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    hirePro,
                                    style: AppTextStyleSU.semiBold18(
                                      Colors.white,
                                      textHeight: 22 / 18,
                                    ),
                                  ),
                                  if (showRecommended) ...[
                                    8.horizontalSpace,
                                    // CSS: font-size 12px, italic, color: #FBBC04
                                    Text(
                                      priceLabel,
                                      style: TextStyle(
                                        fontFamily: 'Helvetica',
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12.sp,
                                        height: 14 / 12,
                                        color: const Color(0xFFFBBC04),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              // CSS: font-size 16px or 20px, font-weight 700
                              Text(
                                price,
                                style: AppTextStyleSU.semiBold16(
                                  Colors.white,
                                  textHeight: 22 / 16,
                                ),
                              ),
                            ],
                          ),
                          12.verticalSpace,
                          // Features Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildFeatureItem(
                                  feature1Icon,
                                  feature1Text,
                                  false,
                                  isSelected,
                                ),
                              ),
                              16.horizontalSpace,
                              Expanded(
                                child: _buildFeatureItem(
                                  feature2Icon,
                                  feature2Text,
                                  feature2Bold,
                                  isSelected,
                                ),
                              ),
                            ],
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
      ),
    );
  }

  Widget _buildFeatureItem(String icon, String text, bool isBold, bool isSelected) {
    final textColor = isSelected ? Colors.white : Colors.white.withValues(alpha: 0.7);
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgIcon(
          assetPath: icon,
          height: 24.h,
          width: 24.w,
          color: textColor,
        ),
        8.horizontalSpace,
        Expanded(
          child: Text(
            text,
            style: isBold
                ? AppTextStyleSU.semiBold14(textColor, textHeight: 16 / 14)
                : AppTextStyleSU.regular14(textColor, textHeight: 16 / 14),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioButton(bool isSelected) {
    // CSS: background #FFFFFF, border 1px solid #001D3D when not selected
    return Container(
      width: 21.w,
      height: 21.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: AppColors.primaryColor,
          width: 1,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 10.w,
                height: 10.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBottomSection() {
    // CSS: height 110px
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          // Two buttons: Skip (102px) and Save (243px) - CSS: gap 16px
          Row(
            children: [
              // Skip Button - CSS: width 102px, height 50px, border 1.5px solid #001D3D
              SizedBox(
                width: 102.w,
                height: 50.h,
                child: OutlinedButton(
                  onPressed: () {
                    // Navigate to Set Price page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SetPricePage(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: AppColors.primaryColor,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context).skip,
                    style: AppTextStyleSU.semiBold18(
                      AppColors.primaryColor,
                      textHeight: 16 / 18,
                    ),
                  ),
                ),
              ),
              16.horizontalSpace,
              // Save Button - CSS: width 243px, height 50px
              Expanded(
                child: AppCommonButtonContainer(
                  text: AppLocalizations.of(context).save,
                  height: 50.h,
                  onPressed: () {
                    // Navigate to Pick Date Time page with selected option
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PickDateTimePage(
                          assessmentType: _selectedOption == 0
                              ? AssessmentType.tenantPlacement
                              : AssessmentType.propertyAssessment,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  borderColor: Colors.transparent,
                  backgroundColor: AppColors.primaryColor,
                  textColor: Colors.white,
                ),
              ),
            ],
          ),
          12.verticalSpace,
          // Progress Bar - 1.5 segments active
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // CSS: First segment full + second half active
    return Row(
      children: List.generate(6, (index) {
        return Expanded(
          child: index == 1
              // Second segment - half filled
              ? Container(
                  height: 4.h,
                  margin: EdgeInsets.only(right: 5.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(4.75.r),
                              bottomLeft: Radius.circular(4.75.r),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(4.75.r),
                              bottomRight: Radius.circular(4.75.r),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Container(
                  height: 4.h,
                  margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
                  decoration: BoxDecoration(
                    color: index == 0
                        ? AppColors.primaryColor
                        : const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4.75.r),
                  ),
                ),
        );
      }),
    );
  }
}
