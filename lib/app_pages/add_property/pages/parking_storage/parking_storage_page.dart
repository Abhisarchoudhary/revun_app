import 'dart:ui';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/app_pages/add_property/pages/rent_manage/rent_manage_page.dart';

class ParkingStoragePage extends StatefulWidget {
  /// When true, shows manual input fields (Enter Level + Parking spot) instead of dropdown
  /// Use for Room, Laneway/Coach, Condominium, and Apartment property types
  final bool showManualParkingInput;
  
  const ParkingStoragePage({super.key, this.showManualParkingInput = false});

  @override
  State<ParkingStoragePage> createState() => _ParkingStoragePageState();
}

class _ParkingStoragePageState extends State<ParkingStoragePage> {
  // Use the widget's showManualParkingInput to determine input type
  bool get _isParkingSpaceDropdown => !widget.showManualParkingInput;

  // Dropdown options - Parking Type
  final List<String> _parkingTypeOptions = [
    'Building Parking',
    'Garage Parking',
    'Garage & Outdoor',
    'Street parking',
    'Outdoor parking lot',
    'Full driveway & Garage',
    'Full driveway',
  ];

  // Logic lists - Start empty (0, 0)
  final List<Map<String, String>> _parkingRows = [];
  final List<Map<String, String>> _storageRows = [];

  // Counters
  int get _parkingCount => _parkingRows.length;
  int get _storageCount => _storageRows.length;

  void _updateParkingCount(int newCount) {
    setState(() {
      if (newCount > _parkingRows.length) {
        int diff = newCount - _parkingRows.length;
        for (int i = 0; i < diff; i++) {
          _parkingRows.add({'type': '', 'details': ''});
        }
      } else if (newCount < _parkingRows.length) {
        int diff = _parkingRows.length - newCount;
        for (int i = 0; i < diff; i++) {
          _parkingRows.removeLast();
        }
      }
    });
  }

  void _removeParkingRow(int index) {
    setState(() {
      _parkingRows.removeAt(index);
    });
  }

  void _updateStorageCount(int newCount) {
    setState(() {
      if (newCount > _storageRows.length) {
        int diff = newCount - _storageRows.length;
        for (int i = 0; i < diff; i++) {
          _storageRows.add({'type': '', 'details': ''});
        }
      } else if (newCount < _storageRows.length) {
        int diff = _storageRows.length - newCount;
        for (int i = 0; i < diff; i++) {
          _storageRows.removeLast();
        }
      }
    });
  }

  void _removeStorageRow(int index) {
    setState(() {
      _storageRows.removeAt(index);
    });
  }

  bool get _isFormValid {
    // Validation: Parking rows (if any) must be filled
    // if (_parkingRows.isEmpty) return false; // Removed to make optional

    // Check validation for all parking rows
    for (final row in _parkingRows) {
      if ((row['type']?.isEmpty ?? true) || (row['details']?.isEmpty ?? true)) {
        return false;
      }
    }

    // Optional: Check validation for storage rows if any exist
    for (final row in _storageRows) {
      if ((row['type']?.isEmpty ?? true) || (row['details']?.isEmpty ?? true)) {
        return false;
      }
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: "Essential Info",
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
          const TextSpan(text: "Parking & storage "),
          TextSpan(
            text: "info",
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
          child: Image.asset(
            ImagePath.parking,
            fit: BoxFit.cover,
          ),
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

              // Parking Section
              _buildSectionRow(
                iconPath: ImagePath.newParking,
                title: "Parking Spaces",
                count: _parkingCount,
                onAdd: () => _updateParkingCount(_parkingCount + 1),
                onRemove: () => _updateParkingCount(_parkingCount - 1),
              ),

              // Dynamic Parking Rows
              if (_parkingCount > 0) ...[
                8.verticalSpace,
                ...List.generate(_parkingRows.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 6.h),
                    child: _buildParkingRow(index),
                  );
                }),
              ],

              16.verticalSpace, // Reduced gap to match Figma

              // Storage Section
              _buildSectionRow(
                iconPath: ImagePath.newLocker,
                title: "Locker/Storage",
                count: _storageCount,
                onAdd: () => _updateStorageCount(_storageCount + 1),
                onRemove: () => _updateStorageCount(_storageCount - 1),
              ),

              // Dynamic Storage Rows
              if (_storageCount > 0) ...[
                8.verticalSpace,
                ...List.generate(_storageRows.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: _buildStorageRow(index),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelperText() {
    // CSS: font-size: 16px, line-height: 16px, color: #6A7282
    return Text(
      "You will add more details later.",
      style: AppTextStyleSU.regular16(
        const Color(0xFF6A7282),
        textHeight: 16 / 16,
      ),
    );
  }

  Widget _buildSectionRow({
    required String iconPath,
    required String title,
    required int count,
    required VoidCallback onAdd,
    required VoidCallback onRemove,
  }) {
    // CSS: Component layout - icon 40x40, text, counter 148x40
    return Row(
      children: [
        // Icon Container - CSS: 40x40, icon inside 32x32
        SizedBox(
          width: 40.w,
          height: 40.h,
          child: Center(
            child: Image.asset(
              iconPath,
              width: 32.w,
              height: 32.h,
            ),
          ),
        ),
        8.horizontalSpace, // gap: 8px from CSS

        // Title - CSS: font-size: 16px, color: #001D3D
        Expanded(
          child: Text(
            title,
            style: AppTextStyleSU.regular16(
              AppColors.primaryColor, // #001D3D
              textHeight: 16 / 16,
            ),
          ),
        ),

        // Counter Container - CSS: 148x40, border-radius: 8px
        Container(
          width: 148.w,
          height: 40.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            // No background/border as per CSS (transparent)
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Minus Button - CSS: 32x32, border-radius: 30px
              _buildCounterButton(
                icon: Icons.remove,
                isActive: count > 0,
                onTap: count > 0 ? onRemove : null,
              ),

              // Count - CSS: font-size: 14px, color: #001D3D
              Text(
                "$count",
                style: AppTextStyleSU.regular14(
                  AppColors.primaryColor,
                  textHeight: 22 / 14,
                ),
              ),

              // Plus Button - CSS: 32x32, border-radius: 30px
              _buildCounterButton(
                icon: Icons.add,
                isActive: true,
                onTap: onAdd,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCounterButton({
    required IconData icon,
    required bool isActive,
    VoidCallback? onTap,
  }) {
    // CSS: 32x32, border-radius: 30px (circle)
    // Active: #001D3D, Inactive: #99A1AF
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32.w,
        height: 32.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isActive
                ? AppColors.primaryColor // #001D3D
                : const Color(0xFF99A1AF),
            width: 1.5,
          ),
        ),
        child: Icon(
          icon,
          size: 18.r,
          color: isActive
              ? AppColors.primaryColor // #001D3D
              : const Color(0xFF99A1AF),
        ),
      ),
    );
  }

  Widget _buildParkingRow(int index) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: _isParkingSpaceDropdown
              ? _buildDropdownField(
                  hint: "Select option",
                  items: _parkingTypeOptions,
                  onChanged: (val) {
                    setState(() {
                      _parkingRows[index]['type'] = val ?? '';
                    });
                  },
                )
              : _buildTextField(
                  hint: "Enter Level",
                  onChanged: (val) {
                    setState(() {
                      _parkingRows[index]['type'] = val;
                    });
                  },
                ),
        ),
        8.horizontalSpace,
        Expanded(
          flex: 1,
          child: _buildTextField(
            hint: _isParkingSpaceDropdown ? "Enter details" : "Parking spot",
            onChanged: (val) {
              setState(() {
                _parkingRows[index]['details'] = val;
              });
            },
          ),
        ),
        8.horizontalSpace,
        Padding(
          padding: EdgeInsets.only(top: 12.h),
          child: GestureDetector(
            onTap: () => _removeParkingRow(index),
            child: Container(
              height: 24.h,
              width: 24.h,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(4.r),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.remove, color: Colors.white, size: 16.r),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStorageRow(int index) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: _buildDropdownField(
            hint: "Select option",
            items: const ["Locker", "Storage Unit"],
            onChanged: (val) {
              setState(() {
                _storageRows[index]['type'] = val ?? '';
              });
            },
          ),
        ),
        8.horizontalSpace,
        Expanded(
          flex: 1,
          child: _buildTextField(
            hint: "Enter details",
            onChanged: (val) {
              setState(() {
                _storageRows[index]['details'] = val;
              });
            },
          ),
        ),
        8.horizontalSpace,
        Padding(
          padding: EdgeInsets.only(top: 12.h),
          child: GestureDetector(
            onTap: () => _removeStorageRow(index),
            child: Container(
              height: 24.h,
              width: 24.h,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(4.r),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.remove, color: Colors.white, size: 16.r),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    // Figma CSS: border: 1px solid #F3F4F6, border-radius: 8px
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color: const Color(0xFFF3F4F6),
        width: 1,
      ),
    );

    // Figma CSS: height: 40px
    return SizedBox(
      height: 40.h,
      child: TextField(
        style: AppTextStyleSU.regular14(Colors.black),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyleSU.regular14(const Color(0xFF9CA3AF)),
          // Figma CSS: padding: 8px 8px 8px 16px
          contentPadding: EdgeInsets.only(left: 16.w, right: 8.w),
          filled: true,
          fillColor: Colors.white,
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: Color(0xFFF3F4F6)),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDropdownField({
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    // Figma CSS: border: 1px solid #F3F4F6, border-radius: 8px
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color: const Color(0xFFF3F4F6),
        width: 1,
      ),
    );

    // Figma CSS: height: 40px
    return SizedBox(
      height: 40.h,
      child: DropdownButtonFormField2<String>(
        isExpanded: true,
        decoration: InputDecoration(
          // Reduced padding to 40%
          contentPadding: EdgeInsets.only(left: 1.w, right: 1.w),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: Color(0xFFF3F4F6)),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        hint: Text(
          hint,
          style: AppTextStyleSU.regular14(const Color(0xFF9CA3AF)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        items: items
            .map((item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: AppTextStyleSU.regular14(Colors.black),
                  ),
                ))
            .toList(),
        onChanged: onChanged,
        selectedItemBuilder: (context) {
          return items.map((item) {
            return Text(
              item,
              style: AppTextStyleSU.regular14(Colors.black),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          }).toList();
        },
        buttonStyleData: ButtonStyleData(
          padding: EdgeInsets.zero,
        ),
        // Figma CSS: Trailing Icon 20x20px
        iconStyleData: IconStyleData(
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Color(0xFF001D3D),
          ),
          iconSize: 20.r,
        ),
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
          ),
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
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          // Button - CSS: height: 50px, border-radius: 16px
          AppCommonButtonContainer(
            text: "Next",
            height: 50.h,
            onPressed: _isFormValid
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RentManagePage(),
                      ),
                    );
                  }
                : () {},
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: _isFormValid
                ? AppColors.primaryColor
                : const Color(0xFFE5E7EB), // Disabled color
            textColor: _isFormValid
                ? Colors.white
                : const Color(0xFF9AA2B0), // Disabled text color
          ),
          12.verticalSpace,
          // Progress bar - CSS: gap: 5px, height: 4px
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // CSS: 6 segments, 56px each, 4px height, gap: 5px
    // border-radius: 4.75832px (use ~5)
    // Inactive: #E5E7EB, Active (first): #001D3D
    return Row(
      children: List.generate(6, (index) {
        final isActive = index == 0; // Only first segment active
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primaryColor // #001D3D
                  : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
