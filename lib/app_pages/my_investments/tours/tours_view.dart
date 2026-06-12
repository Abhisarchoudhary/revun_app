import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' as intl;
import 'package:revun/app_pages/my_investments/tours/tour_settings.dart';
import 'package:revun/app_pages/my_investments/tours/tours_list_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ToursView extends StatefulWidget {
  final bool showAppBar;

  const ToursView({this.showAppBar = true, super.key});

  @override
  State<ToursView> createState() => _ToursViewState();

  static Route route() {
    return MaterialPageRoute(
      builder: (_) => ToursView(),
      settings: RouteSettings(name: "/tours_view"),
    );
  }
}

class _ToursViewState extends State<ToursView> {
  final ValueNotifier<bool> _showFilter = ValueNotifier(false);

  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);

  final List<Tour> tours = [
    Tour(
      id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      agentId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      property: Property(
        id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
        name: "422 Cherry Street, Toronto, ON M5A 4T3",
        address: "422 Cherry Street, Toronto, ON M5A 4T3",
        latitude: "43.6494",
        longitude: "-79.3551",
        thumbnailImage:
            "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
    Tour(
      id: "4c7d8a2c-d062-4c9e-8b20-3bw8e7683brf",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      agentId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      property: Property(
        id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
        name: "422 Cherry Street, Toronto, ON M5A 4T3",
        address: "422 Cherry Street, Toronto, ON M5A 4T3",
        latitude: "43.6494",
        longitude: "-79.3551",
        thumbnailImage:
            "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.toursOnboardingScreen,
      pages: _toursOnboardingPages(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar:
            widget.showAppBar
                ? CommonAppbar(
                  titleWidget: ValueListenableBuilder(
                    valueListenable: _showFilter,
                    builder: (context, value, child) {
                      if (_showFilter.value) return SizedBox.shrink();
                      return RichText(
                        text: TextSpan(
                          text: "${AppLocalizations.of(context).toursTitle}   ",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                          children: [
                            TextSpan(
                              text: tours.isEmpty ? "" : "${tours.length}",
                              style: AppTextStyleSU.regular14(
                                AppColors.subTextColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  actions: [
                    ValueListenableBuilder(
                      valueListenable: _showFilter,
                      builder: (context, value, child) {
                        return _showFilter.value
                            ? Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    _showFilter.value = false;
                                  },
                                  child: Row(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 5L5 15M5 5L15 15" stroke="#99A1AF" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      5.horizontalSpace,
                                      Text(
                                        AppLocalizations.of(context).toursClear,
                                        style: AppTextStyleSU.regular18(
                                          AppColors.activeBorderColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                24.horizontalSpace,
                                GestureDetector(
                                  onTap: () {
                                    _showFilter.value = false;
                                  },
                                  child: Row(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.6654 5L7.4987 14.1667L3.33203 10" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      5.horizontalSpace,
                                      Text(
                                        AppLocalizations.of(context).toursApply,
                                        style: AppTextStyleSU.semiBold18(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                            : IconButton(
                              onPressed: () {
                                _showToursMenu(context);
                              },
                              icon: SvgIcon(
                                assetPath: ImagePath.more,
                                height: 18.h,
                                width: 4.w,
                                color: AppColors.primaryText,
                              ),
                            );
                      },
                    ),
                    12.horizontalSpace,
                  ],
                )
                : null,
        body: SafeArea(
          child: Column(
            children: [
              24.verticalSpace,
              _filters(),
              ToursListView(tours, widget.showAppBar),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filters() {
    double dateFilterWidth = getScreenWidth() / 2 - 24;
    return ValueListenableBuilder(
      valueListenable: _showFilter,
      builder: (context, value, child) {
        if (_showFilter.value == false) return SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(bottom: 24),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    height: 50.h,
                    width: dateFilterWidth,
                    child: TextField(
                      readOnly: true,
                      controller: fromDateController,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                      onTap: () async {
                        final picked = await showCustomDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null) {
                          fromDateController.text = intl.DateFormat(
                            'dd/MM/yyyy',
                          ).format(picked);
                        }
                      },
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        ),
                        suffixIcon: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ), // Increased right padding
                          child: SvgPicture.asset(
                            // ImagePath.calenderIcon,
                            "assets/svg_icons/rented_calender.svg",
                            fit: BoxFit.contain,
                            height: 20,
                            width: 20,
                          ),
                        ),
                        hintText: AppLocalizations.of(context).toursFrom,
                        hintStyle: AppTextStyleSU.regular18(
                          AppColors.subTextColor,
                        ),
                      ),
                    ),
                  ),
                  15.horizontalSpace,
                  SizedBox(
                    height: 50.h,
                    width: dateFilterWidth,
                    child: TextField(
                      readOnly: true,
                      controller: toDateController,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                      onTap: () async {
                        final picked = await showCustomDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null) {
                          toDateController.text = intl.DateFormat(
                            'dd/MM/yyyy',
                          ).format(picked);
                        }
                      },
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        ),
                        suffixIcon: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ), // Increased right padding
                          child: SvgPicture.asset(
                            // ImagePath.calenderIcon,
                            "assets/svg_icons/rented_calender.svg",
                            fit: BoxFit.contain,
                            height: 20,
                            width: 20,
                          ),
                        ),
                        hintText: AppLocalizations.of(context).toursTo,
                        hintStyle: AppTextStyleSU.regular18(
                          AppColors.subTextColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              24.verticalSpace,
              _tabBars(),
            ],
          ),
        );
      },
    );
  }

  Widget _tabBars() {
    final tabValues = [tours.length, 0, 0, 0];

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, value, _) {
        final tabs = [
          " ${AppLocalizations.of(context).toursTabAll}",
          " ${AppLocalizations.of(context).toursTabScheduled}",
          " ${AppLocalizations.of(context).toursTabCompleted}",
          " ${AppLocalizations.of(context).toursTabDeclined}",
        ];
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(tabs.length, (index) {
              final bool isActive = value == index;

              final String countText =
                  tabValues[index] > 0
                      ? "  ${tabValues[index] > 9 ? tabValues[index] : "0${tabValues[index]}"} "
                      : " ";

              final TextSpan span = TextSpan(
                text: tabs[index],
                style:
                    isActive
                        ? AppTextStyleSU.semiBold16(AppColors.primaryColor)
                        : AppTextStyleSU.regular16(AppColors.secondaryText),
                children: [
                  if (countText.isNotEmpty)
                    TextSpan(
                      text: countText,
                      style: AppTextStyleSU.regular16(AppColors.secondaryText),
                    ),
                ],
              );

              final TextPainter textPainter = TextPainter(
                text: span,
                maxLines: 1,
                textDirection: TextDirection.ltr,
              )..layout();

              final double textWidth = textPainter.width;

              return GestureDetector(
                onTap: () => _selectedIndex.value = index,
                child: Padding(
                  padding: EdgeInsets.only(right: 16.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(text: span),
                      12.verticalSpace,
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 2.h,
                        width: isActive ? textWidth : 0,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  List<OnboardingPageData> _toursOnboardingPages() {
    var assetPath = 'assets/tutorial/tours';

    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Like',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' What You See',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description: 'Like tours to get more homes that match your style.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Book',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Tours Instantly',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Schedule a tour or reserve a unit while browsing through tours.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Swipe',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' to Discover',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Browse tours by swiping to explore available homes nearby.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Share',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' with Others',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Share tours with friends, family, or anyone helping you decide.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Save',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Your Favorites',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description: 'Save tours and organize them so you can come back later.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Saved',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Tours & Homes',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description: 'Keep all your saved tours and properties in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  void _showToursMenu(BuildContext context) {
    showGeneralDialog(
      barrierLabel: "Menu",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.2),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.only(top: 120, right: 8),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _menuItem(
                      AppLocalizations.of(context).toursMenuFilter,
                      ImagePath.filterIcon,
                      onTap: () {
                        _showFilter.value = true;
                        Navigator.of(context).pop();
                      },
                    ),
                    _menuItem(
                      AppLocalizations.of(context).toursMenuTourSettings,
                      ImagePath.settingsIcon2,
                      onTap: () async {
                        Navigator.of(context).pop();
                        await Future.delayed(Duration(milliseconds: 200));
                        Navigator.of(context).push(TourSettings.route());
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    );
  }

  Widget _menuItem(String title, String iconPath, {VoidCallback? onTap}) {
    return InkWell(
      onTap: () {
        onTap?.call();
        print("Tapped → $title");
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SvgPicture.asset(
              iconPath,
              width: 22,
              height: 22,
              // colorFilter: ColorFilter.mode(Color(0xFF0A2342), BlendMode.srcIn),
            ),
            SizedBox(width: 16),
            Text(title, style: AppTextStyleSU.regular16(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }
}
