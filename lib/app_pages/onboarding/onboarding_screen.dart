import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentPage = ValueNotifier<int>(0);

  static final List<_OnboardingData> _pages = [
    _OnboardingData(
      image: ImagePath.propertyTempImage1,
      title: 'Discover Your Next\nHome',
      description:
          'Browse real-time listings, compare market prices, and find the perfect place to live or invest.',
    ),
    _OnboardingData(
      image: ImagePath.onboarding2,
      title: 'Live Tracking, No\nWaiting Around',
      description:
          'Track showings and maintenance visits live, get real-time updates, and use built-in directions or Uber when needed.',
    ),
    _OnboardingData(
      image: ImagePath.onboarding3,
      title: 'Ontario-Compliant\nPaperwork',
      description:
          'From OREA forms and leases to notices and signatures, Revun keeps everything aligned with RECO and the Residential Tenancies Act.',
    ),
    _OnboardingData(
      image: ImagePath.onboarding4,
      title: 'Payments, Financing\n& Rent Collection',
      description:
          'Send and receive money, pay in installments, access financing, and get rent deposited fast without waiting.',
    ),
    _OnboardingData(
      image: ImagePath.onboarding5,
      title: 'Your Entire Portfolio,\nSimplified',
      description:
          'Oversee tours, leases, & tenants effortlessly. Connect with experts directly for tenant placement, property management, legal, etc.',
    ),
    _OnboardingData(
      image: ImagePath.onboarding6,
      title: 'Careers Across\nMultiple Brands',
      description:
          'Explore jobs in property management, real estate, maintenance, tech, and more across multiple companies in one place.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _currentPage.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage.value < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToChooseUserType();
    }
  }

  void _navigateToChooseUserType() {
    NavigationService.navigateToReplacement(AppRoutes.chooseUserType);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              onPageChanged: (index) => _currentPage.value = index,
              itemBuilder: (context, index) {
                final page = _pages[index];
                return _OnboardingPage(data: page);
              },
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 42.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _navigateToChooseUserType,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Text(
                'Skip',
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: _currentPage,
            builder: (context, currentPage, _) {
              return GestureDetector(
                onTap: _onNext,
                child: Container(
                  height: 50.h,
                  padding: EdgeInsets.symmetric(horizontal: 48.w),
                  decoration: BoxDecoration(
                    color: AppColors.newPrimaryColor,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF005CE6).withValues(alpha: 0.24),
                        blurRadius: 16,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Next',
                    style: AppTextStyleSU.semiBold18(Colors.white),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;

  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          child: Image.asset(
            data.image,
            fit: BoxFit.fill,
            height: 0.60 * getScreenHeight(),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 0.65 * getScreenHeight(),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.99,
                colors: [Colors.white.withValues(alpha: 0), Colors.white],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0),
                  Colors.white.withValues(alpha: 0.90),
                  Colors.white,
                ],
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                55.verticalSpace,
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00FFFFFF),
                        Color(0xE6FFFFFF),
                        Colors.white,
                      ],
                    ),
                  ),
                ),
                _GradientTitle(text: data.title),
                SizedBox(height: 20.h),
                SizedBox(
                  width: getScreenWidth() - 48,
                  child: Text(
                    data.description,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                      textHeight: 1.375,
                    ),
                    maxLines: 3,
                  ),
                ),
                56.verticalSpace,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GradientTitle extends StatelessWidget {
  final String text;

  const _GradientTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback:
          (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryColor, AppColors.newPrimaryColor],
          ).createShader(bounds),
      child: Text(
        text,
        style: AppTextStyleSU.bold32(Colors.white, textHeight: 1.375),
      ),
    );
  }
}

class _OnboardingData {
  final String image;
  final String title;
  final String description;

  const _OnboardingData({
    required this.image,
    required this.title,
    required this.description,
  });
}
