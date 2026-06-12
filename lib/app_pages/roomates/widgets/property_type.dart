import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class PreferencesTypeSectionWidget extends StatelessWidget {
  const PreferencesTypeSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).roommatePropertyType,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        16.verticalSpace,
        SizedBox(
          height: 160.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildPropertyTypeCard(context, "Any"),
              12.horizontalSpace,
              _buildPropertyTypeCard(context, "Condominium"),
              12.horizontalSpace,
              _buildPropertyTypeCard(context, "Apartment Building"),
              12.horizontalSpace,
              _buildPropertyTypeCard(context, "Detached House"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyTypeCard(BuildContext context, String title) {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        bool isSelected = state.selectedPropertyTypes.contains(title);

        return GestureDetector(
          onTap:
              () => context.read<RoommateProfileCubit>().updatePropertyType(
                title,
              ),
          child: Container(
            width: 160.w,
            height: 160.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: isSelected ? AppColors.primaryColor : Colors.transparent,
                width: 2,
              ),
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
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          decoration: BoxDecoration(
                            color: AppColors.iconOverlayColor,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.textWhiteColor,
                                  ),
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
      case "Any":
        return ImagePath.rentalPreferencesImage8;
      case "Condominium":
        return ImagePath.rentalPreferencesImage7;
      case "Apartment Building":
        return ImagePath.rentalPreferencesImage;
      case "Detached House":
        return ImagePath.rentalPreferencesImage1;
      case "Semi-Detached House":
        return ImagePath.rentalPreferencesImage2;
      case "Townhouse":
        return ImagePath.rentalPreferencesImage3;
      case "Duplex / Triplex / Fourplex Unit":
        return ImagePath.rentalPreferencesImage4;
      case "Laneway/ Coach Home":
        return ImagePath.rentalPreferencesImage5;
      case "Room":
        return ImagePath.rentalPreferencesImage6;
      default:
        return ImagePath.rentalPreferencesImage;
    }
  }
}
