import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/create_wishlist_pop_widget.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class MoveWishlistDialog extends StatefulWidget {
  final Function(int index) onMovePressed;
  String currentWishlistId; // Add current wishlist index
  bool isFromAdd;

  /// When true the add path saves the selected reels (type=REEL) instead of
  /// properties; move (onMovePressed) is handled by the caller either way.
  bool isReel;

  MoveWishlistDialog({
    super.key,
    required this.onMovePressed,
    required this.currentWishlistId,
    this.isFromAdd = false,
    this.isReel = false,
  });

  @override
  State<MoveWishlistDialog> createState() => _MoveWishlistDialogState();
}

class _MoveWishlistDialogState extends State<MoveWishlistDialog> {
  int selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WishListCubit, WishListState>(
      builder:
          (context, state) => Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height / 1.5,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                10.verticalSpace,
                Container(
                  height: 3.h,
                  width: 70.w,
                  decoration: BoxDecoration(
                    color: AppColors.textClayColor,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                24.verticalSpace,
                Row(
                  // mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        widget.isFromAdd
                            ? (widget.isReel
                                ? "Choose a library"
                                : AppLocalizations.of(
                                  context,
                                ).wishlistAddToYourWishlist)
                            : AppLocalizations.of(context).wishlistMoveTo,
                        style: AppTextStyleSU.semiBold20(
                          AppColors.textBlackColor,
                        ),
                      ),
                    ),

                    // 20.horizontalSpace,
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder:
                              (context) => CreateWishlistPopWidget(
                                isReel: widget.isReel,
                                onCreatePressed: (value) async {
                                  print("Hello ==> $value");
                                  if (value != null || value!.isNotEmpty) {
                                    await context
                                        .read<WishListCubit>()
                                        .createWishlistApiCall(value);
                                    context
                                        .read<WishListCubit>()
                                        .getAllWishlistApiCall();
                                  }
                                  NavigationService.goBack;
                                },
                              ),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.only(right: 8.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              ImagePath.addIcon,
                              height: 24.h,
                              width: 24.h,
                              colorFilter: ColorFilter.mode(
                                AppColors.newPrimaryColor,
                                BlendMode.srcIn,
                              ),
                            ),
                            4.horizontalSpace,
                            Text(
                              AppLocalizations.of(context).wishlistNew,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.newPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                20.verticalSpace,
                Flexible(
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 24,
                      mainAxisExtent: 173.h,
                    ),
                    itemCount:
                        state.getAllWishlistModel?.data
                            ?.where(
                              (item) =>
                                  item.id != widget.currentWishlistId &&
                                  item.name != "All Saved",
                            )
                            .length ??
                        0,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      final wishlistItem =
                          state.getAllWishlistModel?.data
                              ?.where(
                                (item) =>
                                    item.id != widget.currentWishlistId &&
                                    item.name != "All Saved",
                              )
                              .toList()[index];
                      return GestureDetector(
                        onTap: () async {
                          setState(() => selectedIndex = index ?? 0);
                          if (widget.isFromAdd) {
                            if (widget.isReel) {
                              await context
                                  .read<WishListCubit>()
                                  .addToWishListApiCall(
                                    state.selectedReelItemsList
                                        .map((e) => e.id)
                                        .whereType<String>()
                                        .toList(),
                                    wishlistItem!.id!,
                                    type: WishlistType.REEL,
                                  );
                            } else {
                              await context
                                  .read<WishListCubit>()
                                  .addToWishListApiCall(
                                    state.selectedItemsList
                                        .map((e) => e.id!)
                                        .toList(),
                                    wishlistItem!.id!,
                                  );
                            }
                            NavigationService.goBack;
                            NavigationService.goBack;
                            context
                                .read<WishListCubit>()
                                .updateCurrentMenuOption('');
                            context.read<WishListCubit>().getAllWishlistApiCall(
                              type: widget.isReel ? WishlistType.REEL : null,
                            );
                            NavigationService.navigateTo(
                              AppRoutes.wishlistListView,
                              arguments: {
                                "title": wishlistItem.name,
                                "id": wishlistItem.id,
                                "wishListIndex": state.getAllWishlistModel?.data
                                    ?.indexOf(wishlistItem),
                                if (widget.isReel) "type": WishlistType.REEL,
                              },
                            );
                          } else {
                            NavigationService.goBack;
                            moveConfirmDialog(
                              context,
                              wishlistItem?.name ?? '',
                              state.getAllWishlistModel?.data?.indexOf(
                                    wishlistItem!,
                                  ) ??
                                  0,
                            );
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Stack(
                            children: [
                              // Image.asset(
                              //   tempImage[getRandomBedUpTo3()],
                              //   height: 173.h,
                              //   // width: 137.w,
                              //   width: double.infinity,
                              //   fit: BoxFit.cover,
                              // ),
                              AppCacheImage(
                                url: "",
                                height: 173.h,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),

                              // bottom glass bar
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(8.r),
                                  ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 7.1,
                                      sigmaY: 7.1,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.iconOverlayColor,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              wishlistItem?.name ?? '',
                                              style: AppTextStyleSU.semiBold18(
                                                AppColors.textWhiteColor,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Text(
                                            (wishlistItem?.count ?? 0)
                                                .toString(),
                                            style: AppTextStyleSU.regular16(
                                              AppColors.textWhiteColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              Positioned(
                                right: 12.w,
                                top: 12.h,
                                child:
                                    selectedIndex == index
                                        ? Container(
                                          height: 20.h,
                                          width: 20.w,
                                          // padding: EdgeInsets.all(4),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AppColors.newPrimaryColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.textWhiteColor,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.check,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                        )
                                        : Container(
                                          height: 24.h,
                                          width: 24.w,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                            border: Border.all(
                                              color: AppColors.newPrimaryColor,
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
          ),
    );
  }

  moveConfirmDialog(
    BuildContext context,
    String wishlistName,
    int itemOriginalIndex,
  ) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) {
        return SizedBox.expand(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 15.w),
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        widget.isReel
                            ? "Remove from this library"
                            : AppLocalizations.of(
                              context,
                            ).wishlistRemoveFromThisWishlist,
                        style: AppTextStyleSU.semiBold20(
                          AppColors.textBlackColor,
                        ),
                      ),
                      20.verticalSpace,
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              ).wishlistRemoveTransferDescription,
                              style: AppTextStyleSU.regular16(
                                AppColors.textBlackColor,
                                textHeight: 1.25,
                              ),
                            ),
                            TextSpan(
                              text: " ${wishlistName.capitalize()}",
                              style: AppTextStyleSU.semiBold16(
                                AppColors.textBlackColor,
                                textHeight: 1.25,
                              ),
                            ),
                            TextSpan(
                              text: widget.isReel
                                  ? " library."
                                  : " ${AppLocalizations.of(context).wishlistWishlistSuffix}",
                              style: AppTextStyleSU.regular16(
                                AppColors.textBlackColor,
                                textHeight: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      16.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: AppCommonTextButton(
                              text: AppLocalizations.of(context).cancel,
                              onPressed: () => NavigationService.goBack,
                              borderRadius: BorderRadius.circular(16.r),
                              fontStyle: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                          15.horizontalSpace,
                          Expanded(
                            child: AppCommonTextButton(
                              text: AppLocalizations.of(context).wishlistMove,
                              onPressed: () {
                                NavigationService.goBack;
                                NavigationService.goBack;
                                widget.onMovePressed(itemOriginalIndex);
                              },
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
