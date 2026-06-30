import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ReviewDialogWidget extends StatelessWidget {
  final String avatar;

  const ReviewDialogWidget({super.key, required this.avatar});

  @override
  Widget build(BuildContext context) {
    return SizedBox.shrink(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.r),
                color: Colors.white,
              ),
              child: Material(
                color: Colors.transparent,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 32,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Stack(
                                children: [
                                  Container(
                                    height: 120.h,
                                    width: 120.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      image: DecorationImage(
                                        image: AssetImage(avatar),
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  26.verticalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).reviewDialogReviewerName,
                                    style: AppTextStyleSU.semiBold20(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                  8.verticalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).reviewDialogReviewerRole,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          24.verticalSpace,
                          Text(
                            AppLocalizations.of(context).reviewDialogReviewBody,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                              textHeight: 1.25,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          24.verticalSpace,
                          Row(
                            spacing: 4,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.star,
                                color: AppColors.newPrimaryColor,
                                size: 18,
                              ),
                              Icon(
                                Icons.star,
                                color: AppColors.newPrimaryColor,
                                size: 18,
                              ),
                              Icon(
                                Icons.star,
                                color: AppColors.newPrimaryColor,
                                size: 18,
                              ),
                              Icon(
                                Icons.star,
                                color: AppColors.newPrimaryColor,
                                size: 18,
                              ),
                              Icon(
                                Icons.star_border,
                                color: AppColors.newPrimaryColor,
                                size: 18,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(25.0),
                          child: SvgIcon(
                            assetPath: ImagePath.closeIcon,
                            color: AppColors.primaryColor,
                            height: 14.h,
                            width: 14.w,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
