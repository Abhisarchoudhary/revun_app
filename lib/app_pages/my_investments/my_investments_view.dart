import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/my_investments_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/my_investments/action_pinner_header.dart';
import 'package:revun/app_pages/my_investments/maintenance/maintenance_screen.dart';
import 'package:revun/app_pages/my_investments/multi_status_request_indicator.dart';
import 'package:revun/app_pages/my_investments/properties_listing/properties_list.dart';
import 'package:revun/app_pages/my_investments/properties_listing/property_listing_detail.dart';
import 'package:revun/app_pages/my_investments/transactions/transactions_graph.dart';
import 'package:revun/app_pages/my_investments/transactions/transactions_screen.dart';
import 'package:revun/app_pages/onboarding/choose_user_type.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class MyInvestmentsView extends StatefulWidget {
  final bool fromHome;

  const MyInvestmentsView({this.fromHome = false, super.key});

  @override
  State<MyInvestmentsView> createState() => _MyInvestmentsViewState();
}

class _MyInvestmentsViewState extends State<MyInvestmentsView> {
  // Portfolio number is not part of the summary API yet — kept as placeholder.
  String portfolioNumber = "89198141";
  int propertyCount = 1;
  int maintenanceCount = 0;
  double occupancyPercentage = 0;
  int condosCount = 0;
  int housesCount = 0;
  int apartmentsCount = 0;

  // Net income / income / expenses are not part of the summary API.
  double netIncome = 0.0;
  double income = 0.0;
  double expenses = 0.0;

  bool _isLoading = true;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isCollapsed = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 80 && !_isCollapsed.value) {
        _isCollapsed.value = true;
      } else if (_scrollController.offset <= 80 && _isCollapsed.value) {
        _isCollapsed.value = false;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchSummary());
  }

  /// Load the owner's investment summary and populate the dashboard fields.
  Future<void> _fetchSummary() async {
    final ownerId = context.read<AuthCubit>().state.userData?.id;
    if (ownerId == null || ownerId.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final summary = await MyInvestmentsService.getSummary(ownerId: ownerId);
    if (!mounted) return;

    setState(() {
      if (summary != null) {
        propertyCount = summary.totalProperties;
        occupancyPercentage = summary.occupancyPercentage;
        condosCount = summary.condosCount;
        housesCount = summary.housesCount;
        apartmentsCount = summary.apartmentsCount;
      }
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    UserRole userRole = UserRole.fromString(
      PreferencesManager.getString("userRole") ?? UserRole.tenant.name,
    );

    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.investmentsOnboardingScreen,
      pages: _investmentOnboardingPages(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar:
            widget.fromHome
                ? AppBar(
                  scrolledUnderElevation: 0,
                  actionsPadding: EdgeInsets.only(left: 16),
                  centerTitle: false,
                  titleSpacing: 16,
                  title: Text(
                    AppLocalizations.of(context).myInvestmentsTitle,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  actions: [
                    IconButton(
                      onPressed: () {
                        _handleMenuAction();
                      },
                      icon: SvgIcon(
                        assetPath: ImagePath.more,
                        height: 18.h,
                        width: 4.w,
                        color: AppColors.primaryText,
                      ),
                    ),
                    12.horizontalSpace,
                  ],
                )
                : CommonAppbar(
                  titleWidget: ValueListenableBuilder(
                    valueListenable: _isCollapsed,
                    builder: (_, __, ___) {
                      return _isCollapsed.value
                          ? RichText(
                            text: TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).myInvestmentsPortfolioNoPrefix,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                              ),
                              children: [
                                TextSpan(
                                  text: portfolioNumber,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          )
                          : Text(
                            AppLocalizations.of(context).myInvestmentsTitle,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          );
                    },
                  ),
                  actions: [
                    IconButton(
                      onPressed: () {
                        _handleMenuAction();
                      },
                      icon: SvgIcon(
                        assetPath: ImagePath.more,
                        height: 18.h,
                        width: 4.w,
                        color: AppColors.primaryText,
                      ),
                    ),
                    12.horizontalSpace,
                  ],
                ),
        body:
            _isLoading
                ? Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
                )
                : CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (userRole == UserRole.owner)
                              _buildPortfolioCard(),
                            if (!widget.fromHome) 24.verticalSpace,

                            ///todo: show when portfolio is not empty (properties count > 1)
                            if (!widget.fromHome) _buildPortfolioSection(),
                            30.verticalSpace,
                          ],
                        ),
                      ),
                    ),

                    SliverPersistentHeader(
                      pinned: true,
                      delegate: PinnedHeaderDelegate(),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            30.verticalSpace,
                            _buildPropertiesSection(),
                            32.verticalSpace,
                            _buildMaintenanceSection(),
                            32.verticalSpace,
                            _buildTransactionsSection(),
                            16.verticalSpace,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildPortfolioCard() {
    return Padding(
      padding: EdgeInsets.only(top: 32),
      child: Column(
        children: [
          // Image card with gradient overlay and text
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: SizedBox(
              height: 228.h,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(ImagePath.portfolioHouse, fit: BoxFit.cover),
                  // Dark gradient overlay
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.7),
                          Colors.black.withValues(alpha: 0.3),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                  // Bottom text content
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).myInvestmentsStartBuildingPortfolio,
                            style: AppTextStyleSU.semiBold20(Colors.white),
                          ),
                        ),
                        4.verticalSpace,
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).myInvestmentsAddFirstPropertyDescription,
                            style: AppTextStyleSU.regular14(
                              Colors.white.withValues(alpha: 0.9),
                              textHeight: 1.3,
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
          12.verticalSpace,
          // Action row: Learn more + List a Property button
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  // TODO: Navigate to learn more
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  child: Text(
                    AppLocalizations.of(context).myInvestmentsLearnMore,
                    style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
                  ),
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    NavigationService.navigateTo(AppRoutes.addPropertyView);
                  },
                  child: Container(
                    height: 42.h,
                    decoration: BoxDecoration(
                      color: AppColors.newPrimaryColor,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      AppLocalizations.of(context).myInvestmentsListAProperty,
                      style: AppTextStyleSU.semiBold16(Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleMenuAction() {}

  List<OnboardingPageData> _investmentOnboardingPages() {
    var assetPath = 'assets/tutorial/investments';

    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text:
                AppLocalizations.of(
                  context,
                ).myInvestmentsOnboardingGlanceTitleYour,
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text:
                    AppLocalizations.of(
                      context,
                    ).myInvestmentsOnboardingGlanceTitleInvestment,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text:
                    AppLocalizations.of(
                      context,
                    ).myInvestmentsOnboardingGlanceTitleAtAGlance,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(
              context,
            ).myInvestmentsOnboardingGlanceDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text:
                AppLocalizations.of(
                  context,
                ).myInvestmentsOnboardingEditTitleEdit,
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text:
                    AppLocalizations.of(
                      context,
                    ).myInvestmentsOnboardingEditTitleYourUnit,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(
              context,
            ).myInvestmentsOnboardingEditUnitDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text:
                AppLocalizations.of(
                  context,
                ).myInvestmentsOnboardingToursTitleScheduled,
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text:
                    AppLocalizations.of(
                      context,
                    ).myInvestmentsOnboardingToursTitleTours,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(
              context,
            ).myInvestmentsOnboardingToursDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text:
                AppLocalizations.of(context).myInvestmentsOnboardingOffersTitle,
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
          ),
        ),
        description:
            AppLocalizations.of(
              context,
            ).myInvestmentsOnboardingOffersDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text:
                AppLocalizations.of(
                  context,
                ).myInvestmentsOnboardingMaintenanceTitleMaintenance,
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text:
                    AppLocalizations.of(
                      context,
                    ).myInvestmentsOnboardingMaintenanceTitleOverview,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(
              context,
            ).myInvestmentsOnboardingMaintenanceDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Your ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Financial',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Overview',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(
              context,
            ).myInvestmentsOnboardingFinancialDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Guarantee',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Your Rent',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Protect your rental income with coverage for missed rent and property damage.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'All ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Services',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' in One Place',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Access property management, tenant placement, maintenance, insurance, and more.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  Widget _buildPortfolioSection() {
    return Row(
      children: [
        SvgPicture.string(
          '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.7772 31.1128V12.224C27.7772 9.46618 27.2016 8.89062 24.4438 8.89062H17.7772C15.0194 8.89062 14.4438 9.46618 14.4438 12.224V22.7795M27.7772 31.1128V15.5573H31.1105C33.8683 15.5573 34.4438 16.1328 34.4438 18.8906V31.1128H27.7772ZM27.7772 31.1128H14.4438" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20 13.3359H22.2222M20 16.6693H22.2222M20 20.0026H22.2222" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M32.2251 18.8906H34.4473M32.2251 22.224H34.4473M32.2251 25.5573H34.4473" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M23.8871 31.112V26.6675C23.8871 25.6198 23.8871 25.0964 23.5615 24.7709C23.236 24.4453 22.7127 24.4453 21.6649 24.4453H20.5538C19.506 24.4453 18.9827 24.4453 18.6571 24.7709C18.3315 25.0964 18.3315 25.6198 18.3315 26.6675V31.112" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M5.89542 24.6684C5.67613 24.8908 5.5541 25.1913 5.55618 25.5038C5.55826 25.8163 5.68428 26.1151 5.90652 26.3346C6.12876 26.554 6.42902 26.6762 6.74123 26.6741C7.05344 26.672 7.35204 26.5459 7.57134 26.3234L11.1118 22.7802L14.6635 26.3346C14.7735 26.4432 14.9039 26.5291 15.0472 26.5873C15.1904 26.6455 15.3437 26.6749 15.4983 26.6738C15.6529 26.6727 15.8057 26.6412 15.9481 26.581C16.0906 26.5207 16.2197 26.4331 16.3283 26.3229C16.4368 26.2127 16.5226 26.0822 16.5808 25.9389C16.6389 25.7955 16.6683 25.6421 16.6672 25.4874C16.6662 25.3327 16.6346 25.1797 16.5745 25.0372C16.5143 24.8947 16.4267 24.7654 16.3166 24.6568L12.0552 20.392C11.9313 20.2676 11.784 20.1689 11.6219 20.1016C11.4597 20.0343 11.2858 19.9998 11.1103 20C10.9347 20.0002 10.7609 20.0351 10.5989 20.1028C10.4369 20.1705 10.2899 20.2695 10.1662 20.3943L5.89542 24.6684Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.5538 26.6719V30.0041C15.5538 30.2987 15.4369 30.5812 15.2287 30.7895C15.0206 30.9978 14.7383 31.1149 14.4439 31.1149H7.78468C7.49032 31.1149 7.20802 30.9978 6.99988 30.7895C6.79174 30.5812 6.6748 30.2987 6.6748 30.0041V26.6719" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.2198 31.1149V27.7826C12.2198 27.488 12.1028 27.2055 11.8947 26.9972C11.6865 26.7889 11.4042 26.6719 11.1099 26.6719C10.8155 26.6719 10.5332 26.7889 10.3251 26.9972C10.1169 27.2055 10 27.488 10 27.7826V31.1149" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
        ),
        8.horizontalSpace,
        Text(
          "Portfolio No.",
          style: AppTextStyleSU.regular20(AppColors.primaryText),
        ),
        Spacer(),
        Text(
          portfolioNumber,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    );
  }

  Widget _buildPropertiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => Navigator.of(context).push(PropertiesList.route()),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.string(
                '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8.22144 31.4535H32.3334M16.2748 8.54688H23.2921C24.2512 8.54723 25.171 8.9285 25.8491 9.60684C26.5272 10.2852 26.9081 11.2051 26.9081 12.1642V31.4535H12.6574V12.1642C12.6574 11.2048 13.0385 10.2847 13.7169 9.60637C14.3953 8.92799 15.3154 8.54688 16.2748 8.54688Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M17.1787 13.3672H22.3867M17.1787 18.1899H22.3867M26.9081 16.3805H27.8241C28.7835 16.3805 29.7035 16.7616 30.3819 17.44C31.0603 18.1184 31.4414 19.0385 31.4414 19.9979V31.4512M9.47475 31.4512V22.4085M9.47475 22.4085C9.23723 22.4085 9.00271 22.3624 8.78327 22.2715C8.56383 22.1806 8.36444 22.0474 8.19649 21.8794C8.02854 21.7115 7.89532 21.5121 7.80442 21.2927C7.71353 21.0732 7.66675 20.838 7.66675 20.6005V18.7925C7.66675 18.555 7.71353 18.3198 7.80442 18.1004C7.89532 17.8809 8.02854 17.6816 8.19649 17.5136C8.36444 17.3456 8.56383 17.2124 8.78327 17.1215C9.00271 17.0306 9.2379 16.9839 9.47541 16.9839C9.71293 16.9839 9.94812 17.0306 10.1676 17.1215C10.387 17.2124 10.5864 17.3456 10.7543 17.5136C10.9223 17.6816 11.0555 17.8809 11.1464 18.1004C11.2373 18.3198 11.2841 18.555 11.2841 18.7925V20.6005C11.2841 20.838 11.2373 21.0732 11.1464 21.2927C11.0555 21.5121 10.9223 21.7115 10.7543 21.8794C10.5864 22.0474 10.387 22.1806 10.1676 22.2715C9.94812 22.3624 9.71227 22.4085 9.47475 22.4085ZM19.5907 23.0112H20.0241C20.2616 23.0112 20.4968 23.058 20.7163 23.1489C20.9357 23.2399 21.1351 23.3732 21.303 23.5412C21.4709 23.7092 21.6041 23.9087 21.6948 24.1282C21.7856 24.3477 21.8323 24.583 21.8321 24.8205V31.4512H17.7814V24.8205C17.7812 24.5829 17.8279 24.3475 17.9188 24.1279C18.0097 23.9083 18.1429 23.7088 18.311 23.5407C18.479 23.3727 18.6785 23.2394 18.8981 23.1486C19.1177 23.0577 19.3531 23.011 19.5907 23.0112Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
              ),
              8.horizontalSpace,
              Text(
                "Properties",
                style: AppTextStyleSU.regular20(AppColors.primaryText),
              ),
              const Spacer(),
              Text(
                "$propertyCount   ",
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
              Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
        24.verticalSpace,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 160.w,
              height: 160.h,
              child: MultiStatusRequestIndicator(
                data: [
                  MultiStatusData(
                    value: condosCount.toDouble(),
                    color: AppColors.primaryColor,
                  ),
                  MultiStatusData(
                    value: housesCount.toDouble(),
                    color: AppColors.subTextColor,
                  ),
                  MultiStatusData(
                    value: apartmentsCount.toDouble(),
                    color: AppColors.activeBorderColor,
                  ),
                ],
                labelValue: RichText(
                  text: TextSpan(
                    text: occupancyPercentage.toInt().toString(),
                    style: AppTextStyleSU.semiBold28(AppColors.primaryText),
                    children: [
                      TextSpan(
                        text: "%",
                        style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      ),
                    ],
                  ),
                ),
                label: "Occupancy",
              ),
            ),
            16.horizontalSpace,
            // Property Type Counts
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildPropertyTypeChip(
                    "Condos",
                    condosCount,
                    isSelected: false,
                    bgColor: AppColors.primaryText,
                  ),
                  12.verticalSpace,
                  _buildPropertyTypeChip(
                    "Houses",
                    housesCount,
                    bgColor: AppColors.subTextColor,
                  ),
                  12.verticalSpace,
                  _buildPropertyTypeChip(
                    "Apartments",
                    apartmentsCount,
                    bgColor: AppColors.lightText,
                  ),
                ],
              ),
            ),
          ],
        ),
        24.verticalSpace,
        // Property Cards
        if (propertyCount == 0)
          _buildEmptyPropertyCard()
        else
          _buildPropertyCard(
            image: ImagePath.propertyTempImage2,
            address: "123, Portland St. Mississauga, ON",
            status: null,
          ),
      ],
    );
  }

  Widget _buildPropertyTypeChip(
    String label,
    int count, {
    bool isSelected = false,
    required Color bgColor,
  }) {
    return Container(
      width: 169.w,
      height: 40.h,
      padding: EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color:
              isSelected ? AppColors.primaryColor : AppColors.fieldBorderColor,
          width: 1.5.w,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyleSU.regular18(
              isSelected ? Colors.white : AppColors.subTextColor,
            ),
          ),
          Spacer(),
          Container(
            width: 40.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              count < 10 ? "0$count" : count.toString(),
              style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPropertyCard() {
    return SizedBox(
      height: 216.h,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Image.asset(
                ImagePath.createWishlistImage,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16.r),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                  child: Container(
                    height: 40.h,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.iconOverlayColor,
                    ),
                    child: Text(
                      'Add property',
                      style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              height: 60.h,
              width: 64.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(.5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.textWhiteColor,
                  width: 1.5.w,
                ),
              ),
              child: SvgPicture.asset(
                ImagePath.addIcon,
                height: 24.h,
                width: 24.h,
                fit: BoxFit.scaleDown,
                color: AppColors.textWhiteColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyCard({
    required String image,
    required String address,
    String? status,
  }) {
    return SizedBox(
      height: 216.h,
      width: getScreenWidth(),
      child: ListView(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        primary: false,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                PropertyListingDetail.route(
                  "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                ),
              );
            },
            child: Container(
              height: 216.h,
              width: 300.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                image: DecorationImage(
                  image: AssetImage(image),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  if (status != null)
                    Positioned(
                      top: 12.h,
                      left: 12.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          status,
                          style: AppTextStyleSU.regular12(Colors.white),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                        child: Container(
                          height: 40.h,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16.r),
                              bottomRight: Radius.circular(16.r),
                            ),
                          ),
                          child: Row(
                            children: [
                              SvgIcon(
                                assetPath: ImagePath.mapPinIcon,
                                width: 16.w,
                                height: 16.h,
                                color: Colors.white,
                              ),
                              8.horizontalSpace,
                              Expanded(
                                child: Text(
                                  address,
                                  style: AppTextStyleSU.regular14(Colors.white),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
          12.horizontalSpace,
          SizedBox(
            width: 300.w,
            height: 216.h,
            child: _buildEmptyPropertyCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            Navigator.of(context).push(MaintenanceScreen.route());
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.string(
                    '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14 14L18.5 18.5M14 14H11L10 11L11 10L14 11V14ZM27.259 10.741L24.6314 13.3686C24.2354 13.7646 24.0373 13.9627 23.9632 14.191C23.8979 14.3918 23.8979 14.6082 23.9632 14.809C24.0373 15.0373 24.2354 15.2354 24.6314 15.6314L24.8686 15.8686C25.2646 16.2646 25.4627 16.4627 25.691 16.5368C25.8918 16.6021 26.1082 16.6021 26.309 16.5368C26.5373 16.4627 26.7354 16.2646 27.1314 15.8686L29.5893 13.4107C29.854 14.0549 30 14.7604 30 15.5C30 18.5376 27.5376 21 24.5 21C24.1338 21 23.7759 20.9642 23.4298 20.8959C22.9436 20.8001 22.7005 20.7521 22.5532 20.7668C22.3965 20.7824 22.3193 20.8059 22.1805 20.8802C22.0499 20.9501 21.919 21.081 21.657 21.343L14.5 28.5C13.6716 29.3284 12.3284 29.3284 11.5 28.5C10.6716 27.6716 10.6716 26.3284 11.5 25.5L18.657 18.343C18.919 18.081 19.0499 17.9501 19.1198 17.8195C19.1941 17.6807 19.2176 17.6035 19.2332 17.4468C19.2479 17.2995 19.1999 17.0564 19.1041 16.5702C19.0358 16.2241 19 15.8662 19 15.5C19 12.4624 21.4624 10 24.5 10C25.5055 10 26.448 10.2698 27.259 10.741ZM20.0001 22.9999L25.5 28.4999C26.3284 29.3283 27.6716 29.3283 28.5 28.4999C29.3284 27.6715 29.3284 26.3283 28.5 25.4999L23.9753 20.9753C23.655 20.945 23.3427 20.8872 23.0408 20.8043C22.6517 20.6975 22.2249 20.7751 21.9397 21.0603L20.0001 22.9999Z" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  ),
                  8.horizontalSpace,
                  Text(
                    "Maintenance",
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    "$maintenanceCount   ",
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            ],
          ),
        ),
        16.verticalSpace,
        if (maintenanceCount == 0)
          _buildEmptyMaintenanceCard()
        else
          _buildMaintenanceCard(
            image: ImagePath.propertyTempImage2,
            title: "Cleaning",
            priority: "High Priority",
            status: "Completed",
            date: "15-12-25",
          ),
      ],
    );
  }

  Widget _buildEmptyMaintenanceCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            ImagePath.createWishlistImage,
            height: 160.h,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 0,
            width: MediaQuery.of(context).size.width,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16.r),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                child: Container(
                  height: 40.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.iconOverlayColor),
                  child: Text(
                    'Add request',
                    style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 60.h,
            width: 64.h,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(.5),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.textWhiteColor, width: 1.5.w),
            ),
            child: SvgPicture.asset(
              ImagePath.addIcon,
              height: 24.h,
              width: 24.h,
              fit: BoxFit.scaleDown,
              color: AppColors.textWhiteColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceCard({
    required String image,
    required String title,
    required String priority,
    required String status,
    required String date,
  }) {
    return Container(
      height: 150.h,
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 12.h,
            left: 12.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(title, style: AppTextStyleSU.regular12(Colors.white)),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16.r),
                  bottomRight: Radius.circular(16.r),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.priority_high, color: Colors.red, size: 16.sp),
                      4.horizontalSpace,
                      Text(
                        priority,
                        style: AppTextStyleSU.regular12(Colors.white),
                      ),
                      12.horizontalSpace,
                      Container(
                        width: 8.w,
                        height: 8.h,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      4.horizontalSpace,
                      Text(
                        status,
                        style: AppTextStyleSU.regular12(Colors.white),
                      ),
                    ],
                  ),
                  4.verticalSpace,
                  Row(
                    children: [
                      Icon(Icons.access_time, color: Colors.white, size: 14.sp),
                      4.horizontalSpace,
                      Text(date, style: AppTextStyleSU.regular12(Colors.white)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            Navigator.of(context).push(TransactionsScreen.route());
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.string(
                    '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M29 29H12.6C12.0399 29 11.7599 29 11.546 28.891C11.3578 28.7951 11.2049 28.6422 11.109 28.454C11 28.2401 11 27.9601 11 27.4V11M29 15L23.5657 20.4343C23.3677 20.6323 23.2687 20.7313 23.1545 20.7684C23.0541 20.8011 22.9459 20.8011 22.8455 20.7684C22.7313 20.7313 22.6323 20.6323 22.4343 20.4343L20.5657 18.5657C20.3677 18.3677 20.2687 18.2687 20.1545 18.2316C20.0541 18.1989 19.9459 18.1989 19.8455 18.2316C19.7313 18.2687 19.6323 18.3677 19.4343 18.5657L15 23M29 15H25M29 15V19" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                  ),
                  8.horizontalSpace,
                  Text(
                    "Transactions",
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                ],
              ),
              Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
        16.verticalSpace,
        if (income == 0 && expenses == 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              "Transactions will appear once rent or expenses are processed.",
              style: AppTextStyleSU.regular14(
                AppColors.subTextColor,
                textHeight: 20 / 16,
              ),
            ),
          ),
        16.verticalSpace,
        Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Text(
            "Net income",
            style: AppTextStyleSU.regular14(AppColors.subTextColor),
          ),
        ),
        8.verticalSpace,
        Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Text(
            "\$${netIncome.toStringAsFixed(2)}",
            style: AppTextStyleSU.regular24(AppColors.primaryText),
          ),
        ),
        16.verticalSpace,
        Row(
          children: [
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Income",
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                  8.verticalSpace,
                  Text(
                    "\$${income.toStringAsFixed(2)}",
                    style: AppTextStyleSU.regular20(AppColors.blueSegment),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Expenses",
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                  8.verticalSpace,
                  Text(
                    "\$${expenses.toStringAsFixed(2)}",
                    style: AppTextStyleSU.regular20(AppColors.errorColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        40.verticalSpace,
        // Simple Chart Placeholder
        SizedBox(
          height: 186.h,
          width: double.infinity,
          child: TransactionsGraph(),
        ),
        34.verticalSpace,
      ],
    );
  }
}
