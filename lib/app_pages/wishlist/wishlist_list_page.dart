import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/api/api_service/reels_service.dart';
import 'package:revun/app_pages/reels/reels_view.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:revun/app_pages/wishlist/widgets/empty_wishlist_widget.dart';
import 'package:revun/app_pages/wishlist/widgets/rename_wishlist_dialog.dart';
import 'package:revun/app_pages/wishlist/widgets/select_from_liked_bottomsheet.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/compare_bottom_selection.dart';
import 'package:revun/common_widget/property_list_widget.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class WishlistListPage extends StatefulWidget {
  final String title;
  final String id;
  final int wishListIndex;

  /// Property libraries vs reel (Tours) libraries — drives which data is
  /// loaded and whether the reels grid or the property list is shown.
  final WishlistType type;

  const WishlistListPage({
    super.key,
    required this.title,
    required this.id,
    required this.wishListIndex,
    this.type = WishlistType.PROPERTY,
  });

  // const WishlistListPage({super.key, required this.wishListIndex});

  @override
  State<WishlistListPage> createState() => _WishlistListPageState();
}

class _WishlistListPageState extends State<WishlistListPage> {
  bool get _isReel => widget.type == WishlistType.REEL;

  @override
  void initState() {
    final wishListCubit = context.read<WishListCubit>();
    wishListCubit.updateWishlistTitle(widget.title);

    // index 0 = "All Saved" (liked) feed; other index = a specific library.
    if (widget.wishListIndex != 0) {
      wishListCubit.getWishlistDetailsApiCall(widget.id, type: widget.type);
    } else {
      wishListCubit.getAllLikedApiCall(type: widget.type);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final wishListCubit = context.read<WishListCubit>();
    return BlocBuilder<WishListCubit, WishListState>(
      builder: (context, state) {
        return Scaffold(
          appBar:
              state.showBottomButton
                  ? AppBar(
                    backgroundColor: Colors.white,
                    leading: GestureDetector(
                      onTap:
                          () => context
                              .read<WishListCubit>()
                              .updateCurrentMenuOption(""),
                      child: Container(
                        height: 40.h,
                        width: 40.w,
                        margin: EdgeInsets.fromLTRB(12.w, 8, 8, 8),
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          // color: AppColors.backButtonBGColor,
                          // borderRadius: BorderRadius.circular(60.r),
                          // border: Border.all(
                          //   color: AppColors.backButtonBorderColor,
                          //   width: 1.5,
                          // ),
                        ),
                        child: SvgPicture.asset(
                          ImagePath.closeIcon,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    leadingWidth: 60.w,
                    actions: [
                      Text(
                        "${_isReel ? state.selectedReelItemsList.length : state.selectedItemsList.length} Selected",
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                        ),
                      ),
                      16.horizontalSpace,
                    ],
                  )
                  : CommonAppbar(
                    title: state.wishlistTitle ?? '',
                    actions: [
                      if (_isReel
                          ? (widget.wishListIndex == 0
                              ? state.likedReelsList?.isNotEmpty == true
                              : state.wishlistDetailsModel?.reels?.isNotEmpty ==
                                  true)
                          : (widget.wishListIndex == 0
                              ? state.likedPropertiesList?.isNotEmpty == true
                              : state
                                      .wishlistDetailsModel
                                      ?.properties
                                      ?.isNotEmpty ==
                                  true))
                        GestureDetector(
                          onTapDown: (details) {
                            _showCustomMenu(
                              context,
                              details.globalPosition,
                              state.currentMenuOption,
                              state.wishlistTitle ?? '',
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 7.h,
                            ),
                            child: const Icon(
                              Icons.more_vert,
                              color: Colors.black,
                              size: 22,
                            ),
                          ),
                        ),
                      16.horizontalSpace,
                    ],
                  ),
          body:
              _isReel
                  ? _buildReelsBody(state)
                  : Column(
                    children: [
                      (widget.wishListIndex == 0
                              ? state.likedPropertiesList?.isEmpty == true
                              : state
                                      .wishlistDetailsModel
                                      ?.properties
                                      ?.isEmpty ==
                                  true)
                          ? const SizedBox.shrink()
                          : 24.verticalSpace,

                      state.isLoading
                          ? AppLoader()
                          : SizedBox(
                            height: getScreenHeight() - 143,
                            child: Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                (widget.wishListIndex == 0
                                        ? state.likedPropertiesList?.isEmpty ==
                                            true
                                        : state
                                                .wishlistDetailsModel
                                                ?.properties
                                                ?.isEmpty ==
                                            true)
                                    ? Align(
                                      alignment: Alignment.topCenter,
                                      child: EmptyWishlistWidget(
                                        wishlistName: state.wishlistTitle ?? '',
                                        wishListId: widget.id,
                                      ),
                                    )
                                    : ListView.separated(
                                      shrinkWrap: true,
                                      itemCount:
                                          widget.wishListIndex == 0
                                              ? (state
                                                      .likedPropertiesList
                                                      ?.length ??
                                                  0)
                                              : state
                                                      .wishlistDetailsModel
                                                      ?.properties
                                                      ?.length ??
                                                  0,
                                      physics: const BouncingScrollPhysics(),
                                      padding: EdgeInsets.only(bottom: 110),
                                      separatorBuilder:
                                          (context, index) => 24.verticalSpace,
                                      itemBuilder: (context, index) {
                                        PropertiesListData? property =
                                            (widget.wishListIndex == 0
                                                ? state
                                                    .likedPropertiesList![index]
                                                : state
                                                    .wishlistDetailsModel
                                                    ?.properties?[index]);
                                        return PropertyListWidget(
                                          propertyId: property?.id,
                                          price:
                                              (property?.price ?? 0).toDouble(),
                                          onTap: () {
                                            NavigationService.navigateTo(
                                              AppRoutes.propertyDetailsView,
                                              arguments: {"id": property?.id},
                                            );
                                          },
                                          image: property?.thumbnailUrl ?? '',
                                          address:
                                              (property?.city != null &&
                                                      property?.province !=
                                                          null)
                                                  ? [
                                                    property?.city,
                                                    property?.province,
                                                  ].join(",")
                                                  : "-",
                                          // address: property?.address??'',
                                          bed: property?.bedrooms ?? '',
                                          bath:
                                              property?.bathrooms.toString() ??
                                              '',
                                          isFavourite: true,
                                          showCheckBox: state.showBottomButton,
                                          selectedCheckBox: state
                                              .selectedItemsList
                                              .contains(property),
                                          onChangeCheckbox: (value) {
                                            wishListCubit
                                                .updateSelectedWishListItems(
                                                  property!,
                                                  value!,
                                                );
                                          },
                                          onCompareTap: () {
                                            context
                                                .read<WishListCubit>()
                                                .updateCurrentMenuOption(
                                                  'compare',
                                                );
                                          },
                                          onHeartTap: () {
                                            wishListCubit.deleteWishlistItem(
                                              property!,
                                            );
                                            if (widget.wishListIndex == 0) {
                                              wishListCubit.removeLikedApiCall([
                                                property.id!,
                                              ]);
                                            } else {
                                              wishListCubit
                                                  .deleteWishlistProperties(
                                                    propertyIds: [property.id!],
                                                    wishlistId: widget.id,
                                                  );
                                            }
                                            context
                                                .read<WishListCubit>()
                                                .getAllWishlistApiCall();
                                            // wishListCubit.unFavoriteProperty(
                                            //   index: index,
                                            //   mainWishlistIndex: widget.wishListIndex,
                                            // );
                                          },
                                        );
                                      },
                                    ),

                                /// Bottom button
                                state.currentMenuOption == "compare"
                                    ? Positioned(
                                      bottom: 0,
                                      child: SafeArea(
                                        bottom: false,
                                        child: CompareBottomSelection(
                                          propertiesList:
                                              state.selectedItemsList,
                                        ),
                                      ),
                                    )
                                    : Positioned(
                                      bottom: 40.h,
                                      child: SafeArea(
                                        child: Visibility(
                                          visible:
                                              state.showBottomButton &&
                                              state
                                                  .selectedItemsList
                                                  .isNotEmpty,
                                          child: GestureDetector(
                                            onTap:
                                                () => wishListCubit
                                                    .onTapBottomButton(
                                                      state.wishlistTitle ?? '',
                                                      widget.wishListIndex,
                                                      widget.id,
                                                    ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                              child: BackdropFilter(
                                                filter: ImageFilter.blur(
                                                  sigmaX: 15,
                                                  sigmaY: 15,
                                                ),
                                                child: Container(
                                                  height: 50.h,
                                                  // width: 147.w,
                                                  padding: EdgeInsets.symmetric(
                                                    vertical: 12.h,
                                                    horizontal: 24.w,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors
                                                        .newSurfaceColor
                                                        .withValues(alpha: 0.5),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16.r,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          AppColors
                                                              .textWhiteColor,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      SvgPicture.asset(
                                                        height: 24.h,
                                                        width: 24.w,
                                                        _getBottomButtonIcon(
                                                          state.currentMenuOption ??
                                                              '',
                                                        ),
                                                        colorFilter:
                                                            const ColorFilter.mode(
                                                              AppColors
                                                                  .textWhiteColor,
                                                              BlendMode.srcIn,
                                                            ),
                                                      ),
                                                      10.horizontalSpace,
                                                      Text(
                                                        state.currentMenuOption ==
                                                                "delete liked"
                                                            ? AppLocalizations.of(
                                                              context,
                                                            ).wishlistDelete
                                                            : (state.currentMenuOption ??
                                                                    '')
                                                                .capitalize(),
                                                        style:
                                                            AppTextStyleSU.semiBold16(
                                                              AppColors
                                                                  .textWhiteColor,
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
                                    ),

                                Positioned(
                                  bottom: 0,
                                  child:
                                      (widget.wishListIndex == 0
                                              ? state
                                                      .likedPropertiesList
                                                      ?.isEmpty ==
                                                  true
                                              : state
                                                      .wishlistDetailsModel
                                                      ?.properties
                                                      ?.isEmpty ==
                                                  true)
                                          ? SafeArea(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  _isReel
                                                      ? "Start saving properties to see them in All saved.\nOnce you've saved some, you can create libraries\nto keep them organized."
                                                      : AppLocalizations.of(
                                                        context,
                                                      ).wishlistEmptyAllSavedHint,
                                                  style:
                                                      AppTextStyleSU.regular16(
                                                        AppColors.subTextColor,
                                                      ).copyWith(height: 1.2),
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
                                                    width:
                                                        getScreenWidth() - 32,
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppColors
                                                              .newPrimaryColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      AppLocalizations.of(
                                                        context,
                                                      ).wishlistBrowseProperties,
                                                      style:
                                                          AppTextStyleSU.semiBold18(
                                                            AppColors
                                                                .textWhiteColor,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                          : SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
        );
      },
    );
  }

  /// Reels-in-wishlist grid (Figma 804-17531): 2-col mosaic of reel
  /// thumbnails, each with a bottom gradient + bed/bath counts.
  Widget _buildReelsBody(WishListState state) {
    if (state.isLoading) {
      return AppLoader();
    }
    final List<Reel> reels =
        (widget.wishListIndex == 0
            ? state.likedReelsList
            : state.wishlistDetailsModel?.reels) ??
        <Reel>[];
    if (reels.isEmpty) {
      return EmptyWishlistWidget(
        wishlistName: state.wishlistTitle ?? '',
        wishListId: widget.id,
        title: AppLocalizations.of(context).wishlistNoSavedReels,
      );
    }
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        GridView.builder(
          padding: EdgeInsets.only(top: 20.h, bottom: 12.h),
          physics: const BouncingScrollPhysics(),
          itemCount: reels.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 1,
            mainAxisSpacing: 1,
            mainAxisExtent: 220.h,
          ),
          itemBuilder: (context, index) => _reelCard(state, reels[index]),
        ),
        if (state.showBottomButton && state.selectedReelItemsList.isNotEmpty)
          Positioned(
            bottom: 40.h,
            child: SafeArea(
              child: GestureDetector(
                onTap:
                    () => context.read<WishListCubit>().onTapReelBottomButton(
                      widget.wishListIndex,
                      widget.id,
                    ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      height: 50.h,
                      padding: EdgeInsets.symmetric(
                        vertical: 12.h,
                        horizontal: 24.w,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.newSurfaceColor.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppColors.textWhiteColor,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            height: 24.h,
                            width: 24.w,
                            _getBottomButtonIcon(state.currentMenuOption ?? ''),
                            colorFilter: const ColorFilter.mode(
                              AppColors.textWhiteColor,
                              BlendMode.srcIn,
                            ),
                          ),
                          10.horizontalSpace,
                          Text(
                            state.currentMenuOption == "delete liked"
                                ? AppLocalizations.of(context).wishlistDelete
                                : _menuOptionLabel(state.currentMenuOption),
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
  }

  // Reels use "library" wording instead of "wishlist".
  String _menuOptionLabel(String? option) {
    final raw = option ?? '';
    if (_isReel) {
      return raw
          .replaceAll(RegExp('wishlist', caseSensitive: false), 'library')
          .capitalize();
    }
    return raw.capitalize();
  }

  Widget _reelCard(WishListState state, Reel reel) {
    final thumb = reel.thumbnailUrl;
    final property = reel.property;
    final beds = property?.bedrooms ?? '0';
    final baths = _trimNumber(property?.bathrooms);
    final bool selected = state.selectedReelItemsList.contains(reel);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (state.showBottomButton) {
          context.read<WishListCubit>().updateSelectedReelItems(reel);
        } else {
          _openSingleReel(reel);
        }
      },
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(color: AppColors.lightGrayBorderColor),
        child: Stack(
          fit: StackFit.expand,
          children: [
            (thumb != null && thumb.isNotEmpty)
                ? CachedNetworkImage(imageUrl: thumb, fit: BoxFit.cover)
                : Image.asset(tempImage[0], fit: BoxFit.cover),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                width: double.infinity,
                height: 40.h,
                padding: EdgeInsets.all(8.w),
                alignment: Alignment.bottomLeft,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black],
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _reelStat(
                      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.83496 10.8369H18.0039C18.7327 10.8371 19.3516 11.4728 19.3516 12.2852V18.4092C19.3516 18.4717 19.3067 18.4961 19.2842 18.4961C19.2615 18.4959 19.2178 18.4715 19.2178 18.4092V17.1348H4.62109V18.4092C4.62109 18.4717 4.57725 18.496 4.55469 18.4961C4.53212 18.4961 4.4873 18.4717 4.4873 18.4092V12.2852C4.4873 11.4729 5.10629 10.8372 5.83496 10.8369ZM4.62109 16.9619H18.9639V16.708H19.2178V15.0938H4.62109V16.9619Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M6.83398 5.9541H17.0059C17.4327 5.95417 17.8078 6.06454 18.0684 6.22852C18.3326 6.39489 18.4473 6.59287 18.4473 6.76855V9.27344C18.4281 9.28096 18.3992 9.29004 18.3613 9.29004H16.1973C16.1929 9.18359 16.1713 9.07851 16.1309 8.97754H16.1318L15.793 8.12402L15.792 8.12305C15.6664 7.80842 15.3928 7.56725 15.0674 7.40723C14.7387 7.2457 14.3359 7.1553 13.9121 7.15527H9.92676C9.50252 7.15527 9.09922 7.24561 8.77051 7.40723C8.44498 7.56737 8.17099 7.80926 8.0459 8.12402L7.70703 8.97754C7.66679 9.07851 7.646 9.18366 7.6416 9.29004H5.47754C5.43939 9.29002 5.41076 9.28102 5.3916 9.27344V6.76855C5.3916 6.59261 5.50636 6.39489 5.77051 6.22852C6.03118 6.06434 6.40684 5.9541 6.83398 5.9541Z" fill="white" stroke="white" stroke-width="0.506757"/>
</svg>
''',
                      beds,
                    ),
                    8.horizontalSpace,
                    _reelStat(
                      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.2793 8.86328C7.38854 8.86328 7.47752 8.95228 7.47754 9.06152C7.47754 9.17079 7.38856 9.25977 7.2793 9.25977C7.17005 9.25974 7.08105 9.17077 7.08105 9.06152C7.08108 8.9523 7.17007 8.8633 7.2793 8.86328Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M7.29492 4.35156C7.90137 4.35156 8.39544 4.84571 8.39551 5.45215C8.39551 6.05864 7.90141 6.55273 7.29492 6.55273C6.68849 6.55266 6.19434 6.0586 6.19434 5.45215C6.19441 4.84576 6.68853 4.35163 7.29492 4.35156Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M10.4336 7.05566C11.289 7.05566 11.9853 7.75203 11.9854 8.60742C11.9854 9.4629 11.2891 10.1592 10.4336 10.1592C9.5782 10.1591 8.88184 9.46284 8.88184 8.60742C8.88193 7.75209 9.57826 7.05576 10.4336 7.05566Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M11.0693 11.6006V15.4082C11.0693 15.5177 10.9806 15.6064 10.8711 15.6064H8.16406C8.05462 15.6064 7.96582 15.5177 7.96582 15.4082V11.6006H11.0693Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M15.8984 4.35156C16.7538 4.35158 17.4501 5.04794 17.4502 5.90332V11.6016H18.6055C18.9639 11.6016 19.2549 11.8925 19.2549 12.251C19.2547 12.6092 18.9638 12.8994 18.6055 12.8994H12.4814V11.6016H17.0547V10.1621H16.3496C16.2403 10.1621 16.1516 10.0741 16.1514 9.96484C16.1514 9.85538 16.2401 9.7666 16.3496 9.7666H17.0547V5.90332C17.0546 5.266 16.5358 4.74807 15.8984 4.74805C15.2611 4.74805 14.7423 5.26598 14.7422 5.90332V6.35449C14.7422 6.4639 14.6543 6.55264 14.5449 6.55273C14.4355 6.55273 14.3467 6.46396 14.3467 6.35449V5.90332C14.3468 5.04793 15.043 4.35156 15.8984 4.35156Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M5 11.6006H6.55176V12.8994H5C4.64158 12.8994 4.35059 12.6084 4.35059 12.25C4.35063 11.8916 4.64159 11.6006 5 11.6006Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M6.5498 14.3086V15.4092C6.5498 16.2954 7.27002 17.0164 8.15625 17.0166H10.8643C11.7504 17.0164 12.4707 16.2954 12.4707 15.4092V14.3086H18.2041L17.8701 15.9795C17.7203 16.7278 17.2802 17.3832 16.6904 17.8008L16.4453 17.9746L16.6582 18.1865L17.3232 18.8516H18.1436C18.2529 18.8516 18.3407 18.9395 18.3408 19.0488C18.3408 19.1583 18.253 19.247 18.1436 19.2471H17.2412C17.1889 19.2471 17.1387 19.2264 17.1016 19.1895V19.1885L16.1699 18.2578L16.0596 18.1475L15.9121 18.1953C15.6253 18.2887 15.3276 18.3447 15.0215 18.3447H8.57129C8.26515 18.3447 7.96745 18.2887 7.68066 18.1953L7.5332 18.1475L7.42285 18.2578L6.49121 19.1885V19.1895C6.45411 19.2264 6.4039 19.2471 6.35156 19.2471H5.44922C5.33977 19.247 5.25098 19.1583 5.25098 19.0488C5.25113 18.9395 5.33987 18.8516 5.44922 18.8516H6.26953L7.14648 17.9746L6.90137 17.8008C6.31177 17.3831 5.87245 16.7277 5.72266 15.9795L5.38867 14.3086H6.5498Z" fill="white" stroke="white" stroke-width="0.506757"/>
</svg>
''',
                      baths,
                    ),
                  ],
                ),
              ),
            ),
            if (state.showBottomButton)
              Positioned(
                top: 8.h,
                left: 8.w,
                child: Transform.scale(
                  scale: 1.1,
                  // Square checkbox matching the Properties tab
                  // (PropertyListWidget): default Material shape, navy border.
                  child: Checkbox(
                    value: selected,
                    checkColor: Colors.white,
                    fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.newPrimaryColor;
                      }
                      return Colors.white;
                    }),
                    side: const BorderSide(
                      color: AppColors.newPrimaryColor,
                      width: 2,
                    ),
                    onChanged:
                        (_) => context
                            .read<WishListCubit>()
                            .updateSelectedReelItems(reel),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSingleReel(Reel reel) async {
    // Fetch the full reel by id so the player shows fresh isLiked / isBookmarked
    // (the wishlist copy can be stale). Fall back to the wishlist reel on
    // failure. A short loader covers the single round-trip.
    final id = reel.id ?? '';
    Reel toOpen = reel;
    if (id.isNotEmpty) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        builder:
            (_) => const Center(
              child: CupertinoActivityIndicator(color: Colors.white),
            ),
      );
      toOpen = await ReelsService.getReelById(id) ?? reel;
      if (!mounted) return;
      Navigator.of(context).pop(); // dismiss loader
    }
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReelsView(initialReels: [toOpen])),
    );
  }

  Widget _reelStat(String icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.string(icon),
        4.horizontalSpace,
        Text(value, style: AppTextStyleSU.regular16(AppColors.textWhiteColor)),
      ],
    );
  }

  String _trimNumber(num? value) {
    if (value == null) return '0';
    if (value == value.toInt()) return value.toInt().toString();
    return value.toString();
  }

  void _showCustomMenu(
    BuildContext context,
    Offset position,
    String? currentSelection,
    String title,
  ) {
    showMenu(
      context: context,
      menuPadding: EdgeInsets.zero,
      constraints: BoxConstraints(maxWidth: 180.w),
      position: RelativeRect.fromLTRB(20.w, 118.h, 15.w, 0),
      // position: RelativeRect.fromLTRB(position.dx, MediaQuery.of(context).viewInsets.top + 67.h, 0, 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4.r),
        side: BorderSide(color: AppColors.backButtonBorderColor),
      ),
      items:
          widget.wishListIndex == 0
              ? [
                _buildPopupMenuItem(
                  title:
                      _isReel
                          ? "Add to library"
                          : AppLocalizations.of(context).wishlistAddToWishlist,
                  icon: ImagePath.addIcon,
                  value: 'add to wishlist',
                  isSelected: currentSelection == 'add to wishlist',
                ),
                _buildPopupMenuItem(
                  title: AppLocalizations.of(context).wishlistCompare,
                  icon: ImagePath.compareIcon,
                  value: 'compare',
                  isSelected: currentSelection == 'compare',
                ),
                _buildPopupMenuItem(
                  title: AppLocalizations.of(context).wishlistDelete,
                  icon: ImagePath.wishlistDeleteIcon,
                  value: 'delete liked',
                  isSelected: currentSelection == 'delete liked',
                  color: Color(0xFFEB1C26),
                ),
              ]
              : [
                _buildPopupMenuItem(
                  title: AppLocalizations.of(context).wishlistMove,
                  icon: ImagePath.moveIcon,
                  value: 'move',
                  isSelected: currentSelection == 'move',
                ),
                _buildPopupMenuItem(
                  title: AppLocalizations.of(context).wishlistCompare,
                  icon: ImagePath.compareIcon,
                  value: 'compare',
                  isSelected: currentSelection == 'compare',
                ),
                _buildPopupMenuItem(
                  title: AppLocalizations.of(context).wishlistRename,
                  icon: ImagePath.renameIcon,
                  value: 'rename',
                  isSelected: currentSelection == 'rename',
                ),
                _buildPopupMenuItem(
                  title: AppLocalizations.of(context).wishlistDelete,
                  icon: ImagePath.wishlistDeleteIcon,
                  value: 'delete',
                  isSelected: currentSelection == 'delete',
                  color: Color(0xFFEB1C26),
                ),
              ],
      elevation: 4,
      color: Colors.white,
    ).then((value) {
      context.read<WishListCubit>().updateCurrentMenuOption(value);
      if (value != null) {
        if (value == 'add') {
          showModalBottomSheet(
            barrierColor: Colors.transparent,
            context: context,
            builder:
                (context) => SelectFromLikedBottomSheet(
                  onDoneTap: (selectedList) async {
                    await context.read<WishListCubit>().addToWishListApiCall(
                      selectedList.map((e) => e.id!).toList(),
                      widget.id,
                    );
                    context.read<WishListCubit>().addMoreToWishList(widget.id);
                    context.read<WishListCubit>().getAllWishlistApiCall();
                    NavigationService.goBack;
                  },
                ),
            isScrollControlled: true,
            useSafeArea: true,
          );
        } else if (value == 'isMenuOptionSelected') {
        } else if (value == 'rename') {
          showDialog(
            context: NavigationService.context,
            builder:
                (context) => RenameWishlistDialog(
                  dialogTitle: _isReel ? "Rename this library" : "Rename This Wishlist",
                  hintText: _isReel ? "Rename library" : "Rename Wishlist",
                  emptyErrorText: _isReel
                      ? "Please enter library name"
                      : "Please enter wishlist name",
                  onCreatePressed: (value) {
                    if (value != null) {
                      context.read<WishListCubit>().updateWishlistTitle(
                        value,
                        index: widget.wishListIndex,
                      );
                      context.read<WishListCubit>().renameWishlist(
                        wishlistId: widget.id,
                        name: value,
                      );
                    }
                    NavigationService.goBack;
                  },
                  wishlistName: title,
                ),
          );
        }
        print("Selected: $value");
      }
      // if(value == 'move') {
      //   context.read<WishListCubit>().updateCurrentMenuOption(value);
      // } else {
      //   context.read<WishListCubit>().updateCurrentMenuOption(null);
      // }
    });
  }

  PopupMenuItem _buildPopupMenuItem({
    required String title,
    required String icon,
    required String value,
    required isSelected,
    Color? color,
  }) {
    return PopupMenuItem(
      value: value,
      padding: EdgeInsets.zero,
      height: 48.h,
      child: IntrinsicWidth(
        child: Container(
          height: 35.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          constraints: BoxConstraints(minWidth: 180.w, maxWidth: 180.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.r),
            color: isSelected ? AppColors.newPrimaryColor : null,
          ),
          child: Row(
            children: [
              4.horizontalSpace,
              SvgPicture.asset(
                icon,
                height: 20.h,
                width: 20.w,
                fit: BoxFit.fill,
                colorFilter:
                    isSelected
                        ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                        : ColorFilter.mode(
                          color ?? AppColors.primaryColor,
                          BlendMode.srcIn,
                        ),
              ),
              8.horizontalSpace,
              Text(
                title,
                style: AppTextStyleSU.regular16(
                  isSelected
                      ? AppColors.textWhiteColor
                      : color ?? AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _getBottomButtonIcon(String value) {
    switch (value) {
      case 'add':
        return ImagePath.addIcon;
      case 'move':
        return ImagePath.moveIcon;
      case 'compare':
        return ImagePath.compareIcon;
      case 'rename':
        return ImagePath.renameIcon;
      case 'delete':
        return ImagePath.wishlistDeleteIcon;
      case 'delete liked':
        return ImagePath.wishlistDeleteIcon;
      default:
        return ImagePath.addIcon;
    }
  }
}
