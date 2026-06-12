import 'dart:ui';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/add_property/pages/parking_storage/parking_storage_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/app_toast.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';

class EssentialInfoPage extends StatefulWidget {
  /// When true, passes isEditMode to ParkingStoragePage for Save+pop behavior
  final bool isEditMode;

  const EssentialInfoPage({super.key, this.isEditMode = false});

  @override
  State<EssentialInfoPage> createState() => _EssentialInfoPageState();
}

class _EssentialInfoPageState extends State<EssentialInfoPage> {
  String? _selectedBedrooms;
  String? _selectedBathrooms;
  final TextEditingController _squareFeetController = TextEditingController();
  final FocusNode _squareFeetFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  DateTime? _selectedDate;

  void _updateKeyboardVisibility() {
    final hasFocus = _squareFeetFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  final List<String> _bedroomOptions = [
    '1',
    '1 + Den',
    '2',
    '2 + Den',
    '3',
    '3 + Den',
    '4',
    '4 + Den',
    '5',
    '5 + Den',
    '6',
    '6 + Den',
    '7',
    '7 + Den',
    '8',
    '8 + Den',
    '9',
    '9 + Den',
    '10',
    '10 + Den',
  ];
  final List<String> _bathroomOptions = [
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

  bool get _isFormValid =>
      _selectedBedrooms != null &&
      _selectedBathrooms != null &&
      _squareFeetController.text.isNotEmpty &&
      _selectedDate != null;

  @override
  void initState() {
    super.initState();
    _squareFeetFocusNode.addListener(_updateKeyboardVisibility);
    if (widget.isEditMode) {
      // Pre-populate form fields from existing cubit state
      final state = context.read<AddPropertyCubit>().state;
      final data = state.essentialInfoData;
      if (data != null) {
        _selectedBedrooms = data.selectedNumberOfBedrooms;
        _selectedBathrooms = data.selectedNumberOfBathrooms;
        if (data.squareFeet != null) {
          _squareFeetController.text = data.squareFeet!;
        }
        _selectedDate = data.availableDate;
      }
    }
  }

  @override
  void dispose() {
    _squareFeetController.dispose();
    _squareFeetFocusNode.removeListener(_updateKeyboardVisibility);
    _squareFeetFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyEssentialInfo,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Section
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
                      // Hero Image with overlapping form
                      _buildHeroWithForm(),
                    ],
                  ),
                ),
              ),
              _buildBottomSection(),
            ],
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_squareFeetFocusNode]),
            ),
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
            TextSpan(text: AppLocalizations.of(context).addPropertyBasicInfoOf),
            TextSpan(
              text: AppLocalizations.of(context).addPropertyProperty,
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

  Widget _buildHeroWithForm() {
    return Stack(
      children: [
        // Hero Image
        Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 200.h,
              child: Image.asset(ImagePath.bedroomBasicInfo, fit: BoxFit.cover),
            ),
            // Spacer for form section
            SizedBox(height: 280.h),
          ],
        ),
        // Frosted glass form section overlapping the image
        Positioned(top: 160.h, left: 0, right: 0, child: _buildFormSection()),
      ],
    );
  }

  Widget _buildFormSection() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).addPropertyAddMoreDetailsLater,
                style: AppTextStyleSU.regular16(
                  const Color(0xFF6A7282),
                  textHeight: 16 / 16,
                ),
              ),
              24.verticalSpace,
              // Bedrooms
              _buildFormField(
                iconPath: ImagePath.unitBedIcon,
                label: AppLocalizations.of(context).addPropertyBedrooms,
                child: _buildDropdown(
                  value: _selectedBedrooms,
                  hint: AppLocalizations.of(context).addPropertySelect,
                  items: _bedroomOptions,
                  onChanged: (value) {
                    setState(() {
                      _selectedBedrooms = value;
                    });
                  },
                ),
              ),
              16.verticalSpace,
              // Bathrooms
              _buildFormField(
                iconPath: ImagePath.unitBathroomIcon,
                label: AppLocalizations.of(context).addPropertyBathrooms,
                child: _buildDropdown(
                  value: _selectedBathrooms,
                  hint: AppLocalizations.of(context).addPropertySelect,
                  items: _bathroomOptions,
                  onChanged: (value) {
                    setState(() {
                      _selectedBathrooms = value;
                    });
                  },
                ),
              ),
              16.verticalSpace,
              // Square Feet
              _buildFormField(
                iconPath: ImagePath.squareFeetIcon,
                label: AppLocalizations.of(context).addPropertySquareFeet,
                child: _buildTextField(
                  controller: _squareFeetController,
                  focusNode: _squareFeetFocusNode,
                  textInputAction: TextInputAction.done,
                  hint: AppLocalizations.of(context).addPropertyEnter,
                  suffix: AppLocalizations.of(context).addPropertySqft,
                  keyboardType: TextInputType.number,
                ),
              ),
              16.verticalSpace,
              // Available Date
              _buildFormField(
                iconPath: ImagePath.availableDateIcon,
                label: AppLocalizations.of(context).addPropertyAvailableDate,
                child: _buildDatePicker(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required String iconPath,
    required String label,
    required Widget child,
  }) {
    return Row(
      children: [
        SizedBox(
          height: 40.h,
          width: 40.w,
          child: Center(
            child: SvgIcon(assetPath: iconPath, height: 32.h, width: 32.w),
          ),
        ),
        12.horizontalSpace,
        SizedBox(
          width: 100.w, // Increased to fit "Available Date"
          child: Text(
            label,
            style: AppTextStyleSU.regular16(
              AppColors.primaryColor,
              textHeight: 26 / 16,
            ),
          ),
        ),
        16.horizontalSpace, // Space between label and input
        Expanded(child: child),
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    // Shared border style for consistency
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: const Color(0xFFF3F4F6), width: 1.5),
    );

    // Focused border style - keep same color to avoid "weird blue border"
    var focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(
        color: const Color(0xFFF3F4F6), // Keep same as enabled
        width: 1.5,
      ),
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
            child: SvgIcon(assetPath: ImagePath.downArrowIcon),
          ),
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 10.h),
          border: border,
          enabledBorder: border,
          focusedBorder: focusedBorder,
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
            items.map((item) {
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    String? suffix,
    TextInputType? keyboardType,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
  }) {
    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: textInputAction,
              keyboardType: keyboardType,
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
                textHeight: 16 / 16,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                hintText: hint,
                hintStyle: AppTextStyleSU.regular16(
                  const Color(0xFF9AA2B0),
                  textHeight: 16 / 16,
                ),
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
            ),
          ),
          if (suffix != null)
            Text(
              suffix,
              style: AppTextStyleSU.regular14(
                const Color(0xFF6A7282),
                textHeight: 16 / 14,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate:
              _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
          firstDate: DateTime.now().add(
            const Duration(days: 1),
          ), // Only future dates, not today
          lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: AppColors.primaryColor,
                  onPrimary: Colors.white,
                  surface: Colors.white,
                  onSurface: AppColors.primaryColor,
                ),
              ),
              child: child!,
            );
          },
        );
        if (date != null) {
          setState(() {
            _selectedDate = date;
          });
        }
      },
      child: Container(
        height: 50.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _selectedDate != null
                    ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
                    : AppLocalizations.of(context).addPropertyChooseDate,
                style: AppTextStyleSU.regular16(
                  _selectedDate != null
                      ? AppColors.primaryColor
                      : const Color(0xFF9AA2B0),
                  textHeight: 16 / 16,
                ),
              ),
            ),
            SvgIcon(
              assetPath: ImagePath.calenderIcon,
              height: 20.w,
              width: 20.w,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          AppCommonButtonContainer(
            text:
                widget.isEditMode
                    ? AppLocalizations.of(context).save
                    : AppLocalizations.of(context).next,
            height: 50.h,
            onPressed:
                _isFormValid
                    ? () {
                      context.read<AddPropertyCubit>().saveEssentialInfo(
                        selectedNumberOfBedrooms: _selectedBedrooms,
                        selectedNumberOfBathrooms: _selectedBathrooms,
                        squareFeet: _squareFeetController.text,
                        availableDate: _selectedDate,
                      );
                      // Check if property type requires manual parking input
                      final cubit = context.read<AddPropertyCubit>();
                      final propertyType =
                          cubit.state.selectedPropertyType?.displayName ?? '';
                      final showManualParkingInput =
                          propertyType == 'Room' ||
                          propertyType.contains('Laneway') ||
                          propertyType.contains('Coach') ||
                          propertyType == 'Condominium' ||
                          propertyType.contains('Apartment');
                      // Always navigate to ParkingStoragePage as it is part of Essential Info
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => ParkingStoragePage(
                                showManualParkingInput: showManualParkingInput,
                                isEditMode: widget.isEditMode,
                              ),
                        ),
                      );
                    }
                    : () {
                      ToastUtil.showToast(
                        AppLocalizations.of(context).addPropertyPleaseFillAllFields,
                        type: ToastType.info,
                      );
                    },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor:
                _isFormValid ? AppColors.primaryColor : const Color(0xFFE5E7EB),
            textColor: _isFormValid ? Colors.white : const Color(0xFF9AA2B0),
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
    // CSS: 5 segments, 56px each, 4px height, gap: 5px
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
