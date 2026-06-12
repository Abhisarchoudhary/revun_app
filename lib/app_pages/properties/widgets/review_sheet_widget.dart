import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/google_place_detail_model.dart';
import 'package:revun/models/google_review_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ReviewSheetWidget extends StatefulWidget {
  final Result reviews;
  final GooglePlaceDetailsModel place;
  final String title;
  final String openOnClose;
  final bool isFromDetails;
  const ReviewSheetWidget({
    super.key,
    required this.reviews,
    required this.title,
    required this.place,
    this.isFromDetails = false,
    this.openOnClose = '',
  });

  @override
  State<ReviewSheetWidget> createState() => _ReviewSheetWidgetState();
}

class _ReviewSheetWidgetState extends State<ReviewSheetWidget> {
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.3,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Container(
            color: AppColors.textWhiteColor.withAlpha(204),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: Container(
                decoration: BoxDecoration(
                  // color: AppColors.popUpBGColor ,
                  color: AppColors.primaryColor.withAlpha(127),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    SingleChildScrollView(
                      controller: scrollController,
                      physics: const ClampingScrollPhysics(),
                      child: _buildStickyHeader(context),
                    ), // Review List
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: widget.isFromDetails ? 16 : 0,
                        ),
                        child:
                            (widget.reviews.reviews?.isEmpty ?? true)
                                ? Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Text(
                                    AppLocalizations.of(context).reviewSheetNoReviewsYet,
                                    style: AppTextStyleSU.regular16(
                                      widget.isFromDetails
                                          ? AppColors.primaryColor
                                          : AppColors.textWhiteColor,
                                    ),
                                  ),
                                )
                                : ListView.builder(
                                  controller: scrollController,
                                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                                  itemCount: widget.reviews.reviews!.length,
                                  itemBuilder: (context, index) {
                                    final review = widget.reviews.reviews![index];
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: AppCacheImage(
                                                  url:
                                                      review.profilePhotoUrl ??
                                                      '',
                                                  height: 50.h,
                                                  width: 50.w,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              12.horizontalSpace,
                                              Expanded(
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      "${review.text?.trim()}",
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: AppTextStyleSU.regular16(
                                                        widget.isFromDetails
                                                            ? AppColors.lightText
                                                            : AppColors
                                                                .textWhiteColor,
                                                      ),
                                                    ),
                                                    12.verticalSpace,
                                                    reviewStarBuilder(review.rating??0)
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  reviewStarBuilder(int rating) {
    List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      stars.add(
        // SvgIcon(
        //   assetPath: i < rating ? ImagePath.starIcon : ImagePath.starIcon,
        //   height: 16,
        //   width: 16,
        //   color: i < rating ? AppColors.primaryColor : AppColors.lightText,
        // ),
        Icon(
          i < rating ? Icons.star : Icons.star_border,
          color: Colors.white,
          // color: i < rating ? AppColors.primaryColor : AppColors.lightText,
          size: 18,
        ),
      );
    }
    return Row(
      spacing: 4.5.w,
      children: stars,
    );
  }

  Widget _buildStickyHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          Column(
            // crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              8.verticalSpace,
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: 70,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Color(0xFFD1D5DC),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              24.verticalSpace,
              Text(
                    textAlign: TextAlign.center,
                    widget.title,
                    style: AppTextStyleSU.semiBold16(
                      widget.isFromDetails
                          ? AppColors.primaryColor
                          : AppColors.textWhiteColor,
                    ),
                  ),

              16.verticalSpace,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AppCacheImage(
                      url:
                          widget.place.photoReference != null
                              ? getPhotoUrl(widget.place.photoReference!)
                              : '',
                      height: 80.h,
                      width: 80.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                  16.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        4.verticalSpace,
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.place.name ?? '',
                                style: AppTextStyleSU.semiBold18(
                                  widget.isFromDetails
                                      ? AppColors.primaryText
                                      : AppColors.textWhiteColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: 2),
                              child: Icon(
                                Icons.star_rounded,
                                color:
                                    widget.isFromDetails
                                        ? AppColors.lightText
                                        : AppColors.textWhiteColor,
                                size: 19,
                              ),
                            ),
                            4.horizontalSpace,
                            Text(
                              widget.place.rating?.toString() ?? '0',
                              style: AppTextStyleSU.regular14(
                                widget.isFromDetails
                                    ? AppColors.primaryText
                                    : AppColors.textWhiteColor,
                              ),
                            ),
                          ],
                        ),
                        12.verticalSpace,
                        Text(
                          widget.place.vicinity ?? '',
                          style: AppTextStyleSU.regular16(
                            widget.isFromDetails
                                ? AppColors.lightText
                                : AppColors.textWhiteColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if(widget.reviews.formattedPhoneNumber != null)
              16.verticalSpace,
              if(widget.reviews.formattedPhoneNumber != null)
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () {
                    print("hellooooo");
                    callOnNumber(widget.reviews.formattedPhoneNumber??'');
                  },
                  child: Text(
                    widget.reviews.formattedPhoneNumber ?? '',
                    style: AppTextStyleSU.regular16(
                      AppColors.textWhiteColor,
                    ),
                  ),
                ),
              ),
              if (widget.reviews.website != null) ...[
                widget.reviews.formattedPhoneNumber != null ? 4.verticalSpace : 16.verticalSpace,
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: () => launchUrl(widget.reviews.website?.trim() ?? ''),
                    child: Text(
                      widget.reviews.website ?? '',
                      style: AppTextStyleSU.regular16(
                        widget.isFromDetails
                            ? AppColors.primaryText
                            : AppColors.textWhiteColor,
                      ),
                    ),
                  ),
                ),
              ],
              16.verticalSpace,
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context).reviewSheetDescription,
                  style: AppTextStyleSU.semiBold18(
                    widget.isFromDetails
                        ? AppColors.primaryText
                        : AppColors.textWhiteColor,
                  ),
                ),
              ),
              // if (widget.reviews.editorialSummary?.overview != null) ...[
                16.verticalSpace,
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    widget.reviews.editorialSummary?.overview ?? AppLocalizations.of(context).reviewSheetNoDescriptionYet,
                    style: AppTextStyleSU.regular16(
                      widget.isFromDetails
                          ? AppColors.primaryText
                          : AppColors.textWhiteColor,
                      textHeight: 20 / 14,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
              // ],
              // 24.verticalSpace,
              // const Divider(color: AppColors.lightText, indent: 34, endIndent: 34),
              24.verticalSpace,
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context).reviewSheetReviews,
                  style: AppTextStyleSU.semiBold18(
                    widget.isFromDetails
                        ? AppColors.primaryText
                        : AppColors.textWhiteColor,
                  ),
                ),
              ),
              16.verticalSpace,
            ],
          ),
          Positioned(
            top: 16.h,
            right: 0,
            child: InkWell(
              onTap: () => Navigator.pop(context, widget.openOnClose),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  height: 40,
                  width: 40,
                  // decoration: BoxDecoration(
                  //   shape: BoxShape.circle,
                  //   color: AppColors.primaryColor.withAlpha(76),
                  // ),
                  child: Center(
                    child: SvgIcon(
                      assetPath: ImagePath.closeIcon,
                      height: 16.h,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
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
