import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart' show PropertyType;
import 'package:revun/app_pages/add_property/pages/add_property/pin_your_property_page.dart';
import 'package:revun/app_pages/add_property/pages/property_type/property_type_page.dart';
import 'package:revun/app_pages/add_property/pages/room_property_type/room_property_type_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/app_toast.dart';
import 'package:revun/utils/image_path.dart';

class PropertyCategoryPage extends StatefulWidget {
  const PropertyCategoryPage({super.key});

  @override
  State<PropertyCategoryPage> createState() => _PropertyCategoryPageState();
}

class _PropertyCategoryPageState extends State<PropertyCategoryPage> {
  int? _selectedIndex;

  final List<PropertyCategory> _propertyTypes = [
    PropertyCategory(name: 'Room', imagePath: ImagePath.room),
    PropertyCategory(name: 'Condominium', imagePath: ImagePath.condominium),
    PropertyCategory(name: 'Apartment', imagePath: ImagePath.apartment),
    PropertyCategory(name: 'Detached', imagePath: ImagePath.detachedHouse),
    PropertyCategory(name: 'Semi-Detached', imagePath: ImagePath.semiDetachedHouse),
    PropertyCategory(name: 'Townhouse', imagePath: ImagePath.townHouse),
    PropertyCategory(name: 'Triplex / Fourplex', imagePath: ImagePath.fourPlexUnit),
    PropertyCategory(name: 'Laneway / Coach', imagePath: ImagePath.coachHome),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyCategoryListAProperty,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                _buildTitleSection(),
                24.verticalSpace,
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPropertyGrid(),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Align(
      alignment: Alignment.centerLeft,
      child: RichText(
        text: TextSpan(
          style: AppTextStyleSU.semiBold24(
            AppColors.primaryColor,
            textHeight: 1.2, // 120% as per Figma
          ),
          children: [
            TextSpan(
              text:
                  AppLocalizations.of(context).addPropertyCategoryWhatProperty,
            ),
            TextSpan(
              text: AppLocalizations.of(context).addPropertyCategoryListingWord,
              style: AppTextStyleSU.semiBold24(
                AppColors.blueSegment,
                textHeight: 1.2, // 120% as per Figma
              ),
            ),
            TextSpan(
              text: AppLocalizations.of(context).addPropertyCategoryQuestionMark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyGrid() {
    return Wrap(
      spacing: 15.w,
      runSpacing: 24.h,
      children: List.generate(_propertyTypes.length, (index) {
        return _buildPropertyCard(index);
      }),
    );
  }

  Widget _buildPropertyCard(int index) {
    final propertyType = _propertyTypes[index];
    final isSelected = _selectedIndex == index;
    final cardWidth = (MediaQuery.of(context).size.width - 32.w - 15.w) / 2;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        width: cardWidth,
        height: 160.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: isSelected
              ? Border.all(color: AppColors.primaryColor, width: 3)
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isSelected ? 13.r : 16.r),
          child: Stack(
            children: [
              // Background Image
              Positioned.fill(
                child: Image.asset(
                  propertyType.imagePath,
                  fit: BoxFit.cover,
                ),
              ),
              // Radio Button
              Positioned(
                top: 10.h,
                left: 10.w,
                child: _buildRadioButton(isSelected),
              ),
              // Bottom Label with Blur
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(isSelected ? 10.r : 13.r),
                    bottomRight: Radius.circular(isSelected ? 10.r : 13.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                    child: Container(
                      height: 36.h,
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      child: Text(
                        propertyType.name,
                        style: isSelected
                            ? AppTextStyleSU.bold16(
                                Colors.white,
                                textHeight: 18 / 16,
                              )
                            : AppTextStyleSU.regular16(
                                Colors.white,
                                textHeight: 18 / 16,
                              ),
                        textAlign: TextAlign.center,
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

  Widget _buildRadioButton(bool isSelected) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          width: 24.w,
          height: 24.h,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.24),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 21.w,
              height: 21.h,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryColor,
                  width: 1,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12.w,
                        height: 12.h,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    final isValid = _selectedIndex != null;
    
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).next,
            height: 50.h,
            onPressed: isValid
                ? () {
                    final selectedPropertyName = _propertyTypes[_selectedIndex!].name;
                    
                    // Map local property name to PropertyType enum and save to cubit
                    PropertyType? propertyTypeEnum;
                    switch (selectedPropertyName) {
                      case 'Room':
                        propertyTypeEnum = PropertyType.room;
                        break;
                      case 'Condominium':
                        propertyTypeEnum = PropertyType.condominium;
                        break;
                      case 'Apartment':
                        propertyTypeEnum = PropertyType.apartment;
                        break;
                      case 'Detached':
                        propertyTypeEnum = PropertyType.detachedHouse;
                        break;
                      case 'Semi-Detached':
                        propertyTypeEnum = PropertyType.semiDetachedHome;
                        break;
                      case 'Townhouse':
                        propertyTypeEnum = PropertyType.townhouse;
                        break;
                      case 'Triplex / Fourplex':
                        propertyTypeEnum = PropertyType.fourplex;
                        break;
                      case 'Laneway / Coach':
                        propertyTypeEnum = PropertyType.coachHome;
                        break;
                    }
                    
                    // Save to cubit state
                    if (propertyTypeEnum != null) {
                      context.read<AddPropertyCubit>().selectPropertyType(
                        selectedPropertyType: propertyTypeEnum,
                      );
                    }
                    
                    // Conditional navigation based on selected property type
                    if (selectedPropertyName == 'Room') {
                      // Room -> Navigate to Room Property Type page
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RoomPropertyTypePage(),
                        ),
                      );
                    } else if (selectedPropertyName == 'Detached' ||
                               selectedPropertyName == 'Semi-Detached' ||
                               selectedPropertyName == 'Townhouse' ||
                               selectedPropertyName == 'Triplex / Fourplex') {
                      // House types -> Navigate to Property Type page
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PropertyTypePage(),
                        ),
                      );
                    } else {
                      // Laneway/Coach, Condominium, Apartment -> Navigate to Pin Your Property (map) page with unit number field
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PinYourPropertyPage(showUnitNumberField: true),
                        ),
                      );
                    }
                  }
                : () {
                    ToastUtil.showToast(
                      AppLocalizations.of(
                        context,
                      ).addPropertyCategorySelectCategoryError,
                      type: ToastType.info,
                    );
                  },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: isValid
                ? AppColors.primaryColor
                : const Color(0xFFE5E7EB),
            textColor: isValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          12.verticalSpace,
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    const double progressPercent = 1; // ~5% progress for this step

    return Row(
      children: List.generate(5, (index) {
        final isFirstSegment = index == 0;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
            child: isFirstSegment
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: constraints.maxWidth * progressPercent,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(4.75.r),
                          ),
                        ),
                      );
                    },
                  )
                : null,
          ),
        );
      }),
    );
  }
}

class PropertyCategory {
  final String name;
  final String imagePath;

  PropertyCategory({required this.name, required this.imagePath});
}
