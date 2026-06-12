import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/pages/add_property/pin_your_property_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/app_toast.dart';
import 'package:revun/utils/image_path.dart';

class PropertyTypePage extends StatefulWidget {
  const PropertyTypePage({super.key});

  @override
  State<PropertyTypePage> createState() => _PropertyTypePageState();
}

class _PropertyTypePageState extends State<PropertyTypePage> {
  int? _selectedIndex;

  final List<PropertyTypeItem> _propertyTypes = [
    PropertyTypeItem(name: 'Full House', imagePath: ImagePath.fullHouse),
    PropertyTypeItem(name: 'Above Ground', imagePath: ImagePath.aboveGround),
    PropertyTypeItem(name: 'Basement', imagePath: ImagePath.basement),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyListAProperty,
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
                  _buildPropertyList(),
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
              text: AppLocalizations.of(context).addPropertyTypeTitlePrefix,
            ),
            TextSpan(
              text: AppLocalizations.of(context).addPropertyTypeTitleHighlight,
              style: AppTextStyleSU.semiBold24(
                AppColors.blueSegment,
                textHeight: 1.2, // 120% as per Figma
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyList() {
    return Column(
      children: List.generate(_propertyTypes.length, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index < _propertyTypes.length - 1 ? 24.h : 0),
          child: _buildPropertyCard(index),
        );
      }),
    );
  }

  Widget _buildPropertyCard(int index) {
    final propertyType = _propertyTypes[index];
    final isSelected = _selectedIndex == index;
    final localizedName = _localizedPropertyTypeName(propertyType.name);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        width: double.infinity,
        height: 164.h,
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
                top: 12.h,
                left: 12.w,
                child: _buildRadioButton(isSelected),
              ),
              // Bottom Label with Blur
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(isSelected ? 8.r : 8.r),
                    bottomRight: Radius.circular(isSelected ? 8.r : 8.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                    child: Container(
                      height: 36.h,
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      alignment: Alignment.centerLeft,
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Text(
                        localizedName,
                        style: isSelected
                            ? AppTextStyleSU.bold18(
                                Colors.white,
                                textHeight: 18 / 18,
                              )
                            : AppTextStyleSU.regular18(
                                Colors.white,
                                textHeight: 18 / 18,
                              ),
                        textAlign: TextAlign.left,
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

  String _localizedPropertyTypeName(String name) {
    final l10n = AppLocalizations.of(context);
    switch (name) {
      case 'Full House':
        return l10n.addPropertyTypeFullHouse;
      case 'Above Ground':
        return l10n.addPropertyTypeAboveGround;
      case 'Basement':
        return l10n.addPropertyTypeBasement;
      default:
        return name;
    }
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
                    // Navigate to Essential Info page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PinYourPropertyPage(),
                      ),
                    );
                  }
                : () {
                    ToastUtil.showToast(
                      AppLocalizations.of(context).addPropertyTypeSelectPrompt,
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
    const double progressPercent = 1; // 1% progress for this step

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

class PropertyTypeItem {
  final String name;
  final String imagePath;

  PropertyTypeItem({required this.name, required this.imagePath});
}
