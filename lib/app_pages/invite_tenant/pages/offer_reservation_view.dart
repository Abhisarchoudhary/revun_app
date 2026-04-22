import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_information_view.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_sign_agreement_page.dart';
import 'package:rypm_app/app_pages/property_details/owner_profile_view.dart';
import 'package:rypm_app/common_widget/app_common_outline_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/offer/offer.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class OfferReservationView extends StatefulWidget {
  final Offer offer;

  const OfferReservationView(this.offer, {super.key});

  @override
  State<OfferReservationView> createState() => _OfferReservationViewState();
}

class _OfferReservationViewState extends State<OfferReservationView> {
  final List<Map<String, String>> userData = [
    {"image": "assets/my_stays/profile1.png", "name": "John D"},
    {"image": "assets/my_stays/name.png", "name": "Emily C"},
  ];
  bool isSigned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Offer to Lease"),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            16.verticalSpace,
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
                      height: 288.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 16.h,
                    left: 16.w,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          height: 32,
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 5.h,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: labelBGColor(widget.offer.status ?? ""),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: RichText(
                            text: TextSpan(
                              text: widget.offer.status ?? "",
                              style: AppTextStyleSU.semiBold16(
                                AppColors.textWhiteColor,
                              ),
                              children: [
                                if (widget.offer.expiresIn.isNotEmpty)
                                  TextSpan(
                                    text:
                                        " · Expires in ${widget.offer.expiresIn}",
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
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      text:
                                          "\$${NumberFormat('#,###').format(widget.offer.offerAmount)}",
                                      style: AppTextStyleSU.semiBold18(
                                        AppColors.textWhiteColor,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "/month",
                                          style: AppTextStyleSU.regular12(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        ImagePath.propertyBadIcon,
                                        height: 32.h,
                                        width: 32.w,
                                      ),
                                      4.horizontalSpace,
                                      Text(
                                        "2",
                                        style: AppTextStyleSU.regular18(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                      8.horizontalSpace,
                                      SvgPicture.asset(
                                        ImagePath.propertyBathIcon,
                                        height: 32.h,
                                        width: 32.w,
                                      ),
                                      16.horizontalSpace,
                                      Text(
                                        "2",
                                        style: AppTextStyleSU.regular18(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    ImagePath.mapPinIcon,
                                    colorFilter: const ColorFilter.mode(
                                      Colors.white,
                                      BlendMode.srcIn,
                                    ),
                                    width: 16.w,
                                    height: 16.h,
                                  ),
                                  4.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      "Portland St. Mississauga, ON",
                                      style: AppTextStyleSU.regular16(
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
                      ),
                    ),
                  ),
                ],
              ),
            ),
            32.verticalSpace,
            Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                                        OfferInformationView(buttonshow: true),
                              ),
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
                                      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M34.5 24.0015V18.0015C34.5 13.7595 34.5 11.637 33.1815 10.32C31.8645 9 29.742 9 25.5 9H19.5C15.258 9 13.1355 9 11.8185 10.32C10.5 11.637 10.5 13.7595 10.5 18V30C10.5 34.245 10.5 36.366 11.8185 37.683C13.1355 39.0015 15.258 39.0015 19.5 39.0015H22.5" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M16.5039 28.5H22.5039M16.5039 22.5H28.5039M27.7539 9H17.2539C17.2539 11.121 17.2539 12.1815 17.9139 12.84C18.5709 13.5 19.6314 13.5 21.7539 13.5H23.2539C25.3749 13.5 26.4354 13.5 27.0939 12.84C27.7539 12.1815 27.7539 11.121 27.7539 9ZM29.6094 38.4795L27.0039 39L27.5244 36.3945C27.6294 35.865 27.8904 35.3805 28.2729 34.9995L34.3704 28.9005C34.4972 28.7735 34.6478 28.6728 34.8135 28.604C34.9793 28.5353 35.157 28.4999 35.3364 28.4999C35.5158 28.4999 35.6935 28.5353 35.8593 28.604C36.025 28.6728 36.1756 28.7735 36.3024 28.9005L37.1034 29.7015C37.2304 29.8283 37.3311 29.9789 37.3999 30.1446C37.4686 30.3104 37.504 30.4881 37.504 30.6675C37.504 30.8469 37.4686 31.0246 37.3999 31.1904C37.3311 31.3561 37.2304 31.5067 37.1034 31.6335L31.0059 37.731C30.6257 38.1145 30.1393 38.3753 29.6094 38.4795Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                    ),
                                    8.verticalSpace,
                                    Text(
                                      "Lease Info",
                                      style: AppTextStyleSU.regular14(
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
                  32.verticalSpace,
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadiusGeometry.circular(24),
                      color: AppColors.dividerColor,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Document signing progress",
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  12.verticalSpace,
                                  RichText(
                                    text: TextSpan(
                                      text: "50%",
                                      style: AppTextStyleSU.semiBold16(
                                        AppColors.primaryText,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: " Completed",
                                          style: AppTextStyleSU.regular16(
                                            AppColors.subTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  6.verticalSpace,
                                  Text(
                                    "Lease Agreement",
                                    style: AppTextStyleSU.regular14(
                                      AppColors.blueSegment,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SvgPicture.string(
                              '''<svg width="80" height="80" viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M26.3672 60.4487C26.3672 60.4487 28.6451 49.0821 30.9138 49.0821C33.1826 49.0821 35.7787 60.4487 37.7338 60.4487C39.6888 60.4487 40.1662 55.9021 42.2804 55.9021C44.3946 55.9021 44.8447 60.4487 46.8271 60.4487C48.8094 60.4487 53.647 55.9021 53.647 55.9021M26.3672 17.4375H53.647M26.3672 27.4856H53.647M26.3672 37.7155H53.647" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M58.1852 5.89844H21.8121C18.0456 5.89844 14.9922 8.95184 14.9922 12.7184V67.278C14.9922 71.0446 18.0456 74.098 21.8121 74.098H58.1852C61.9518 74.098 65.0052 71.0446 65.0052 67.278V12.7184C65.0052 8.95184 61.9518 5.89844 58.1852 5.89844Z" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4"/>
</svg>
''',
                            ),
                          ],
                        ),
                        24.verticalSpace,
                        AppCommonOutlineButton(
                          width: double.infinity,
                          borderRadius: BorderRadius.circular(12),
                          borderWidth: 1.5,
                          text: "Sign Now",
                          onPressed: () async {
                            bool? isDone = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OfferSignAgreementPage(),
                              ),
                            );
                            if (isDone != null) {
                              setState(() {
                                isSigned = true;
                              });
                            }
                            // ScaffoldMessenger.of(context).showSnackBar(
                            //   SnackBar(
                            //     content: Text(
                            //       "This will be working after Api Integration",
                            //     ),
                            //   ),
                            // );
                            // NavigationService.navigateTo(AppRoutes.signDocument);
                          },
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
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
                              text: "2 Tenants",
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
                              ).copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                      Spacer(),
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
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
                  32.verticalSpace,
                  SizedBox(
                    height: 136.h,
                    child: ListView.separated(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      itemCount: userData.length,
                      separatorBuilder: (context, index) => 8.horizontalSpace,
                      itemBuilder: (context, index) {
                        final user = userData[index];
                        return Column(
                          children: [
                            Stack(
                              alignment: AlignmentGeometry.xy(.8, .9),
                              children: [
                                Container(
                                  height: 108.h,
                                  width: 108.w,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(100.r),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(100.r),
                                    child: Image.asset(
                                      user["image"]!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                if (index == 0)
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
                        );
                      },
                    ),
                  ),
                  32.verticalSpace,
                  Text(
                    "Tenant's Agent",
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  24.verticalSpace,
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OwnerProfileScreen(),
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
                                          OwnerProfileScreen(isReviews: true),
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
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  textBaseline: TextBaseline.ideographic,
                                  children: [
                                    SvgPicture.asset(
                                      ImagePath.starOutLineIcon,
                                      height: 14.h,
                                      width: 14.w,
                                    ),
                                    4.horizontalSpace,
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3.0),
                                      child: Text(
                                        "Rating",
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
                                      "Points",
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
                                      "Properties",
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

                  // Bottom Section with Owner Info and Buttons
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color labelBGColor(String status) {
    switch (status) {
      case "Pending":
        return AppColors.newSurfaceColor.withValues(alpha: 0.3);
      case "Approved":
        return AppColors.verifyColor.withValues(alpha: 0.5);
      default:
        return AppColors.errorTextColor.withValues(alpha: 0.64);
    }
  }
}
