import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

/// Data model for each onboarding page in the carousel.
class OnboardingPageData {
  final String title;
  final String description;
  final Widget content;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.content,
  });
}

/// A reusable onboarding overlay that shows a carousel of pages on top of
/// any screen. It persists the "seen" state via [PreferencesManager] using
/// the provided [preferencesKey].
///
/// Usage:
/// ```dart
/// FeatureOnboardingOverlay(
///   preferencesKey: 'chatOnboardingSeen',
///   pages: [ OnboardingPageData(...), ... ],
///   child: YourActualScreen(),
/// )
/// ```
class FeatureOnboardingOverlay extends StatefulWidget {
  /// The key used in SharedPreferences to track whether the user
  /// has already seen this onboarding.
  final String preferencesKey;

  /// The list of carousel pages to display.
  final List<OnboardingPageData> pages;

  /// The actual screen content shown behind the overlay.
  final Widget child;

  /// Extra bottom padding to avoid being hidden behind a bottom nav bar.
  final double bottomPadding;

  const FeatureOnboardingOverlay({
    super.key,
    required this.preferencesKey,
    required this.pages,
    required this.child,
    this.bottomPadding = 0,
  });

  @override
  State<FeatureOnboardingOverlay> createState() =>
      _FeatureOnboardingOverlayState();
}

class _FeatureOnboardingOverlayState extends State<FeatureOnboardingOverlay> {
  late bool _showOnboarding;
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();

    _showOnboarding = !PreferencesManager.getBool(widget.preferencesKey);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isLastPage => _currentPage == widget.pages.length - 1;

  void _dismiss() {
    PreferencesManager.setBool(widget.preferencesKey, true);
    setState(() {
      _showOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_showOnboarding) return widget.child;

    return Stack(
      children: [
        // widget.child,
        // Semi-transparent background
        GestureDetector(child: Container(color: Colors.white)),
        // Onboarding card
        SafeArea(
          child: Column(
            children: [
              // Top bar: back arrow + Skip
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (_currentPage > 0) {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          _dismiss();
                        }
                      },
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.black,
                        size: 20.sp,
                      ),
                    ),
                    GestureDetector(
                      onTap: _dismiss,
                      child: Text(
                        'Skip',
                        style: AppTextStyleSU.regular16(Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              // Carousel content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final page = widget.pages[index];
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        children: [
                          // Title
                          Text(
                            page.title,
                            style: AppTextStyleSU.semiBold24(
                              AppColors.primaryColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 8.h),
                          // Description
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Text(
                              page.description,
                              style: AppTextStyleSU.regular16(
                                AppColors.secondaryText,
                                textHeight: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          // Page dot indicators
                          _buildDotIndicators(),
                          SizedBox(height: 24.h),
                          // Content (e.g. preview image)
                          Expanded(child: page.content),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // "Get Started" button on the last page
        if (_isLastPage)
          Positioned(
            bottom: widget.bottomPadding,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  onPressed: _dismiss,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blueSegment,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    'Get Started',
                    style: AppTextStyleSU.semiBold18(Colors.white),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDotIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.pages.length, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: isActive ? 24.w : 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryColor : AppColors.lightText,
            borderRadius: BorderRadius.circular(4.r),
          ),
        );
      }),
    );
  }
}

/// A standalone fullscreen page that displays onboarding carousel pages.
/// Used from the Feature Guides / FAQ section to replay onboarding.
class OnboardingViewerPage extends StatefulWidget {
  final String title;
  final List<OnboardingPageData> pages;

  const OnboardingViewerPage({
    super.key,
    required this.title,
    required this.pages,
  });

  @override
  State<OnboardingViewerPage> createState() => _OnboardingViewerPageState();
}

class _OnboardingViewerPageState extends State<OnboardingViewerPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isLastPage => _currentPage == widget.pages.length - 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_currentPage > 0) {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.black,
                          size: 20.sp,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          'Close',
                          style: AppTextStyleSU.regular16(Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.pages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final page = widget.pages[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Column(
                          children: [
                            Text(
                              page.title,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 8.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Text(
                                page.description,
                                style: AppTextStyleSU.regular14(
                                  AppColors.secondaryText,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            _buildDotIndicators(),
                            SizedBox(height: 24.h),
                            Expanded(child: page.content),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            if (_isLastPage)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blueSegment,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                      child: Text(
                        'Done',
                        style: AppTextStyleSU.semiBold18(Colors.white),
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

  Widget _buildDotIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.pages.length, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: isActive ? 24.w : 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryColor : AppColors.lightText,
            borderRadius: BorderRadius.circular(4.r),
          ),
        );
      }),
    );
  }
}
