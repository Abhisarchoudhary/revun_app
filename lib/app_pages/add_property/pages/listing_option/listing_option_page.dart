import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/featured_services/featured_services_page.dart';
import 'package:revun/app_pages/add_property/pages/set_monthly_rent/set_monthly_rent_page.dart';

class ListingOptionPage extends StatefulWidget {
  const ListingOptionPage({super.key});

  @override
  State<ListingOptionPage> createState() => _ListingOptionPageState();
}

class _ListingOptionPageState extends State<ListingOptionPage> {
  // 0 = List on MLS (default/recommended), 1 = Book a consultation
  int _selectedOption = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyListingOption,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double gapOffset =
                    constraints.maxHeight * 0.02; // 2% additional space
                double cardHeight =
                    (constraints.maxHeight - 32.h - gapOffset) / 2;
                if (cardHeight < 270.h) cardHeight = 270.h;

                return SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        16.verticalSpace,

                        // Option 1: List on MLS & other platforms (Recommended)
                        _buildImageCard(
                          index: 0,
                          imagePath: ImagePath.listingMlsImage,
                          title:
                              AppLocalizations.of(context).addPropertyListOnMls,
                          subtitle:
                              AppLocalizations.of(
                                context,
                              ).addPropertyFastestWayToGetLive,
                          description:
                              AppLocalizations.of(
                                context,
                              ).addPropertyMlsDescription,
                          isRecommended: true,
                          height: cardHeight,
                        ),

                        16.verticalSpace,

                        // Option 2: Book a consultation
                        _buildImageCard(
                          index: 1,
                          imagePath: ImagePath.listingConsultationImage,
                          title:
                              AppLocalizations.of(
                                context,
                              ).addPropertyBookAConsultation,
                          subtitle:
                              AppLocalizations.of(
                                context,
                              ).addPropertyWantExtraGuidance,
                          description:
                              AppLocalizations.of(
                                context,
                              ).addPropertyConsultationDescription,
                          isRecommended: false,
                          height: cardHeight,
                        ),
                      ],
                    ),
                  ),
                );
              },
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
    required String description,
    required bool isRecommended,
    required double height,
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
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color:
                isSelected
                    ? AppColors
                        .primaryColor // #001D3D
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
              Image.asset(imagePath, fit: BoxFit.cover),

              // Bottom gradient overlay for text readability
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 140.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
              ),

              // Radio button (top-left)
              Positioned(
                top: 16.h,
                left: 16.w,
                child: _buildRadioButton(isSelected),
              ),

              // "Recommended" badge (top-right) — Figma CSS
              if (isRecommended)
                Positioned(
                  top: 16.h,
                  right: 16.w,
                  child: Container(
                    height: 24.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      // CSS: rgba(64,136,255,0.15) over #FFFFFF → pre-blended opaque
                      color: const Color(0xFFE2EDFF),
                      borderRadius: BorderRadius.circular(9999.r), // pill shape
                    ),
                    child: Text(
                      AppLocalizations.of(context).addPropertyRecommended,
                      style: AppTextStyleSU.semiBold12(
                        const Color(0xFF005CE6), // blue text from CSS
                        textHeight: 16 / 12,
                      ),
                    ),
                  ),
                ),

              // Text overlay (bottom)
              Positioned(
                bottom: 16.h,
                left: 16.w,
                right: 16.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                      title,
                      style: AppTextStyleSU.semiBold20(
                        Colors.white,
                        textHeight: 26 / 20,
                      ),
                    ),
                    4.verticalSpace,
                    // Subtitle (bold)
                    Text(
                      subtitle,
                      style: AppTextStyleSU.semiBold14(
                        Colors.white,
                        textHeight: 20 / 14,
                      ),
                    ),
                    2.verticalSpace,
                    // Description
                    Text(
                      description,
                      style: AppTextStyleSU.regular14(
                        Colors.white.withValues(alpha: 0.9),
                        textHeight: 20 / 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioButton(bool isSelected) {
    // Circular radio indicator matching the Figma design
    return Container(
      width: 24.w,
      height: 24.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            isSelected
                ? AppColors.primaryColor
                : Colors.white.withValues(alpha: 0.8),
        border: Border.all(
          color:
              isSelected
                  ? Colors
                      .white // CSS: 1.5px solid #FFFFFF for selected
                  : AppColors
                      .primaryColor, // CSS: 1.5px solid #001D3D for unselected
          width: 1.5,
        ),
      ),
      child:
          isSelected
              ? Center(
                child: Icon(Icons.check, color: Colors.white, size: 16.r),
              )
              : null,
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          // Next Button
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).next,
            height: 50.h,
            onPressed: () {
              final listingType = _selectedOption == 0 ? "List on MLS & other platforms" : "Book a consultation";
              context.read<AddPropertyCubit>().setListingType(listingType);

              if (_selectedOption == 1) {
                // Book a consultation → Featured Services
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FeaturedServicesPage(),
                  ),
                );
              } else {
                // List on MLS → Set Monthly Rent
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SetMonthlyRentPage(),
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
          // Progress Bar
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // 6 segments, first 3 active (this is step 3 in the flow)
    return Row(
      children: List.generate(5, (index) {
        final isActive = index < 3;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
            decoration: BoxDecoration(
              color:
                  isActive
                      ? AppColors
                          .primaryColor // #001D3D
                      : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
