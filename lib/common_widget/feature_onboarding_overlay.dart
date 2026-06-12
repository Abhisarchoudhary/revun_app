import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Data model for each onboarding page in the carousel.
class OnboardingPageData {
  final Widget title;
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

  /// Label for the final-page CTA button. Defaults to 'Get Started'.
  final String ctaText;

  /// Action for the final-page CTA. When null, the button just dismisses the
  /// onboarding (default behaviour). Override e.g. to route a guest to login.
  final VoidCallback? onCtaPressed;

  /// When false the onboarding always shows and cannot be dismissed by Skip or
  /// the back button — it stays until the CTA action removes it (e.g. a guest
  /// signing in). Skip then just jumps to the last page. Defaults to true.
  final bool allowDismiss;

  const FeatureOnboardingOverlay({
    super.key,
    required this.preferencesKey,
    required this.pages,
    required this.child,
    this.bottomPadding = 0,
    this.ctaText = 'Get Started',
    this.onCtaPressed,
    this.allowDismiss = true,
  });

  @override
  State<FeatureOnboardingOverlay> createState() =>
      _FeatureOnboardingOverlayState();
}

class _FeatureOnboardingOverlayState extends State<FeatureOnboardingOverlay> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentPage = ValueNotifier<int>(0);

  /// Inserted into the root [Overlay] so the onboarding renders above
  /// everything — including a parent shell's bottom navigation bar — on every
  /// screen that uses this widget.
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    final shouldShow =
        widget.allowDismiss
            ? !PreferencesManager.getBool(widget.preferencesKey)
            : true;
    if (shouldShow) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _insertOverlay();
      });
    }
  }

  void _insertOverlay() {
    if (_overlayEntry != null) return;
    _overlayEntry = OverlayEntry(builder: (_) => _buildOverlayContent());
    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeOverlay();
    _pageController.dispose();
    _currentPage.dispose();
    super.dispose();
  }

  void _dismiss() {
    PreferencesManager.setBool(widget.preferencesKey, true);
    _removeOverlay();
  }

  void _onCta() {
    if (widget.onCtaPressed != null) {
      // Remove first — the root overlay would otherwise float above whatever
      // the CTA navigates to (e.g. a login screen).
      _removeOverlay();
      widget.onCtaPressed!();
    } else {
      _dismiss();
    }
  }

  void _skipToEnd() {
    _pageController.animateToPage(
      widget.pages.length - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;

  Widget _buildOverlayContent() {
    return Material(
      color: Colors.white,
      child: Stack(
          children: [
            // Semi-transparent background
            GestureDetector(child: Container(color: Colors.white)),
            // Onboarding card
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Top bar: back arrow + Skip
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
                            if (_currentPage.value > 0) {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            } else if (widget.allowDismiss) {
                              _dismiss();
                            } else {
                              Navigator.of(context).maybePop();
                            }
                          },
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.black,
                            size: 20.sp,
                          ),
                        ),
                        ValueListenableBuilder(
                          valueListenable: _currentPage,
                          builder: (context, value, child) {
                            if (value == widget.pages.length - 1) {
                              return SizedBox.shrink();
                            }
                            return GestureDetector(
                              onTap: widget.allowDismiss ? _dismiss : _skipToEnd,
                              child: Text(
                                AppLocalizations.of(context).commonSkip,
                                style: AppTextStyleSU.regular16(Colors.grey),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32.h),
                  // Page dot indicators
                  ValueListenableBuilder<int>(
                    valueListenable: _currentPage,
                    builder: (context, currentPage, _) {
                      return _buildDotIndicators(currentPage);
                    },
                  ),
                  SizedBox(height: 16.h),
                  // Carousel content
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: widget.pages.length,
                      onPageChanged: (index) {
                        _currentPage.value = index;
                      },
                      itemBuilder: (context, index) {
                        final page = widget.pages[index];
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            children: [
                              // Title
                              page.title,
                              SizedBox(height: 16.h),
                              // Description
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: Text(
                                  page.description,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.subTextColor,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              38.verticalSpace,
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
            ValueListenableBuilder<int>(
              valueListenable: _currentPage,
              builder: (context, currentPage, child) {
                if (currentPage != widget.pages.length - 1) {
                  return const SizedBox.shrink();
                }
                return child!;
              },
              child: Positioned(
                bottom: widget.bottomPadding,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      topRight: Radius.circular(16.r),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: _onCta,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blueSegment,
                        elevation: 0,
                        shadowColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                      child: Text(
                        widget.ctaText,
                        style: AppTextStyleSU.semiBold18(Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
  }

  Widget _buildDotIndicators(int currentPage) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.pages.length, (index) {
        final isActive = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: isActive ? 24.w : 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            color:
                isActive
                    ? AppColors.newPrimaryColor
                    : AppColors.disableButtonColor,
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
  final ValueNotifier<int> _currentPage = ValueNotifier<int>(0);

  @override
  void dispose() {
    _pageController.dispose();
    _currentPage.dispose();
    super.dispose();
  }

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
                          if (_currentPage.value > 0) {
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
                          AppLocalizations.of(context).commonSkip,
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
                      _currentPage.value = index;
                    },
                    itemBuilder: (context, index) {
                      final page = widget.pages[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Column(
                          children: [
                            page.title,
                            SizedBox(height: 16.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: Text(
                                page.description,
                                style: AppTextStyleSU.regular16(
                                  AppColors.secondaryText,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            ValueListenableBuilder<int>(
                              valueListenable: _currentPage,
                              builder: (context, currentPage, _) {
                                return _buildDotIndicators(currentPage);
                              },
                            ),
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
            ValueListenableBuilder<int>(
              valueListenable: _currentPage,
              builder: (context, currentPage, child) {
                if (currentPage != widget.pages.length - 1) {
                  return const SizedBox.shrink();
                }
                return child!;
              },
              child: Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      topRight: Radius.circular(16.r),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50.h,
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
                        AppLocalizations.of(context).commonGetStarted,
                        style: AppTextStyleSU.semiBold18(Colors.white),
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

  Widget _buildDotIndicators(int currentPage) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.pages.length, (index) {
        final isActive = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: isActive ? 20.w : 5.w,
          height: 5.h,
          decoration: BoxDecoration(
            color:
                isActive
                    ? AppColors.primaryColor
                    : AppColors.lightGrayBorderColor,
            borderRadius: BorderRadius.circular(4.r),
          ),
        );
      }),
    );
  }
}
