import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

/// Guest prompt shown when an unauthenticated user tries to save a property or
/// tour. Presents a horizontal carousel of wishlist features over the current
/// screen and a Sign In CTA. Sign In routes to login (which lands on home once
/// auth completes — the standard flow, no return-to-origin here).
class WishlistAuthenticationBottomSheet extends StatelessWidget {
  const WishlistAuthenticationBottomSheet({super.key});

  static void show(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder: (context) => const WishlistAuthenticationBottomSheet(),
    );
  }

  static const List<_FeatureCard> _cards = [
    _FeatureCard(
      highlight: 'Save',
      rest: ' Homes You Love',
      image: 'assets/tutorial/wishlist/1.png',
    ),
    _FeatureCard(
      highlight: 'Create',
      rest: ' Wishlists Your Way',
      image: 'assets/tutorial/wishlist/2.png',
    ),
    _FeatureCard(
      highlight: 'Compare',
      rest: ' Home Side by Side',
      image: 'assets/tutorial/wishlist/3.png',
    ),
    _FeatureCard(
      highlight: 'Organize',
      rest: ' Tours Your Way',
      image: 'assets/tutorial/wishlist/4.png',
    ),
  ];

  // Go to login, then let the auth flow pop back to home (openingPage), and
  // reopen this wishlist pop-up there once the user has actually signed in.
  // AuthCubit.init seeds openingPage (login_view only reads isFromScheduleTour),
  // otherwise the post-login popUntil can't find home and lands on splash/root.
  void _onSignIn(BuildContext context) async {
    final args = {
      "isFromScheduleTour": true,
      "openingPage": AppRoutes.bottomNavigationBarView,
    };
    context.read<AuthCubit>().init(args: args);
    await NavigationService.navigateTo(AppRoutes.loginView, arguments: args);
    // if (token != null) {
    //   final ctx = NavigationService.context;
    //   if (ctx != null) show(ctx);
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.textWhiteColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 0, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 70.w,
                  height: 3.h,
                  margin: EdgeInsets.only(right: 16.w),
                  decoration: BoxDecoration(
                    color: AppColors.textClayColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
              24.verticalSpace,
              RichText(
                text: TextSpan(
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).wishlistSavedHighlight,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                    TextSpan(
                      text: AppLocalizations.of(context).wishlistSavedRest,
                    ),
                  ],
                ),
              ),
              12.verticalSpace,
              RichText(
                text: TextSpan(
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).wishlistSignInPrefix,
                    ),
                    TextSpan(
                      text: AppLocalizations.of(context).wishlistSignInHighlight,
                      style: AppTextStyleSU.semiBold16(AppColors.subTextColor),
                    ),
                    TextSpan(
                      text: AppLocalizations.of(context).wishlistSignInSuffix,
                    ),
                  ],
                ),
              ),
              34.verticalSpace,
              Stack(
                children: [
                  SizedBox(
                    height: 427.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.only(right: 16.w),
                      itemCount: _cards.length,
                      separatorBuilder: (_, __) => 28.horizontalSpace,
                      itemBuilder: (context, index) => _card(_cards[index]),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: EdgeInsets.only(right: 16.w),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: AppCommonButton(
                          text: AppLocalizations.of(context).wishlistSignIn,
                          elevation: 0,
                          onPressed: () => _onSignIn(context),
                          backgroundColor: AppColors.newPrimaryColor,
                          disabledBackgroundColor:
                              AppColors.lightGrayBorderColor,
                          borderRadius: BorderRadius.circular(16.r),
                          borderColor: AppColors.newPrimaryColor,
                          child: Text(
                            AppLocalizations.of(context).wishlistSignIn,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(_FeatureCard card) {
    return SizedBox(
      width: 182.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.semiBold13(AppColors.primaryColor),
              children: [
                TextSpan(
                  text: card.highlight,
                  style: AppTextStyleSU.semiBold13(AppColors.newPrimaryColor),
                ),
                TextSpan(text: card.rest),
              ],
            ),
          ),
          12.verticalSpace,
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: Image.asset(
                card.image,
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => const SizedBox(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard {
  final String highlight;
  final String rest;
  final String image;

  const _FeatureCard({
    required this.highlight,
    required this.rest,
    required this.image,
  });
}
