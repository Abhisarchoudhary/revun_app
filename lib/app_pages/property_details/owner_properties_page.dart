import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class OwnerPropertiesPage extends StatelessWidget {
  const OwnerPropertiesPage({super.key});

  static const int _listingCount = 6;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        titleWidget: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Listings",
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
            ),
            8.horizontalSpace,
            Container(
              width: 20.w,
              height: 20.w,
              alignment: Alignment.center,
              child: Text(
                _listingCount.toString().padLeft(2, '0'),
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
              ),
            ),
          ],
        ),
      ),
      body: ListView.separated(
        itemCount: _listingCount,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        itemBuilder: (context, index) {
          return _PropertyCard(
            image: tempImage[index % tempImage.length],
            price: '\$1,650',
            period: '/month',
            location: 'Portland St. Mississauga, ON',
            beds: '2',
            baths: '2',
          );
        },
        separatorBuilder: (context, index) => 16.verticalSpace,
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({
    required this.image,
    required this.price,
    required this.period,
    required this.location,
    required this.beds,
    required this.baths,
  });

  final String image;
  final String price;
  final String period;
  final String location;
  final String beds;
  final String baths;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => NavigationService.navigateTo(AppRoutes.propertyDetailsView),
      borderRadius: BorderRadius.circular(16.r),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: SizedBox(
          height: 220.h,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(image, fit: BoxFit.cover),
              Align(
                alignment: Alignment.bottomCenter,
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(16.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 3.55, sigmaY: 3.55),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      color: AppColors.primaryText.withValues(alpha: 0.3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: price,
                                        style: AppTextStyleSU.semiBold18(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                      TextSpan(
                                        text: period,
                                        style: AppTextStyleSU.regular14(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              _IconCount(
                                assetPath: ImagePath.newBedIcon,
                                count: beds,
                              ),
                              16.horizontalSpace,
                              _IconCount(
                                assetPath: ImagePath.newBathIcon,
                                count: baths,
                              ),
                            ],
                          ),
                          12.verticalSpace,
                          Row(
                            children: [
                              SvgIcon(
                                assetPath: ImagePath.ionLocationOutline,
                                color: AppColors.textWhiteColor,
                                height: 16.h,
                                width: 16.w,
                              ),
                              4.horizontalSpace,
                              Expanded(
                                child: Text(
                                  location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.textWhiteColor,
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
      ),
    );
  }
}

class _IconCount extends StatelessWidget {
  const _IconCount({required this.assetPath, required this.count});

  final String assetPath;
  final String count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          alignment: Alignment.center,
          child: SvgIcon(
            assetPath: assetPath,
            color: AppColors.textWhiteColor,
            height: 22.h,
            width: 22.w,
          ),
        ),
        4.horizontalSpace,
        Text(count, style: AppTextStyleSU.regular18(AppColors.textWhiteColor)),
      ],
    );
  }
}
