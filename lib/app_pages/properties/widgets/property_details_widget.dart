import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/properties/widgets/auth_verification.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/widgets/wishlist_bottom_sheet.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class PropertyDetailsWidget extends StatefulWidget {
  final PropertiesListData propertyData;

  const PropertyDetailsWidget({super.key, required this.propertyData});

  @override
  State<PropertyDetailsWidget> createState() => _PropertyDetailsWidgetState();
}

class _PropertyDetailsWidgetState extends State<PropertyDetailsWidget> {
  late List<String> images;
  late bool isLiked;
  late bool isNew;

  @override
  void initState() {
    images = getShuffledImages();
    isLiked = widget.propertyData.liked ?? false;
    isNew = widget.propertyData.isNewProperty ?? false;
    print("isNew: $isNew");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        NavigationService.navigateTo(
          AppRoutes.propertyDetailsView,
          arguments: {"id": widget.propertyData.id},
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 282.h,
                width: double.infinity,
                // color: Colors.white70,
                child: Stack(
                  children: [
                    // Image.asset(
                    //   ImagePath.propertyTempImage,
                    //   width: double.infinity,
                    //   fit: BoxFit.cover,
                    // ),
                    // AppCacheImage(url: widget.propertyData.thumbnailUrl ?? '',fit: BoxFit.cover,width: double.infinity,),
                    PageView.builder(
                      controller: PageController(initialPage: 0),
                      // onPageChanged: (int page) {
                      //   setState(() {
                      //     _currentPage = page;
                      //   });
                      // },
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length,
                      itemBuilder: (context, index) {
                        return Image.asset(
                          images[index],
                          height: 393.h,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        );
                      },
                    ),
                    Positioned(
                      bottom: 0,
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                          child: Container(
                            height: 68.h,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            width: MediaQuery.of(context).size.width * .92,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withAlpha(76),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                top: 4.0,
                                              ),
                                              child: RichText(
                                                text: TextSpan(
                                                  text:
                                                      " \$${NumberFormat('#,###').format(widget.propertyData.price)}",
                                                  style:
                                                      AppTextStyleSU.semiBold18(
                                                        AppColors
                                                            .textWhiteColor,
                                                      ),
                                                  children: [
                                                    TextSpan(
                                                      text:
                                                          AppLocalizations.of(
                                                            context,
                                                          ).propertyDetailsPerMonth,
                                                      style:
                                                          AppTextStyleSU.regular14(
                                                            AppColors
                                                                .textWhiteColor,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              SvgPicture.asset(
                                                ImagePath.propertyBadIcon,
                                                height: 32,
                                                width: 32,
                                              ),
                                              4.horizontalSpace,
                                              Text(
                                                removeTrailingZeros(
                                                  widget.propertyData.bedrooms,
                                                ),
                                                // "2",
                                                style: AppTextStyleSU.regular14(
                                                  AppColors.textWhiteColor,
                                                ),
                                              ),
                                              16.horizontalSpace,
                                              SvgPicture.asset(
                                                ImagePath.propertyBathIcon,
                                                height: 32,
                                                width: 32,
                                                color: AppColors.textWhiteColor,
                                              ),
                                              4.horizontalSpace,
                                              Text(
                                                removeTrailingZeros(
                                                  widget.propertyData.bathrooms,
                                                ),
                                                // "2",
                                                style: AppTextStyleSU.regular14(
                                                  AppColors.textWhiteColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      // 5.verticalSpace,
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          SvgPicture.asset(
                                            ImagePath.mapOutlinePinIcon,
                                            colorFilter: const ColorFilter.mode(
                                              Colors.white,
                                              BlendMode.srcIn,
                                            ),
                                            height: 16.h,
                                            width: 16.w,
                                          ),
                                          4.horizontalSpace,
                                          Expanded(
                                            child: Text(
                                              widget.propertyData.address ?? '',
                                              // "Portland St. Mississauga, ON",
                                              style: AppTextStyleSU.regular16(
                                                AppColors.textWhiteColor,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      4.verticalSpace,
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 68,
                      top: 16,
                      child: GestureDetector(
                        onTap: () async {
                          if (token == null) {
                            WishlistAuthenticationBottomSheet.show(context);
                            return;
                          }
                          int index = Random().nextInt(115);
                          if (!isLiked) {
                            isLiked = true;
                            await context
                                .read<WishListCubit>()
                                .addToLikedApiCall(widget.propertyData.id!);
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              barrierColor: Colors.transparent,
                              builder:
                                  (c) => WishlistBottomSheet(
                                    propertyId: widget.propertyData.id!,
                                  ),
                            );
                            // isPropertyLiked = true;
                          } else {
                            isLiked = false;
                            await context
                                .read<WishListCubit>()
                                .removeLikedApiCall([widget.propertyData.id!]);
                            print("Hellooooooo");
                            // isPropertyLiked = false;
                          }

                          // context.read<MapCubit>().addToWishlist(index);
                          setState(() {});
                        },
                        child: overlayIcon(
                          iconPath:
                              isLiked
                                  ? ImagePath.propertyFilledHeartIcon
                                  : ImagePath.propertyHeartIcon,
                        ),
                      ),
                    ),
                    if (isNew)
                      Positioned(
                        left: 16,
                        top: 16,
                        child: GestureDetector(
                          onTap: () => NavigationService.goBack,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                              child: Container(
                                width: 114,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Color(
                                    0xFF3D6195,
                                  ).withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).propertyDetailsNewListing,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      right: 16,
                      top: 16,
                      child: GestureDetector(
                        onTap: () => NavigationService.goBack,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                            child: Container(
                              height: 40,
                              width: 40,
                              padding: EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: Color(0xFF3D6195).withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: SvgPicture.asset(ImagePath.closeIcon),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Text(
              AppLocalizations.of(context).propertyDetailsAmazingProperties,
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
            ),
          ),
        ],
      ),
    );
  }

  Widget overlayIcon({required String iconPath}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          height: 40,
          width: 40,
          padding: EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Color(0xFF3D6195).withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(100),
          ),
          child: SvgPicture.asset(iconPath),
        ),
      ),
    );
  }
}
