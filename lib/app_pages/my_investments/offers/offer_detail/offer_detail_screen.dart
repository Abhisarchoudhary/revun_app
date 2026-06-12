import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_investments/offers/offer_information/offer_information.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class OfferDetailScreen extends StatefulWidget {
  const OfferDetailScreen({super.key});

  @override
  State<OfferDetailScreen> createState() => _OfferDetailScreenState();

  static Route route() {
    return MaterialPageRoute(
      builder: (_) => OfferDetailScreen(),
      settings: RouteSettings(name: "/offer_detail_screen"),
    );
  }
}

class _OfferDetailScreenState extends State<OfferDetailScreen> {
  final Offer offer = Offer(
    id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
    createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
    moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
    expiresIn: "19h 59m",
    status: "Pending",
    agentId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
    propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
    offerAmount: 1650,
    property: Property(
      id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      name: "422 Cherry Street, Toronto, ON M5A 4T3",
      address: "422 Cherry Street, Toronto, ON M5A 4T3",
      latitude: "43.6494",
      longitude: "-79.3551",
      thumbnailImage:
          "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
      city: "Toronto",
      isTaskScheduled: false,
    ),
  );

  late List<String> images;

  @override
  void initState() {
    super.initState();
    images = getShuffledImages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).offerDetailTitle),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _propertyCard(),
                32.verticalSpace,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Image.asset("assets/images/single_key.png"),
                ),
                32.verticalSpace,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _tenantsWidget(),
                ),
                42.verticalSpace,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _tenantAgentWidget(),
                ),
                152.verticalSpace,
              ],
            ),
          ),
          Column(
            children: [
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8.r),
                  topRight: Radius.circular(8.r),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    color: AppColors.primaryColor.withValues(alpha: 0.5),
                    child: SafeArea(
                      top: false,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(OfferInformation.route());
                        },
                        child: Container(
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context).offerDetailViewOffer,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _propertyCard() => Stack(
    children: [
      SizedBox(
        height: 311.h,
        child: PageView.builder(
          controller: PageController(initialPage: 0),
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
      ),
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: SizedBox(
          height: 48.h,
          width: getScreenWidth(),
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                height: 48.h,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.3),
                ),
                child: _propertyDetail(),
              ),
            ),
          ),
        ),
      ),
      Positioned(
        top: 16,
        left: 16,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: 32.h,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _getStatusBg(),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    offer.status ?? "",
                    style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
                  ),
                  offer.expiresIn.isEmpty
                      ? SizedBox.shrink()
                      : Row(
                        children: [
                          10.horizontalSpace,
                          Text(
                            "•",
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                          10.horizontalSpace,
                          Text(
                            "Expires in ${offer.expiresIn}",
                            style: AppTextStyleSU.regular16(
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
  );

  Color _getStatusBg() {
    switch (offer.status) {
      case "Declined":
        return AppColors.errorColor.withValues(alpha: 0.64);
      default:
        return AppColors.primaryText.withValues(alpha: 0.3);
    }
  }

  Widget _propertyDetail() => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SvgPicture.string(
            '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2 7.99854V9.67188C2 11.8719 2 12.9719 2.68333 13.6552C3.36667 14.3385 4.46667 14.3385 6.66667 14.3385H9.33333C11.5333 14.3385 12.6333 14.3385 13.3167 13.6552C14 12.9719 14 11.8719 14 9.67188V7.99854C14 6.87721 14 6.31721 13.7627 5.83187C13.5253 5.34654 13.0827 5.00254 12.1987 4.31454L10.8653 3.27787C9.48867 2.20721 8.8 1.67188 8 1.67188C7.2 1.67188 6.51133 2.20721 5.13467 3.27787L3.80133 4.31454C2.91667 5.00254 2.47467 5.34654 2.23733 5.83187C2 6.31721 2 6.87721 2 7.99854Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.33464 10.0052C9.33464 9.65159 9.19416 9.31245 8.94411 9.0624C8.69406 8.81235 8.35492 8.67188 8.0013 8.67188C7.64768 8.67188 7.30854 8.81235 7.05849 9.0624C6.80844 9.31245 6.66797 9.65159 6.66797 10.0052C6.66797 10.3588 6.80844 10.698 7.05849 10.948C7.30854 11.1981 7.64768 11.3385 8.0013 11.3385C8.35492 11.3385 8.69406 11.1981 8.94411 10.948C9.19416 10.698 9.33464 10.3588 9.33464 10.0052Z" stroke="white" stroke-width="1.5" stroke-linejoin="round"/>
</svg>
''',
          ),
          4.horizontalSpace,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1.0),
              child: Text(
                "Unit 176 - ${offer.property?.name}",
                style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget overlayIcon({required String iconPath}) {
    return Container(
      height: 40,
      width: 40,
      padding: EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: SvgPicture.asset(iconPath),
    );
  }

  Widget _tenantsWidget() {
    return InkWell(
      onTap: () {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => OwnerProfileScreen()),
        // );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: AppLocalizations.of(context).offerDetailTenants,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
              children: [
                TextSpan(
                  text: AppLocalizations.of(context).offerDetailTotalTwoTenants,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          28.verticalSpace,
          Row(
            children: [
              Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 108.h,
                        width: 108.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(ImagePath.profileImageRounded),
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
                  8.verticalSpace,
                  Text(
                    "Tony S",
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                ],
              ),
              18.horizontalSpace,
              Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 108.h,
                        width: 108.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(ImagePath.profileImage2),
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
                  8.verticalSpace,
                  Text(
                    "Alex M",
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tenantAgentWidget() {
    return InkWell(
      onTap: () {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => OwnerProfileScreen()),
        // );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: AppLocalizations.of(context).offerDetailTenantsAgent,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
          ),
          28.verticalSpace,
          Row(
            children: [
              Column(
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            height: 108.h,
                            width: 108.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                image: AssetImage(
                                  ImagePath.profileImageRounded,
                                ),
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
                      16.horizontalSpace,
                      Text(
                        "Jack S",
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          32.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _statItem(
                icon:
                    '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.35742 0.987305C7.61541 0.404412 8.38459 0.404412 8.64258 0.987305L10.0498 4.16797C10.3085 4.75291 10.8466 5.1684 11.4824 5.24707L14.8174 5.65918C15.3937 5.73044 15.6939 6.52581 15.2119 6.99121L12.7461 9.36914C12.287 9.81193 12.0868 10.4642 12.2061 11.0908L12.8613 14.5264C12.9939 15.2225 12.3061 15.6348 11.8242 15.3535L8.89355 13.6436C8.33923 13.3199 7.66077 13.3199 7.10645 13.6436L4.17578 15.3535C3.69395 15.6348 3.00606 15.2225 3.13867 14.5264L3.79395 11.0908C3.91315 10.4642 3.71298 9.81193 3.25391 9.36914L0.788086 6.99121C0.306062 6.5258 0.606334 5.73044 1.18262 5.65918L4.51758 5.24707C5.15338 5.1684 5.6915 4.75291 5.9502 4.16797L7.35742 0.987305Z" stroke="#6A7282" stroke-width="1.1"/>
</svg>
''',
                value: "4.7",
                label: AppLocalizations.of(context).offerDetailRating,
              ),
              Container(
                height: 32.h,
                width: 1,
                color: AppColors.disableButtonTextColor,
              ),
              _statItem(
                icon:
                    '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.55705 0.466213C5.63947 0.136535 5.97317 -0.0638496 6.30285 0.0184892C6.63253 0.100909 6.83292 0.434616 6.75058 0.764296C5.56294 5.51485 5.56294 10.4851 6.75058 15.2357C6.83292 15.5654 6.63253 15.8991 6.30285 15.9815C5.97317 16.0638 5.63947 15.8635 5.55705 15.5338C4.32046 10.5873 4.32046 5.41267 5.55705 0.466213ZM9.69714 0.0184892C10.0268 -0.0638496 10.3605 0.136535 10.443 0.466213C11.6795 5.41267 11.6795 10.5873 10.443 15.5338C10.3605 15.8635 10.0268 16.0638 9.69714 15.9815C9.36747 15.8991 9.16708 15.5654 9.24942 15.2357C10.4371 10.4851 10.4371 5.51485 9.24942 0.764296C9.16708 0.434616 9.36747 0.100909 9.69714 0.0184892ZM8.43871 10.7951C8.7642 10.6976 9.1073 10.8825 9.20495 11.208C9.3025 11.5335 9.11757 11.8766 8.79208 11.9742C8.27541 12.1292 7.72459 12.1292 7.20792 11.9742C6.88243 11.8766 6.6975 11.5335 6.79505 11.208C6.8927 10.8825 7.2358 10.6976 7.56129 10.7951C7.84737 10.8809 8.15263 10.8809 8.43871 10.7951ZM0.0184894 9.69714C0.100909 9.36747 0.434616 9.16708 0.764296 9.24942L3.84127 10.0187C4.17095 10.1011 4.37134 10.4348 4.289 10.7645C4.20658 11.0941 3.87287 11.2945 3.54319 11.2122L0.466214 10.443C0.136535 10.3605 -0.06385 10.0268 0.0184894 9.69714ZM15.2357 9.24942C15.5654 9.16708 15.8991 9.36747 15.9815 9.69714C16.0638 10.0268 15.8635 10.3605 15.5338 10.443L12.4568 11.2122C12.1271 11.2945 11.7934 11.0941 11.711 10.7645C11.6287 10.4348 11.829 10.1011 12.1587 10.0187L15.2357 9.24942ZM3.54319 4.7878C3.87287 4.70546 4.20658 4.90585 4.289 5.23553C4.37134 5.56521 4.17095 5.89891 3.84127 5.98133L0.764296 6.75058C0.434616 6.83292 0.100909 6.63253 0.0184894 6.30285C-0.0638497 5.97317 0.136535 5.63947 0.466214 5.55705L3.54319 4.7878ZM11.711 5.23553C11.7934 4.90585 12.1271 4.70547 12.4568 4.7878L15.5338 5.55705C15.8635 5.63947 16.0638 5.97317 15.9815 6.30285C15.8991 6.63253 15.5654 6.83292 15.2357 6.75058L12.1587 5.98133C11.829 5.89891 11.6287 5.56521 11.711 5.23553ZM7.20792 4.02577C7.72459 3.87081 8.27541 3.87081 8.79208 4.02577C9.11757 4.12342 9.3025 4.46652 9.20495 4.79201C9.1073 5.1175 8.7642 5.30243 8.43871 5.20488C8.15263 5.11906 7.84737 5.11906 7.56129 5.20488C7.2358 5.30243 6.8927 5.1175 6.79505 4.79201C6.6975 4.46652 6.88243 4.12342 7.20792 4.02577Z" fill="#6A7282"/>
</svg>
''',
                value: "1358",
                label: AppLocalizations.of(context).offerDetailPoints,
              ),
              Container(
                height: 40.h,
                width: 1,
                color: AppColors.subTextColor.withValues(alpha: 0.4),
              ),
              _statItem(
                icon:
                    '''<svg width="15" height="15" viewBox="0 0 15 15" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13.8978 4.15658L8.92014 0.481209C8.50016 0.168748 7.99063 0 7.46716 0C6.94369 0 6.43417 0.168748 6.01418 0.481209L1.03653 4.15658C0.714014 4.39795 0.45236 4.71134 0.27243 5.07175C0.0924997 5.43216 -0.00072919 5.82962 0.000177655 6.23245V12.3776C-0.00774795 13.0463 0.249793 13.6908 0.716338 14.1699C1.18288 14.649 1.82036 14.9235 2.48901 14.9333H12.4443C13.113 14.9235 13.7505 14.649 14.2171 14.1698C14.6836 13.6907 14.9411 13.0461 14.9332 12.3774V6.23245C14.9343 5.8297 14.8412 5.43226 14.6615 5.07184C14.4817 4.71142 14.2202 4.398 13.8978 4.15658ZM13.9376 12.3774C13.9459 12.7822 13.7933 13.1737 13.5134 13.4662C13.2335 13.7587 12.8491 13.9283 12.4443 13.9378H2.48901C2.08427 13.9283 1.69982 13.7587 1.41991 13.4662C1.14 13.1737 0.987455 12.7822 0.995709 12.3774V6.23245C0.994498 5.98555 1.05095 5.74179 1.16058 5.52056C1.27021 5.29933 1.42998 5.10676 1.62717 4.95818L6.60483 1.28281C6.85384 1.09723 7.15611 0.996982 7.46666 0.996982C7.77722 0.996982 8.07949 1.09723 8.3285 1.28281L13.3062 4.95818C13.5033 5.10676 13.6631 5.29933 13.7727 5.52056C13.8824 5.74179 13.9388 5.98555 13.9376 6.23245V12.3774Z" fill="#6A7282"/>
<path d="M9.4598 6.96875H5.47767C5.08176 6.9692 4.7022 7.12667 4.42225 7.40662C4.1423 7.68657 3.98482 8.06613 3.98438 8.46204V10.4531C3.98482 10.849 4.1423 11.2286 4.42225 11.5085C4.7022 11.7885 5.08176 11.9459 5.47767 11.9464H9.4598C9.85571 11.9459 10.2353 11.7885 10.5152 11.5085C10.7952 11.2286 10.9526 10.849 10.9531 10.4531V8.46204C10.9526 8.06613 10.7952 7.68657 10.5152 7.40662C10.2353 7.12667 9.85571 6.9692 9.4598 6.96875ZM9.95757 10.4531C9.95757 10.5851 9.90512 10.7117 9.81177 10.8051C9.71842 10.8984 9.59181 10.9508 9.4598 10.9508H5.47767C5.34566 10.9508 5.21905 10.8984 5.1257 10.8051C5.03235 10.7117 4.97991 10.5851 4.97991 10.4531V8.46204C4.97991 8.33002 5.03235 8.20341 5.1257 8.11006C5.21905 8.01672 5.34566 7.96427 5.47767 7.96427H9.4598C9.59181 7.96427 9.71842 8.01672 9.81177 8.11006C9.90512 8.20341 9.95757 8.33002 9.95757 8.46204V10.4531Z" fill="#6A7282"/>
</svg>
''',
                value: "6",
                label: AppLocalizations.of(context).offerDetailProperties,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem({
    required String icon,
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: AppTextStyleSU.regular18(AppColors.primaryColor)),
        8.verticalSpace,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.string(icon),
            4.horizontalSpace,
            Text(
              label,
              style: AppTextStyleSU.regular16(AppColors.subTextColor),
            ),
          ],
        ),
      ],
    );
  }
}
