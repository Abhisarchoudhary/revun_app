import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:revun/app_pages/wishlist/widgets/wishlist_tab_content.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class WishlistView extends StatefulWidget {
  /// Which tab to open on entry: Properties (default) or Tours (reels).
  final WishlistType type;

  const WishlistView({super.key, this.type = WishlistType.PROPERTY});

  @override
  State<WishlistView> createState() => _WishlistViewState();
}

class _WishlistViewState extends State<WishlistView> {
  late final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(
    widget.type == WishlistType.REEL ? 1 : 0,
  );

  @override
  void initState() {
    context.read<WishListCubit>().updateShowWishlistDelete(false);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Tab 0 = Properties, Tab 1 = Tours (reels). Both tabs render the same
    // WishlistTabContent — only the WishlistType differs.
    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, tabIndex, _) {
        return BlocBuilder<WishListCubit, WishListState>(
          builder: (context, state) {
            return Scaffold(
              appBar:
                  (token == null)
                      ? null
                      : (state.showWishlistDelete)
                      ? AppBar(
                        backgroundColor: Colors.white,
                        leading: GestureDetector(
                          onTap: () {
                            context
                                .read<WishListCubit>()
                                .updateLastSelectedMenuOption('');
                            context
                                .read<WishListCubit>()
                                .updateShowWishlistDelete(
                                  !context
                                      .read<WishListCubit>()
                                      .state
                                      .showWishlistDelete,
                                );
                          },
                          child: Container(
                            height: 40.h,
                            width: 40.w,
                            margin: EdgeInsets.fromLTRB(12.w, 8, 8, 8),
                            padding: const EdgeInsets.all(12.0),
                            child: SvgPicture.asset(
                              ImagePath.closeIcon,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        leadingWidth: 60.w,
                        actions: [
                          Text(
                            "${state.selectedWishlistItemsList.length} Selected",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                            ),
                          ),
                          16.horizontalSpace,
                        ],
                      )
                      : CommonAppbar(
                        title:
                            (token == null)
                                ? ""
                                : AppLocalizations.of(
                                  context,
                                ).wishlistSavedTitle,
                        actions:
                            (token == null)
                                ? []
                                : [
                                  if (state.getAllWishlistModel?.data
                                          ?.skip(1)
                                          .isNotEmpty ==
                                      true)
                                    GestureDetector(
                                      onTapDown: (details) {
                                        context
                                            .read<WishListCubit>()
                                            .updateLastSelectedMenuOption(
                                              'delete',
                                            );
                                        context
                                            .read<WishListCubit>()
                                            .updateShowWishlistDelete(
                                              !context
                                                  .read<WishListCubit>()
                                                  .state
                                                  .showWishlistDelete,
                                            );
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(8.h),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            60.r,
                                          ),
                                        ),
                                        child: SvgPicture.asset(
                                          ImagePath.wishlistDeleteIcon,
                                          height: 24.h,
                                          width: 24.w,
                                        ),
                                      ),
                                    ),
                                  16.horizontalSpace,
                                ],
                      ),
              body:
                  (token == null)
                      ? FeatureOnboardingOverlay(
                        preferencesKey: PreferencesKeys.wishlistOnboardingSeen,
                        pages: _wishlistOnboardingPages(),
                        ctaText: AppLocalizations.of(context).wishlistSignIn,
                        onCtaPressed: _goToLogin,
                        allowDismiss: false,
                        child: const SizedBox.shrink(),
                      )
                      : SafeArea(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _tabBars(),
                            Expanded(
                              child: WishlistTabContent(
                                // Remount + refetch the correct set on tab switch.
                                key: ValueKey(tabIndex),
                                type:
                                    tabIndex == 1
                                        ? WishlistType.REEL
                                        : WishlistType.PROPERTY,
                              ),
                            ),
                          ],
                        ),
                      ),
            );
          },
        );
      },
    );
  }

  // Mirrors the tour flow: push login, then pop back to this screen once auth
  // completes. The auth flow reads openingPage from AuthCubit state (login_view
  // only sets isFromScheduleTour), so we must seed it via init() — otherwise
  // the post-login popUntil falls back to scheduleTourView and lands on home.
  void _goToLogin() async {
    final args = {
      "isFromScheduleTour": true,
      "openingPage": AppRoutes.wishlistView,
    };
    context.read<AuthCubit>().init(args: args);
    await NavigationService.navigateTo(AppRoutes.loginView, arguments: args);
    // Back on this screen after the login flow popped to it. If the user
    // actually signed in, refresh so the authenticated wishlist replaces the
    // onboarding overlay; if they backed out, token stays null and onboarding
    // remains.
    if (!mounted) return;
    if (token != null) {
      context.read<WishListCubit>().getAllWishlistApiCall();
    }
  }

  List<OnboardingPageData> _wishlistOnboardingPages() {
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Save',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Homes You Love',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Keep your favourite listings in one place to compare, revisit, '
            'and book showings.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wishlist/1.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Create',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Wishlists Your Way',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Sort saved homes into custom lists by city, budget, move-in date, '
            'and more.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wishlist/2.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Compare',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Homes Side by Side',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'See prices, features, and key details together so you can quickly '
            'find the right fit.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wishlist/3.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Organize',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Tours Your Way',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Save tours into custom libraries so you can keep track of the '
            'homes you want to revisit.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wishlist/4.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    ];
  }

  Widget _tabBars() {
    final tabs = [" Properties ", " Tours "];

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, value, _) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          width: 164.w,
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: List.generate(tabs.length, (index) {
              final bool isActive = value == index;
              final TextSpan span = TextSpan(
                text: tabs[index],
                style:
                    isActive
                        ? AppTextStyleSU.semiBold16(AppColors.primaryColor)
                        : AppTextStyleSU.regular16(AppColors.secondaryText),
              );

              final TextPainter textPainter = TextPainter(
                text: span,
                maxLines: 1,
                textDirection: TextDirection.ltr,
              )..layout();

              final double textWidth = textPainter.width;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (_selectedIndex.value == index) return;
                    // Leaving delete mode on tab switch — selection indexes
                    // belong to the previous tab's list and would be stale.
                    context.read<WishListCubit>().updateShowWishlistDelete(
                      false,
                    );
                    context.read<WishListCubit>().updateLastSelectedMenuOption(
                      '',
                    );
                    _selectedIndex.value = index;
                  },
                  child: SizedBox(
                    height: 48,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        RichText(text: span),
                        8.verticalSpace,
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
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
