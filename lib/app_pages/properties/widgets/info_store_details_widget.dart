import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_cache_image.dart';
import 'package:rypm_app/models/google_place_detail_model.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class InfoStoreDetailsWidget extends StatelessWidget {
  final GooglePlaceDetailsModel googlePlaceDetailsModel;
  final bool isCloseDial;
  const InfoStoreDetailsWidget({
    super.key,
    required this.googlePlaceDetailsModel,
    required this.isCloseDial,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context, "next"),
      // onTap: () async {
      //   final _reviews = await context.read<MapCubit>().getPlaceReviews(
      //     googlePlaceDetailsModel.placeId ?? '',
      //   );
      //   NavigationService.goBack;
      //   showModalBottomSheet(
      //     context: context,
      //     isScrollControlled: true,
      //     backgroundColor: Colors.transparent,
      //     barrierColor: Colors.transparent,
      //     builder:
      //         (c) => ReviewSheetWidget(reviews: _reviews.result!,title: googlePlaceDetailsModel.name??'',place: googlePlaceDetailsModel,),
      //   );
      // },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            clipBehavior: Clip.hardEdge,
            margin: const EdgeInsets.all(16.0),
            height: 200.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                AppCacheImage(
                  height: 200.h,
                  width: double.infinity,
                  url:
                      googlePlaceDetailsModel.photoReference != null
                          ? getPhotoUrl(
                            googlePlaceDetailsModel.photoReference ?? '',
                          )
                          : '',
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: GestureDetector(
                    onTap:
                        () =>
                            isCloseDial
                                ? Navigator.pop(context)
                                : Navigator.pop(context, "Previous"),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                        child: Container(
                          height: 40.h,
                          width: 40.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryColor.withAlpha(76),
                          ),
                          child: Center(
                            child: SvgIcon(
                              assetPath: ImagePath.closeIcon,
                              height: 14.h,
                              width: 14.w,
                              fit: BoxFit.fill,
                            ),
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
                      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                      child: Container(
                        width: MediaQuery.of(context).size.width - 32,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withAlpha(76),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              googlePlaceDetailsModel.name,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.textWhiteColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            5.verticalSpace,
                            Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.mapOutlinePinIcon,
                                  color: Colors.white,
                                  height: 16.h,
                                  width: 16.w,
                                ),
                                4.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    googlePlaceDetailsModel.vicinity ?? '',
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
        ],
      ),
    );
  }

  String getPhotoUrl(String photoRef) {
    return 'https://maps.googleapis.com/maps/api/place/photo'
        '?maxwidth=400'
        '&photoreference=$photoRef'
        '&key=$googleApiKey';
  }
}
