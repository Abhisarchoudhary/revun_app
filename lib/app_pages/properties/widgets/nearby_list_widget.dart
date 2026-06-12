import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/properties/widgets/expandable_place_tile.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/google_place_detail_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

double sheetInitialOffset = 0.0;

class NearbyListWidget extends StatefulWidget {
  final List<GooglePlaceDetailsModel> googlePlaceDetailsList;
  final String title;
  final ScrollController scrollController;
  final Color titleColor;
  final Color descColor;
  final bool fromPropertyDetails;

  const NearbyListWidget({
    super.key,
    required this.googlePlaceDetailsList,
    required this.title,
    required this.scrollController,
    this.titleColor = AppColors.textWhiteColor,
    this.descColor = AppColors.textWhiteColor,
    this.fromPropertyDetails = false,
  });

  @override
  State<NearbyListWidget> createState() => _NearbyListWidgetState();
}

class _NearbyListWidgetState extends State<NearbyListWidget> {
  @override
  void initState() {
    Future.delayed(Durations.extralong1, () {
      widget.scrollController.animateTo(
        sheetInitialOffset,
        duration: Duration(milliseconds: 500),
        curve: Curves.bounceIn,
      );
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    print("_sheetInitialOffset ===> $sheetInitialOffset");
    return DraggableScrollableSheet(
      initialChildSize: sheetInitialOffset == 0.0 ? 0.125 : .65,
      minChildSize: 0.125 ,
      maxChildSize: 0.7,
      builder: (context, sheetScrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF3D6195).withValues(alpha: 0.5),
              ),
              child: Stack(
                children: [
                  Column(
                    children: [
                      SingleChildScrollView(
                        controller: sheetScrollController,
                        physics: const ClampingScrollPhysics(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            // color: bgColor,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          child: Column(
                            children: [
                              8.verticalSpace,
                              Center(
                                child: Container(
                                  width: 70,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD1D5DC),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                              24.verticalSpace,
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                      widget.fromPropertyDetails ? 16.0 : 0,
                                ),
                                child: Text(
                                  widget.title,
                                  style: AppTextStyleSU.semiBold16(
                                    widget.titleColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      24.verticalSpace,
                      Expanded(
                        child: widget.googlePlaceDetailsList.isEmpty
                            ? Center(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).propertyNoNearbyPlaces,
                                style: AppTextStyleSU.semiBold16(
                                  widget.titleColor,
                                ),
                              ),
                            )
                       : ListView.builder(
                          controller: widget.scrollController,
                          itemCount: widget.googlePlaceDetailsList.length,
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemBuilder: (context, index) {
                            final place = widget.googlePlaceDetailsList[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 24.0),
                              child: InkWell(
                                onTap: () {
                                  sheetInitialOffset =
                                      widget.scrollController.offset;
                                  if(widget.fromPropertyDetails) {
                                    context.read<PropertyDetailCubit>().showStepTwoBottomSheet(
                                      place,
                                      'sheet',
                                      title: widget.title,
                                    );
                                  } else {
                                    context.read<MapCubit>().showStepTwoBottomSheet(
                                    place,
                                    'sheet',
                                    title: widget.title,
                                  );
                                  }
                                },
                                child: ExpandablePlaceTile(
                                  place: place,
                                  title: widget.title,
                                  titleTextColor: widget.titleColor,
                                  descTextColor: widget.descColor,
                                  fromPropertyDetails: widget.fromPropertyDetails,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 16.h,
                    right: 16.w,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(100),
                      onTap: () => widget.fromPropertyDetails ? context.read<PropertyDetailCubit>().toggleBottomSheet(false) : context.read<MapCubit>().toggleBottomSheet(false),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: Container(
                          height: 40.h,
                          width: 40.w,
                          decoration: BoxDecoration(
                            // shape: BoxShape.circle,
                            // color: AppColors.primaryColor.withAlpha(76),
                          ),
                          child: Center(
                            child: SvgIcon(
                              assetPath: ImagePath.closeIcon,
                              height: 14.h,
                              fit: BoxFit.fill,
                            ),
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
      },
    );
  }

  String getPhotoUrl(String photoRef) {
    return 'https://maps.googleapis.com/maps/api/place/photo'
        '?maxwidth=400'
        '&photoreference=$photoRef'
        '&key=$googleApiKey';
  }
}
