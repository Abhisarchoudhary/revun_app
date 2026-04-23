import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_information_view.dart';
import 'package:rypm_app/app_pages/property_details/owner_profile_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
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
    print("offer status ===> ${widget.offer.status}");
    return Scaffold(
      appBar: CommonAppbar(title: "Offer to Lease"),
      extendBody: true,
      bottomNavigationBar:
          widget.offer.status == "Declined" ||
                  widget.offer.status == "Counter-Offer Received"
              ? ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3D6195).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(8.r),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: AppCommonButton(
                        text:
                            widget.offer.status ==
                                    OfferStatus.counterOffer
                                        .getFormattedStatus()
                                ? "View Offer"
                                : "Reserve",
                        height: 50.h,
                        width: double.infinity,
                        backgroundColor: AppColors.newPrimaryColor,
                        borderColor: AppColors.newPrimaryColor,
                        onPressed: () {},
                      ),
                    ),
                  ),
                ),
              )
              : null,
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
<path d="M32.8889 32.8889L40 40M36.4444 22.2222C36.4444 18.4503 34.946 14.8328 32.2789 12.1656C29.6117 9.49841 25.9942 8 22.2222 8C18.4503 8 14.8328 9.49841 12.1656 12.1656C9.49841 14.8328 8 18.4503 8 22.2222C8 25.9942 9.49841 29.6117 12.1656 32.2789C14.8328 34.946 18.4503 36.4444 22.2222 36.4444C25.9942 36.4444 29.6117 34.946 32.2789 32.2789C34.946 29.6117 36.4444 25.9942 36.4444 22.2222Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22.889 21.1105C22.889 20.1674 22.5144 19.263 21.8475 18.5962C21.1807 17.9293 20.2762 17.5547 19.3332 17.5547C18.3901 17.5547 17.4857 17.9293 16.8188 18.5962C16.152 19.263 15.7773 20.1674 15.7773 21.1105C15.7773 22.0536 16.152 22.958 16.8188 23.6249C17.4857 24.2917 18.3901 24.6663 19.3332 24.6663C20.2762 24.6663 21.1807 24.2917 21.8475 23.6249C22.5144 22.958 22.889 22.0536 22.889 21.1105Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M21.1463 18.0508C21.0341 17.253 21.1963 16.4407 21.6061 15.747C22.016 15.0533 22.6493 14.5194 23.4023 14.2327C24.1552 13.946 24.9833 13.9236 25.7507 14.169C26.5181 14.4144 27.1794 14.9132 27.6263 15.5836C28.0732 16.2541 28.2791 17.0564 28.2104 17.8592C28.1416 18.6619 27.8023 19.4176 27.248 20.0023C26.6936 20.587 25.9571 20.9661 25.1592 21.0775C24.3612 21.1889 23.5491 21.026 22.8558 20.6155M24.6675 30.0002C24.6675 28.5856 24.1055 27.2289 23.1052 26.2287C22.105 25.2284 20.7483 24.6664 19.3337 24.6664C17.9191 24.6664 16.5625 25.2284 15.5622 26.2287C14.5619 27.2289 14 28.5856 14 30.0002" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M30.0017 26.4431C30.0017 25.0285 29.4398 23.6719 28.4395 22.6716C27.4392 21.6713 26.0826 21.1094 24.668 21.1094" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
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
                  if (widget.offer.status ==
                      OfferStatus.counterOffer.getFormattedStatus())
                    Container(
                      padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadiusGeometry.circular(24),
                        color: AppColors.dividerColor,
                      ),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Counter-Offered Received",
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryText,
                                ),
                              ),
                              12.verticalSpace,
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text:
                                                "\$${NumberFormat('#,###').format(widget.offer.offerAmount)}",
                                            style:
                                                AppTextStyleSU.semiBold16(
                                                  AppColors.primaryText,
                                                ),
                                          ),
                                          TextSpan(
                                            text: "/month",
                                            style:
                                                AppTextStyleSU.regular12(
                                                  AppColors.primaryText,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    4.verticalSpace,
                                    Text(
                                      "Offer amount",
                                      style: AppTextStyleSU.regular14(
                                        AppColors.newPrimaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: SvgPicture.string(
                                '''<svg width="80" height="80" viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M56.668 30.0026V23.3359H50.0013" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M23.332 50V56.6667H29.9987" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M56.6654 23.3359L46.6654 33.3359" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M23.332 56.6667L33.332 46.6667" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M43.332 40.0026C43.332 41.7705 42.6296 43.466 41.3794 44.7162C40.1292 45.9664 38.4335 46.6693 36.6654 46.6693C34.8972 46.6693 33.2015 45.9664 31.9513 44.7162C30.7011 43.466 29.998 41.7705 29.998 40.0026C29.998 38.2345 30.7011 36.539 31.9513 35.2888C33.2015 34.0386 34.8972 33.3359 36.6654 33.3359C38.4335 33.3359 40.1292 34.0386 41.3794 35.2888C42.6296 36.539 43.332 38.2345 43.332 40.0026Z" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M49.9987 40.0026C49.9987 41.7705 49.2963 43.466 48.0461 44.7162C46.7959 45.9664 45.1002 46.6693 43.332 46.6693C41.5639 46.6693 39.8682 45.9664 38.618 44.7162C37.3678 43.466 36.6654 41.7705 36.6654 40.0026C36.6654 38.2345 37.3678 36.539 38.618 35.2888C39.8682 34.0386 41.5639 33.3359 43.332 33.3359C45.1002 33.3359 46.7959 34.0386 48.0461 35.2888C49.2963 36.539 49.9987 38.2345 49.9987 40.0026Z" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                                height: 80.h,
                                width: 80.w,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadiusGeometry.circular(24),
                        color: AppColors.dividerColor,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Lease Signing Progress",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryText,
                                  ),
                                ),
                                12.verticalSpace,
                                Row(
                                  children: [
                                    SizedBox(
                                      height: 40.h,
                                      width: 40.w,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          SizedBox(
                                            height: 40.h,
                                            width: 40.w,
                                            child:
                                                CircularProgressIndicator(
                                                  value: 0.33,
                                                  strokeWidth: 3.5,
                                                  backgroundColor:
                                                      AppColors
                                                          .fieldBorderColor,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                        Color
                                                      >(
                                                        AppColors
                                                            .primaryText,
                                                      ),
                                                  strokeCap:
                                                      StrokeCap.round,
                                                ),
                                          ),
                                          Text(
                                            "33%",
                                            style:
                                                AppTextStyleSU.semiBold10(
                                                  AppColors.primaryText,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    18.horizontalSpace,
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Signatures Pending",
                                          style: AppTextStyleSU.regular16(
                                            AppColors.subTextColor,
                                          ),
                                        ),
                                        8.verticalSpace,
                                        Text(
                                          "Lease Documents",
                                          style: AppTextStyleSU.regular14(
                                            AppColors.blueSegment,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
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
                                    SvgPicture.string(
                                      '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.35742 0.987305C7.61541 0.404412 8.38459 0.404412 8.64258 0.987305L10.0498 4.16797C10.3085 4.75291 10.8466 5.1684 11.4824 5.24707L14.8174 5.65918C15.3937 5.73044 15.6939 6.52581 15.2119 6.99121L12.7461 9.36914C12.287 9.81193 12.0868 10.4642 12.2061 11.0908L12.8613 14.5264C12.9939 15.2225 12.3061 15.6348 11.8242 15.3535L8.89355 13.6436C8.33923 13.3199 7.66077 13.3199 7.10645 13.6436L4.17578 15.3535C3.69395 15.6348 3.00606 15.2225 3.13867 14.5264L3.79395 11.0908C3.91315 10.4642 3.71298 9.81193 3.25391 9.36914L0.788086 6.99121C0.306062 6.5258 0.606334 5.73044 1.18262 5.65918L4.51758 5.24707C5.15338 5.1684 5.6915 4.75291 5.9502 4.16797L7.35742 0.987305Z" stroke="#6A7282" stroke-width="1.1"/>
</svg>
''',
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
                                  SvgPicture.string(
                                    '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.75 16.5V6C3.75 3.879 3.75 2.81775 4.40925 2.15925C5.06775 1.5 6.129 1.5 8.25 1.5H9.75C11.871 1.5 12.9323 1.5 13.5908 2.15925C14.25 2.81775 14.25 3.879 14.25 6V16.5H3.75Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M2.25 16.5H15.75M9 3.75V9.75M12 6.75H6M6 8.25V5.25C6 4.00875 6.25875 3.75 7.5 3.75H10.5C11.7412 3.75 12 4.00875 12 5.25V8.25C12 9.49125 11.7412 9.75 10.5 9.75H7.5C6.25875 9.75 6 9.49125 6 8.25Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6.006 12.75H6" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                    height: 16,
                                    width: 16,
                                  ),
                                  4.horizontalSpace,
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3.0),
                                    child: Text(
                                      "Tours",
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
                                  12.horizontalSpace,
                                  SvgPicture.string(
                                    '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_31953_48113)">
<path d="M8.62432 1.56821L14.6407 6.3171C14.7947 6.43842 14.907 6.60473 14.9621 6.79287C15.0171 6.98101 15.0121 7.18163 14.9479 7.36682C14.8836 7.552 14.7631 7.71254 14.6033 7.82609C14.4436 7.93965 14.2523 8.00057 14.0563 8.00038H13.5993V10.4501C13.5993 12.4294 13.5993 13.4198 12.9841 14.0343C12.3695 14.6495 11.3792 14.6495 9.39982 14.6495H6.60019C4.62084 14.6495 3.63047 14.6495 3.01595 14.0343C2.40073 13.4198 2.40073 12.4294 2.40073 10.4501V8.00038H1.94369C1.74766 8.00057 1.55645 7.93965 1.39666 7.82609C1.23687 7.71254 1.11645 7.552 1.05215 7.36682C0.987858 7.18163 0.982886 6.98101 1.03793 6.79287C1.09298 6.60473 1.2053 6.43842 1.35927 6.3171L7.37568 1.56821C7.55353 1.42788 7.77346 1.35156 8 1.35156C8.22654 1.35156 8.44648 1.42788 8.62432 1.56821Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.74954 14.6494V11.4998C9.74954 10.8454 9.74954 10.5185 9.60886 10.2749C9.51672 10.1153 9.3842 9.98282 9.22461 9.89068C8.98104 9.75 8.65419 9.75 7.99977 9.75C7.34536 9.75 7.0185 9.75 6.77493 9.89068C6.61535 9.98282 6.48282 10.1153 6.39068 10.2749C6.25 10.5185 6.25 10.8454 6.25 11.4998V14.6494" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_31953_48113">
<rect width="16" height="16" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                                  ),
                                  4.horizontalSpace,
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3.0),
                                    child: Text(
                                      "Listings",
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
                  36.verticalSpace,

                  if (widget.offer.status == "Pending") ...[
                    RichText(
                      text: TextSpan(
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                        children: [
                          TextSpan(text: "Click "),
                          TextSpan(
                            text: "Send Reminder",
                            style: AppTextStyleSU.semiBold14(
                              AppColors.primaryText,
                            ),
                          ),
                          TextSpan(text: " to remind all parties to sign."),
                        ],
                      ),
                    ),
                    16.verticalSpace,
                    AppCommonOutlineButton(
                      text: "Send reminder",
                      width: double.infinity,
                      height: 50.h,
                      borderRadius: BorderRadius.circular(16.r),
                      borderWidth: 1.5,
                      borderColor: AppColors.newPrimaryColor,
                      textColor: AppColors.newPrimaryColor,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.string(
                            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79389 17.4974C8.3815 18.016 9.15337 18.3307 9.99874 18.3307C10.8441 18.3307 11.616 18.016 12.2036 17.4974M1.91032 4.84731C1.89836 3.63785 2.55043 2.50843 3.60383 1.91406M18.0839 4.84731C18.0958 3.63785 17.4437 2.50844 16.3903 1.91407M14.9987 6.66406C14.9987 5.33798 14.472 4.06621 13.5343 3.12853C12.5966 2.19085 11.3248 1.66406 9.99874 1.66406C8.67266 1.66406 7.40089 2.19085 6.46321 3.12853C5.52553 4.06621 4.99874 5.33798 4.99874 6.66406C4.99874 9.23922 4.34913 11.0024 3.62346 12.1686C3.01135 13.1523 2.70529 13.6442 2.71651 13.7814C2.72894 13.9333 2.76113 13.9912 2.88356 14.082C2.99413 14.1641 3.49257 14.1641 4.48945 14.1641H15.508C16.5049 14.1641 17.0034 14.1641 17.1139 14.082C17.2364 13.9912 17.2685 13.9333 17.281 13.7814C17.2922 13.6442 16.9861 13.1523 16.374 12.1686C15.6484 11.0024 14.9987 9.23922 14.9987 6.66406Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                            height: 20.h,
                            width: 20.w,
                          ),
                          12.horizontalSpace,
                          Text(
                            "Send reminder",
                            style: AppTextStyleSU.semiBold18(
                              AppColors.newPrimaryColor,
                            ),
                          ),
                        ],
                      ),
                      onPressed: () {},
                    ),
                    32.verticalSpace,
                  ],
                  if (widget.offer.status == "Declined")
                    SizedBox(height: 100.h),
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
      case "Counter-Offer Received":
        return AppColors.newSurfaceColor.withValues(alpha: 0.3);
      case "Approved":
        return AppColors.verifyColor.withValues(alpha: 0.5);
      default:
        return AppColors.errorTextColor.withValues(alpha: 0.64);
    }
  }
}
