import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/app_pages/add_property/pages/tenant_assessment/tenant_assessment_page.dart';
import 'package:revun/app_pages/add_property/pages/work_in_progress/work_in_progress_page.dart';

class RentManagePage extends StatefulWidget {
  const RentManagePage({super.key});

  @override
  State<RentManagePage> createState() => _RentManagePageState();
}

class _RentManagePageState extends State<RentManagePage> {
  // 0 = Rent, 1 = Manage, null = none selected
  int? _selectedOption;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyListingPurpose,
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
                    _buildTitleSection(),
                    16.verticalSpace, // gap: 16px from CSS
                    _buildSubtitle(),
                    16.verticalSpace,
                    // Rent Option
                    _buildOptionCard(
                      index: 0,
                      title: AppLocalizations.of(context).addPropertyRent,
                      subtitle:
                          AppLocalizations.of(context).addPropertyRentSubtitle,
                    ),
                    16.verticalSpace,
                    // Manage Option
                    _buildOptionCard(
                      index: 1,
                      title: AppLocalizations.of(context).addPropertyManage,
                      subtitle: AppLocalizations.of(
                        context,
                      ).addPropertyManageSubtitle,
                    ),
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
    // Figma: font-size: 24px, font-weight: 700, line-height: 32px, color: #001D3D
    return Text(
      AppLocalizations.of(context).addPropertyRentUnitTodayQuestion,
      style: AppTextStyleSU.semiBold24(
        AppColors.primaryColor, // #001D3D - all same color as per Figma
        textHeight: 1.2, // 120% as per Figma
      ),
    );
  }

  Widget _buildSubtitle() {
    // Figma: font-size: 16px, font-weight: 400, color: #99A1AF
    return Text(
      AppLocalizations.of(context).addPropertyRentOrManagePrompt,
      style: AppTextStyleSU.regular16(
        const Color(0xFF99A1AF),
        textHeight: 16 / 16,
      ),
    );
  }

  Widget _buildOptionCard({
    required int index,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedOption == index;

    // CSS specs:
    // Selected: background #F9FAFB, border 2px solid #001D3D, border-radius 16px
    // Unselected: border 1.5px solid #F3F4F6, border-radius 16px
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = index;
        });
      },
      child: Container(
        width: double.infinity,
        height: 56.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF9FAFB) : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryColor // #001D3D
                : const Color(0xFFF3F4F6),
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            // Radio Button
            _buildRadioButton(isSelected),
            8.horizontalSpace, // gap: 8px for selected, 10px for unselected (using 8)
            // Text
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: title,
                      style: isSelected
                          ? AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                              textHeight: 16 / 16,
                            )
                          : AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                              textHeight: 16 / 16,
                            ),
                    ),
                    TextSpan(
                      text: subtitle,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryColor,
                        textHeight: 16 / 16,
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

  Widget _buildRadioButton(bool isSelected) {
    // CSS: 20x20, border-radius 12px (circular)
    return Container(
      width: 20.w,
      height: 20.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryColor, // #001D3D
          width: 1.5,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 10.w,
                height: 10.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor, // #001D3D
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBottomSection() {
    // CSS: height: 110px, background: #FFFFFF
    final isValid = _selectedOption != null;

    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          // Save Button - CSS: height 50px, border-radius 16px
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).save,
            height: 50.h,
            onPressed: () {
              if (isValid) {
                if (_selectedOption == 0) {
                  // Rent option - Navigate to Tenant Assessment
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TenantAssessmentPage(),
                    ),
                  );
                } else if (_selectedOption == 1) {
                  // Manage option - Work in Progress
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WorkInProgressPage(
                        title: AppLocalizations.of(
                          context,
                        ).addPropertyPropertyManagement,
                      ),
                    ),
                  );
                }
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: isValid
                ? AppColors.primaryColor // #001D3D
                : const Color(0xFFE5E7EB),
            textColor: isValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          12.verticalSpace,
          // Progress Bar - CSS: 6 segments, gap 5px
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // Figma CSS: First segment full active, second half active (1.5 total)
    // Active segments: #001D3D, Inactive: #E5E7EB
    return Row(
      children: List.generate(6, (index) {
        return Expanded(
          child: index == 1
              // Second segment - show half filled
              ? Container(
                  height: 4.h,
                  margin: EdgeInsets.only(right: 5.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor, // #001D3D - left half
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
                            color: const Color(0xFFE5E7EB), // right half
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
              // Other segments - full color
              : Container(
                  height: 4.h,
                  margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
                  decoration: BoxDecoration(
                    color: index == 0
                        ? AppColors.primaryColor // #001D3D - first segment active
                        : const Color(0xFFE5E7EB), // Inactive
                    borderRadius: BorderRadius.circular(4.75.r),
                  ),
                ),
        );
      }),
    );
  }
}
