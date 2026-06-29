import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:revun/app_pages/wishlist/widgets/property_saved_pop_up.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/create_wishlist_pop_widget.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/debouncer.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class WishlistBottomSheet extends StatefulWidget {
  /// Id of the item being saved — a property id, or a reel id when
  /// [type] is REEL.
  final String propertyId;

  /// Which library set to load/save into — passed by the calling screen
  /// (Properties screens → PROPERTY, reels screen → REEL).
  final WishlistType type;

  /// Property id behind a saved reel. When [type] is REEL and this is set, the
  /// "Save Property" button lets the user also save that property — the sheet
  /// switches to PROPERTY mode (see [_switchToProperty]).
  final String? linkedPropertyId;

  const WishlistBottomSheet({
    super.key,
    required this.propertyId,
    this.type = WishlistType.PROPERTY,
    this.linkedPropertyId,
  });

  @override
  State<WishlistBottomSheet> createState() => _WishlistBottomSheetState();
}

class _WishlistBottomSheetState extends State<WishlistBottomSheet> {
  late OverlayState overlayState;
  late OverlayEntry entry;

  int tapItemIndex = -1;

  /// Active mode + item id. Start from the widget, but the "Save Property"
  /// button can flip these from REEL → PROPERTY at runtime.
  late WishlistType _type;
  late String _itemId;

  @override
  void initState() {
    _type = widget.type;
    _itemId = widget.propertyId;
    overlayState = Overlay.of(context);
    // Load the library set matching the calling screen (property vs reel).
    context
        .read<WishListCubit>()
        .getAllWishlistApiCall(type: _type)
        .then((value) => setState(() {}));

    super.initState();
  }

  /// "Save Property" (REEL mode): also like the property behind the reel and
  /// switch the sheet to PROPERTY mode so the user can file it into a property
  /// wishlist.
  Future<void> _switchToProperty() async {
    final propId = widget.linkedPropertyId;
    if (propId == null || propId.isEmpty) return;
    setState(() {
      _type = WishlistType.PROPERTY;
      _itemId = propId;
    });
    final cubit = context.read<WishListCubit>();
    await cubit.addToLikedApiCall(propId, type: WishlistType.PROPERTY);
    await cubit.getAllWishlistApiCall(type: WishlistType.PROPERTY);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        NavigationService.goBack;
      },
      onVerticalDragStart: (details) {
        NavigationService.goBack;
      },
      excludeFromSemantics: true,
      child: DraggableScrollableSheet(
        initialChildSize:
            context
                        .read<WishListCubit>()
                        .state
                        .getAllWishlistModel
                        ?.data
                        ?.length !=
                    1
                ? 0.48
                : 0.33,
        minChildSize:
            context
                        .read<WishListCubit>()
                        .state
                        .getAllWishlistModel
                        ?.data
                        ?.length !=
                    1
                ? 0.48
                : 0.33,
        maxChildSize: 0.7,
        builder: (context, scrollController) {
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(color: Colors.white),
              child: BlocBuilder<WishListCubit, WishListState>(
                builder: (context, state) {
                  final allProperties = state.getAllWishlistModel?.data;
                  print(
                    "allProperties--- ${allProperties?.toList().toString()}",
                  );
                  final itemCount =
                      state.getAllWishlistModel?.data?[0].count ?? 0;
                  final images = tempImage.take(itemCount).toList();
                  return Column(
                    children: [
                      SingleChildScrollView(
                        controller: scrollController,
                        physics: const ClampingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            10.verticalSpace,
                            Align(
                              alignment: Alignment.center,
                              child: Container(
                                width: 70.w,
                                height: 3.h,
                                decoration: BoxDecoration(
                                  color: Color(0xFFD1D5DC),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            24.verticalSpace,
                            Row(
                              children: [
                                Text(
                                  _type == WishlistType.PROPERTY
                                      ? AppLocalizations.of(
                                        context,
                                      ).wishlistPropertySaved
                                      : "Video Saved",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.textBlackColor,
                                  ),
                                ),
                                const Spacer(),
                                if (_type == WishlistType.REEL &&
                                    (widget.linkedPropertyId?.isNotEmpty ??
                                        false))
                                  AppCommonButton(
                                    text: "Save Property",
                                    borderRadius: BorderRadius.circular(8),
                                    borderWidth: 1.5,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    fontStyle: AppTextStyleSU.semiBold16(
                                      AppColors.primaryColor,
                                    ),
                                    height: 36,
                                    backgroundColor: Colors.transparent,
                                    borderColor: AppColors.primaryColor,
                                    onPressed: _switchToProperty,
                                  ),
                              ],
                            ),
                            16.verticalSpace,
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: SizedBox(
                                      height: 173.h,
                                      width: 173.w,
                                      child: Stack(
                                        alignment: Alignment.bottomCenter,
                                        children: [
                                          LayoutBuilder(
                                            builder: (context, constraints) {
                                              final double gridSpacing = 5;
                                              final double halfWidth =
                                                  (constraints.maxWidth -
                                                      gridSpacing) /
                                                  2;

                                              if (itemCount == 1) {
                                                // Single image full width
                                                return Image.asset(
                                                  images[0],
                                                  width: double.infinity,
                                                  height: 200,
                                                  fit: BoxFit.cover,
                                                );
                                              }

                                              if (itemCount == 2) {
                                                // Two side-by-side images
                                                return Column(
                                                  children: [
                                                    Expanded(
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              2.r,
                                                            ),
                                                        child: Image.asset(
                                                          images[0],
                                                          height: 200,
                                                          width:
                                                              double.infinity,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      height: gridSpacing,
                                                    ),
                                                    Expanded(
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              2.r,
                                                            ),
                                                        child: Image.asset(
                                                          images[1],
                                                          height: 200,
                                                          width:
                                                              double.infinity,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }

                                              if (itemCount == 3) {
                                                // Two on top, one long bottom
                                                return Column(
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Image.asset(
                                                            images[0],
                                                            height: 80.h,
                                                            fit: BoxFit.cover,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          width: gridSpacing,
                                                        ),
                                                        Expanded(
                                                          child: Image.asset(
                                                            images[1],
                                                            height: 80.h,
                                                            fit: BoxFit.cover,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: gridSpacing,
                                                    ),
                                                    Image.asset(
                                                      images[2],
                                                      height: 200,
                                                      width: double.infinity,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ],
                                                );
                                              }

                                              // Default case: 2×2 grid for 4 or more
                                              return GridView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                itemCount: min(itemCount, 4),
                                                gridDelegate:
                                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount: 2,
                                                      mainAxisSpacing: 5,
                                                      crossAxisSpacing: 5,
                                                    ),
                                                itemBuilder: (context, index) {
                                                  return Image.asset(
                                                    images[index],
                                                    fit: BoxFit.cover,
                                                  );
                                                },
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
                                                height: 48.h,
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                ),
                                                alignment: Alignment.center,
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
                                                    Text(
                                                      // state.wishListItems[0].name,
                                                      allProperties != null &&
                                                              allProperties
                                                                  .isNotEmpty
                                                          ? allProperties[0]
                                                              .name
                                                              .toString()
                                                          : "",
                                                      style:
                                                          AppTextStyleSU.semiBold18(
                                                            AppColors
                                                                .textWhiteColor,
                                                          ),
                                                    ),
                                                    Text(
                                                      allProperties != null &&
                                                              allProperties
                                                                  .isNotEmpty
                                                          ? "${allProperties[0].count}"
                                                          : "",
                                                      style:
                                                          AppTextStyleSU.regular16(
                                                            AppColors
                                                                .textWhiteColor,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          Align(
                                            alignment: Alignment.center,
                                            child:
                                                _type ==
                                                        WishlistType.PROPERTY
                                                    ? SvgPicture.asset(
                                                      ImagePath
                                                          .propertyFilledHeartIcon,
                                                      width: 32.w,
                                                      height: 30.h,
                                                    )
                                                    : SvgPicture.string(
                                                      '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5 9.46667C5 6.85309 5 5.5463 5.51383 4.54804C5.9658 3.66995 6.687 2.95605 7.57404 2.50864C8.58249 2 9.90261 2 12.5429 2H19.4571C22.0974 2 23.4175 2 24.426 2.50864C25.313 2.95605 26.0342 3.66995 26.4862 4.54804C27 5.5463 27 6.85309 27 9.46667V30L16 23.7778L5 30V9.46667Z" fill="#E7000B" stroke="white" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                                    ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                15.horizontalSpace,
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder:
                                            (
                                              context,
                                            ) => CreateWishlistPopWidget(
                                              isReel:
                                                  _type == WishlistType.REEL,
                                              onCreatePressed: (value) {
                                                if (value != null ||
                                                    value!.isNotEmpty) {
                                                  context
                                                      .read<WishListCubit>()
                                                      .createWishlistApiCall(
                                                        value,
                                                        type: _type,
                                                      );
                                                  // context.read<WishListCubit>().addToWishList(WishlistModel(name: value, propertyCount: 0,image: tempImage[getRandomBedUpTo3()]));
                                                }
                                                NavigationService.goBack;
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
                                                  ).withValues(alpha: 0.4),
                                                  Color(
                                                    0xFF001D3D,
                                                  ).withValues(alpha: 0.7),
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
                                                  _type == WishlistType.REEL
                                                      ? "Create library"
                                                      : AppLocalizations.of(
                                                        context,
                                                      ).wishlistCreateWishlist,
                                                  style:
                                                      AppTextStyleSU.semiBold18(
                                                        AppColors
                                                            .textWhiteColor,
                                                      ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                                                  color:
                                                      AppColors.textWhiteColor,
                                                  width: 1.5.w,
                                                ),
                                              ),
                                              child: SvgPicture.asset(
                                                ImagePath.addIcon,
                                                height: 24.h,
                                                width: 24.h,
                                                fit: BoxFit.scaleDown,
                                                color:
                                                    AppColors.newPrimaryColor,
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
                            if (allProperties?.length != 1) 24.verticalSpace,
                            if (allProperties?.length != 1)
                              Text(
                                _type == WishlistType.REEL
                                    ? "Choose a library"
                                    : AppLocalizations.of(
                                      context,
                                    ).wishlistAddToYourWishlist,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.textBlackColor,
                                ),
                              ),
                            20.verticalSpace,
                          ],
                        ),
                      ),
                      Expanded(
                        child:
                            allProperties != null && allProperties.isNotEmpty
                                ? GridView.builder(
                                  physics: const ClampingScrollPhysics(),
                                  // physics: NeverScrollableScrollPhysics(),
                                  controller: scrollController,
                                  // shrinkWrap: true,
                                  itemCount: allProperties.skip(1).length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 14,
                                        mainAxisSpacing: 24,
                                        mainAxisExtent: 173.h,
                                      ),
                                  itemBuilder: (context, index) {
                                    int itemIndex = index + 1;
                                    return InkWell(
                                      onTap: () {
                                        setState(() {
                                          tapItemIndex = itemIndex;
                                        });

                                        context
                                            .read<WishListCubit>()
                                            .addToWishListApiCall(
                                              [_itemId],
                                              allProperties[itemIndex].id
                                                  .toString(),
                                              type: _type,
                                            );

                                        NavigationService.goBack;

                                        // PropertySavedPopUp confirmation is
                                        // shown for properties only, not reels.
                                        if (_type != WishlistType.PROPERTY) {
                                          return;
                                        }

                                        final debouncer = Debouncer(
                                          milliseconds: 3000,
                                        );
                                        debouncer.run(() => entry.remove());
                                        entry = OverlayEntry(
                                          builder:
                                              (_) => IgnorePointer(
                                                ignoring: false,
                                                child: Stack(
                                                  children: [
                                                    // Background must ignore touches COMPLETELY
                                                    Positioned.fill(
                                                      child: IgnorePointer(
                                                        ignoring:
                                                            true, // 🔥 allows scroll behind
                                                        child: Container(
                                                          color:
                                                              Colors
                                                                  .transparent,
                                                        ),
                                                      ),
                                                    ),

                                                    Align(
                                                      alignment:
                                                          AlignmentGeometry
                                                              .bottomCenter,
                                                      child: Material(
                                                        color:
                                                            Colors.transparent,
                                                        child: PropertySavedPopUp(
                                                          wishListData:
                                                              allProperties[itemIndex],
                                                          index: index,
                                                          onPressedView: () {
                                                            entry.remove();
                                                            debouncer.dispose();
                                                            NavigationService.navigateTo(
                                                              AppRoutes
                                                                  .wishlistListView,
                                                              arguments: {
                                                                "title":
                                                                    allProperties[itemIndex]
                                                                        .name,
                                                                "id":
                                                                    allProperties[itemIndex]
                                                                        .id,
                                                                "wishListIndex":
                                                                    itemIndex,
                                                              },
                                                            );
                                                          },
                                                          // onClose: () => entry.remove(),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                        );

                                        overlayState.insert(entry);
                                      },
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        child: Stack(
                                          alignment: Alignment.bottomCenter,
                                          children: [
                                            Image.asset(
                                              tempImage[0],
                                              height: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                    bottom: Radius.circular(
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
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 8.w,
                                                  ),
                                                  alignment: Alignment.center,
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
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets.only(
                                                                right: 8.0,
                                                              ),
                                                          child: Text(
                                                            allProperties !=
                                                                        null &&
                                                                    allProperties
                                                                        .isNotEmpty
                                                                ? allProperties[itemIndex]
                                                                    .name
                                                                    .toString()
                                                                : "",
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
                                                      Text(
                                                        allProperties != null &&
                                                                allProperties
                                                                    .isNotEmpty
                                                            ? "${allProperties[itemIndex].count}"
                                                            : "",
                                                        style:
                                                            AppTextStyleSU.regular16(
                                                              AppColors
                                                                  .textWhiteColor,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            tapItemIndex == itemIndex
                                                ? Positioned(
                                                  top: 8.h,
                                                  right: 8.w,
                                                  child: Container(
                                                    height: 20.h,
                                                    width: 20.w,
                                                    // padding: EdgeInsets.all(4),
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppColors
                                                              .newPrimaryColor,
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color:
                                                            AppColors
                                                                .textWhiteColor,
                                                      ),
                                                    ),
                                                    child: Icon(
                                                      Icons.check,
                                                      size: 16,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                )
                                                : SizedBox.shrink(),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                )
                                : SizedBox.shrink(),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
