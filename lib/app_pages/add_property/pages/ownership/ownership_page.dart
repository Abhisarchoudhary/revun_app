import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/app_pages/add_property/pages/company_details/company_details_page.dart';
import 'package:revun/app_pages/add_property/pages/terms_and_conditions/terms_and_conditions_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';


class OwnershipPage extends StatefulWidget {
  const OwnershipPage({super.key});

  @override
  State<OwnershipPage> createState() => _OwnershipPageState();
}

class _OwnershipPageState extends State<OwnershipPage> {
  // 0 = Personally Owned (default), 1 = Company Owned
  int _selectedOption = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyOwnershipTitle,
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
                    16.verticalSpace,

                    // Option 1: Personally Owned (selected by default)
                    _buildImageCard(
                      index: 0,
                      imagePath: ImagePath.personallyOwnedImage,
                      title: AppLocalizations.of(
                        context,
                      ).addPropertyOwnershipPersonallyOwned,
                      subtitle: AppLocalizations.of(
                        context,
                      ).addPropertyOwnershipPersonallyOwnedSubtitle,
                    ),

                    16.verticalSpace,

                    // Option 2: Company Owned
                    _buildImageCard(
                      index: 1,
                      imagePath: ImagePath.companyOwnedImage,
                      title: AppLocalizations.of(
                        context,
                      ).addPropertyOwnershipCompanyOwned,
                      subtitle: AppLocalizations.of(
                        context,
                      ).addPropertyOwnershipCompanyOwnedSubtitle,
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

  Widget _buildImageCard({
    required int index,
    required String imagePath,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedOption == index;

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
            color: isSelected
                ? AppColors.primaryColor // #001D3D
                : const Color(0xFFF3F4F6),
            width: isSelected ? 3 : 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isSelected ? 14.r : 14.5.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  isSelected ? Colors.transparent : Colors.grey,
                  isSelected ? BlendMode.dst : BlendMode.saturation,
                ),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                ),
              ),

              // Grey overlay for unselected state
              if (!isSelected)
                Container(
                  color: const Color(0xFF99A1AF).withValues(alpha: 0.7),
                ),

              // Radio button (top-left)
              Positioned(
                top: 12.h,
                left: 12.w,
                child: _buildRadioButton(isSelected),
              ),

              // Bottom overlay with title + subtitle
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.r),
                    topRight: Radius.circular(12.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Title
                          Text(
                            title,
                            style: AppTextStyleSU.semiBold18(
                              Colors.white,
                              textHeight: 22 / 18,
                            ),
                          ),
                          4.verticalSpace,
                          // Subtitle
                          Text(
                            subtitle,
                            style: AppTextStyleSU.regular14(
                              Colors.white,
                              textHeight: 17 / 14,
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
      ),
    );
  }

  Widget _buildRadioButton(bool isSelected) {
    return Container(
      width: 24.w,
      height: 24.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.24),
      ),
      child: Center(
        child: Container(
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
                    width: 12.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryColor,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          // Next Button
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).next,
            height: 50.h,
            onPressed: () {
              final ownershipName =
                  _selectedOption == 0 ? "Personally Owned" : "Company Owned";
              context.read<AddPropertyCubit>().setOwnership(ownershipName);

              if (_selectedOption == 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TermsAndConditionsPage(),
                  ),
                );
              } else {
                context.read<AddPropertyCubit>().clearCompanyDetails();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CompanyDetailsPage(),
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: AppColors.primaryColor,
            textColor: Colors.white,
          ),
          12.verticalSpace,
          // Progress bar
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // 5 segments, first 4 active
    return Row(
      children: List.generate(5, (index) {
        final isActive = index <= 3;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color: isActive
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
