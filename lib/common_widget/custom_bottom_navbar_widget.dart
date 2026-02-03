// custom_bottom_nav_bar.dart

import 'dart:ui';

import 'package:circle_nav_bar/circle_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 110.h,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            children: [
              ClipRRect(
                child: Container(
                  height: 85.h,
                  alignment: Alignment.bottomCenter,
                  color: Colors.transparent,
                  child: CircleNavBar(
                    activeIcons: [
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.asset(ImagePath.homeBottomIcon),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.asset(ImagePath.homeServicesIcon),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.asset(ImagePath.rypmBottomIcon),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.asset(ImagePath.chatBottomIcon),
                      ),
                      _profileNavIcon(isActive: true),
                      // token == null
                      //     ? IconButton(
                      //       onPressed: () {},
                      //       icon: SvgPicture.asset(ImagePath.accountBottomIcon),
                      //     )
                      //     : Container(
                      //       width: 49.w,
                      //       height: 40.h,
                      //       clipBehavior: Clip.antiAlias,
                      //       decoration: const BoxDecoration(
                      //         shape: BoxShape.circle,
                      //       ),
                      //       child: Image.asset(
                      //         ImagePath.profileImage2,
                      //         fit: BoxFit.cover,
                      //       ),
                      //     ),
                    ],
                    levels: ["Homes", "Services", "Tours", "Chat", "Profile"],
                    inactiveIcons: [
                      SvgPicture.asset(ImagePath.homeBottomIcon),
                      SvgPicture.asset(ImagePath.homeServicesIcon),
                      SvgPicture.asset(ImagePath.rypmBottomIcon),
                      SvgPicture.asset(ImagePath.chatBottomIcon),
                      _profileNavIcon(isActive: false),
                    ],

                    // inactiveIcons: [
                    //   for (var iconPath in [
                    //     ImagePath.homeBottomIcon,
                    //     ImagePath.homeServicesIcon,
                    //     ImagePath.rypmBottomIcon,
                    //     ImagePath.chatBottomIcon,
                    //     ImagePath.accountBottomIcon,
                    //   ])
                    //     SizedBox(
                    //       height: 32.h,
                    //       width: 32.w,
                    //       child: ClipRRect(child: SvgPicture.asset(iconPath)),
                    //     ),
                    // ],
                    color: AppColors.primaryColor.withOpacity(.5),
                    circleColor: AppColors.tabBGColor,
                    height: 70.h,
                    circleWidth: 45.w,
                    activeIndex: currentIndex,
                    onTap: onTap,
                    activeLevelsStyle: AppTextStyleSU.bold12(
                      AppColors.textWhiteColor,
                    ),
                    inactiveLevelsStyle: AppTextStyleSU.semiBold10(
                      Colors.transparent,
                    ),
                    tabCurve: Curves.bounceInOut,
                    cornerRadius: BorderRadius.only(
                      topLeft: Radius.circular(8.r),
                      topRight: Radius.circular(8.r),
                    ),
                    elevation: 10,
                  ),
                ),
              ),
              Container(
                color: AppColors.primaryColor.withOpacity(.5),
                height: 41.h,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _profileNavIcon({required bool isActive}) {
    if (token == null) {
      // Not logged in → default account icon
      return SvgPicture.asset(
        ImagePath.accountBottomIcon,
        height: isActive ? 40.h : 32.h,
        width: isActive ? 40.w : 32.w,
      );
    } else {
      // Logged in → show profile image ALWAYS
      return Container(
        width: isActive ? 49.w : 32.w,
        height: isActive ? 40.h : 32.h,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: Image.asset(ImagePath.profileImage2, fit: BoxFit.cover),
      );
    }
  }
}
