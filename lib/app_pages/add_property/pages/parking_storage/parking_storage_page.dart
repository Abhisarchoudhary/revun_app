import 'dart:ui';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/listing_option/listing_option_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class ParkingStoragePage extends StatefulWidget {
  /// When true, shows manual input fields (Enter Level + Parking spot) instead of dropdown
  /// Use for Room, Laneway/Coach, Condominium, and Apartment property types
  final bool showManualParkingInput;

  /// When true, shows "Save" button and pops back instead of continuing flow
  final bool isEditMode;

  const ParkingStoragePage({
    super.key,
    this.showManualParkingInput = false,
    this.isEditMode = false,
  });

  @override
  State<ParkingStoragePage> createState() => _ParkingStoragePageState();
}

class _ParkingStoragePageState extends State<ParkingStoragePage> {
  // Dropdown options for parking spaces and locker/storage (0–10)
  final List<String> _countOptions = [
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
  ];

  // Selected dropdown values
  String? _selectedParkingSpaces;
  String? _selectedLockerStorage;

  bool get _isFormValid {
    // Both dropdowns must have a selection
    return _selectedParkingSpaces != null && _selectedLockerStorage != null;
  }

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode) {
      // Pre-populate from cubit state
      final state = context.read<AddPropertyCubit>().state;
      final data = state.essentialInfoData;
      if (data != null) {
        _selectedParkingSpaces = data.selectedNumberOfParking;
        _selectedLockerStorage = data.selectedNumberOfLocker;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyEssentialInfoTitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Section - matches CSS top: 132px relative positioning
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        24.verticalSpace, // Match other pages
                        _buildTitleSection(),
                        24.verticalSpace, // Match other pages
                      ],
                    ),
                  ),
                  // Image + Form Stack
                  _buildImageAndForm(),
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
    // Figma: font-size: 24px, line-height: 120%
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor, // #001D3D
          textHeight: 1.2, // 120% as per Figma
        ),
        children: [
          TextSpan(
            text: AppLocalizations.of(
              context,
            ).addPropertyParkingStorageHeadingPrefix,
          ),
          TextSpan(
            text: AppLocalizations.of(
              context,
            ).addPropertyParkingStorageHeadingHighlight,
            style: AppTextStyleSU.semiBold24(
              AppColors.blueSegment, // Blue color for "info"
              textHeight: 1.2, // 120% as per Figma
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageAndForm() {
    // CSS: Image 200px height, Form has margin: -40px 0px (overlap)
    return Column(
      children: [
        // Image Section - CSS: height: 200px
        SizedBox(
          width: double.infinity,
          height: 200.h,
          child: Image.asset(ImagePath.parking, fit: BoxFit.cover),
        ),
        // Form Section with -40px overlap (using Transform)
        Transform.translate(
          offset: Offset(0, -40.h),
          child: _buildFormSection(),
        ),
      ],
    );
  }

  Widget _buildFormSection() {
    // CSS: background: rgba(255, 255, 255, 0.8), backdrop-filter: blur(7.5px)
    // padding: 16px, gap: 24px, NO border-radius
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.8), // rgba(255,255,255,0.8)
            // NO border-radius as per CSS
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHelperText(),
              24.verticalSpace, // gap: 24px
              // Parking Section - Figma: dropdown "Select" with options 1–10
              _buildFormField(
                iconPath: ImagePath.unitParkingIcon,
                label: AppLocalizations.of(context).addPropertyParkingSpaces,
                child: _buildCountDropdown(
                  value: _selectedParkingSpaces,
                  hint: AppLocalizations.of(context).addPropertySelectHint,
                  onChanged: (val) {
                    setState(() {
                      _selectedParkingSpaces = val;
                    });
                    context.read<AddPropertyCubit>().selectNumberOfParking(val);
                  },
                ),
              ),

              16.verticalSpace,

              // Storage Section - Figma: dropdown "Select" with options 1–10
              _buildFormField(
                iconPath: ImagePath.unitLockerIcon,
                label: AppLocalizations.of(context).addPropertyLockerStorage,
                child: _buildCountDropdown(
                  value: _selectedLockerStorage,
                  hint: AppLocalizations.of(context).addPropertySelectHint,
                  onChanged: (val) {
                    setState(() {
                      _selectedLockerStorage = val;
                    });
                    context.read<AddPropertyCubit>().selectNumberOfLocker(val);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelperText() {
    // CSS: font-size: 16px, line-height: 16px, color: #6A7282
    return Text(
      AppLocalizations.of(context).addPropertyAddDetailsLaterHelper,
      style: AppTextStyleSU.regular16(
        const Color(0xFF6A7282),
        textHeight: 16 / 16,
      ),
    );
  }

  /// Form field layout matching Essential Info page pattern
  /// Icon (40×40) | Label | Child widget (dropdown)
  Widget _buildFormField({
    required String iconPath,
    required String label,
    required Widget child,
  }) {
    return Row(
      children: [
        // Icon Container - 40x40, icon inside 32x32
        SizedBox(
          width: 40.w,
          height: 40.h,
          child: Center(
            child: SvgIcon(assetPath: iconPath, width: 32.w, height: 32.h),
          ),
        ),
        12.horizontalSpace,

        // Label
        SizedBox(
          width: 120.w,
          child: Text(
            label,
            style: AppTextStyleSU.regular16(
              AppColors.primaryColor, // #001D3D
              textHeight: 26 / 16,
            ),
          ),
        ),
        16.horizontalSpace,

        // Dropdown
        Expanded(child: child),
      ],
    );
  }

  /// Dropdown matching Figma design — "Select" hint, options 1–10, down arrow icon
  Widget _buildCountDropdown({
    required String? value,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: const Color(0xFFF3F4F6), width: 1.5),
    );

    return SizedBox(
      height: 50.h,
      child: DropdownButtonFormField2<String>(
        isExpanded: true,
        value: value,
        iconStyleData: IconStyleData(
          icon: Container(
            margin: EdgeInsets.only(right: 16.w),
            width: 12.w,
            child: Icon(
              Icons.keyboard_arrow_down,
              color: const Color(0xFF001D3D),
              size: 20.r,
            ),
          ),
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 10.h),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        hint: Text(
          hint,
          style: AppTextStyleSU.regular16(
            const Color(0xFF9AA2B0),
            textHeight: 16 / 16,
          ),
        ),
        items:
            _countOptions.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryColor,
                    textHeight: 16 / 16,
                  ),
                ),
              );
            }).toList(),
        onChanged: onChanged,
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15.r),
            color: Colors.white,
          ),
        ),
        menuItemStyleData: MenuItemStyleData(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    // CSS: height: 110px, background: #FFFFFF
    // Button: 50px height, border-radius: 16px
    // Disabled: background #E5E7EB, text #9AA2B0
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          // Button - CSS: height: 50px, border-radius: 16px
          AppCommonButtonContainer(
            text: widget.isEditMode
                ? AppLocalizations.of(context).save
                : AppLocalizations.of(context).next,
            height: 50.h,
            onPressed:
                _isFormValid
                    ? () async {
                      if (widget.isEditMode) {
                        final success =
                            await context
                                .read<AddPropertyCubit>()
                                .submitFullProperty();
                        if (success && context.mounted) {
                          // Pop back to EditPropertyDetailsPage (2 pages: EssentialInfo + ParkingStorage)
                          Navigator.of(context).popUntil((route) {
                            // Pop until we reach the EditPropertyDetailsPage
                            return route.isFirst ||
                                route.settings.name ==
                                    'EditPropertyDetailsPage';
                          });
                        }
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ListingOptionPage(),
                          ),
                        );
                      }
                    }
                    : () {},
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor:
                _isFormValid
                    ? AppColors.primaryColor
                    : const Color(0xFFE5E7EB), // Disabled color
            textColor:
                _isFormValid
                    ? Colors.white
                    : const Color(0xFF9AA2B0), // Disabled text color
          ),
          if (!widget.isEditMode) ...[
            12.verticalSpace,
            _buildProgressBar(),
            16.verticalSpace,
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // CSS: 6 segments, 56px each, 4px height, gap: 5px
    // border-radius: 4.75832px (use ~5)
    // Inactive: #E5E7EB, Active (first): #001D3D
    return Row(
      children: List.generate(5, (index) {
        final isActive = index < 2; // First 2 segments active
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
            decoration: BoxDecoration(
              color:
                  isActive
                      ? AppColors
                          .primaryColor // #001D3D
                      : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
