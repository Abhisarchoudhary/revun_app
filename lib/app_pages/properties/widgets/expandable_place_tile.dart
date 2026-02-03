import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/properties/cubit/map_cubit.dart'
    show MapCubit;
import 'package:rypm_app/app_pages/properties/widgets/review_sheet_widget.dart';
import 'package:rypm_app/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:rypm_app/common_widget/app_cache_image.dart';
import 'package:rypm_app/models/google_place_detail_model.dart';
import 'package:rypm_app/models/google_review_model.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';

class ExpandablePlaceTile extends StatefulWidget {
  final GooglePlaceDetailsModel place;
  final String title;
  final Color titleTextColor;
  final Color descTextColor;
  final bool fromPropertyDetails;

  const ExpandablePlaceTile({
    super.key,
    required this.place,
    required this.title,
    this.fromPropertyDetails = false,
    this.titleTextColor = AppColors.textWhiteColor,
    this.descTextColor = AppColors.textWhiteColor,
  });

  @override
  State<ExpandablePlaceTile> createState() => _ExpandablePlaceTileState();
}

class _ExpandablePlaceTileState extends State<ExpandablePlaceTile> {
  GoogleReviewModel? _reviews;
  @override
  void initState() {
    super.initState();
    _toggleExpand();
  }

  void _toggleExpand() async {
    if (_reviews == null) {
      final reviews = await context.read<MapCubit>().getPlaceReviews(
        widget.place.placeId ?? '',
      );
      setState(() => _reviews = reviews);
    }
  }

  String generateDescription(GooglePlaceDetailsModel place) {
    final rating =
        place.rating != null ? ' with a ${place.rating}-star rating' : '';

    final reviews =
        _reviews?.result?.reviews != null
            ? ' based on ${_reviews?.result?.reviews?.length} reviews'
            : '';

    final operational = ' Currently operational and serving customers.';

    return 'This is located in ${place.vicinity ?? 'the area'}$rating$reviews.$operational';
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AppCacheImage(
                url:
                    place.photoReference != null
                        ? getPhotoUrl(place.photoReference!)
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
                          place.name ?? '',
                          style: AppTextStyleSU.semiBold18(
                            widget.titleTextColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Icon(
                          Icons.star_rounded,
                          color: widget.descTextColor,
                          size: 19,
                        ),
                      ),
                      4.horizontalSpace,
                      Text(
                        place.rating?.toString() ?? '0',
                        style: AppTextStyleSU.regular14(
                          widget.titleTextColor,
                        ),
                      ),
                    ],
                  ),
                  12.verticalSpace,
                  Padding(
                    padding: const EdgeInsets.only(right: 24.0),
                    child: Text(
                      place.vicinity ?? '',
                      style: AppTextStyleSU.regular16(widget.titleTextColor,textHeight: 1.25),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // 4.verticalSpace,
                  // _reviews != null
                  //     ? Padding(
                  //       padding: const EdgeInsets.only(right: 24.0),
                  //       child: Text(
                  //         _reviews?.result?.editorialSummary?.overview ??
                  //             generateDescription(place),
                  //         style: AppTextStyleSU.regular12(
                  //           widget.titleTextColor,
                  //           textHeight: 1.2,
                  //         ),
                  //         maxLines: 2,
                  //         overflow: TextOverflow.ellipsis,
                  //       ),
                  //     )
                  //     : SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _openReviewSheet(BuildContext context, String title) {
    if (_reviews == null || _reviews?.result?.reviews == null) return;
    if (widget.fromPropertyDetails) {
      context.read<PropertyDetailCubit>().toggleBottomSheet(false);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder:
          (c) => ReviewSheetWidget(
            reviews: _reviews!.result!,
            title: widget.title,
            place: widget.place,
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
