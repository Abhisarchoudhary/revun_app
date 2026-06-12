import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/property_category/property_category_page.dart';

/// Model for walkthrough card data
class WalkthroughCardData {
  final String imagePath;
  final String title;
  final String description;
  final int stepNumber;

  const WalkthroughCardData({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.stepNumber,
  });
}

class ListPropertyPage extends StatefulWidget {
  const ListPropertyPage({super.key});

  @override
  State<ListPropertyPage> createState() => _ListPropertyPageState();
}

class _ListPropertyPageState extends State<ListPropertyPage> {
  // PageController with viewportFraction for visible peek of next card (~8-10%)
  late final PageController _pageController;
  int _currentPage = 0;

  /// Walkthrough cards data with all content from Figma
  final List<WalkthroughCardData> _walkthroughCards = const [
    WalkthroughCardData(
      imagePath: 'assets/images/add_property/frame_1.png',
      title: 'Start with the basics',
      description: 'Start with the basics: type, size, rooms, and location.',
      stepNumber: 1,
    ),
    WalkthroughCardData(
      imagePath: 'assets/images/add_property/frame_2.png',
      title: 'Schedule tours your way',
      description: 'Choose slots and manage your property tours.',
      stepNumber: 2,
    ),
    WalkthroughCardData(
      imagePath: 'assets/images/add_property/frame_3.png',
      title: 'Make a great first impression',
      description: 'Show your property at its best with photos and video.',
      stepNumber: 3,
    ),
    WalkthroughCardData(
      imagePath: 'assets/images/add_property/frame_4.png',
      title: 'Go Live and Rent!',
      description: 'Set the price, hit publish, and showcase your property.',
      stepNumber: 4,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // viewportFraction 0.90 = 10% peek of next card visible
    _pageController = PageController(viewportFraction: 0.90);
    
    // Trigger draft creation immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AddPropertyCubit>().createDraftProperty();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyListAProperty,
      ),
      body: Column(
        children: [
          24.verticalSpace,
          // Title Section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _buildTitleSection(),
          ),
          24.verticalSpace,
          // Hero Carousel Card
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _walkthroughCards.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return _buildWalkthroughCard(_walkthroughCards[index]);
              },
            ),
          ),
          8.verticalSpace,
          // Page Indicators
          _buildPageIndicators(),
          32.verticalSpace,
          // Get Started Button
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _buildGetStartedButton(),
          ),
          32.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Align(
      alignment: Alignment.centerLeft,
      child: RichText(
        text: TextSpan(
          style: AppTextStyleSU.semiBold24(
            AppColors.primaryColor,
            textHeight: 1.2,
          ),
          children: [
            TextSpan(
              text: AppLocalizations.of(context).addPropertyListFastGetNoticed,
            ),
            TextSpan(
              text: AppLocalizations.of(context).addPropertyFaster,
              style: AppTextStyleSU.semiBold24(
                AppColors.blueSegment,
                textHeight: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds walkthrough card with image filling entire card and info section OVERLAPPING on top
  Widget _buildWalkthroughCard(WalkthroughCardData cardData) {
    return Padding(
      // Reduced horizontal padding - card closer to screen edges
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 12.h), // Reduced space for subtle shadow
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          // Subtle shadow matching Figma
          boxShadow: [
            // Primary shadow - reduced intensity
            BoxShadow(
              color: const Color(0xFF001D3D).withValues(alpha: 0.08),
              blurRadius: 10,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
            // Secondary shadow - lighter
            BoxShadow(
              color: const Color(0xFF001D3D).withValues(alpha: 0.04),
              blurRadius: 20,
              spreadRadius: -2,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image fills ENTIRE card (100% height and width)
              Positioned.fill(
                child: Image.asset(
                  cardData.imagePath,
                  fit: BoxFit.cover,
                ),
              ),
              // Info section OVERLAPS on top of image at bottom
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    // No border radius needed - parent ClipRRect handles all corners
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title row with step number badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Title
                          Expanded(
                            child: Text(
                              cardData.title,
                              style: TextStyle(
                                fontFamily: 'Helvetica',
                                fontWeight: FontWeight.w700,
                                fontSize: 20.sp,
                                height: 1.0,
                                color: const Color(0xFF001D3D),
                              ),
                            ),
                          ),
                          // Step number badge - aligned to right edge
                          Container(
                            width: 20.w,
                            height: 20.h,
                            margin: EdgeInsets.only(left: 8.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: Text(
                                cardData.stepNumber.toString(),
                                style: TextStyle(
                                  fontFamily: 'Helvetica',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.sp,
                                  height: 1.0,
                                  color: const Color(0xFF001D3D),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      12.verticalSpace,
                      // Description
                      Text(
                        cardData.description,
                        style: TextStyle(
                          fontFamily: 'Helvetica',
                          fontWeight: FontWeight.w400,
                          fontSize: 16.sp,
                          height: 1.25,
                          color: const Color(0xFF6A7282),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Page indicators
  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _walkthroughCards.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: index == _currentPage ? 32.w : 8.w,
          height: 8.h,
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            color: index == _currentPage
                ? const Color(0xFF005CE6)
                : const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(100.r),
          ),
        ),
      ),
    );
  }

  /// Get Started button
  Widget _buildGetStartedButton() {
    return AppCommonButtonContainer(
      text: AppLocalizations.of(context).addPropertyGetStarted,
      height: 50.h,
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PropertyCategoryPage(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16.r),
      borderColor: Colors.transparent,
      backgroundColor: AppColors.primaryColor,
      textColor: Colors.white,
    );
  }
}
