import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentPage = ValueNotifier<int>(0);

  /// Number of onboarding pages. Kept as a const so paging logic never has to
  /// build the localized list just to read its length.
  static const int _pageCount = 6;

  /// Onboarding content built from [AppLocalizations] at render time so the
  /// titles/descriptions follow the active locale. Can't be a static-const list
  /// (no `BuildContext` at static-init), hence resolved per build.
  List<_OnboardingData> _pages(AppLocalizations l10n) => [
    _OnboardingData(
      image: ImagePath.onboarding1,
      title: l10n.onboardingDiscoverTitle,
      description: l10n.onboardingDiscoverDesc,
    ),
    _OnboardingData(
      image: ImagePath.onboarding2,
      title: l10n.onboardingTrackingTitle,
      description: l10n.onboardingTrackingDesc,
    ),
    _OnboardingData(
      image: ImagePath.onboarding3,
      title: l10n.onboardingPaperworkTitle,
      description: l10n.onboardingPaperworkDesc,
    ),
    _OnboardingData(
      image: ImagePath.onboarding4,
      title: l10n.onboardingPaymentsTitle,
      description: l10n.onboardingPaymentsDesc,
    ),
    _OnboardingData(
      image: ImagePath.onboarding5,
      title: l10n.onboardingPortfolioTitle,
      description: l10n.onboardingPortfolioDesc,
    ),
    _OnboardingData(
      image: ImagePath.onboarding6,
      title: l10n.onboardingCareersTitle,
      description: l10n.onboardingCareersDesc,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _currentPage.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage.value < _pageCount - 1) {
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
    final pages = _pages(AppLocalizations.of(context));
    return  Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: pages.length,
              onPageChanged: (index) => _currentPage.value = index,
              itemBuilder: (context, index) {
                final page = pages[index];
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
                AppLocalizations.of(context).skip,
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
                    AppLocalizations.of(context).next,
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
          left: 0,
          right: 0,
          bottom: 150,
          child: Image.asset(
            data.image,
            fit: BoxFit.fitHeight,
            height: 0.60 * getScreenHeight(),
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
