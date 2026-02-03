import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:rypm_app/app_pages/wishlist/widgets/select_from_liked_bottomsheet.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class EmptyWishlistWidget extends StatelessWidget {
  final String wishlistName;
  final String wishListId;
  const EmptyWishlistWidget({
    super.key,
    required this.wishlistName,
    required this.wishListId,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        // mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          215.verticalSpace,
          SvgPicture.asset(ImagePath.emptyWishlistIcon),
          20.verticalSpace,
          Text(
            "Start Liking",
            style: AppTextStyleSU.semiBold20(AppColors.textBlackColor),
          ),
          16.verticalSpace,
          Text(
            "Save properties to your",
            // textAlign: TextAlign.center,
            style: AppTextStyleSU.regular16(AppColors.textBlackColor),
          ),
          4.verticalSpace,
          RichText(text: TextSpan(
            children: [
              TextSpan(text: wishlistName,style: AppTextStyleSU.semiBold16(AppColors.primaryText,textHeight: 1.5)),
              TextSpan(text: " wishlist.",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 1.5)),
            ]
          ),),
          // Text(
          //   "$wishlistName wishlist",
          //   textAlign: TextAlign.center,
          //   style: AppTextStyleSU.regular14(AppColors.textBlackColor),
          // ),
          24.verticalSpace,
          InkWell(
            onTap: () {
              context.read<WishListCubit>().updateCurrentMenuOption(null);
              showModalBottomSheet(
                barrierColor: Colors.transparent,
                context: context,
                builder:
                    (context) => SelectFromLikedBottomSheet(
                      onDoneTap: (selectedList) async {
                        context.read<WishListCubit>().addToWishlist(
                          wishListId,
                          selectedList,
                        );
                        await context.read<WishListCubit>().addToWishListApiCall(
                          selectedList.map((e) => e.id!).toList(),
                          // [wishListId],
                          wishListId,
                        );
                        context.read<WishListCubit>().getAllWishlistApiCall();

                        NavigationService.goBack;
                      },
                    ),
                isScrollControlled: true,
                useSafeArea: true,
              );
            },
            child: Container(
              width: 177.w,
              height: 50.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(ImagePath.addCircleIcon,color: Colors.white,height: 17.h,width: 17.w,),
                  10.horizontalSpace,
                  Text(
                    "Add to wishlist",
                    style: AppTextStyleSU.regular18(AppColors.textWhiteColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
