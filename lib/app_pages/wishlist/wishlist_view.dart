import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:revun/app_pages/wishlist/widgets/delete_from_wishlist_dialog.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/create_wishlist_pop_widget.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/all_wishlist_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class WishlistView extends StatefulWidget {
  const WishlistView({super.key});

  @override
  State<WishlistView> createState() => _WishlistViewState();
}

class _WishlistViewState extends State<WishlistView> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);

  @override
  void initState() {
    context.read<WishListCubit>().updateShowWishlistDelete(false);
    context.read<WishListCubit>().getAllWishlistApiCall();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WishListCubit, WishListState>(
      builder: (context, state) {
        return Scaffold(
          appBar:
              (token == null)
                  ? null
                  : state.showWishlistDelete
                  ? AppBar(
                    backgroundColor: Colors.white,
                    leading: GestureDetector(
                      onTap: () {
                        context
                            .read<WishListCubit>()
                            .updateLastSelectedMenuOption('');
                        context.read<WishListCubit>().updateShowWishlistDelete(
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
                            : AppLocalizations.of(context).wishlistSavedTitle,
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
                                        .updateLastSelectedMenuOption('delete');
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
                                      borderRadius: BorderRadius.circular(60.r),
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
                    child: BlocBuilder<WishListCubit, WishListState>(
                      builder: (context, state) {
                        List<AllWishlistData> fullWishList =
                            state.getAllWishlistModel?.data ?? [];
                        if (fullWishList.isEmpty) {
                          return AppLoader();
                        }
                        return Stack(
                          fit: StackFit.expand,
                          alignment: Alignment.bottomCenter,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _tabBars(),
                                if (!state.showWishlistDelete) 24.verticalSpace,
                                if (!state.showWishlistDelete)
                                  Container(
                                    height: 173.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: InkWell(
                                            onTap: () {
                                              if (state.showWishlistDelete) {
                                                //todo
                                              } else {
                                                NavigationService.navigateTo(
                                                  AppRoutes.wishlistListView,
                                                  arguments: {
                                                    "title":
                                                        fullWishList[0].name,
                                                    "id": fullWishList[0].id,
                                                    "wishListIndex": 0,
                                                  },
                                                );
                                              }
                                            },
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              child: Stack(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                children: [
                                                  GridView.builder(
                                                    itemCount: 4,
                                                    physics:
                                                        NeverScrollableScrollPhysics(),
                                                    gridDelegate:
                                                        SliverGridDelegateWithFixedCrossAxisCount(
                                                          crossAxisCount: 2,
                                                          mainAxisSpacing: 5,
                                                          crossAxisSpacing: 5,
                                                        ),
                                                    itemBuilder: (
                                                      context,
                                                      index,
                                                    ) {
                                                      if (index >=
                                                          (state
                                                                  .getAllWishlistModel
                                                                  ?.data?[0]
                                                                  .count ??
                                                              0)) {
                                                        return Container(
                                                          height:
                                                              double.infinity,
                                                          color:
                                                              AppColors
                                                                  .lightGrayBorderColor,
                                                        );
                                                      }
                                                      final propertyThumbs =
                                                          state
                                                              .getAllWishlistModel
                                                              ?.data?[0]
                                                              .properties ??
                                                          const <String>[];
                                                      final url =
                                                          index <
                                                                  propertyThumbs
                                                                      .length
                                                              ? propertyThumbs[index]
                                                              : null;
                                                      if (url != null &&
                                                          url.isNotEmpty) {
                                                        return AppCacheImage(
                                                          url: url,
                                                          height:
                                                              double.infinity,
                                                          fit: BoxFit.cover,
                                                        );
                                                      }
                                                      return Image.asset(
                                                        tempImage[getRandomBedUpTo3()],
                                                        height: double.infinity,
                                                        fit: BoxFit.cover,
                                                      );
                                                    },
                                                  ),
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.vertical(
                                                          bottom:
                                                              Radius.circular(
                                                                8.r,
                                                              ),
                                                        ),
                                                    child: BackdropFilter(
                                                      filter: ImageFilter.blur(
                                                        sigmaX: 15,
                                                        sigmaY: 15,
                                                      ),
                                                      child: Container(
                                                        height: 50.h,
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 8.w,
                                                              vertical: 8.h,
                                                            ),
                                                        alignment:
                                                            Alignment.center,
                                                        decoration: BoxDecoration(
                                                          color:
                                                              AppColors
                                                                  .iconOverlayColor,
                                                        ),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Expanded(
                                                              child: Text(
                                                                fullWishList[0]
                                                                        .name ??
                                                                    '',
                                                                style: AppTextStyleSU.semiBold18(
                                                                  AppColors
                                                                      .textWhiteColor,
                                                                ),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                            Text(
                                                              "${fullWishList[0].count?..toInt()}",
                                                              style: AppTextStyleSU.regular16(
                                                                AppColors
                                                                    .textWhiteColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        16.horizontalSpace,
                                        Expanded(
                                          child: InkWell(
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder:
                                                    (
                                                      context,
                                                    ) => CreateWishlistPopWidget(
                                                      onCreatePressed: (
                                                        value,
                                                      ) async {
                                                        if (value != null ||
                                                            value!.isNotEmpty) {
                                                          NavigationService
                                                              .goBack;
                                                          AllWishlistData?
                                                          data = await context
                                                              .read<
                                                                WishListCubit
                                                              >()
                                                              .createWishlistApiCall(
                                                                value,
                                                                isNavigateToNext:
                                                                    true,
                                                              );
                                                          await Future.delayed(
                                                            Durations
                                                                .extralong4,
                                                          );
                                                          NavigationService.navigateTo(
                                                            AppRoutes
                                                                .wishlistListView,
                                                            arguments: {
                                                              "title":
                                                                  data?.name,
                                                              "id": data?.id,
                                                              "wishListIndex":
                                                                  state
                                                                      .getAllWishlistModel!
                                                                      .data!
                                                                      .length +
                                                                  1,
                                                            },
                                                          );
                                                        }
                                                      },
                                                    ),
                                              );
                                            },
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              child: Stack(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                children: [
                                                  Image.asset(
                                                    ImagePath
                                                        .createWishlistImage,
                                                    height: 173.h,
                                                    fit: BoxFit.fitWidth,
                                                  ),
                                                  Container(
                                                    height: 173.h,
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end:
                                                            Alignment
                                                                .bottomCenter,
                                                        colors: [
                                                          Color(
                                                            0xFF1154B3,
                                                          ).withValues(
                                                            alpha: 0.2,
                                                          ),
                                                          Color(
                                                            0xFF001D3D,
                                                          ).withValues(
                                                            alpha: 0.6,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.vertical(
                                                          bottom:
                                                              Radius.circular(
                                                                8.r,
                                                              ),
                                                        ),
                                                    child: BackdropFilter(
                                                      filter: ImageFilter.blur(
                                                        sigmaX: 15,
                                                        sigmaY: 15,
                                                      ),
                                                      child: Container(
                                                        height: 48.h,
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 8.w,
                                                            ),
                                                        alignment:
                                                            Alignment.center,
                                                        decoration:
                                                            BoxDecoration(
                                                              color: AppColors
                                                                  .primaryColor
                                                                  .withValues(
                                                                    alpha: 0.3,
                                                                  ),
                                                            ),
                                                        child: Text(
                                                          AppLocalizations.of(
                                                            context,
                                                          ).wishlistCreateWishlist,
                                                          style: AppTextStyleSU.semiBold18(
                                                            AppColors
                                                                .textWhiteColor,
                                                          ),
                                                          maxLines: 1,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Positioned(
                                                    top: 58.h,
                                                    child: Container(
                                                      height: 48.h,
                                                      width: 48.h,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppColors
                                                                .textWhiteColor,
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color:
                                                              AppColors
                                                                  .textWhiteColor,
                                                          width: 1.5.w,
                                                        ),
                                                      ),
                                                      child: SvgPicture.asset(
                                                        ImagePath.addIcon,
                                                        height: 24.h,
                                                        width: 24.h,
                                                        fit: BoxFit.scaleDown,
                                                        color:
                                                            AppColors
                                                                .newPrimaryColor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                24.verticalSpace,
                                if (fullWishList.skip(1).isNotEmpty)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0,
                                      ),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).wishlistWishlists,
                                        style: AppTextStyleSU.semiBold18(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ),
                                  ),
                                16.verticalSpace,
                                _gridView(state, fullWishList),
                                24.verticalSpace,
                                (fullWishList.skip(1).isEmpty)
                                    ? Expanded(
                                      child: Column(
                                        children: [
                                          const Spacer(),
                                          Visibility(
                                            visible:
                                                fullWishList.first.count == 0,
                                            child: Text(
                                              AppLocalizations.of(
                                                context,
                                              ).wishlistEmptyCreateHint,
                                              style: AppTextStyleSU.regular16(
                                                AppColors.subTextColor,
                                              ).copyWith(height: 1.3),
                                            ),
                                          ),
                                          16.verticalSpace,
                                          GestureDetector(
                                            onTap: () {
                                              Navigator.popUntil(
                                                context,
                                                (route) =>
                                                    route.settings.name ==
                                                    AppRoutes
                                                        .bottomNavigationBarView,
                                              );
                                            },
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                  ),
                                              alignment: Alignment.center,
                                              height: 50.h,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    AppColors.newPrimaryColor,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Text(
                                                AppLocalizations.of(
                                                  context,
                                                ).wishlistBrowseProperties,
                                                style:
                                                    AppTextStyleSU.semiBold18(
                                                      AppColors.textWhiteColor,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                    : SizedBox.shrink(),
                              ],
                            ),
                            Visibility(
                              visible:
                                  state.showWishlistDelete &&
                                  state.selectedWishlistItemsList.isNotEmpty,
                              child: Positioned(
                                bottom: 40.h,
                                child: GestureDetector(
                                  onTap: () {
                                    if (state
                                        .selectedWishlistItemsList
                                        .isEmpty) {
                                      ShowAppMessage.showToast(
                                        AppLocalizations.of(
                                          context,
                                        ).wishlistSelectAtLeastOneToDelete,
                                        type: ToastType.error,
                                      );
                                      return;
                                    }
                                    showDialog(
                                      context: NavigationService.context,
                                      builder:
                                          (context) => DeleteFromWishlistDialog(
                                            titleText:
                                                AppLocalizations.of(
                                                  context,
                                                ).wishlistDeleteSelectedTitle,
                                            onDeletePressed: () {
                                              context
                                                  .read<WishListCubit>()
                                                  .deleteWishlistApiCall();
                                              context
                                                  .read<WishListCubit>()
                                                  .deleteWishlist();
                                              NavigationService.goBack;
                                            },
                                            onCancelPressed: () {
                                              context
                                                  .read<WishListCubit>()
                                                  .hideSelectCheckFromMain();
                                              NavigationService.goBack;
                                            },
                                          ),
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16.r),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: 15,
                                        sigmaY: 15,
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                          horizontal: 40.w,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Color(
                                            0xFF3D6195,
                                          ).withValues(alpha: 0.5),
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFD1D5DC),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            SvgPicture.asset(
                                              height: 16.h,
                                              width: 14.w,
                                              ImagePath.wishlistDeleteIcon,
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                    AppColors.textWhiteColor,
                                                    BlendMode.srcIn,
                                                  ),
                                            ),
                                            10.horizontalSpace,
                                            Text(
                                              AppLocalizations.of(
                                                context,
                                              ).wishlistDelete,
                                              style: AppTextStyleSU.semiBold16(
                                                AppColors.textWhiteColor,
                                                textHeight: 1.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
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
                  onTap: () => _selectedIndex.value = index,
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

  Widget _gridView(state, List<AllWishlistData> fullWishList) {
    if (fullWishList.skip(1).isEmpty) {
      return Container(
        padding: const EdgeInsets.only(top: 55.0),
        alignment: Alignment.center,
        width: getScreenWidth(),
        child: Text(
          "No Wishlist Created Yet",
          style: AppTextStyleSU.semiBold20(AppColors.activeBorderColor),
        ),
      );
    }
    return Expanded(
      child: GridView.builder(
        shrinkWrap: true,
        // physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 64.h),
        itemCount: fullWishList.skip(1).length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 24,
          mainAxisExtent: 173.h,
        ),
        itemBuilder: (context, index) {
          index = index + 1;
          return InkWell(
            onTap: () {
              if (state.showWishlistDelete) {
                if (state.selectedWishlistItemsList.contains(index)) {
                  context.read<WishListCubit>().updateSelectedWishList(
                    index,
                    false,
                  );
                } else {
                  context.read<WishListCubit>().updateSelectedWishList(
                    index,
                    true,
                  );
                }
              } else {
                NavigationService.navigateTo(
                  AppRoutes.wishlistListView,
                  arguments: {
                    "title": fullWishList[index].name,
                    "id": fullWishList[index].id,
                    "wishListIndex": index,
                  },
                );
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  fullWishList[index].properties?.isEmpty == true
                      ? Image.asset(
                        tempImage[0],
                        height: double.infinity,
                        fit: BoxFit.cover,
                      )
                      : AppCacheImage(
                        key:
                            fullWishList[index].id == null
                                ? UniqueKey()
                                : Key(fullWishList[index].id!),
                        url:
                            fullWishList[index].properties?.isEmpty == true
                                ? tempImage[0]
                                : fullWishList[index].properties?.first,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(8.r),
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        height: 40.h,
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.iconOverlayColor,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                fullWishList[index].name ?? '',
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.textWhiteColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              "${fullWishList[index].count?..toInt()}",
                              style: AppTextStyleSU.regular16(
                                AppColors.textWhiteColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: index != 0 && state.showWishlistDelete,
                    child: Positioned(
                      top: 0.h,
                      right: 0.w,
                      child: Container(
                        padding: EdgeInsets.zero,
                        child: Transform.scale(
                          scale: 1.25,
                          child: Checkbox(
                            value: state.selectedWishlistItemsList.contains(
                              index,
                            ),
                            checkColor: Colors.white,
                            fillColor: WidgetStateProperty.resolveWith<Color>((
                              Set<WidgetState> states,
                            ) {
                              if (states.contains(WidgetState.selected)) {
                                return AppColors
                                    .newPrimaryColor; // When selected
                              }
                              return Colors.white; // When unselected
                            }),
                            side: BorderSide(
                              color:
                                  state.selectedWishlistItemsList.contains(
                                        index,
                                      )
                                      ? Colors.white
                                      : AppColors.newPrimaryColor,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            onChanged: (val) {
                              context
                                  .read<WishListCubit>()
                                  .updateSelectedWishList(index, val!);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _menuItem({
    required String icon,
    required String label,
    bool isSelected = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(6.r),
      ),
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            height: 16.h,
            width: 16.w,
            colorFilter:
                isSelected
                    ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                    : null,
          ),
          10.horizontalSpace,
          Text(
            label,
            style: AppTextStyleSU.regular14(
              isSelected ? AppColors.textWhiteColor : AppColors.textBlackColor,
            ),
          ),
        ],
      ),
    );
  }
}
