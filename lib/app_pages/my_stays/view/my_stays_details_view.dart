import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/profile_view/profile_screen.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../routes/app_pages.dart';
import '../../../utils/navigation.dart';
import '../../invite_tenant/pages/offer_information_view.dart';

class MyStaysDetailsView extends StatefulWidget {
  const MyStaysDetailsView({super.key});

  @override
  State<MyStaysDetailsView> createState() => _MyStaysDetailsViewState();
}

class _MyStaysDetailsViewState extends State<MyStaysDetailsView> {
  @override
  void initState() {
    super.initState();

    // Delay navigation until after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showReservedDialog();
    });
  }

  final List<Map<String, String>> userData = [
    {"image": "assets/my_stays/profile1.png", "name": "John D."},
    {"image": "assets/my_stays/name.png", "name": "Emily C."},
  ];
  bool isCancelled = false;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        NavigationService.navigateToAndRemoveAll(
          AppRoutes.bottomNavigationBarView,
        );
        return true;
      },
      child: Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).myStaysOfferReservation,
          leading: GestureDetector(
            onTap: () {
              NavigationService.navigateToAndRemoveAll(
                AppRoutes.bottomNavigationBarView,
              );
              // NavigationService.navigatePopUntil(AppRoutes.propertyDetailsView);
              // NavigationService.navigatePopUntil(routeName: AppRoutes.myStaysView);
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: SvgPicture.asset(
                ImagePath.backThemeIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
          ),
          // actions: [
          //   GestureDetector(
          //     onTapDown: (details) {},
          //     child: Container(
          //       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 7.h),
          //       decoration: BoxDecoration(
          //         color: AppColors.backButtonBGColor,
          //         borderRadius: BorderRadius.circular(60.r),
          //         border: Border.all(
          //           color: AppColors.backButtonBorderColor,
          //           width: 1.5,
          //         ),
          //       ),
          //       child: SvgPicture.asset(
          //         'assets/svg_icons/Vector.svg',
          //         width: 17.0,
          //         height: 17.0,
          //         color: Colors.black,
          //         semanticsLabel: 'Restore settings',
          //       ),
          //     ),
          //   ),
          //   16.horizontalSpace,
          // ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              24.verticalSpace,
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(0.r),
                      child: Image.asset(
                        ImagePath.propertyTempImage2,
                        height: 299.h,
                        width: double.infinity,
                        fit: BoxFit.fill,
                      ),
                    ),
                    Positioned(
                      top: 16.h,
                      left: 16.w,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isCancelled
                                      ? Colors.red
                                      : AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Text(
                              isCancelled
                                  ? AppLocalizations.of(context).myStaysRejected
                                  : AppLocalizations.of(context).myStaysPending,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.textWhiteColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      child: ClipRRect(
                        // borderRadius: BorderRadius.vertical(
                        //   bottom: Radius.circular(16.r),
                        // ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 10.h,
                            ),
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                              color: AppColors.iconOverlayColor,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "\$1,650",
                                        style: AppTextStyleSU.semiBold18(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                      4.verticalSpace,
                                      Row(
                                        children: [
                                          SvgPicture.asset(
                                            ImagePath.mapPinIcon,
                                            colorFilter: const ColorFilter.mode(
                                              Colors.white,
                                              BlendMode.srcIn,
                                            ),
                                            width: 12.w,
                                            height: 12.h,
                                          ),
                                          4.horizontalSpace,
                                          Expanded(
                                            child: Text(
                                              "Portland St. Mississauga, ON",
                                              style: AppTextStyleSU.regular14(
                                                AppColors.textWhiteColor,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      ImagePath.propertyBadIcon,
                                      height: 32.h,
                                      width: 32.w,
                                    ),
                                    8.horizontalSpace,
                                    Text(
                                      "2",
                                      style: AppTextStyleSU.regular14(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                    8.horizontalSpace,
                                    SvgPicture.asset(
                                      ImagePath.propertyBathIcon,
                                      height: 32.h,
                                      width: 32.w,
                                    ),
                                    8.horizontalSpace,
                                    Text(
                                      "2",
                                      style: AppTextStyleSU.regular14(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              Padding(
                padding: EdgeInsets.only(left: 16.w, right: 16.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: AppLocalizations.of(context).myStaysTenants,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryText,
                            ),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(context).myStaysTotalTenant,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ).copyWith(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ),
                    16.verticalSpace,
                    SizedBox(
                      height: 136.h,
                      child: ListView.separated(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemCount: userData.length,
                        separatorBuilder: (context, index) => 8.horizontalSpace,
                        itemBuilder: (context, index) {
                          final user = userData[index];
                          return InkWell(
                            onTap:
                                () => NavigationService.navigateTo(
                                  AppRoutes.accountDetailsView,
                                  arguments: {"initialIndex": 0},
                                ),
                            child: Column(
                              children: [
                                Stack(
                                  alignment: AlignmentGeometry.xy(.8, .9),
                                  children: [
                                    Container(
                                      height: 108.h,
                                      width: 108.w,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          100.r,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          100.r,
                                        ),
                                        child: Image.asset(
                                          user["image"]!,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    SvgIcon(
                                      assetPath: ImagePath.blueVerifyTickIcon,
                                    ),
                                  ],
                                ),
                                8.verticalSpace,
                                Text(
                                  user["name"]!,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    40.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: InkResponse(
                            onTap: () {
                              Navigator.push(
                                context,
                                OfferInformationView.route(buttonShow: true),
                              );
                            },
                            child: Stack(
                              children: [
                                Container(
                                  height: 112.h,
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadiusGeometry.circular(
                                      16,
                                    ),
                                    border: Border.all(
                                      width: 1.5,
                                      color: AppColors.fieldBorderColor,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M34.3333 24.9987V19.6654C34.3333 15.8947 34.3333 14.0081 33.1613 12.8374C31.9907 11.6641 30.104 11.6641 26.3333 11.6641H21C17.2293 11.6641 15.3427 11.6641 14.172 12.8374C13 14.0081 13 15.8947 13 19.6641V30.3307C13 34.1041 13 35.9894 14.172 37.1601C15.3427 38.3321 17.2293 38.3321 21 38.3321H23.6667" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.3359 28.9974H23.6693M18.3359 23.6641H29.0026M28.3359 11.6641H19.0026C19.0026 13.5494 19.0026 14.4921 19.5893 15.0774C20.1733 15.6641 21.1159 15.6641 23.0026 15.6641H24.3359C26.2213 15.6641 27.1639 15.6641 27.7493 15.0774C28.3359 14.4921 28.3359 13.5494 28.3359 11.6641ZM29.9853 37.8681L27.6693 38.3307L28.1319 36.0147C28.2253 35.5441 28.4573 35.1134 28.7973 34.7747L34.2173 29.3534C34.33 29.2405 34.4638 29.151 34.6112 29.0899C34.7585 29.0288 34.9164 28.9973 35.0759 28.9973C35.2354 28.9973 35.3934 29.0288 35.5407 29.0899C35.6881 29.151 35.8219 29.2405 35.9346 29.3534L36.6466 30.0654C36.7595 30.1781 36.849 30.3119 36.9101 30.4593C36.9712 30.6066 37.0027 30.7646 37.0027 30.9241C37.0027 31.0836 36.9712 31.2415 36.9101 31.3889C36.849 31.5362 36.7595 31.67 36.6466 31.7827L31.2266 37.2027C30.8887 37.5437 30.4563 37.7754 29.9853 37.8681Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      8.verticalSpace,
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).myStaysLeaseInfo,
                                        style: AppTextStyleSU.regular13(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 22,
                                  child: SvgPicture.string(
                                    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_25504_43465)">
<path d="M9.9974 6.66406V9.9974M9.9974 13.3307H10.0057M18.3307 9.9974C18.3307 14.5998 14.5998 18.3307 9.9974 18.3307C5.39502 18.3307 1.66406 14.5998 1.66406 9.9974C1.66406 5.39502 5.39502 1.66406 9.9974 1.66406C14.5998 1.66406 18.3307 5.39502 18.3307 9.9974Z" stroke="#E7000B" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_25504_43465">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: InkResponse(
                            onTap:
                                () => NavigationService.navigateTo(
                                  AppRoutes.transactionView,
                                ),
                            child: Container(
                              height: 112.h,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadiusGeometry.circular(16),
                                border: Border.all(
                                  width: 1.5,
                                  color: AppColors.fieldBorderColor,
                                ),
                              ),
                              child: Column(
                                children: [
                                  SvgPicture.string(
                                    '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M32.25 37.7565C31.8018 37.9592 31.3193 38.0752 30.828 38.0985C29.2215 38.1795 26.9715 38.25 24 38.25C21.0285 38.25 18.7785 38.1788 17.172 38.0978C16.6807 38.0747 16.1982 37.9589 15.75 37.7565M35.625 33.6593C35.0511 34.0277 34.3907 34.2392 33.7095 34.2727C31.6185 34.3867 28.4332 34.4993 24 34.4993C19.5668 34.4993 16.3815 34.3867 14.2905 34.2727C13.6093 34.2392 12.9489 34.0277 12.375 33.6593M8.5485 27.1575C8.733 29.0287 10.242 30.3735 12.1208 30.4762C14.5365 30.609 18.4215 30.75 24 30.75C29.5785 30.75 33.4635 30.609 35.88 30.4762C37.758 30.3735 39.267 29.0287 39.4515 27.1575C39.6105 25.5457 39.75 23.2702 39.75 20.25C39.75 17.2298 39.6105 14.9542 39.4515 13.3425C39.267 11.4705 37.758 10.1265 35.8793 10.0237C33.4635 9.891 29.5785 9.75 24 9.75C18.4215 9.75 14.5365 9.891 12.12 10.0237C10.242 10.1265 8.733 11.4713 8.5485 13.3425C8.3895 14.955 8.25 17.2298 8.25 20.25C8.25 23.2702 8.3895 25.5457 8.5485 27.1575Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M27 16.8825C27 16.8825 25.8 15.9637 24 15.9637C22.5 15.9637 21 16.8825 21 18.1065C21 21.168 27 19.3313 27 22.3928C27 23.6168 25.5 24.5355 24 24.5355M24 24.5355C22.2 24.5355 21 23.6168 21 23.6168M24 24.5355V26.25M24 15.9645V14.25M33.75 20.25H33M15 20.25H14.25" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                  ),
                                  8.verticalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysTransactions,
                                    style: AppTextStyleSU.regular14(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: Container(
                            height: 112.h,
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadiusGeometry.circular(16),
                              border: Border.all(
                                width: 1.5,
                                color: AppColors.fieldBorderColor,
                              ),
                            ),
                            child: Column(
                              children: [
                                SvgPicture.string(
                                  '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M20.4425 40.0021C22.0114 40.0021 23.2834 38.7302 23.2834 37.1612C23.2834 35.5922 22.0114 34.3203 20.4425 34.3203C18.8735 34.3203 17.6016 35.5922 17.6016 37.1612C17.6016 38.7302 18.8735 40.0021 20.4425 40.0021Z" stroke="#001D3D" stroke-width="2"/>
<path d="M33.7003 40.0021C35.2693 40.0021 36.5412 38.7302 36.5412 37.1612C36.5412 35.5922 35.2693 34.3203 33.7003 34.3203C32.1313 34.3203 30.8594 35.5922 30.8594 37.1612C30.8594 38.7302 32.1313 40.0021 33.7003 40.0021Z" stroke="#001D3D" stroke-width="2"/>
<path d="M8.13281 8.75H11.9207L18.557 29.5833H33.7009" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M17.0814 24.848L13.4375 13.4844H37.1249C37.2751 13.4842 37.4231 13.5197 37.5568 13.588C37.6905 13.6563 37.806 13.7553 37.8939 13.8771C37.9818 13.9988 38.0395 14.1397 38.0622 14.2881C38.0849 14.4365 38.072 14.5881 38.0245 14.7306L34.8674 24.2003C34.8046 24.3887 34.6841 24.5527 34.523 24.669C34.3619 24.7852 34.1683 24.8478 33.9696 24.848H17.0814Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                ),
                                8.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).myStaysServices,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    24.verticalSpace,
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfileScreen(),
                              ),
                            );
                          },
                          child: Stack(
                            children: [
                              // CircleAvatar(
                              //   backgroundImage: AssetImage(ImagePath.profileImage1),
                              //   radius: 60,
                              // ),
                              Container(
                                height: 120.h,
                                width: 120.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: AssetImage(ImagePath.profileImage1),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 10,
                                right: 4,
                                child: SvgIcon(
                                  assetPath: ImagePath.verifiedBlueIcon,
                                  height: 24.h,
                                  width: 24.w,
                                ),
                              ),
                            ],
                          ),
                        ),
                        16.horizontalSpace,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            22.verticalSpace,
                            Text(
                              "Mark A",
                              style: AppTextStyleSU.semiBold20(
                                AppColors.primaryColor,
                              ),
                            ),
                            8.verticalSpace,
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 11.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.backButtonBGColor,
                                borderRadius: BorderRadius.circular(50.r),
                              ),
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    ImagePath.chatBottomIcon,
                                    height: 21.h,
                                    width: 21.w,
                                    colorFilter: const ColorFilter.mode(
                                      AppColors.primaryColor,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  11.horizontalSpace,
                                  Text(
                                    AppLocalizations.of(context).myStaysChat,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    32.verticalSpace,
                    IntrinsicHeight(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            ProfileScreen(isReviews: true),
                                  ),
                                );
                              },
                              child: Column(
                                children: [
                                  Text(
                                    "4.7",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  8.verticalSpace,
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    textBaseline: TextBaseline.ideographic,
                                    children: [
                                      SvgPicture.asset(
                                        ImagePath.starOutLineIcon,
                                        height: 14.h,
                                        width: 14.w,
                                      ),
                                      4.horizontalSpace,
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 3.0,
                                        ),
                                        child: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).myStaysRating,
                                          style: AppTextStyleSU.regular16(
                                            AppColors.lightText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: 12),
                            width: 1,
                            color: AppColors.lightGrayBorderColor,
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  "1358",
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                ),
                                8.verticalSpace,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      ImagePath.pointIcon,
                                      height: 16,
                                      width: 16,
                                    ),
                                    4.horizontalSpace,
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3.0),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).myStaysPoints,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.lightText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: 12),
                            width: 1,
                            color: AppColors.lightGrayBorderColor,
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  "6",
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                ),
                                8.verticalSpace,
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      ImagePath.homeBottomIcon,
                                      height: 16,
                                      width: 16,
                                      colorFilter: const ColorFilter.mode(
                                        Color(0xFF99A1AF),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    4.horizontalSpace,
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3.0),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).myStaysProperties,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.lightText,
                                        ),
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
                    24.verticalSpace,
                    Text(
                      AppLocalizations.of(context).myStaysOwnerResponseNotice,
                      style: AppTextStyleSU.regular16(
                        AppColors.subTextColor,
                        textHeight: 22 / 16,
                      ),
                    ),
                    24.verticalSpace,
                    // Bottom Section with Owner Info and Buttons
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: ClipRRect(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(8),
            topLeft: Radius.circular(8),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            // ~10% blur effect
            child: Container(
              height: 104,
              padding: EdgeInsets.only(left: 12.w, right: 12.w, bottom: 25.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(8),
                  topLeft: Radius.circular(8),
                ),
                color: const Color(0xFF001D3D).withOpacity(0.5),
              ),
              child: Row(
                children: [
                  if (!isCancelled) ...[
                    Expanded(
                      child: AppCommonButton(
                        height: 50.h,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        borderRadius: BorderRadius.circular(16),
                        text: AppLocalizations.of(context).myStaysCancelOffer,
                        onPressed: () {
                          _showCancelOfferDialog();
                        },
                        fontStyle: AppTextStyleSU.semiBold16(
                          AppColors.textWhiteColor,
                        ),
                        backgroundColor: Colors.transparent,
                        borderColor: AppColors.textWhiteColor,
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: AppCommonButton(
                        height: 50.h,
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        text: AppLocalizations.of(context).myStaysEditOffer,
                        borderRadius: BorderRadius.circular(16),
                        onPressed: () {},
                        fontStyle: AppTextStyleSU.semiBold16(
                          AppColors.textWhiteColor,
                        ),
                        backgroundColor: AppColors.primaryColor,
                      ),
                    ),
                  ],
                  if (isCancelled) ...[
                    Expanded(
                      child: AppCommonButton(
                        height: 50.h,
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        text: AppLocalizations.of(context).myStaysReserve,
                        borderRadius: BorderRadius.circular(16),
                        onPressed: () {
                          NavigationService.navigateTo(AppRoutes.myStaysView);
                        },
                        fontStyle: AppTextStyleSU.semiBold16(
                          AppColors.textWhiteColor,
                        ),
                        backgroundColor: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showCancelOfferDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2),
      // semi-transparent layer
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // 10% blur approx
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    8.verticalSpace,
                    Text(
                      AppLocalizations.of(context).myStaysCancelReservation,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    16.verticalSpace,
                    Text(
                      AppLocalizations.of(context).myStaysCancelReservationBody,
                      style: AppTextStyleSU.regular16(
                        Color(0xFF001D3D),
                        textHeight: 1.25,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: AppCommonTextButton(
                            height: 50,
                            text:
                                AppLocalizations.of(context).myStaysCancelReserve,
                            onPressed: () {
                              Navigator.of(context).pop();
                              _showCancellationConfirmation();
                            },
                            fontStyle: AppTextStyleSU.regular18(
                              AppColors.errorTextColor,
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          flex: 2,
                          child: AppCommonTextButton(
                            height: 50,
                            text: AppLocalizations.of(context).myStaysGoBack,
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                    8.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showCancellationConfirmation() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,

      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2),
      // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with close button
                  Padding(
                    padding: EdgeInsets.only(
                      top: 24.h,
                      right: 16.w,
                      left: 16.w,
                    ),
                    child: Text(
                      AppLocalizations.of(context).myStaysReserveCancelled,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      textAlign: TextAlign.center, // centers text in Expanded
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 16.h),
                    child: Column(
                      children: [
                        // Text(
                        //   "Your reservation has been",
                        //   style: AppTextStyleSU.regular16(
                        //     Color(0xFF001D3D),
                        //     textHeight: 1.25,
                        //   ),
                        //   textAlign: TextAlign.center,
                        // ),
                        RichText(
                          text: TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).myStaysYourReservationHasBeen,
                            children: [
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysCancelledLower,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                  textHeight: 1.25,
                                ),
                              ),
                            ],
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 1.25,
                            ),
                          ),
                        ),
                        16.verticalSpace,
                        // Property image in dialog
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.asset(
                                  ImagePath.propertyTempImage2,
                                  height: 239.h,
                                  width: double.infinity,
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Positioned(
                                top: 16.h,
                                left: 16.w,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16.r),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 10,
                                      sigmaY: 10,
                                    ),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                        vertical: 5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                      ),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).myStaysCancelled,
                                        style: AppTextStyleSU.semiBold14(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(8.r),
                                    bottomRight: Radius.circular(8.r),
                                  ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 7.1,
                                      sigmaY: 7.1,
                                    ),
                                    child: Container(
                                      height: 58,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 10.h,
                                      ),
                                      width:
                                          MediaQuery.of(context).size.width -
                                          32.w,
                                      decoration: BoxDecoration(
                                        color: AppColors.iconOverlayColor,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "\$1,650",
                                                  style:
                                                      AppTextStyleSU.semiBold18(
                                                        AppColors
                                                            .textWhiteColor,
                                                      ),
                                                ),
                                                4.verticalSpace,
                                                Row(
                                                  children: [
                                                    SvgPicture.asset(
                                                      ImagePath.mapPinIcon,
                                                      colorFilter:
                                                          const ColorFilter.mode(
                                                            Colors.white,
                                                            BlendMode.srcIn,
                                                          ),
                                                      width: 12.w,
                                                      height: 12.h,
                                                    ),
                                                    4.horizontalSpace,
                                                    Expanded(
                                                      child: Text(
                                                        "1241-123 Main Street Niagara Falls, ON.",
                                                        style:
                                                            AppTextStyleSU.regular14(
                                                              AppColors
                                                                  .textWhiteColor,
                                                            ),
                                                        maxLines: 1,
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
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
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        AppCommonTextButton(
                          height: 50,
                          width: double.infinity,
                          text: AppLocalizations.of(context).done,
                          onPressed: () {
                            setState(() {
                              isCancelled = true; // update status
                            });
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showReservedDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,

      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2),
      // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 10.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with close button
                  Padding(
                    padding: EdgeInsets.only(
                      top: 24.h,
                      right: 16.w,
                      left: 16.w,
                    ),
                    child: Text(
                      AppLocalizations.of(context).myStaysReserved,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      textAlign: TextAlign.center, // centers text in Expanded
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              const Color(0xFF001D3D),
                              textHeight: 1.25,
                            ),

                            children: [
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysOwnerWillReview,
                              ),
                              // TextSpan(
                              //   text: '"My Stays."',
                              //   style: AppTextStyleSU.semiBold16(
                              //     const Color(0xFF001D3D),
                              //     textHeight: 1.25,
                              //   ), // bold
                              // ),
                            ],
                          ),
                        ),
                        16.verticalSpace,
                        // Property image in dialog
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.asset(
                                  ImagePath.propertyTempImage2,
                                  height: 239.h,
                                  width: double.infinity,
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(8.r),
                                    bottomRight: Radius.circular(8.r),
                                  ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 7.1,
                                      sigmaY: 7.1,
                                    ),
                                    child: Container(
                                      height: 58,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 10.h,
                                      ),
                                      width:
                                          MediaQuery.of(context).size.width -
                                          32.w,
                                      decoration: BoxDecoration(
                                        color: AppColors.iconOverlayColor,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "\$1,650",
                                                  style:
                                                      AppTextStyleSU.semiBold18(
                                                        AppColors
                                                            .textWhiteColor,
                                                      ),
                                                ),
                                                4.verticalSpace,
                                                Row(
                                                  children: [
                                                    SvgPicture.asset(
                                                      ImagePath.mapPinIcon,
                                                      colorFilter:
                                                          const ColorFilter.mode(
                                                            Colors.white,
                                                            BlendMode.srcIn,
                                                          ),
                                                      width: 12.w,
                                                      height: 12.h,
                                                    ),
                                                    4.horizontalSpace,
                                                    Expanded(
                                                      child: Text(
                                                        "1241-123 Main Street Niagara Falls, ON.",
                                                        style:
                                                            AppTextStyleSU.regular14(
                                                              AppColors
                                                                  .textWhiteColor,
                                                            ),
                                                        maxLines: 1,
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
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
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                              textHeight: 1.25,
                            ),

                            children: [
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysEditOfferNotice,
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysMyStaysQuoted,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.subTextColor,
                                  textHeight: 1.25,
                                ), // bold
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        Row(
                          children: [
                            Expanded(
                              child: AppCommonTextButton(
                                height: 50,
                                width: double.infinity,
                                text: AppLocalizations.of(context).myStaysMyStays,
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  NavigationService.navigateTo(
                                    AppRoutes.myStaysView,
                                  );
                                  // _showCompleteDialog();
                                },
                                fontStyle: AppTextStyleSU.regular18(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                            Expanded(
                              child: AppCommonTextButton(
                                height: 50,
                                width: double.infinity,
                                text: AppLocalizations.of(context).done,
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  _showCompleteDialog();
                                },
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
          ),
        );
      },
    );
  }

  void _showCompleteDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,

      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2),
      // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 10.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with close button
                  Padding(
                    padding: EdgeInsets.only(
                      top: 24.h,
                      right: 16.w,
                      left: 16.w,
                    ),
                    child: Text(
                      AppLocalizations.of(context).myStaysFillOutDetails,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      textAlign: TextAlign.center, // centers text in Expanded
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              const Color(0xFF001D3D),
                              textHeight: 20 / 16,
                            ),

                            children: [
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysPleaseFillIn,
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(context).myStaysMyDetails,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                  textHeight: 20 / 16,
                                ), // bold
                              ),

                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysAndUploadDocuments,
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysDocumentsVault,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                  textHeight: 20 / 16,
                                ), // bold
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).myStaysReviewOfferOneTime,
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        // Property image in dialog
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Image.asset(
                            "assets/my_stays/lottie.png",
                            height: 248.h,
                            width: double.infinity,
                            fit: BoxFit.fill,
                          ),
                        ),
                        24.verticalSpace,
                        Row(
                          children: [
                            Expanded(
                              child: AppCommonTextButton(
                                height: 50,
                                width: double.infinity,
                                text: AppLocalizations.of(context).myStaysLater,
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                fontStyle: AppTextStyleSU.regular18(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                            Expanded(
                              child: AppCommonTextButton(
                                height: 50,
                                width: double.infinity,
                                text: AppLocalizations.of(context).myStaysFillNow,
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  NavigationService.navigateTo(
                                    AppRoutes.accountDetailsView,
                                    arguments: {"initialIndex": 0},
                                  );
                                },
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
          ),
        );
      },
    );
  }
}
