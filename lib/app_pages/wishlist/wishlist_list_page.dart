import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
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
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class WishlistListPage extends StatefulWidget {
  final String title;
  final String id;
  final int wishListIndex;
  const WishlistListPage({
    super.key,
    required this.title,
    required this.id,
    required this.wishListIndex,
  });
  // const WishlistListPage({super.key, required this.wishListIndex});

  @override
  State<WishlistListPage> createState() => _WishlistListPageState();
}

class _WishlistListPageState extends State<WishlistListPage> {
  @override
  void initState() {
    final wishListCubit = context.read<WishListCubit>();
    wishListCubit.updateWishlistTitle(widget.title);

    widget.wishListIndex != 0
        ? wishListCubit.getWishlistDetailsApiCall(widget.id)
        : wishListCubit.getAllLikedApiCall();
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
                        "${state.selectedItemsList.length} Selected",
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
                      if (widget.wishListIndex == 0
                          ? state.likedPropertiesList?.isNotEmpty == true
                          : state
                                  .wishlistDetailsModel
                                  ?.properties
                                  ?.isNotEmpty ==
                              true)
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
          body: Column(
            children: [
              (widget.wishListIndex == 0
                      ? state.likedPropertiesList?.isEmpty == true
                      : state.wishlistDetailsModel?.properties?.isEmpty == true)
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
                                ? state.likedPropertiesList?.isEmpty == true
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
                                      ? (state.likedPropertiesList?.length ?? 0)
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
                                        ? state.likedPropertiesList![index]
                                        : state
                                            .wishlistDetailsModel
                                            ?.properties?[index]);
                                return PropertyListWidget(
                                  propertyId: property?.id,
                                  price: (property?.price ?? 0).toDouble(),
                                  onTap: () {
                                    NavigationService.navigateTo(
                                      AppRoutes.propertyDetailsView,
                                      arguments: {"id": property?.id},
                                    );
                                  },
                                  image: property?.thumbnailUrl ?? '',
                                  address:
                                      (property?.city != null &&
                                              property?.province != null)
                                          ? [
                                            property?.city,
                                            property?.province,
                                          ].join(",")
                                          : "-",
                                  // address: property?.address??'',
                                  bed: property?.bedrooms ?? '',
                                  bath: property?.bathrooms.toString() ?? '',
                                  isFavourite: true,
                                  showCheckBox: state.showBottomButton,
                                  selectedCheckBox: state.selectedItemsList
                                      .contains(property),
                                  onChangeCheckbox: (value) {
                                    wishListCubit.updateSelectedWishListItems(
                                      property!,
                                      value!,
                                    );
                                  },
                                  onCompareTap: () {
                                    context
                                        .read<WishListCubit>()
                                        .updateCurrentMenuOption('compare');
                                  },
                                  onHeartTap: () {
                                    wishListCubit.deleteWishlistItem(property!);
                                    if (widget.wishListIndex == 0) {
                                      wishListCubit.removeLikedApiCall([
                                        property.id!,
                                      ]);
                                    } else {
                                      wishListCubit.deleteWishlistProperties(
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
                                  propertiesList: state.selectedItemsList,
                                ),
                              ),
                            )
                            : Positioned(
                              bottom: 40.h,
                              child: SafeArea(
                                child: Visibility(
                                  visible:
                                      state.showBottomButton &&
                                      state.selectedItemsList.isNotEmpty,
                                  child: GestureDetector(
                                    onTap:
                                        () => wishListCubit.onTapBottomButton(
                                          state.wishlistTitle ?? '',
                                          widget.wishListIndex,
                                          widget.id,
                                        ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16.r),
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
                                            color: AppColors.newSurfaceColor
                                                .withValues(alpha: 0.5),
                                            borderRadius: BorderRadius.circular(
                                              16.r,
                                            ),
                                            border: Border.all(
                                              color: AppColors.textWhiteColor,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              SvgPicture.asset(
                                                height: 24.h,
                                                width: 24.w,
                                                _getBottomButtonIcon(
                                                  state.currentMenuOption ?? '',
                                                ),
                                                colorFilter:
                                                    const ColorFilter.mode(
                                                      AppColors.textWhiteColor,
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
                            ),

                        Positioned(
                          bottom: 0,
                          child:
                              (widget.wishListIndex == 0
                                      ? state.likedPropertiesList?.isEmpty ==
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
                                            AppLocalizations.of(
                                              context,
                                            ).wishlistEmptyAllSavedHint,
                                            style: AppTextStyleSU.regular16(
                                              AppColors.subTextColor,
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
                                              width: getScreenWidth() - 32,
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
                  title: AppLocalizations.of(context).wishlistAddToWishlist,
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
