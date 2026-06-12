import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/confirm_payment/confirm_payment_page.dart';
import 'package:revun/app_pages/add_property/pages/schedule_tour/schedule_tour_page.dart';
import 'package:revun/app_pages/add_property/pages/pick_date_time/pick_date_time_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class OwnerAvailablePage extends StatefulWidget {
  final AssessmentType assessmentType;
  final DateTime selectedDate;
  final String selectedTime;

  const OwnerAvailablePage({
    super.key,
    required this.assessmentType,
    required this.selectedDate,
    required this.selectedTime,
  });

  @override
  State<OwnerAvailablePage> createState() => _OwnerAvailablePageState();
}

class _OwnerAvailablePageState extends State<OwnerAvailablePage> {
  // Owner presence selection: null = not selected, true = Yes, false = No
  bool? _ownerPresent;

  // Key location options
  final List<String> _keyLocationOptions = [
    'Lockbox',
    'Door Code',
    'Front desk',
  ];
  String? _selectedKeyLocation;

  // Door code input
  final TextEditingController _doorCodeController = TextEditingController();
  final FocusNode _doorCodeFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _doorCodeFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _doorCodeFocusNode.addListener(_updateKeyboardVisibility);
  }

  String _appBarTitle(BuildContext context) {
    return widget.assessmentType == AssessmentType.tenantPlacement
        ? AppLocalizations.of(context).ownerAvailableTenantPlacement
        : AppLocalizations.of(context).ownerAvailablePropertyAssessment;
  }

  bool get _isFormValid {
    if (_ownerPresent == null) return false;
    if (_ownerPresent == true) return true;
    // If owner not present, need key location
    if (_selectedKeyLocation == null) return false;
    // If lockbox or door code selected, need the code
    if (_selectedKeyLocation == 'Lockbox' || _selectedKeyLocation == 'Door Code') {
      return _doorCodeController.text.isNotEmpty;
    }
    return true;
  }

  @override
  void dispose() {
    _doorCodeController.dispose();
    _doorCodeFocusNode.removeListener(_updateKeyboardVisibility);
    _doorCodeFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: _appBarTitle(context),
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        24.verticalSpace,
                        // Title
                        _buildTitleSection(),
                        24.verticalSpace,
                        // Yes/No Dropdown
                        _buildOwnerPresentDropdown(),
                        // Property Keys Location (only if No is selected)
                        if (_ownerPresent == false) ...[
                          32.verticalSpace,
                          _buildKeyLocationSection(),
                        ],
                        24.verticalSpace,
                      ],
                    ),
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
              child: KeyboardToolbar(focusNodes: [_doorCodeFocusNode]),
            ),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 1.2,
        ),
        children: [
          TextSpan(
            text: AppLocalizations.of(context).ownerAvailableTitlePrefix,
          ),
          TextSpan(
            text: AppLocalizations.of(context).ownerAvailableTitleHighlight,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5),
              textHeight: 1.2,
            ),
          ),
          TextSpan(
            text: AppLocalizations.of(context).ownerAvailableTitleSuffix,
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerPresentDropdown() {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0xFFF3F4F6),
          width: 1.5,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<bool>(
          isExpanded: true,
          hint: Text(
            AppLocalizations.of(context).ownerAvailableSelectHint,
            style: AppTextStyleSU.regular16(
              const Color(0xFF9AA2B0),
            ),
          ),
          value: _ownerPresent,
          items: [
            DropdownMenuItem<bool>(
              value: true,
              child: Text(
                AppLocalizations.of(context).yes,
                style: AppTextStyleSU.regular16(AppColors.primaryColor),
              ),
            ),
            DropdownMenuItem<bool>(
              value: false,
              child: Text(
                AppLocalizations.of(context).no,
                style: AppTextStyleSU.regular16(AppColors.primaryColor),
              ),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _ownerPresent = value;
              // Reset key location if switching to Yes
              if (value == true) {
                _selectedKeyLocation = null;
                _doorCodeController.clear();
              }
            });
          },
          buttonStyleData: ButtonStyleData(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
          ),
          iconStyleData: IconStyleData(
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.primaryColor,
            ),
          ),
          dropdownStyleData: DropdownStyleData(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeyLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).ownerAvailableKeysLocationHeader,
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
            textHeight: 1.0,
          ),
        ),
        16.verticalSpace,
        // Keys Location Row
        _buildKeyLocationRow(),
        // Door Code Row (only if Lockbox or Door Code selected)
        if (_selectedKeyLocation == 'Lockbox' || _selectedKeyLocation == 'Door Code') ...[
          16.verticalSpace,
          _buildDoorCodeRow(),
        ],
      ],
    );
  }

  Widget _buildKeyLocationRow() {
    return Row(
      children: [
        // Icon + Label
        SvgIcon(
          assetPath: ImagePath.solarKeyLinear,
          width: 24.w,
          height: 24.h,
          color: AppColors.primaryColor,
        ),
        12.horizontalSpace,
        Text(
          AppLocalizations.of(context).ownerAvailableKeysLocationLabel,
          style: AppTextStyleSU.regular16(
            AppColors.primaryColor,
          ),
        ),
        const Spacer(),
        // Dropdown
        Container(
          width: 170.w,
          height: 44.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: const Color(0xFFF3F4F6),
              width: 1.5,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              isExpanded: true,
              hint: Text(
                AppLocalizations.of(context).ownerAvailableSelectHint,
                style: AppTextStyleSU.regular14(
                  const Color(0xFF9AA2B0),
                ),
              ),
              value: _selectedKeyLocation,
              items: _keyLocationOptions.map((option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(
                    option,
                    style: AppTextStyleSU.regular14(AppColors.primaryColor),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedKeyLocation = value;
                  // Clear door code if switching to Front desk
                  if (value == 'Front desk') {
                    _doorCodeController.clear();
                  }
                });
              },
              buttonStyleData: ButtonStyleData(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
              ),
              iconStyleData: IconStyleData(
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
              ),
              dropdownStyleData: DropdownStyleData(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDoorCodeRow() {
    return Row(
      children: [
        // Icon + Label
        SvgIcon(
          assetPath: ImagePath.solarGroup,
          width: 24.w,
          height: 24.h,
          color: AppColors.primaryColor,
        ),
        12.horizontalSpace,
        Text(
          AppLocalizations.of(context).ownerAvailableDoorCodeLabel,
          style: AppTextStyleSU.regular16(
            AppColors.primaryColor,
          ),
        ),
        const Spacer(),
        // Text Input
        Container(
          width: 170.w,
          height: 44.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: const Color(0xFFF3F4F6),
              width: 1.5,
            ),
          ),
          child: TextField(
            controller: _doorCodeController,
            focusNode: _doorCodeFocusNode,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.left,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
              hintText: '1234',
              hintStyle: AppTextStyleSU.regular14(const Color(0xFF9AA2B0)),
            ),
            style: AppTextStyleSU.regular14(AppColors.primaryColor),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: AppCommonButtonContainer(
        text: AppLocalizations.of(context).save,
        height: 50.h,
        onPressed: () {
          if (_isFormValid) {
            // Build full address from cubit state
            final cubit = context.read<AddPropertyCubit>();
            final data = cubit.state.addPropertyData;
            String? locationAddress;
            if (data != null) {
              final parts = <String>[
                if (data.streetAddress != null && data.streetAddress!.isNotEmpty) data.streetAddress!,
                if (data.city != null && data.city!.isNotEmpty) data.city!,
                if (data.province != null && data.province!.isNotEmpty) data.province!,
                if (data.postalCode != null && data.postalCode!.isNotEmpty) data.postalCode!,
                if (data.country != null && data.country!.isNotEmpty) data.country!,
              ];
              if (parts.isNotEmpty) {
                locationAddress = parts.join(', ');
              }
            }
            
            // Navigate based on assessment type
            if (widget.assessmentType == AssessmentType.tenantPlacement) {
              // Tenant Placement -> Confirm Payment page
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ConfirmPaymentPage(
                    assessmentType: widget.assessmentType,
                    selectedDate: widget.selectedDate,
                    selectedTime: widget.selectedTime,
                    ownerPresent: _ownerPresent!,
                    keyLocation: _selectedKeyLocation,
                    doorCode: _doorCodeController.text,
                    locationAddress: locationAddress,
                  ),
                ),
              );
            } else {
              // Property Assessment -> Schedule Tour page directly
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ScheduleTourPage(
                    assessmentType: widget.assessmentType,
                    selectedDate: widget.selectedDate,
                    selectedTime: widget.selectedTime,
                    ownerPresent: _ownerPresent!,
                    keyLocation: _selectedKeyLocation,
                    doorCode: _doorCodeController.text,
                    locationAddress: locationAddress,
                  ),
                ),
              );
            }
          }
        },
        borderRadius: BorderRadius.circular(16.r),
        borderColor: Colors.transparent,
        backgroundColor:
            _isFormValid ? AppColors.primaryColor : const Color(0xFFE5E7EB),
        textColor: _isFormValid ? Colors.white : const Color(0xFF9AA2B0),
      ),
    );
  }
}
