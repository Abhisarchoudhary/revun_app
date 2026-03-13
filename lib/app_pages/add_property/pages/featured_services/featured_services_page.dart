import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/pages/schedule/schedule_page.dart';

class FeaturedServicesPage extends StatefulWidget {
  const FeaturedServicesPage({super.key});

  @override
  State<FeaturedServicesPage> createState() => _FeaturedServicesPageState();
}

class _FeaturedServicesPageState extends State<FeaturedServicesPage> {
  // Multi-select: track selected indices
  final Set<int> _selectedServices = {};

  // Service data
  static const List<_ServiceItem> _services = [
    _ServiceItem(
      title: 'Tenant Placement',
      description: 'MLS & multi-platform listing to attract the right tenant.',
      imagePath: ImagePath.serviceTenantPlacement,
      badgeText: 'Popular',
      badgeType: _BadgeType.popular,
    ),
    _ServiceItem(
      title: 'Property Management',
      description: 'We manage rent, maintenance, and daily operations.',
      imagePath: ImagePath.servicePropertyManagement,
      badgeText: 'Recommended',
      badgeType: _BadgeType.recommended,
    ),
    _ServiceItem(
      title: 'Property Sale',
      description: 'Full-service MLS listing and brokerage support.',
      imagePath: ImagePath.servicePropertySale,
      badgeText: null,
      badgeType: _BadgeType.none,
    ),
  ];

  bool get _isFormValid => _selectedServices.isNotEmpty;

  void _toggleService(int index) {
    setState(() {
      if (_selectedServices.contains(index)) {
        _selectedServices.remove(index);
      } else {
        _selectedServices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: "Services",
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
                    12.verticalSpace,
                    _buildSubtitle(),
                    16.verticalSpace,

                    // Service cards
                    ...List.generate(_services.length, (index) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: _buildServiceCard(
                          index: index,
                          service: _services[index],
                        ),
                      );
                    }),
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

  Widget _buildTitle() {
    // "Featured" in dark, "Services" in blue
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Featured ',
            style: AppTextStyleSU.semiBold24(
              AppColors.primaryColor,
              textHeight: 32 / 24,
            ),
          ),
          TextSpan(
            text: 'Services',
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF005CE6),
              textHeight: 32 / 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      "Select one or more services you'd like help with.\nThis helps us assign the right specialist.",
      style: AppTextStyleSU.regular16(
        const Color(0xFF99A1AF),
        textHeight: 22 / 16,
      ),
    );
  }

  Widget _buildServiceCard({
    required int index,
    required _ServiceItem service,
  }) {
    final isSelected = _selectedServices.contains(index);

    return GestureDetector(
      onTap: () => _toggleService(index),
      child: Container(
        width: double.infinity,
        height: 160.h,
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
          borderRadius: BorderRadius.circular(isSelected ? 13.r : 14.5.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              Image.asset(
                service.imagePath,
                fit: BoxFit.cover,
              ),

              // CSS: linear-gradient(359.83deg, rgba(0,0,0,0.7) 0.14%, rgba(0,0,0,0.3) 21.02%, rgba(0,0,0,0.2) 41.9%)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      stops: const [0.0, 0.21, 0.42, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.7),
                        Colors.black.withValues(alpha: 0.3),
                        Colors.black.withValues(alpha: 0.2),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Plus/Check button (top-left)
              Positioned(
                top: 16.h,
                left: 16.w,
                child: _buildToggleIcon(isSelected),
              ),

              // Badge (top-right)
              if (service.badgeText != null)
                Positioned(
                  top: 16.h,
                  right: 16.w,
                  child: _buildBadge(service.badgeText!, service.badgeType),
                ),

              // Text overlay (bottom)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title row
                    Padding(
                      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 4.h),
                      child: Text(
                        service.title,
                        style: AppTextStyleSU.semiBold20(
                          Colors.white,
                          textHeight: 24 / 20,
                        ),
                      ),
                    ),
                    // Frosted glass description bar
                    ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                          color: Colors.black.withValues(alpha: 0.15),
                          child: Text(
                            service.description,
                            style: AppTextStyleSU.regular14(
                              Colors.white.withValues(alpha: 0.9),
                              textHeight: 18 / 14,
                            ),
                          ),
                        ),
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

  Widget _buildToggleIcon(bool isSelected) {
    if (isSelected) {
      // Selected: white circle with translucent dark border + navy check
      return Container(
        width: 32.w,
        height: 32.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.75),
            width: 4,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            Icons.check,
            color: AppColors.primaryColor,
            size: 18.r,
          ),
        ),
      );
    }

    // Unselected: white outer circle → dark navy inner circle → white plus
    return Container(
      width: 32.w,
      height: 32.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 22.w,
          height: 22.h,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryColor,
          ),
          child: Center(
            child: Icon(
              Icons.add,
              color: Colors.white,
              size: 14.r,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, _BadgeType type) {
    Color bgColor;
    Color textColor;

    switch (type) {
      case _BadgeType.popular:
        // Red-tinted badge
        bgColor = const Color(0xFFFDE2E2); // light red/pink
        textColor = const Color(0xFFE53535); // red text
        break;
      case _BadgeType.recommended:
        // Blue-tinted badge (same as listing option page)
        bgColor = const Color(0xFFE2EDFF);
        textColor = const Color(0xFF005CE6);
        break;
      case _BadgeType.none:
        bgColor = Colors.transparent;
        textColor = Colors.transparent;
        break;
    }

    return Container(
      height: 24.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(9999.r), // pill
      ),
      child: Text(
        text,
        style: AppTextStyleSU.semiBold12(
          textColor,
          textHeight: 16 / 12,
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
          AppCommonButtonContainer(
            text: "Next",
            height: 50.h,
            onPressed: _isFormValid
                ? () {
                    // Collect selected titles and join with comma
                    final selectedTitles = _selectedServices.map((idx) => _services[idx].title).toList();
                    final formattedString = selectedTitles.join(', ');

                    context.read<AddPropertyCubit>().setFeaturedService(formattedString);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SchedulePage(),
                      ),
                    );
                  }
                : () {},
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: _isFormValid
                ? AppColors.primaryColor
                : const Color(0xFFE5E7EB),
            textColor: _isFormValid
                ? Colors.white
                : const Color(0xFF9AA2B0),
          ),
          12.verticalSpace,
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // 6 segments, first 4 active
    return Row(
      children: List.generate(5, (index) {
        final isActive = index < 4;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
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

// Data class for service items
class _ServiceItem {
  final String title;
  final String description;
  final String imagePath;
  final String? badgeText;
  final _BadgeType badgeType;

  const _ServiceItem({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.badgeText,
    required this.badgeType,
  });
}

enum _BadgeType { popular, recommended, none }
