import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/all_wishlist_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class PropertySavedPopUp extends StatelessWidget {
  final AllWishlistData wishListData;
  final int index;
  final Function()? onPressedView;
  const PropertySavedPopUp({
    super.key,
    required this.wishListData,
    required this.index,
    this.onPressedView,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Color(0xFF3D6195).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      margin: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 136.h),
      padding: EdgeInsets.all(10.h),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.asset(
                          tempImage[0],
                          height: 94.h,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24.r),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Container(
                            height: 40.h,
                            width: 40.h,
                            padding: EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(.5),
                              shape: BoxShape.circle,
                            ),
                            child: SvgPicture.asset(
                              ImagePath.propertyFilledHeartIcon,
                              height: 94.h,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                16.horizontalSpace,
                Expanded(
                  child: Column(
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              ).wishlistPropertySavedTo,
                              style: AppTextStyleSU.regular16(
                                AppColors.textWhiteColor,
                                textHeight: 1.25,
                              ),
                            ),
                            TextSpan(
                              text: " ${wishListData.name}",
                              style: AppTextStyleSU.semiBold16(
                                AppColors.textWhiteColor,
                                textHeight: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      12.verticalSpace,
                      AppCommonTextButton(
                        fontStyle: AppTextStyleSU.semiBold16(
                          AppColors.textWhiteColor,
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        text: AppLocalizations.of(context).wishlistView,
                        onPressed: () {
                          onPressedView?.call();
                        },
                        height: 40.h,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
