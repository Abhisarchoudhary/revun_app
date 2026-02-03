import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/properties/widgets/auth_verification.dart';
import 'package:rypm_app/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:rypm_app/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:rypm_app/app_pages/wishlist/widgets/delete_from_wishlist_dialog.dart';
import 'package:rypm_app/common_widget/app_cache_image.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/create_wishlist_pop_widget.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/models/all_wishlist_model.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class WishlistView extends StatefulWidget {
  const WishlistView({super.key});

  @override
  State<WishlistView> createState() => _WishlistViewState();
}

class _WishlistViewState extends State<WishlistView> {
  @override
  void initState() {
    context.read<WishListCubit>().updateShowWishlistDelete(false);
    context.read<WishListCubit>().getAllWishlistApiCall();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WishListCubit, WishListState>(builder: (context, state) {
      return Scaffold(
        appBar: state.showWishlistDelete ? AppBar(
          backgroundColor: Colors.white,
          leading: GestureDetector(
            onTap: () {
              context
                  .read<WishListCubit>()
                  .updateLastSelectedMenuOption('');
              context
                  .read<WishListCubit>()
                  .updateShowWishlistDelete(!context.read<WishListCubit>().state.showWishlistDelete);
            },
            child: Container(
              height: 40.h,
              width: 40.w,
              margin:  EdgeInsets.fromLTRB(12.w, 8, 8, 8),
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                // color: AppColors.backButtonBGColor,
                // borderRadius: BorderRadius.circular(60.r),
                // border: Border.all(
                //   color: AppColors.backButtonBorderColor,
                //   width: 1.5,
                // ),
              ),
              child: SvgPicture.asset(ImagePath.closeIcon,
                  color: Colors.black),
            ),
          ),
          leadingWidth: 60.w,
          actions: [
            Text("${state.selectedWishlistItemsList.length} Selected",style: AppTextStyleSU.semiBold16(AppColors.primaryColor),),
            16.horizontalSpace,
          ],
        ) : CommonAppbar(
          title: (token == null) ? "" : "Saved",
          actions:
          (token == null)
              ? []
              : [
            if(state.getAllWishlistModel?.data?.skip(1).isNotEmpty == true)
            GestureDetector(
              onTapDown: (details) {
                context
                    .read<WishListCubit>()
                    .updateLastSelectedMenuOption('delete');
                context
                    .read<WishListCubit>()
                    .updateShowWishlistDelete(!context.read<WishListCubit>().state.showWishlistDelete);
                // _showCustomMenu(context, details.globalPosition);
              },
              child: Container(
                padding: EdgeInsets.all(8.h),
                decoration: BoxDecoration(
                  // color: AppColors.backButtonBGColor,
                  borderRadius: BorderRadius.circular(60.r),
                  // border: Border.all(
                  //   color: AppColors.backButtonBorderColor,
                  //   width: 1.5,
                  // ),
                ),
                child: SvgPicture.asset(
                  ImagePath.wishlistDeleteIcon,
                  height: 24.h,
                  width: 24.w,
                ),
              ),
              // child: Container(
              //   padding: EdgeInsets.symmetric(
              //     horizontal: 8.w,
              //     vertical: 7.h,
              //   ),
              //   decoration: BoxDecoration(
              //     color: AppColors.backButtonBGColor,
              //     borderRadius: BorderRadius.circular(60.r),
              //     border: Border.all(
              //       color: AppColors.backButtonBorderColor,
              //       width: 1.5,
              //     ),
              //   ),
              //   child: const Icon(
              //     Icons.more_vert,
              //     color: Colors.black,
              //     size: 17,
              //   ),
              // ),
            ),
            16.horizontalSpace,
          ],
        ),
        body:
        (token == null)
            ? WishlistAuthContainer(showBottom: false)
            : BlocBuilder<WishListCubit, WishListState>(
          builder: (context, state) {
            List<AllWishlistData> fullWishList = state.getAllWishlistModel?.data??[];
            if(fullWishList.isEmpty) {
              return AppLoader();
            }
            return Stack(
              fit: StackFit.expand,
              alignment: Alignment.bottomCenter,
              children: [
                Column(
                  children: [
                    if(!state.showWishlistDelete)
                    24.verticalSpace,
                    if(!state.showWishlistDelete)
                    Container(
                      height: 173.h,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              // onTap: () => NavigationService.navigateTo(AppRoutes.wishlistListView,arguments: {"title":state.wishListItems[index].name,"count":state.wishListItems[index].propertyCount}),
                              onTap: () {
                                if (state.showWishlistDelete) {
                                  // if (state.selectedWishlistItemsList
                                  //     .contains(0)) {
                                  //   context
                                  //       .read<WishListCubit>()
                                  //       .updateSelectedWishList(
                                  //     0, false,);
                                  // } else {
                                  //   context
                                  //       .read<WishListCubit>()
                                  //       .updateSelectedWishList(
                                  //     0, true,);
                                  // }
                                } else {
                                  NavigationService.navigateTo(
                                      AppRoutes.wishlistListView,
                                      arguments: {
                                        "title": fullWishList[0].name,
                                        "id": fullWishList[0].id,
                                        "wishListIndex": 0,
                                      });
                                }
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    8.r),
                                child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    GridView.builder(
                                      itemCount: 4,
                                      physics: NeverScrollableScrollPhysics(),
                                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          mainAxisSpacing: 5,
                                          crossAxisSpacing: 5),
                                      itemBuilder: (context, index) {
                                        if (index >=
                                            (state.getAllWishlistModel
                                                ?.data?[0].count ??
                                                0)) {
                                          return Container(
                                            height: double.infinity,
                                            color:
                                            AppColors
                                                .lightGrayBorderColor,
                                          );
                                        }
                                        return Image.asset(
                                          tempImage[getRandomBedUpTo3()],
                                          // url: fullWishList[index].properties?[index].thumbnailUrl,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    ),
                                    ClipRRect(
                                      borderRadius: BorderRadius
                                          .vertical(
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
                                            vertical: 8.h
                                          ),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AppColors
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
                                                      .name ?? '',
                                                  style:
                                                  AppTextStyleSU
                                                      .semiBold18(
                                                    AppColors
                                                        .textWhiteColor,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow
                                                      .ellipsis,
                                                ),
                                              ),
                                              Text(
                                                "${fullWishList[0]
                                                    .count
                                                  ?..toInt()}",
                                                style: AppTextStyleSU
                                                    .regular16(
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
                                showDialog(context: context,
                                  builder: (context) =>
                                      CreateWishlistPopWidget(
                                        onCreatePressed: (value) async {
                                          if (value != null ||
                                              value!.isNotEmpty) {
                                            NavigationService.goBack;
                                            AllWishlistData? data = await context
                                                .read<WishListCubit>()
                                                .createWishlistApiCall(
                                                value,
                                                isNavigateToNext: true);
                                            await Future.delayed(
                                                Durations.extralong4);
                                            NavigationService
                                                .navigateTo(AppRoutes
                                                .wishlistListView,
                                                arguments: {
                                                  "title": data?.name,
                                                  "id": data?.id,
                                                  "wishListIndex": state
                                                      .getAllWishlistModel!
                                                      .data!.length + 1,
                                                });
                                          }
                                        },),);
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    8.r),
                                child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    Image.asset(
                                      ImagePath.createWishlistImage,
                                      height: 173.h,
                                      fit: BoxFit.cover,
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
                                            color: AppColors.iconOverlayColor,
                                          ),
                                          child: Text(
                                            'Create Wishlist',
                                            style: AppTextStyleSU
                                                .semiBold18(
                                              AppColors.textWhiteColor,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow
                                                .ellipsis,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: AlignmentGeometry.xy(0, -.1),
                                      child: Container(
                                        height: 48.h,
                                        width: 48.h,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor.withOpacity(.5),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.textWhiteColor,
                                            width: 1.5.w,
                                          ),
                                        ),
                                        child: SvgPicture.asset(ImagePath.addIcon,
                                          height: 24.h,
                                          width: 24.h,
                                          fit: BoxFit.scaleDown,
                                          color: AppColors.textWhiteColor,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    24.verticalSpace,
                    if(fullWishList.skip(1).isNotEmpty)
                    Align(alignment: Alignment.centerLeft, child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0),
                      child: Text("Wishlists", style: AppTextStyleSU
                          .semiBold18(AppColors.primaryText),),
                    )),
                    16.verticalSpace,
                    Expanded(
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
                            // onTap: () => NavigationService.navigateTo(AppRoutes.wishlistListView,arguments: {"title":state.wishListItems[index].name,"count":state.wishListItems[index].propertyCount}),
                            onTap: () {
                              if (state.showWishlistDelete) {
                                if (state.selectedWishlistItemsList
                                    .contains(index)) {
                                  context
                                      .read<WishListCubit>()
                                      .updateSelectedWishList(
                                    index, false,);
                                } else {
                                  context
                                      .read<WishListCubit>()
                                      .updateSelectedWishList(
                                    index, true,);
                                }
                              } else {
                                NavigationService.navigateTo(
                                    AppRoutes.wishlistListView,
                                    arguments: {
                                      "title": fullWishList[index].name,
                                      "id": fullWishList[index].id,
                                      "wishListIndex": index,
                                    });
                              }
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  // state.wishListItems[index].name == 'Liked'
                                  //     ? GridView.builder(
                                  //       itemCount: 4,
                                  //       physics: NeverScrollableScrollPhysics(),
                                  //       gridDelegate:
                                  //           SliverGridDelegateWithFixedCrossAxisCount(
                                  //             crossAxisCount: 2,
                                  //             mainAxisSpacing: 5,
                                  //             crossAxisSpacing: 5,
                                  //           ),
                                  //       itemBuilder:
                                  //           (context, index) => Image.asset(
                                  //             // imageList[index],
                                  //             ImagePath.tempPropertyKitchenImage,
                                  //             height: double.infinity,
                                  //             fit: BoxFit.cover,
                                  //           ),
                                  //     )
                                  //     : Image.asset(
                                  //       // tempImage[getRandomBedUpTo3()],
                                  //       state.wishListItems[index].image,
                                  //       height: double.infinity,
                                  //       width: double.infinity,
                                  //       fit: BoxFit.cover,
                                  //     ),
                                  AppCacheImage(
                                    url: fullWishList[index].properties
                                        ?.isNotEmpty == true
                                        ? fullWishList[index].properties
                                        ?.first.thumbnailUrl
                                        : "",
                                    // tempImage[0],
                                    height: double.infinity,
                                    fit: BoxFit.cover,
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
                                        height: 40.h,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors
                                              .iconOverlayColor,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                fullWishList[index]
                                                    .name ?? '',
                                                style:
                                                AppTextStyleSU.semiBold18(
                                                  AppColors
                                                      .textWhiteColor,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow
                                                    .ellipsis,
                                              ),
                                            ),
                                            Text(
                                              "${fullWishList[index]
                                                  .count
                                                ?..toInt()}",
                                              style: AppTextStyleSU
                                                  .regular16(
                                                AppColors.textWhiteColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Visibility(
                                    visible: index != 0 &&
                                        state.showWishlistDelete,
                                    child: Positioned(
                                      top: 0.h,
                                      right: 0.w,
                                      child: Container(
                                        padding: EdgeInsets.zero,
                                        child: Transform.scale(
                                          scale: 1.25,
                                          child: Checkbox(
                                            value: state.selectedWishlistItemsList.contains(index),
                                            checkColor: Colors.white,
                                            fillColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
                                              if (states.contains(WidgetState.selected)) {
                                                return AppColors.primaryColor; // When selected
                                              }
                                              return Colors.white; // When unselected
                                            }),
                                            side: BorderSide(
                                              color: state.selectedWishlistItemsList.contains(index) ? Colors.white : AppColors.primaryColor,
                                              width: 1.5,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(50),
                                            ),
                                            onChanged: (val) {
                                              context.read<WishListCubit>().updateSelectedWishList(index, val!);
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
                    ),
                    24.verticalSpace,
                  ],
                ),
                Visibility(
                  visible: state.showWishlistDelete && state.selectedWishlistItemsList.isNotEmpty,
                  child: Positioned(
                    bottom: 40.h,
                    child: GestureDetector(
                      onTap:
                          () {
                        if(state.selectedWishlistItemsList.isEmpty) {
                          ShowAppMessage.showToast("Please select at least one wishlist to delete",type: ToastType.error);
                          return ;
                        }
                        showDialog(
                          context: NavigationService.context,
                          builder:
                              (context) => DeleteFromWishlistDialog(
                            titleText: "Delete selected wishlist",
                            onDeletePressed: () {
                              context.read<WishListCubit>().deleteWishlistApiCall();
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
                            sigmaX: 10,
                            sigmaY: 10,
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 12.h,
                              horizontal: 40.w,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x80001D3D),
                              borderRadius: BorderRadius.circular(16.r),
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
                                  colorFilter: const ColorFilter.mode(
                                    AppColors.textWhiteColor,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                10.horizontalSpace,
                                Text(
                                  'Delete',
                                  style: AppTextStyleSU.semiBold16(
                                      AppColors.textWhiteColor,
                                      textHeight: 1.3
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
      );
    },);
  }

  void _showCustomMenu(BuildContext context, Offset position) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Stack(
          children: [
            Positioned(
              right: 16.w,
              top: 118.h,
              child: Material(
                color: Colors.transparent,
                child: BlocBuilder<WishListCubit, WishListState>(
                  builder: (context, state) {
                    return Container(
                      width: 180.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: AppColors.backButtonBorderColor,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.pop(context, 'create');
                              showDialog(context: context, builder: (context) => CreateWishlistPopWidget(onCreatePressed: (value) async {
                                if(value != null || value!.isNotEmpty) {
                                  NavigationService.goBack;
                                  AllWishlistData? data = await context.read<WishListCubit>().createWishlistApiCall(value,isNavigateToNext: true);
                                  await Future.delayed(Durations.extralong4);
                                  NavigationService.navigateTo(AppRoutes.wishlistListView,arguments: {
                                    "title": data?.name,
                                    "id": data?.id,
                                    "wishListIndex": state.getAllWishlistModel!.data!.length+1,
                                  });
                                }

                              },),);
                              // Navigator.pop(context, 'create');
                              // context
                              //     .read<WishListCubit>()
                              //     .updateLastSelectedMenuOption('create');
                              //
                              // // Turn off delete mode when creating wishlist
                              // context
                              //     .read<WishListCubit>()
                              //     .updateShowWishlistDelete(false);
                              //
                              // showDialog(
                              //   context: context,
                              //   builder:
                              //       (context) => CreateWishlistPopWidget(
                              //         onCreatePressed: (value) {
                              //           if (value != null && value.isNotEmpty) {
                              //             context
                              //                 .read<WishListCubit>()
                              //                 .addToWishList(
                              //                   WishlistModel(
                              //                     name: value,
                              //                     propertyCount: 0,
                              //                     image:
                              //                         tempImage[getRandomBedUpTo3()],
                              //                   ),
                              //                 );
                              //           }
                              //           NavigationService.goBack;
                              //           NavigationService.navigateTo(
                              //             AppRoutes.wishlistListView,
                              //             arguments: 1,
                              //           );
                              //         },
                              //       ),
                              // );
                            },
                            child: _menuItem(
                              icon: ImagePath.addCircleIcon,
                              label: "Create Wishlist",
                              isSelected:
                                  state.lastSelectedMenuOption == 'create',
                            ),
                          ),

                          InkWell(
                            onTap: () {


                              context
                                  .read<WishListCubit>()
                                  .updateLastSelectedMenuOption('delete');
                              context
                                  .read<WishListCubit>()
                                  .updateShowWishlistDelete(!state.showWishlistDelete);
                              Navigator.pop(context, 'delete');
                            },
                            child: _menuItem(
                              icon: ImagePath.wishlistDeleteIcon,
                              label: "Delete",
                              isSelected:
                                  state.lastSelectedMenuOption == 'delete',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Reusable menu item widget with selection highlight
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

  // void _showCustomMenu(BuildContext context, Offset position) {
  //   showGeneralDialog(
  //     context: context,
  //     barrierDismissible: true,
  //     barrierLabel: '',
  //     barrierColor: Colors.transparent, // transparent background
  //     transitionDuration: const Duration(milliseconds: 200),
  //     pageBuilder: (context, animation, secondaryAnimation) {
  //       return Stack(
  //         children: [
  //           Positioned(
  //             right: 16.w, // 👈 same as your RelativeRect.fromLTRB
  //             top: 138.h,
  //             child: Material(
  //               color: Colors.transparent,
  //               child: Container(
  //                 width: 172.w,
  //                 decoration: BoxDecoration(
  //                   color: Colors.white,
  //                   borderRadius: BorderRadius.circular(8.r),
  //                   border: Border.all(color: AppColors.backButtonBorderColor),
  //                   boxShadow: [
  //                     BoxShadow(
  //                       color: Colors.black26,
  //                       blurRadius: 6,
  //                       offset: Offset(0, 2),
  //                     ),
  //                   ],
  //                 ),
  //                 child: Column(
  //                   mainAxisSize: MainAxisSize.min,
  //                   children: [
  //                     InkWell(
  //                       onTap: () {
  //                         Navigator.pop(context, 'create');
  //                         // Your create logic
  //                         showDialog(
  //                           context: context,
  //                           builder:
  //                               (context) => CreateWishlistPopWidget(
  //                                 onCreatePressed: (value) {
  //                                   if (value != null && value.isNotEmpty) {
  //                                     context
  //                                         .read<WishListCubit>()
  //                                         .addToWishList(
  //                                           WishlistModel(
  //                                             name: value,
  //                                             propertyCount: 0,
  //                                             image:
  //                                                 tempImage[getRandomBedUpTo3()],
  //                                           ),
  //                                         );
  //                                   }
  //                                   NavigationService.goBack;
  //                                   NavigationService.navigateTo(
  //                                     AppRoutes.wishlistListView,
  //                                     arguments: 1,
  //                                   );
  //                                 },
  //                               ),
  //                         );
  //                       },
  //                       child: _menuItem(
  //                         icon: ImagePath.addCircleIcon,
  //                         label: "Create Wishlist",
  //                       ),
  //                     ),

  //                     InkWell(
  //                       onTap: () {
  //                         Navigator.pop(context, 'delete');
  //                         context
  //                             .read<WishListCubit>()
  //                             .updateShowWishlistDelete(true);
  //                       },
  //                       child: _menuItem(
  //                         icon: ImagePath.deleteIcon,
  //                         label: "Delete",
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // /// Reusable menu item widget
  // Widget _menuItem({required String icon, required String label}) {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
  //     child: Row(
  //       children: [
  //         SvgPicture.asset(icon, height: 16.h, width: 16.w),
  //         10.horizontalSpace,
  //         Text(
  //           label,
  //           style: AppTextStyleSU.regular14(AppColors.textBlackColor),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
