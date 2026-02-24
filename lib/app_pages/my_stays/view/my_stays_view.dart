import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_information_view.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:rypm_app/app_pages/my_stays/enhanced_maintenance_screen.dart';
import 'package:rypm_app/app_pages/my_stays/move_outnote_screen.dart';
import 'package:rypm_app/app_pages/my_stays/view/tenant_profile_view.dart';
import 'package:rypm_app/app_pages/property_details/owner_profile_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/common_widget/flutter_flow_button_tabbar.dart';
import 'package:rypm_app/config/static_function.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class MyStaysView extends StatefulWidget {
  const MyStaysView({super.key});

  @override
  State<MyStaysView> createState() => _MyStaysViewState();
}

class _MyStaysViewState extends State<MyStaysView>
    with TickerProviderStateMixin {
  late TabController _tabController;
  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    super.initState();
  }

  List<String> tabList = ["Current Stays", "Offer/reservation", "Moved out"];

  final List<Map<String, String>> userData = [
    {"image": "assets/my_stays/profile1.png", "name": "John D."},
    {"image": "assets/my_stays/name.png", "name": "Emily C."},
  ];
  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.myStaysOnboardingSeen,
      pages: _myStaysOnboardingPages(),
      child: Scaffold(
        appBar: CommonAppbar(title: "My Stays"),
        body: Column(
          children: [
            SizedBox(
              height: 30.h,
              child: TabBar(
                onTap: (value) => setState(() {}),
                controller: _tabController,
                // isScrollable: true,
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(
                    color: AppColors.primaryText,
                    width: 2, // thickness of indicator
                  ),
                ),
                dividerHeight: 0,
                indicatorSize: TabBarIndicatorSize.label,
                labelPadding: EdgeInsets.zero,
                labelColor: AppColors.primaryText,
                unselectedLabelColor: AppColors.lightText,
                tabs: List.generate(
                  tabList.length,
                  (index) => Text(
                    tabList[index],
                    style:
                        _tabController.index == index
                            ? AppTextStyleSU.semiBold15(AppColors.primaryText)
                            : AppTextStyleSU.regular15(AppColors.primaryText),
                  ),
                ),
              ),
            ),
            // FlutterFlowButtonTabBar(
            //   controller: _tabController,
            //   useToggleButtonStyle: true,
            //   borderWidth: 1,
            //   onTap: (value) {
            //     setState(() {
            //       _tabController.index = value;
            //     });
            //   },
            //   borderColor: Colors.black,
            //   decoration: BoxDecoration(
            //     color: AppColors.primaryColor,
            //     borderRadius: BorderRadius.circular(10),
            //       border: Border.all(color: AppColors.primaryText,width: 1)
            //   ),
            //   labelColor: Colors.white,
            //   unselectedLabelColor: AppColors.primaryText,
            //   padding: EdgeInsets.symmetric(vertical: 5),
            //   labelPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 5),
            //   // labelStyle: TextStyle(
            //   //   fontSize: 12,
            //   // ),
            //   buttonMargin: EdgeInsets.symmetric(horizontal: 10,vertical: 16),
            //   tabs: [
            //     Text("Current stays", style: TextStyle(fontSize: 12),),
            //     Text("Offers", style: TextStyle(fontSize: 12),),
            //     Text("Moved out", style: TextStyle(fontSize: 12),),
            //   ],
            // ),
            16.verticalSpace,
            Expanded(
              child: TabBarView(
                physics: NeverScrollableScrollPhysics(),
                controller: _tabController,
                children: [
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                              // Positioned(
                              //   top: 16.h,
                              //   left: 16.w,
                              //   child: ClipRRect(
                              //     borderRadius: BorderRadius.circular(16.r),
                              //     child: BackdropFilter(
                              //       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              //       child: Container(
                              //         padding: EdgeInsets.symmetric(
                              //           horizontal: 10.w,
                              //           vertical: 5.h,
                              //         ),
                              //         decoration: BoxDecoration(
                              //           color:
                              //           isCancelled
                              //               ? Colors.red
                              //               : AppColors.primaryColor,
                              //           borderRadius: BorderRadius.circular(16.r),
                              //         ),
                              //         child: Text(
                              //           isCancelled ? "Offer Rejected" : "Offer pending",
                              //           style: AppTextStyleSU.semiBold14(
                              //             AppColors.textWhiteColor,
                              //           ),
                              //         ),
                              //       ),
                              //     ),
                              //   ),
                              // ),
                              Positioned(
                                bottom: 0,
                                child: ClipRRect(
                                  // borderRadius: BorderRadius.vertical(
                                  //   bottom: Radius.circular(16.r),
                                  // ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 7.1,
                                      sigmaY: 7.1,
                                    ),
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
                                                        "Portland St. Mississauga, ON",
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
                              Row(
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "Tenants ",
                                          style: AppTextStyleSU.semiBold18(
                                            AppColors.primaryText,
                                          ),
                                        ),
                                        TextSpan(
                                          text: "Total- 2 Tenant",
                                          style: AppTextStyleSU.regular16(
                                            AppColors.subTextColor,
                                          ).copyWith(
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Spacer(),
                                  GestureDetector(
                                    onTap: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "This will be working after Api Integration",
                                          ),
                                        ),
                                      );
                                    },
                                    child: SvgPicture.asset(
                                      ImagePath.arrowRightIcon,
                                      height: 12.h,
                                      width: 12.w,
                                    ),
                                  ),
                                ],
                              ),
                              16.verticalSpace,
                              SizedBox(
                                height: 136.h,
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: userData.length,
                                  separatorBuilder:
                                      (context, index) => 8.horizontalSpace,
                                  itemBuilder: (context, index) {
                                    final user = userData[index];
                                    return InkWell(
                                      onTap: () {
                                        if (index == 0) {
                                          NavigationService.navigateTo(
                                            AppRoutes.accountDetailsView,
                                            arguments: {"initialIndex": 0},
                                          );
                                        } else {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      TenantProfileScreen(
                                                        profileName:
                                                            user["name"]!,
                                                      ),
                                            ),
                                          );
                                        }
                                      },
                                      child: Column(
                                        children: [
                                          Stack(
                                            alignment: AlignmentGeometry.xy(
                                              .8,
                                              .9,
                                            ),
                                            children: [
                                              Container(
                                                height: 108.h,
                                                width: 108.w,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        100.r,
                                                      ),
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        100.r,
                                                      ),
                                                  child: Image.asset(
                                                    user["image"]!,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                              SvgIcon(
                                                assetPath:
                                                    ImagePath
                                                        .blueVerifyTickIcon,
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
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    MaintenanceScreen(),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        height: 112.h,
                                        padding: EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadiusGeometry.circular(16),
                                          border: Border.all(
                                            width: 1.5,
                                            color: AppColors.fieldBorderColor,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            SvgPicture.string(
                                              '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 15L21.75 21.75M15 15H10.5L9 10.5L10.5 9L15 10.5V15ZM34.8885 10.1115L30.9471 14.0529C30.353 14.647 30.056 14.944 29.9447 15.2865C29.8468 15.5877 29.8468 15.9123 29.9447 16.2135C30.056 16.556 30.353 16.853 30.9471 17.4471L31.3029 17.8029C31.897 18.397 32.194 18.694 32.5365 18.8053C32.8377 18.9032 33.1623 18.9032 33.4635 18.8053C33.806 18.694 34.103 18.397 34.6971 17.8029L38.3839 14.1161C38.781 15.0823 39 16.1406 39 17.25C39 21.8063 35.3063 25.5 30.75 25.5C30.2007 25.5 29.6639 25.4463 29.1446 25.3439C28.4154 25.2001 28.0508 25.1282 27.8298 25.1502C27.5948 25.1736 27.479 25.2089 27.2708 25.3203C27.0749 25.4251 26.8785 25.6215 26.4855 26.0145L15.75 36.75C14.5074 37.9926 12.4926 37.9926 11.25 36.75C10.0074 35.5073 10.0074 33.4926 11.25 32.25L21.9855 21.5145C22.3785 21.1215 22.5749 20.9251 22.6797 20.7292C22.7911 20.521 22.8264 20.4052 22.8498 20.1702C22.8718 19.9492 22.7999 19.5846 22.6561 18.8554C22.5537 18.3361 22.5 17.7993 22.5 17.25C22.5 12.6937 26.1937 9 30.75 9C32.2583 9 33.672 9.40473 34.8885 10.1115ZM24.0001 28.4999L32.25 36.7498C33.4926 37.9925 35.5073 37.9925 36.75 36.7498C37.9926 35.5072 37.9926 33.4925 36.75 32.2498L29.963 25.4629C29.4825 25.4175 29.0141 25.3308 28.5612 25.2065C27.9776 25.0463 27.3374 25.1626 26.9095 25.5905L24.0001 28.4999Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                            ),
                                            8.verticalSpace,
                                            Text(
                                              "Maintenance",
                                              style: AppTextStyleSU.regular13(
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
                                    child: InkResponse(
                                      onTap:
                                          () => NavigationService.navigateTo(
                                            AppRoutes.transactionView,
                                          ),
                                      child: Container(
                                        height: 112.h,
                                        padding: EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadiusGeometry.circular(16),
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
                                              "Transactions",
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
                                        borderRadius:
                                            BorderRadiusGeometry.circular(16),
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
                                            "Services",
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
                              InkResponse(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => OfferInformationView(
                                            buttonshow: true,
                                          ),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    SvgPicture.string(
                                      '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M34.3333 24.9987V19.6654C34.3333 15.8947 34.3333 14.0081 33.1613 12.8374C31.9907 11.6641 30.104 11.6641 26.3333 11.6641H21C17.2293 11.6641 15.3427 11.6641 14.172 12.8374C13 14.0081 13 15.8947 13 19.6641V30.3307C13 34.1041 13 35.9894 14.172 37.1601C15.3427 38.3321 17.2293 38.3321 21 38.3321H23.6667" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.3359 28.9974H23.6693M18.3359 23.6641H29.0026M28.3359 11.6641H19.0026C19.0026 13.5494 19.0026 14.4921 19.5893 15.0774C20.1733 15.6641 21.1159 15.6641 23.0026 15.6641H24.3359C26.2213 15.6641 27.1639 15.6641 27.7493 15.0774C28.3359 14.4921 28.3359 13.5494 28.3359 11.6641ZM29.9853 37.8681L27.6693 38.3307L28.1319 36.0147C28.2253 35.5441 28.4573 35.1134 28.7973 34.7747L34.2173 29.3534C34.33 29.2405 34.4638 29.151 34.6112 29.0899C34.7585 29.0288 34.9164 28.9973 35.0759 28.9973C35.2354 28.9973 35.3934 29.0288 35.5407 29.0899C35.6881 29.151 35.8219 29.2405 35.9346 29.3534L36.6466 30.0654C36.7595 30.1781 36.849 30.3119 36.9101 30.4593C36.9712 30.6066 37.0027 30.7646 37.0027 30.9241C37.0027 31.0836 36.9712 31.2415 36.9101 31.3889C36.849 31.5362 36.7595 31.67 36.6466 31.7827L31.2266 37.2027C30.8887 37.5437 30.4563 37.7754 29.9853 37.8681Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                    ),
                                    12.horizontalSpace,
                                    Expanded(
                                      child: Text(
                                        "Lease Information",
                                        style: AppTextStyleSU.regular18(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ),
                                    SvgIcon(
                                      assetPath: ImagePath.arrowRightIcon,
                                      height: 10,
                                      width: 5,
                                    ),
                                  ],
                                ),
                              ),
                              8.verticalSpace,
                              InkResponse(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => MoveOutNoteScreen(),
                                    ),
                                  );
                                  // ScaffoldMessenger.of(context).showSnackBar(
                                  //   SnackBar(
                                  //     content: Text(
                                  //       "This will be working after Api Integration",
                                  //     ),
                                  //   ),
                                  // );
                                },
                                child: Row(
                                  children: [
                                    SvgPicture.string(
                                      '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21 37.0026V29.0026C21 28.2954 21.281 27.6171 21.781 27.117C22.2811 26.6169 22.9594 26.3359 23.6667 26.3359H26.3333C27.0406 26.3359 27.7189 26.6169 28.219 27.117C28.719 27.6171 29 28.2954 29 29.0026" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M34.3333 25H37L25 13L13 25H15.6667V34.3333C15.6667 35.0406 15.9476 35.7189 16.4477 36.219C16.9478 36.719 17.6261 37 18.3333 37H25.6667M30.3333 34.3333H38.3333M38.3333 34.3333L34.3333 30.3333M38.3333 34.3333L34.3333 38.3333" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                    ),
                                    12.horizontalSpace,
                                    Expanded(
                                      child: Text(
                                        "Give notice",
                                        style: AppTextStyleSU.regular18(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ),
                                    SvgIcon(
                                      assetPath: ImagePath.arrowRightIcon,
                                      height: 10,
                                      width: 5,
                                    ),
                                  ],
                                ),
                              ),
                              36.verticalSpace,
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => OwnerProfileScreen(),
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
                                              image: AssetImage(
                                                ImagePath.profileImage1,
                                              ),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 10,
                                          right: 4,
                                          child: SvgIcon(
                                            assetPath:
                                                ImagePath.verifiedBlueIcon,
                                            height: 24.h,
                                            width: 24.w,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  16.horizontalSpace,
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                          borderRadius: BorderRadius.circular(
                                            50.r,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            SvgPicture.asset(
                                              ImagePath.chatBottomIcon,
                                              height: 21.h,
                                              width: 21.w,
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                    AppColors.primaryColor,
                                                    BlendMode.srcIn,
                                                  ),
                                            ),
                                            11.horizontalSpace,
                                            Text(
                                              "Chat",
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      OwnerProfileScreen(
                                                        isReviews: true,
                                                      ),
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
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              textBaseline:
                                                  TextBaseline.ideographic,
                                              children: [
                                                SvgPicture.asset(
                                                  ImagePath.starOutLineIcon,
                                                  height: 14.h,
                                                  width: 14.w,
                                                ),
                                                4.horizontalSpace,
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 3.0,
                                                      ),
                                                  child: Text(
                                                    "Rating",
                                                    style:
                                                        AppTextStyleSU.regular16(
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
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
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
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              SvgPicture.asset(
                                                ImagePath.pointIcon,
                                                height: 16,
                                                width: 16,
                                              ),
                                              4.horizontalSpace,
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 3.0,
                                                ),
                                                child: Text(
                                                  "Points",
                                                  style:
                                                      AppTextStyleSU.regular16(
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
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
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
                                                colorFilter:
                                                    const ColorFilter.mode(
                                                      Color(0xFF99A1AF),
                                                      BlendMode.srcIn,
                                                    ),
                                              ),
                                              4.horizontalSpace,
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 3.0,
                                                ),
                                                child: Text(
                                                  "Properties",
                                                  style:
                                                      AppTextStyleSU.regular16(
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
                              // // Information Container
                              // GestureDetector(
                              //   onTap: () {
                              //     Navigator.push(
                              //       context,
                              //       MaterialPageRoute(
                              //         builder:
                              //             (context) =>
                              //             OfferInformationView(buttonshow: true),
                              //       ),
                              //     );
                              //     // Handle Information tap
                              //   },
                              //   child: Container(
                              //     padding: EdgeInsets.symmetric(
                              //       horizontal: 16.w,
                              //       vertical: 14.h,
                              //     ),
                              //     decoration: BoxDecoration(
                              //       color: Colors.white,
                              //       borderRadius: BorderRadius.circular(24.r),
                              //       border: Border.all(color: AppColors.lightText),
                              //     ),
                              //     child: Row(
                              //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              //       children: [
                              //         Text(
                              //           "Lease Information",
                              //           style: AppTextStyleSU.regular16(
                              //             AppColors.primaryText,
                              //           ),
                              //         ),
                              //         Icon(
                              //           Icons.arrow_forward_ios,
                              //           size: 16.sp,
                              //           color: AppColors.primaryText,
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              // ),
                              // 8.verticalSpace,
                              // // Transactions Container
                              // GestureDetector(
                              //   onTap: () {
                              //     NavigationService.navigateTo(AppRoutes.transactionView);
                              //
                              //     // Handle Transactions tap
                              //   },
                              //   child: Container(
                              //     padding: EdgeInsets.symmetric(
                              //       horizontal: 16.w,
                              //       vertical: 14.h,
                              //     ),
                              //     decoration: BoxDecoration(
                              //       color: Colors.white,
                              //       borderRadius: BorderRadius.circular(24.r),
                              //       border: Border.all(color: AppColors.lightText),
                              //     ),
                              //     child: Row(
                              //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              //       children: [
                              //         Text(
                              //           "Transactions",
                              //           style: AppTextStyleSU.regular16(
                              //             AppColors.primaryText,
                              //           ),
                              //         ),
                              //         Icon(
                              //           Icons.arrow_forward_ios,
                              //           size: 16.sp,
                              //           color: AppColors.primaryText,
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              // ),
                              // 24.verticalSpace,
                              // // Notice Text
                              // Text(
                              //   "The owner has two (2) business days to either accept or decline the offer to lease. If no response is received within this timeframe, the offer to lease agreement will automatically become null and void, and any funds held for this unit will be fully refunded to your account.",
                              //   style: AppTextStyleSU.regular14(
                              //     Color(0xFF99A1AF),
                              //     textHeight: 20 / 14,
                              //   ),
                              // ),
                              24.verticalSpace,

                              // Bottom Section with Owner Info and Buttons
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListView.separated(
                    itemCount: 3,
                    shrinkWrap: true,
                    primary: true,
                    // padding: EdgeInsets.symmetric(horizontal: 16.w),
                    separatorBuilder: (context, index) => 24.verticalSpace,
                    itemBuilder: (context, index) {
                      return InkResponse(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OfferReservationView(),
                            ),
                          );
                        },
                        child: Container(
                          // height: 306.h,
                          // width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            // image: DecorationImage(image: AssetImage(ImagePath.propertyTempImage2),fit: BoxFit.fill),
                          ),
                          child: Stack(
                            children: [
                              Image.asset(
                                ImagePath.propertyTempImage2,
                                height: 393.h,
                                width: double.infinity,
                                fit: BoxFit.fill,
                              ),
                              Positioned(
                                bottom: 0,
                                child: ClipRRect(
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 7.1,
                                      sigmaY: 7.1,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      width: MediaQuery.of(context).size.width,
                                      decoration: BoxDecoration(
                                        color: AppColors.iconOverlayColor,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Align(
                                                alignment: Alignment.topRight,
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                    top: 3.6.h,
                                                  ),
                                                  child: Text(
                                                    "\$${NumberFormat('#,###').format(1650)}",
                                                    style:
                                                        AppTextStyleSU.semiBold18(
                                                          AppColors
                                                              .textWhiteColor,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              Spacer(),
                                              SvgPicture.asset(
                                                ImagePath.propertyBadIcon,
                                                height: 32.h,
                                                width: 32.w,
                                              ),
                                              4.horizontalSpace,
                                              Text(
                                                removeTrailingZeros(1),
                                                style: AppTextStyleSU.regular18(
                                                  AppColors.textWhiteColor,
                                                ),
                                              ),
                                              16.horizontalSpace,
                                              SvgPicture.asset(
                                                ImagePath.propertyBathIcon,
                                                height: 32.h,
                                                width: 32.w,
                                              ),
                                              4.horizontalSpace,
                                              Text(
                                                removeTrailingZeros(2),
                                                style: AppTextStyleSU.regular18(
                                                  AppColors.textWhiteColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              SvgPicture.asset(
                                                ImagePath.mapOutlinePinIcon,
                                                colorFilter:
                                                    const ColorFilter.mode(
                                                      Colors.white,
                                                      BlendMode.srcIn,
                                                    ),
                                                height: 16.h,
                                                width: 16.w,
                                              ),
                                              4.horizontalSpace,
                                              Expanded(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 1.0,
                                                      ),
                                                  child: Text(
                                                    "Portland St. Mississauga, ON",
                                                    style:
                                                        AppTextStyleSU.regular16(
                                                          AppColors
                                                              .textWhiteColor,
                                                        ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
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
                              Positioned(
                                top: 16.h,
                                left: 16.w,
                                child: ClipRRect(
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
                                        color: labelBGColor(index),
                                        // color: AppColors.verifyColor.withOpacity(.5),
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        border: Border.all(
                                          color: labelBGColor(index),
                                        ),
                                      ),
                                      child: Text(
                                        labelBasedOnStatus(index),
                                        style: AppTextStyleSU.semiBold14(
                                          AppColors.textWhiteColor,
                                        ),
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
                  ListView.separated(
                    itemCount: 3,
                    shrinkWrap: true,
                    primary: true,
                    // padding: EdgeInsets.symmetric(horizontal: 16.w),
                    separatorBuilder: (context, index) => 24.verticalSpace,
                    itemBuilder: (context, index) {
                      return InkResponse(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OfferReservationView(),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Stack(
                            children: [
                              Image.asset(
                                ImagePath.propertyTempImage2,
                                height: 393.h,
                                width: double.infinity,
                                fit: BoxFit.fill,
                              ),
                              Positioned(
                                top: 16.h,
                                left: 16.w,
                                child: ClipRRect(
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
                                        color: AppColors.popUpBGColor,
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                      ),
                                      child: Text(
                                        "Moved out",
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
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 7.1,
                                      sigmaY: 7.1,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      width: MediaQuery.of(context).size.width,
                                      decoration: BoxDecoration(
                                        color: AppColors.iconOverlayColor,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Align(
                                                alignment: Alignment.topRight,
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                    top: 3.6.h,
                                                  ),
                                                  child: Text(
                                                    "\$${NumberFormat('#,###').format(1650)}",
                                                    style:
                                                        AppTextStyleSU.semiBold18(
                                                          AppColors
                                                              .textWhiteColor,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              Spacer(),
                                              SvgPicture.asset(
                                                ImagePath.propertyBadIcon,
                                                height: 32.h,
                                                width: 32.w,
                                              ),
                                              4.horizontalSpace,
                                              Text(
                                                removeTrailingZeros(1),
                                                style: AppTextStyleSU.regular18(
                                                  AppColors.textWhiteColor,
                                                ),
                                              ),
                                              16.horizontalSpace,
                                              SvgPicture.asset(
                                                ImagePath.propertyBathIcon,
                                                height: 32.h,
                                                width: 32.w,
                                              ),
                                              4.horizontalSpace,
                                              Text(
                                                removeTrailingZeros(2),
                                                style: AppTextStyleSU.regular18(
                                                  AppColors.textWhiteColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              SvgPicture.asset(
                                                ImagePath.mapOutlinePinIcon,
                                                colorFilter:
                                                    const ColorFilter.mode(
                                                      Colors.white,
                                                      BlendMode.srcIn,
                                                    ),
                                                height: 16.h,
                                                width: 16.w,
                                              ),
                                              4.horizontalSpace,
                                              Expanded(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 1.0,
                                                      ),
                                                  child: Text(
                                                    "Portland St. Mississauga, ON",
                                                    style:
                                                        AppTextStyleSU.regular16(
                                                          AppColors
                                                              .textWhiteColor,
                                                        ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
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
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<OnboardingPageData> _myStaysOnboardingPages() {
    const assetPath = 'assets/tutorial/stays';
    return [
      OnboardingPageData(
        title: 'Track Your Stay',
        description:
            'See your current stay, offers, and move-out status all in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Your Home, Managed Digitally',
        description:
            'Access your lease details, tenants, and home information from one screen.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Easy Documentation',
        description:
            'View and download your lease documents, utilities, and important files anytime.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Financial Overview',
        description:
            'See your payments, deposits, charges, and transaction history clearly.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Maintenance Overview',
        description:
            'View all your maintenance requests and track their status from start to finish.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Move-Out Notice',
        description:
            'Give notice and follow simple steps for a smooth move-out process.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'All Services at Your Fingertips',
        description:
            'Access maintenance, insurance, and other helpful services in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  Color labelBGColor(int index) {
    if (index == 0) {
      return AppColors.verifyColor;
    } else if (index == 1) {
      return AppColors.primaryColor;
    } else if (index == 2) {
      return AppColors.cancelledStatusColor;
    } else {
      return AppColors.popUpBGColor;
    }
  }

  String labelBasedOnStatus(int index) {
    if (index == 0) {
      return "Approved";
    } else if (index == 1) {
      return "Pending";
    } else if (index == 2) {
      return "Rejected";
    } else {
      return "Pending";
    }
  }
}
