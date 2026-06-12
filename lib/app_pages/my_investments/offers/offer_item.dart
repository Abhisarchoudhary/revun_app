import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class OfferItem extends StatefulWidget {
  final GestureTapCallback onTap;
  final Offer offer;

  const OfferItem({super.key, required this.offer, required this.onTap});

  @override
  State<OfferItem> createState() => _OfferItemState();
}

class _OfferItemState extends State<OfferItem> {
  late List<String> images;

  @override
  void initState() {
    super.initState();
    images = getShuffledImages();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      child: Stack(
        children: [
          SizedBox(
            height: 393.h,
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
              height: widget.offer.status == "Declined" ? 52.h : 118.h,
              width: getScreenWidth(),
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    height: widget.offer.status == "Declined" ? 52.h : 118.h,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusBg(),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.offer.status ?? "",
                        style: AppTextStyleSU.semiBold16(
                          AppColors.textWhiteColor,
                        ),
                      ),
                      widget.offer.expiresIn.isEmpty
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
                                "Expires in ${widget.offer.expiresIn}",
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
      ),
    );
  }

  Color _getStatusBg() {
    switch (widget.offer.status) {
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
                "Unit 176 - ${widget.offer.property?.name}",
                style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
      widget.offer.status == "Declined"
          ? SizedBox.shrink()
          : Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          12.verticalSpace,
          Container(
            height: 1.5,
            width: getScreenWidth() - 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.textWhiteColor.withValues(alpha: 0.1),
                  AppColors.textWhiteColor,
                  AppColors.textWhiteColor.withValues(alpha: 0.1),
                ],
              ),
            ),
          ),
          12.verticalSpace,
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "\$ 1,650",
                    style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
                  ),
                  6.verticalSpace,
                  Text(
                    AppLocalizations.of(context).offerItemOfferAmount,
                    style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Jan 1, 2025",
                    style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
                  ),
                  6.verticalSpace,
                  Text(
                    AppLocalizations.of(context).offerItemMoveInDate,
                    style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                  ),
                ],
              ),
            ],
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

  @override
  void dispose() {
    super.dispose();
  }
}
