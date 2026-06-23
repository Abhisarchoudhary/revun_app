// custom_bottom_nav_bar.dart

import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:circle_nav_bar/circle_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/common_widget/profile_photo_shimmer.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final GlobalKey? homesTabKey;
  final GlobalKey? toursTabKey;

  const CustomBottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    this.homesTabKey,
    this.toursTabKey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth =
        WidgetsBinding
            .instance
            .platformDispatcher
            .views
            .first
            .physicalSize
            .width /
        WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    final itemWidth = screenWidth / 5;

    return Stack(
      children: [
        // Invisible anchor widgets for tutorial coach marks
        if (homesTabKey != null)
          Positioned(
            left: itemWidth * 0,
            bottom: 40.h,
            child: SizedBox(key: homesTabKey, width: 75, height: 87.h),
          ),
        if (toursTabKey != null)
          Positioned(
            left: itemWidth * 2,
            bottom: 40.h,
            child: SizedBox(key: toursTabKey, width: 75, height: 87.h),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 110.h,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.6, sigmaY: 10.6),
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
                        icon: SvgPicture.string(
                          '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M22.3358 6.68023L14.3359 0.773372C13.661 0.271203 12.8421 0 12.0008 0C11.1595 0 10.3406 0.271203 9.66565 0.773372L1.66585 6.68023C1.14752 7.06814 0.727008 7.57179 0.437834 8.15102C0.14866 8.73025 -0.00117191 9.36904 0.000285517 10.0164V19.8926C-0.0124521 20.9673 0.401453 22.0031 1.15126 22.7731C1.90106 23.543 2.92558 23.9842 4.00019 24H19.9998C21.0745 23.9842 22.099 23.543 22.8489 22.7729C23.5987 22.0029 24.0125 20.967 23.9997 19.8923V10.0164C24.0015 9.36915 23.8519 8.73041 23.563 8.15117C23.2741 7.57193 22.8539 7.06822 22.3358 6.68023Z" fill="white"/>
<path d="M15.2041 11.1963H8.80424C8.16796 11.197 7.55794 11.4501 7.10802 11.9C6.6581 12.3499 6.40502 12.9599 6.4043 13.5962V16.7961C6.40502 17.4324 6.6581 18.0424 7.10802 18.4923C7.55794 18.9422 8.16796 19.1953 8.80424 19.196H15.2041C15.8404 19.1953 16.4504 18.9422 16.9003 18.4923C17.3502 18.0424 17.6033 17.4324 17.604 16.7961V13.5962C17.6033 12.9599 17.3502 12.3499 16.9003 11.9C16.4504 11.4501 15.8404 11.197 15.2041 11.1963Z" fill="#176FEB"/>
</svg>
''',
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.string(
                          '''<svg width="28" height="28" viewBox="0 0 28 28" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30469_117268)">
<path d="M20.9127 20.9137L26.4436 26.4446L20.9127 20.9137ZM23.6781 12.6174C23.6781 9.68364 22.5127 6.87005 20.4382 4.79557C18.3638 2.72109 15.5502 1.55566 12.6164 1.55566C9.68266 1.55566 6.86907 2.72109 4.79459 4.79557C2.72012 6.87005 1.55469 9.68364 1.55469 12.6174C1.55469 15.5511 2.72012 18.3647 4.79459 20.4392C6.86907 22.5137 9.68266 23.6791 12.6164 23.6791C15.5502 23.6791 18.3638 22.5137 20.4382 20.4392C22.5127 18.3647 23.6781 15.5511 23.6781 12.6174Z" fill="white"/>
<path d="M20.9127 20.9137L26.4436 26.4446M23.6781 12.6174C23.6781 9.68364 22.5127 6.87005 20.4382 4.79557C18.3638 2.72109 15.5502 1.55566 12.6164 1.55566C9.68266 1.55566 6.86907 2.72109 4.79459 4.79557C2.72012 6.87005 1.55469 9.68364 1.55469 12.6174C1.55469 15.5511 2.72012 18.3647 4.79459 20.4392C6.86907 22.5137 9.68266 23.6791 12.6164 23.6791C15.5502 23.6791 18.3638 22.5137 20.4382 20.4392C22.5127 18.3647 23.6781 15.5511 23.6781 12.6174Z" stroke="white" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.1367 11.7525C13.1367 11.019 12.8454 10.3155 12.3267 9.79685C11.808 9.2782 11.1046 8.98682 10.3711 8.98682C9.63761 8.98682 8.93416 9.2782 8.41551 9.79685C7.89685 10.3155 7.60547 11.019 7.60547 11.7525C7.60547 12.4859 7.89685 13.1894 8.41551 13.7081C8.93416 14.2267 9.63761 14.5181 10.3711 14.5181C11.1046 14.5181 11.808 14.2267 12.3267 13.7081C12.8454 13.1894 13.1367 12.4859 13.1367 11.7525Z" stroke="#005CE6" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.7809 9.37282C11.6937 8.75226 11.8198 8.12047 12.1385 7.58094C12.4573 7.04142 12.9499 6.62615 13.5355 6.40317C14.1212 6.18019 14.7652 6.16271 15.3621 6.35361C15.959 6.5445 16.4733 6.93245 16.8209 7.45389C17.1684 7.97533 17.3286 8.59936 17.2752 9.22374C17.2217 9.84811 16.9578 10.4358 16.5266 10.8906C16.0955 11.3454 15.5227 11.6402 14.902 11.7269C14.2814 11.8135 13.6497 11.6868 13.1105 11.3675M14.5196 18.6667C14.5196 17.5665 14.0825 16.5113 13.3045 15.7333C12.5265 14.9554 11.4714 14.5183 10.3711 14.5183C9.27087 14.5183 8.2157 14.9554 7.43771 15.7333C6.65972 16.5113 6.22266 17.5665 6.22266 18.6667" stroke="#005CE6" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.668 15.9009C18.668 14.8007 18.2309 13.7455 17.4529 12.9675C16.6749 12.1895 15.6198 11.7524 14.5195 11.7524" stroke="#005CE6" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30469_117268">
<rect width="28" height="28" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.string(
                          '''<svg width="28" height="26" viewBox="0 0 28 26" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M24.4476 19.1969C23.7671 18.5166 23.3014 17.6514 23.1081 16.7088C23.096 16.6494 23.0521 16.6519 23.0407 16.7075C22.8477 17.6504 22.3821 18.5158 21.7016 19.1963C21.021 19.8768 20.1556 20.3425 19.2128 20.5355C19.1765 20.5433 19.1765 20.5951 19.2128 20.6029C20.1556 20.7959 21.021 21.2616 21.7016 21.9421C22.3821 22.6226 22.8477 23.488 23.0407 24.4309C23.0485 24.4672 23.1004 24.4672 23.1081 24.4309C23.3011 23.488 23.7668 22.6226 24.4473 21.9421C25.1278 21.2616 25.9932 20.7959 26.9361 20.6029C26.9724 20.5951 26.9724 20.5433 26.9361 20.5355C25.9934 20.3426 25.1281 19.8771 24.4476 19.1969Z" fill="white"/>
<path d="M23.0407 16.7088V16.7075M23.0407 16.7075C22.8477 17.6504 22.3821 18.5158 21.7016 19.1963C21.021 19.8768 20.1556 20.3425 19.2128 20.5355C19.1765 20.5433 19.1765 20.5951 19.2128 20.6029C20.1556 20.7959 21.021 21.2616 21.7016 21.9421C22.3821 22.6226 22.8477 23.488 23.0407 24.4309C23.0485 24.4672 23.1004 24.4672 23.1081 24.4309C23.3011 23.488 23.7668 22.6226 24.4473 21.9421C25.1278 21.2616 25.9932 20.7959 26.9361 20.6029C26.9724 20.5951 26.9724 20.5433 26.9361 20.5355C25.9934 20.3426 25.1281 19.8771 24.4476 19.1969C23.7671 18.5166 23.3014 17.6514 23.1081 16.7088C23.096 16.6494 23.0521 16.6519 23.0407 16.7075Z" stroke="white" stroke-width="2.25"/>
<path d="M17.4315 13.6643C18.3921 12.9902 18.873 12.6531 19.0648 12.1644C19.2231 11.7325 19.2231 11.2585 19.0648 10.8267C18.873 10.338 18.3921 10.0009 17.4315 9.32684C16.7849 8.86889 16.1234 8.43224 15.4482 8.01759C14.8852 7.68182 14.3129 7.36194 13.7319 7.05833C12.7104 6.52166 12.1997 6.25333 11.7058 6.31944C11.2697 6.3918 10.8786 6.63011 10.6143 6.98444C10.311 7.40314 10.2721 8.00462 10.1969 9.20758C10.1463 9.99833 10.1113 10.8033 10.1113 11.4955C10.1113 12.1878 10.1463 12.9928 10.1969 13.7835C10.2721 14.9865 10.311 15.588 10.6143 16.0067C10.8671 16.3541 11.2948 16.6146 11.7058 16.6704C12.1997 16.7378 12.7104 16.4694 13.7319 15.9315C14.336 15.6139 14.9374 15.2833 15.4482 14.9735C16.1234 14.5589 16.7849 14.1222 17.4315 13.6643Z" fill="white"/>
<path d="M26.7971 16.468C26.963 15.2844 26.963 13.7354 26.963 11.4954C26.963 7.86574 26.963 6.05093 26.2566 4.66389C25.6352 3.44437 24.6437 2.45287 23.4241 1.83148C22.0371 1.125 20.2223 1.125 16.5927 1.125H11.4075C7.77785 1.125 5.96304 1.125 4.576 1.83148C3.35648 2.45287 2.36498 3.44437 1.74359 4.66389C1.03711 6.05093 1.03711 7.86574 1.03711 11.4954C1.03711 15.125 1.03711 16.9398 1.74359 18.3269C2.36498 19.5464 3.35648 20.5379 4.576 21.1593C5.96304 21.8657 7.77785 21.8657 11.4075 21.8657H15.8486" stroke="white" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.string(
                          '''<svg width="27" height="27" viewBox="0 0 27 27" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25.7639 13.3194C25.7639 20.1923 20.1923 25.7639 13.3194 25.7639C11.6641 25.7639 10.0843 25.4407 8.63963 24.854C8.36313 24.7417 8.22488 24.6855 8.11313 24.6605C8.00381 24.636 7.92292 24.627 7.81089 24.627C7.69636 24.627 7.57161 24.6478 7.32212 24.6894L2.40257 25.5093C1.8874 25.5952 1.62982 25.6381 1.44355 25.5582C1.28053 25.4883 1.15062 25.3584 1.08069 25.1953C1.0008 25.0091 1.04373 24.7515 1.1296 24.2363L1.94952 19.3168C1.9911 19.0673 2.01189 18.9425 2.01188 18.828C2.01186 18.716 2.0029 18.6351 1.9784 18.5258C1.95335 18.414 1.89721 18.2758 1.78491 17.9993C1.19819 16.5546 0.875 14.9748 0.875 13.3194C0.875 6.44657 6.44657 0.875 13.3194 0.875C20.1923 0.875 25.7639 6.44657 25.7639 13.3194Z" fill="white"/>
<path d="M8.47994 11.2454H18.159M8.47994 16.0849H18.159M13.3194 25.7639C20.1923 25.7639 25.7639 20.1923 25.7639 13.3194C25.7639 6.44657 20.1923 0.875 13.3194 0.875C6.44657 0.875 0.875 6.44657 0.875 13.3194C0.875 14.9748 1.19819 16.5546 1.78491 17.9993C1.89721 18.2758 1.95335 18.414 1.9784 18.5258C2.0029 18.6351 2.01186 18.716 2.01188 18.828C2.01189 18.9425 1.9911 19.0673 1.94952 19.3168L1.1296 24.2363C1.04373 24.7515 1.0008 25.0091 1.08069 25.1953C1.15062 25.3584 1.28053 25.4883 1.44355 25.5582C1.62982 25.6381 1.8874 25.5952 2.40257 25.5093L7.32212 24.6894C7.57161 24.6478 7.69636 24.627 7.81089 24.627C7.92292 24.627 8.00381 24.636 8.11313 24.6605C8.22488 24.6855 8.36313 24.7417 8.63963 24.854C10.0843 25.4407 11.6641 25.7639 13.3194 25.7639Z" stroke="#176FEB" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        ),
                      ),
                      _profileNavIcon(context, isActive: true),
                    ],
                    levels: [
                      AppLocalizations.of(context).commonNavHomes,
                      AppLocalizations.of(context).commonNavServices,
                      AppLocalizations.of(context).commonNavTours,
                      AppLocalizations.of(context).commonNavChat,
                      AppLocalizations.of(context).commonNavProfile,
                    ],
                    inactiveIcons: [
                      SvgPicture.asset(ImagePath.homeBottomIcon),
                      SvgPicture.asset(ImagePath.homeServicesIcon),
                      SvgPicture.asset(ImagePath.rypmBottomIcon),
                      SvgPicture.asset(ImagePath.chatBottomIcon),
                      _profileNavIcon(context, isActive: false),
                    ],
                    color: Color(0xFF3D6195).withValues(alpha: 0.5),
                    circleColor: AppColors.newPrimaryColor,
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
                color: Color(0xFF3D6195).withValues(alpha: 0.5),
                height: 41.h,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _profileNavIcon(BuildContext context, {required bool isActive}) {
    if (token == null) {
      // Not logged in → default account icon
      return SvgPicture.asset(
        ImagePath.accountBottomIcon,
        height: isActive ? 40.h : 32.h,
        width: isActive ? 40.w : 32.w,
      );
    }
    // Logged in → show the saved profile photo from AuthCubit (single source
    // of truth), falling back to the placeholder asset.
    return Container(
      width: isActive ? 49.w : 32.w,
      height: isActive ? 40.h : 32.h,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (a, b) => a.userData?.profilePhoto != b.userData?.profilePhoto,
        builder: (context, state) {
          final url = state.userData?.profilePhoto;
          if (url != null && url.isNotEmpty) {
            return CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (_, __) => const ProfilePhotoShimmer(),
              errorWidget: (_, __, ___) =>
                  Image.asset(ImagePath.profileImage2, fit: BoxFit.cover),
            );
          }
          return Image.asset(ImagePath.profileImage2, fit: BoxFit.cover);
        },
      ),
    );
  }
}
