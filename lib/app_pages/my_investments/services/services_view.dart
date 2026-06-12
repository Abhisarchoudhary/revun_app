import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_investments/services/services_slider.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ServicesView extends StatefulWidget {
  final bool showAppBar;
  const ServicesView({this.showAppBar = true, super.key});

  @override
  State<ServicesView> createState() => _ServicesViewState();

  static Route route() {
    return MaterialPageRoute(
      builder: (_) => ServicesView(),
      settings: RouteSettings(name: "/services_view"),
    );
  }
}

class _ServicesViewState extends State<ServicesView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: widget.showAppBar
          ? CommonAppbar(title: AppLocalizations.of(context).servicesTitle)
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                Text(
                  AppLocalizations.of(context).servicesFeaturedTitle,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                16.verticalSpace,
                _featuredServices(),
                32.verticalSpace,

                Text(
                  AppLocalizations.of(context).servicesPropertyEssentialsTitle,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                16.verticalSpace,
                _propertyEssentials(),
                32.verticalSpace,

                Text(
                  AppLocalizations.of(context).servicesSetupAndMovingTitle,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                16.verticalSpace,
                _setupAndMoving(),
                32.verticalSpace,
                widget.showAppBar ? SizedBox.shrink() : 80.verticalSpace,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _featuredServices() {
    return Column(
      children: [
        ServicesSlider([
          ServiceSliderModel(
            "assets/images/services/tenant_placement.jpg",
            AppLocalizations.of(context).servicesTenantPlacementTitle,
            AppLocalizations.of(context).servicesTenantPlacementSubtitle,
            "Popular",
          ),
          ServiceSliderModel(
            "assets/images/services/property.jpg",
            AppLocalizations.of(context).servicesTenantPlacementTitle,
            AppLocalizations.of(context).servicesTenantPlacementSubtitle,
            "Popular",
          ),
          ServiceSliderModel(
            "assets/images/services/maintanance.png",
            AppLocalizations.of(context).servicesTenantPlacementTitle,
            AppLocalizations.of(context).servicesTenantPlacementSubtitle,
            "Popular",
          ),
        ]),
        16.verticalSpace,
        ServicesSlider([
          ServiceSliderModel(
            "assets/images/services/property.jpg",
            AppLocalizations.of(context).servicesPropertyManagementTitle,
            AppLocalizations.of(context).servicesPropertyManagementSubtitle,
            "Recommended",
          ),
          ServiceSliderModel(
            "assets/images/services/maintanance.png",
            AppLocalizations.of(context).servicesPropertyManagementTitle,
            AppLocalizations.of(context).servicesPropertyManagementSubtitle,
            "Recommended",
          ),
        ]),
        16.verticalSpace,
        ServicesSlider([
          ServiceSliderModel(
            "assets/images/services/maintanance.png",
            AppLocalizations.of(context).servicesMaintenanceTitle,
            AppLocalizations.of(context).servicesMaintenanceSubtitle,
            null,
          ),
        ]),
      ],
    );
  }

  Widget _propertyEssentials() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon:
                    '''<svg width="29" height="35" viewBox="0 0 29 35" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.4167 17.4167V15.1783C27.4167 13.815 27.4167 13.135 27.1633 12.5217C26.91 11.91 26.4283 11.4283 25.4633 10.4633L17.57 2.57C16.7383 1.73833 16.3233 1.32333 15.8067 1.07667C15.6997 1.0253 15.5901 0.97968 15.4783 0.94C14.94 0.75 14.3517 0.75 13.1767 0.75C7.76833 0.75 5.06333 0.75 3.23167 2.22667C2.86181 2.5249 2.5249 2.86181 2.22667 3.23167C0.75 5.065 0.75 7.76833 0.75 13.1767V20.75C0.75 27.035 0.75 30.1783 2.70333 32.13C4.65667 34.0817 7.79833 34.085 14.0833 34.085M15.75 1.585V2.41833C15.75 7.13167 15.75 9.49 17.215 10.9533C18.6783 12.4183 21.0367 12.4183 25.75 12.4183H26.5833" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M27.4167 26.7852V23.5019C27.415 23.2549 27.3269 23.0163 27.1677 22.8276C27.0085 22.6388 26.7881 22.5118 26.545 22.4685C24.9938 22.1747 23.498 21.6405 22.1117 20.8852C21.9497 20.7965 21.768 20.75 21.5833 20.75C21.3987 20.75 21.217 20.7965 21.055 20.8852C19.6686 21.6405 18.1728 22.1747 16.6217 22.4685C16.3785 22.5118 16.1582 22.6388 15.999 22.8276C15.8397 23.0163 15.7516 23.2549 15.75 23.5019V26.7852C15.75 31.0719 19.9867 33.4085 21.24 34.0069C21.46 34.1119 21.7067 34.1119 21.9267 34.0069C23.18 33.4085 27.4167 31.0735 27.4167 26.7852Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
</svg>''',
                title: AppLocalizations.of(context).servicesInsurance,
                badge: null,
                onTap: () {},
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: _buildActionButton(
                icon:
                    '''<svg width="34" height="33" viewBox="0 0 34 33" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.75 30.7474V20.7474C10.75 19.8633 11.1012 19.0155 11.7263 18.3904C12.3514 17.7653 13.1993 17.4141 14.0833 17.4141H16.3183" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M28.5533 13.5533L15.75 0.75L0.75 15.75H4.08333V27.4167C4.08333 28.3007 4.43452 29.1486 5.05964 29.7737C5.68477 30.3988 6.53261 30.75 7.41667 30.75H15.75" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M33.25 21C33.25 28.3333 28.3393 32 26.375 32C24.4107 32 19.5 28.3333 19.5 21C21.4643 21 24.4107 20.0833 26.375 18.25C28.3393 20.0833 31.2857 21 33.25 21Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                title: AppLocalizations.of(context).servicesRentalGuarantee,
                badge: null,
                onTap: () {},
              ),
            ),
          ],
        ),
        12.verticalSpace,
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon:
                    '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M35.8333 14.9167V31.5833M9.16667 14.9167V31.5833M4.16667 14.9167V31.5833M30.8333 14.9167V31.5833M3.33333 34.9167H36.6667M0 39.0833H40M20 18.25H18.3333C17.8913 18.25 17.4674 18.4256 17.1548 18.7382C16.8423 19.0507 16.6667 19.4746 16.6667 19.9167V20.5417C16.6667 20.9023 16.7836 21.2532 17 21.5417C17.2164 21.8302 17.5205 22.0407 17.8667 22.1417L22.1333 23.3867C22.4795 23.4876 22.7836 23.6982 23 23.9867C23.2164 24.2752 23.3333 24.6261 23.3333 24.9867V26.5833C23.3333 27.0254 23.1577 27.4493 22.8452 27.7618C22.5326 28.0744 22.1087 28.25 21.6667 28.25H20M20 18.25H21.6667C22.1087 18.25 22.5326 18.4256 22.8452 18.7382C23.1577 19.0507 23.3333 19.4746 23.3333 19.9167V20.75M20 18.25V14.9167M20 28.25H18.3333C17.8913 28.25 17.4674 28.0744 17.1548 27.7618C16.8423 27.4493 16.6667 27.0254 16.6667 26.5833V25.75M20 28.25V31.5833M39.1667 10.3333V11.5833H0.833333V10.3333C9.16667 7.41667 14.1667 4.91667 19.5833 0.75H20.4167C25.8333 4.91667 30.8333 7.41667 39.1667 10.3333Z" stroke="#001D3D" stroke-width="1.5"/>
</svg>''',
                title: AppLocalizations.of(context).servicesFinancing,
                badge: null,
                onTap: () {},
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: _buildActionButton(
                icon:
                    '''<svg width="35" height="32" viewBox="0 0 35 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17.4167 7.41667C19.2577 7.41667 20.75 5.92428 20.75 4.08333C20.75 2.24238 19.2577 0.75 17.4167 0.75C15.5758 0.75 14.0834 2.24238 14.0834 4.08333C14.0834 5.92428 15.5758 7.41667 17.4167 7.41667Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M14.0833 4.08594H4.08333M20.75 4.08594H30.75M25.75 30.7526H9.08333M17.4167 7.41927V30.7526M34.0833 19.0859C34.0833 20.412 33.5566 21.6838 32.6189 22.6215C31.6812 23.5592 30.4094 24.0859 29.0833 24.0859C27.7573 24.0859 26.4855 23.5592 25.5478 22.6215C24.6101 21.6838 24.0833 20.412 24.0833 19.0859M34.0833 19.0859L29.9167 9.08594H28.25L24.0833 19.0859M34.0833 19.0859H24.0833M10.75 19.0859C10.75 20.412 10.2232 21.6838 9.28553 22.6215C8.34785 23.5592 7.07608 24.0859 5.75 24.0859C4.42392 24.0859 3.15215 23.5592 2.21447 22.6215C1.27678 21.6838 0.75 20.412 0.75 19.0859M10.75 19.0859L6.58333 9.08594H4.91667L0.75 19.0859M10.75 19.0859H0.75" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                title: AppLocalizations.of(context).servicesLegal,
                badge: null,
                onTap: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String title,
    String? badge,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5.w),
      ),
      child: Stack(
        alignment: AlignmentGeometry.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
            child: Column(
              children: [
                SvgPicture.string(icon),
                8.verticalSpace,
                Text(
                  title,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Color(0x1AE7000B),
                  shape: BoxShape.circle,
                ),
                child: Text(badge, style: AppTextStyleSU.regular12(Colors.red)),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _setupAndMoving() {
    return Column(
      children: [
        _buildVerticalActionButton(
          icon:
              '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M28.3335 33.3307C30.1744 33.3307 31.6668 31.8383 31.6668 29.9974C31.6668 28.1564 30.1744 26.6641 28.3335 26.6641C26.4925 26.6641 25.0001 28.1564 25.0001 29.9974C25.0001 31.8383 26.4925 33.3307 28.3335 33.3307Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M11.6668 33.3307C13.5078 33.3307 15.0002 31.8383 15.0002 29.9974C15.0002 28.1564 13.5078 26.6641 11.6668 26.6641C9.82588 26.6641 8.3335 28.1564 8.3335 29.9974C8.3335 31.8383 9.82588 33.3307 11.6668 33.3307Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M18.3335 28.3307H25.0002M22.5002 11.6641H24.0718C26.2552 11.6641 27.3485 11.6641 28.2735 12.1891C29.2002 12.7124 29.8168 13.6807 31.0518 15.6157C31.9185 16.9724 32.8252 17.9591 34.1035 18.8341C35.3902 19.7174 36.0035 20.1491 36.3418 20.8407C36.6668 21.5041 36.6668 22.2891 36.6668 23.8591C36.6668 25.9307 36.6668 26.9657 36.0852 27.6241L36.0085 27.7057C35.3968 28.3307 34.4318 28.3307 32.5052 28.3307H31.6668" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M21.6668 11.6641L23.3235 15.8074C24.1352 17.8357 24.5402 18.8507 25.3885 19.4241C26.2352 19.9974 27.3268 19.9974 29.5135 19.9974H35.0002M21.6668 11.6641C21.6668 9.30573 21.6668 8.1274 20.9668 7.3974C20.2668 6.66406 19.1385 6.66406 16.8835 6.66406H8.11683C5.86183 6.66406 4.7335 6.66573 4.0335 7.3974C3.3335 8.12906 3.3335 9.3074 3.3335 11.6641V23.3307C3.3335 25.6891 3.3335 26.8674 4.0335 27.5974C4.7335 28.3307 5.86183 28.3307 8.11683 28.3307M21.6668 11.6641V28.3307H14.4935" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
          title: AppLocalizations.of(context).servicesMovers,
          subTitle: AppLocalizations.of(context).servicesMoversSubtitle,
          onTap: () {},
        ),
        20.verticalSpace,
        _buildVerticalActionButton(
          icon:
              '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.26016 30.0052H30.7402C32.312 30.0052 33.8195 29.3808 34.9309 28.2693C36.0424 27.1579 36.6668 25.6504 36.6668 24.0785V20.0052C36.6668 19.1212 36.3156 18.2733 35.6905 17.6482C35.0654 17.0231 34.2176 16.6719 33.3335 16.6719C32.4494 16.6719 31.6016 17.0231 30.9765 17.6482C30.3514 18.2733 30.0002 19.1212 30.0002 20.0052V22.0052C30.0002 22.3588 29.8597 22.698 29.6096 22.948C29.3596 23.1981 29.0205 23.3385 28.6668 23.3385H11.3335C10.9799 23.3385 10.6407 23.1981 10.3907 22.948C10.1406 22.698 10.0002 22.3588 10.0002 22.0052V20.0052C10.0002 19.1212 9.64897 18.2733 9.02385 17.6482C8.39873 17.0231 7.55088 16.6719 6.66683 16.6719C5.78277 16.6719 4.93493 17.0231 4.30981 17.6482C3.68469 18.2733 3.3335 19.1212 3.3335 20.0052V24.0785C3.3335 25.6504 3.95791 27.1579 5.06938 28.2693C6.18084 29.3808 7.68831 30.0052 9.26016 30.0052Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M33.3335 16.6693C33.3335 15.1193 33.3335 14.3459 33.2052 13.7026C32.948 12.4093 32.313 11.2213 31.3806 10.2889C30.4482 9.35643 29.2602 8.72147 27.9669 8.46427C27.3235 8.33594 26.5502 8.33594 25.0002 8.33594H15.0002C13.4502 8.33594 12.6769 8.33594 12.0335 8.46427C10.7402 8.72147 9.55221 9.35643 8.61979 10.2889C7.68736 11.2213 7.0524 12.4093 6.7952 13.7026C6.66687 14.3459 6.66687 15.1193 6.66687 16.6693" stroke="#001D3D" stroke-width="1.5"/>
<path d="M33.3337 31.6667V30M6.66699 31.6667V30" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
</svg>''',
          title: "Furniture",
          subTitle: "Quality furniture options",
          onTap: () {},
        ),
        20.verticalSpace,
        _buildVerticalActionButton(
          icon:
              '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M23.3334 35H26.6667M23.3334 35C22.6703 35 22.0344 34.7366 21.5656 34.2678C21.0968 33.7989 20.8334 33.163 20.8334 32.5V28.3333H20M23.3334 35H16.6667M20 28.3333H19.1667V32.5C19.1667 33.163 18.9033 33.7989 18.4345 34.2678C17.9656 34.7366 17.3297 35 16.6667 35M20 28.3333V35M16.6667 35H13.3334M23.3334 5H13.3334C8.62004 5 6.26171 5 4.79837 6.465C3.33337 7.92833 3.33337 10.2867 3.33337 15V18.3333C3.33337 23.0467 3.33337 25.405 4.79837 26.8683C6.26171 28.3333 8.62004 28.3333 13.3334 28.3333H27.5M36.6667 9.16667V13.3333C36.6667 14.2174 36.3155 15.0652 35.6904 15.6904C35.0653 16.3155 34.2174 16.6667 33.3334 16.6667H31.6667C30.7827 16.6667 29.9348 16.3155 29.3097 15.6904C28.6846 15.0652 28.3334 14.2174 28.3334 13.3333V9.16667M36.6667 9.16667H28.3334M36.6667 9.16667V5.83333C36.6667 5.61232 36.5789 5.40036 36.4226 5.24408C36.2663 5.0878 36.0544 5 35.8334 5H29.1667C28.9457 5 28.7337 5.0878 28.5775 5.24408C28.4212 5.40036 28.3334 5.61232 28.3334 5.83333V9.16667M32.5 16.6667V35" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
          title: "Cable, Phone & Internet",
          subTitle: "Set up essential utilities",
          onTap: () {},
        ),
        12.horizontalSpace,
      ],
    );
  }

  Widget _buildVerticalActionButton({
    required String icon,
    required String title,
    required String subTitle,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.all(5),
      child: Row(
        children: [
          SvgPicture.string(icon),
          17.horizontalSpace,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
              9.verticalSpace,
              Text(
                subTitle,
                style: AppTextStyleSU.regular13(AppColors.subTextColor),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
