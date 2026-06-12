import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class PropertyTypeSectionWidget extends StatelessWidget {
  const PropertyTypeSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).propertyTypeSectionTitle,
          style: AppTextStyleSU.regular18(AppColors.primaryText),
        ),
        22.verticalSpace,
        SizedBox(
          height: 160.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildPropertyTypeCard(context, "Condominium"),
              8.horizontalSpace,
              _buildPropertyTypeCard(context, "Apartment"),
              8.horizontalSpace,
              _buildPropertyTypeCard(context, "Detached"),
              8.horizontalSpace,
              _buildPropertyTypeCard(context, "Semi-Detached"),
              8.horizontalSpace,
              _buildPropertyTypeCard(context, "Townhouse"),
              8.horizontalSpace,
              _buildPropertyTypeCard(
                context,
                "Triplex / Fourplex",
              ),
              8.horizontalSpace,
              _buildPropertyTypeCard(context, "Laneway / Coach"),
              8.horizontalSpace,
              _buildPropertyTypeCard(context, "Room"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyTypeCard(BuildContext context, String title) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        bool isSelected = state.data?.propertyType?.contains(title)??false;

        return GestureDetector(
          onTap:
              () => context.read<RentalPreferencesCubit>().updatePropertyType(
                title,
              ),
          child: Container(
            width: 160.w,
            height: 160.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              border: isSelected ? Border.all(
                color: AppColors.newPrimaryColor,
                width: 3,
              ) : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15.r),
              child: Stack(
                children: [
                  // Property image
                  Image.asset(
                    _getImageForPropertyType(title),
                    height: 160.h,
                    width: 160.w,
                    fit: BoxFit.cover,
                  ),

                  // Selection indicator
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(10.r),
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          height: 36.h,
                          padding: const EdgeInsets.symmetric(horizontal: 8,vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.iconOverlayColor,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                style: isSelected ? AppTextStyleSU.semiBold16(
                                  AppColors.textWhiteColor,
                                ) : AppTextStyleSU.regular16(
                                  AppColors.textWhiteColor,
                                ),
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
      },
    );
  }

  String _getImageForPropertyType(String propertyType) {
    switch (propertyType) {
      case "Condominium":
        return ImagePath.rentalPreferencesImage7;
      case "Apartment":
        return ImagePath.rentalPreferencesImage;
      case "Detached":
        return ImagePath.rentalPreferencesImage1;
      case "Semi-Detached":
        return ImagePath.rentalPreferencesImage2;
      case "Townhouse":
        return ImagePath.rentalPreferencesImage3;
      case "Triplex / Fourplex":
        return ImagePath.rentalPreferencesImage4;
      case "Laneway / Coach":
        return ImagePath.rentalPreferencesImage5;
      case "Room":
        return ImagePath.rentalPreferencesImage6;
      default:
        return ImagePath.rentalPreferencesImage;
    }
  }
}
