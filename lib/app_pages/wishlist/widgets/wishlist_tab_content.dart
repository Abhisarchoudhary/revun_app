import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:revun/app_pages/wishlist/widgets/delete_from_wishlist_dialog.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/create_wishlist_pop_widget.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/all_wishlist_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

/// The wishlist library grid (first-saved card, create card, custom-wishlist
/// grid, multi-select delete). Shared by both tabs in [WishlistView]; the only
/// difference is [type] — Properties libraries vs Tours (reel) libraries.
class WishlistTabContent extends StatefulWidget {
  final WishlistType type;

  const WishlistTabContent({super.key, required this.type});

  @override
  State<WishlistTabContent> createState() => _WishlistTabContentState();
}

class _WishlistTabContentState extends State<WishlistTabContent> {
  /// Tours tab (reel libraries) — copy says "Library", not "Wishlist".
  bool get _isReel => widget.type == WishlistType.REEL;

  /// True while this tab's library set is being fetched. The widget remounts
  /// on every tab switch (keyed by tab index), so this resets to true and shows
  /// a loader for each switch until that tab's API call returns.
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  // Load the library set for this tab's type — sends type=REEL or
  // type=PROPERTY explicitly based on which WishlistType was passed.
  Future<void> _loadWishlist() async {
    await context.read<WishListCubit>().getAllWishlistApiCall(
      type: widget.type,
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WishListCubit, WishListState>(
      builder: (context, state) {
        // Cupertino loader while this tab's data is loading after a switch.
        if (_loading) {
          return const Center(child: CupertinoActivityIndicator());
        }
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
                if (!state.showWishlistDelete) 24.verticalSpace,
                if (!state.showWishlistDelete)
                  Container(
                    height: 173.h,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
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
                                    "title": fullWishList[0].name,
                                    "id": fullWishList[0].id,
                                    "wishListIndex": 0,
                                    "type": widget.type,
                                  },
                                );
                              }
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  GridView.builder(
                                    itemCount: 4,
                                    physics: NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          mainAxisSpacing: 5,
                                          crossAxisSpacing: 5,
                                        ),
                                    itemBuilder: (context, index) {
                                      if (index >=
                                          (state
                                                  .getAllWishlistModel
                                                  ?.data?[0]
                                                  .count ??
                                              0)) {
                                        return Container(
                                          height: double.infinity,
                                          color: AppColors.lightGrayBorderColor,
                                        );
                                      }
                                      final propertyThumbs =
                                          state
                                              .getAllWishlistModel
                                              ?.data?[0]
                                              .properties ??
                                          const <String>[];
                                      final url =
                                          index < propertyThumbs.length
                                              ? propertyThumbs[index]
                                              : null;
                                      if (url != null && url.isNotEmpty) {
                                        return AppCacheImage(
                                          url: url,
                                          height: double.infinity,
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
                                    borderRadius: BorderRadius.vertical(
                                      bottom: Radius.circular(8.r),
                                    ),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: 15,
                                        sigmaY: 15,
                                      ),
                                      child: Container(
                                        height: 50.h,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 8.h,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.iconOverlayColor,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                fullWishList[0].name ?? '',
                                                style:
                                                    AppTextStyleSU.semiBold18(
                                                      AppColors.textWhiteColor,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Text(
                                              "${fullWishList[0].count?..toInt()}",
                                              style: AppTextStyleSU.regular16(
                                                AppColors.textWhiteColor,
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
                                    (context) => CreateWishlistPopWidget(
                                      isReel: _isReel,
                                      onCreatePressed: (value) async {
                                        if (value != null ||
                                            value!.isNotEmpty) {
                                          NavigationService.goBack;
                                          AllWishlistData? data = await context
                                              .read<WishListCubit>()
                                              .createWishlistApiCall(
                                                value,
                                                isNavigateToNext: true,
                                                type: widget.type,
                                              );
                                          await Future.delayed(
                                            Durations.extralong4,
                                          );
                                          NavigationService.navigateTo(
                                            AppRoutes.wishlistListView,
                                            arguments: {
                                              "title": data?.name,
                                              "id": data?.id,
                                              "wishListIndex":
                                                  state
                                                      .getAllWishlistModel!
                                                      .data!
                                                      .length +
                                                  1,
                                              "type": widget.type,
                                            },
                                          );
                                        }
                                      },
                                    ),
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Image.asset(
                                    ImagePath.createWishlistImage,
                                    height: 173.h,
                                    fit: BoxFit.fitWidth,
                                  ),
                                  Container(
                                    height: 173.h,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(
                                            0xFF1154B3,
                                          ).withValues(alpha: 0.2),
                                          Color(
                                            0xFF001D3D,
                                          ).withValues(alpha: 0.6),
                                        ],
                                      ),
                                    ),
                                  ),
                                  ClipRRect(
                                    borderRadius: BorderRadius.vertical(
                                      bottom: Radius.circular(8.r),
                                    ),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: 15,
                                        sigmaY: 15,
                                      ),
                                      child: Container(
                                        height: 48.h,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor
                                              .withValues(alpha: 0.3),
                                        ),
                                        child: Text(
                                          _isReel
                                              ? "Create Library"
                                              : AppLocalizations.of(
                                                context,
                                              ).wishlistCreateWishlist,
                                          style: AppTextStyleSU.semiBold18(
                                            AppColors.textWhiteColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                        color: AppColors.textWhiteColor,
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
                                        color: AppColors.newPrimaryColor,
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
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        widget.type == WishlistType.PROPERTY
                            ? AppLocalizations.of(context).wishlistWishlists
                            : "Libraries",
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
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
                            visible: fullWishList.first.count == 0,
                            child: Text(
                              _isReel
                                  ? "You need to save properties before you can create\na library. Once you've saved some, you can\norganize them into libraries."
                                  : AppLocalizations.of(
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
                                    AppRoutes.bottomNavigationBarView,
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              alignment: Alignment.center,
                              height: 50.h,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.newPrimaryColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).wishlistBrowseProperties,
                                style: AppTextStyleSU.semiBold18(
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
                    if (state.selectedWishlistItemsList.isEmpty) {
                      ShowAppMessage.showToast(
                        _isReel
                            ? "Please select at least one library to delete"
                            : AppLocalizations.of(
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
                                _isReel
                                    ? "Delete selected library"
                                    : AppLocalizations.of(
                                      context,
                                    ).wishlistDeleteSelectedTitle,
                            onDeletePressed: () {
                              context
                                  .read<WishListCubit>()
                                  .deleteWishlistApiCall();
                              context.read<WishListCubit>().deleteWishlist();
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
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 12.h,
                          horizontal: 40.w,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFF3D6195).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: const Color(0xFFD1D5DC),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              height: 18.h,
                              width: 18.w,
                              ImagePath.wishlistDeleteIcon,
                              colorFilter: const ColorFilter.mode(
                                AppColors.textWhiteColor,
                                BlendMode.srcIn,
                              ),
                            ),
                            10.horizontalSpace,
                            Text(
                              AppLocalizations.of(context).wishlistDelete,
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
    );
  }

  Widget _gridView(state, List<AllWishlistData> fullWishList) {
    if (fullWishList.skip(1).isEmpty) {
      return Container(
        padding: const EdgeInsets.only(top: 55.0),
        alignment: Alignment.center,
        width: getScreenWidth(),
        child: Text(
          _isReel ? "No Library Created Yet" : "No Wishlist Created Yet",
          style: AppTextStyleSU.semiBold20(AppColors.activeBorderColor),
        ),
      );
    }
    return Expanded(
      child: GridView.builder(
        shrinkWrap: true,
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
                    "type": widget.type,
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
                        width: double.infinity,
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
                        width: double.infinity,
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
                                return AppColors.newPrimaryColor;
                              }
                              return Colors.white;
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
}
