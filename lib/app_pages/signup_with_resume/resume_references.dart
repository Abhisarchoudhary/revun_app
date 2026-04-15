import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/common_dropdown.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class ResumeReferences extends StatefulWidget {
  const ResumeReferences({super.key});

  @override
  State<ResumeReferences> createState() => _ResumeReferencesState();
}

class _ResumeReferencesState extends State<ResumeReferences> {
  final ValueNotifier<String> _firstName = ValueNotifier('');
  final ValueNotifier<String> _lastName = ValueNotifier('');
  final ValueNotifier<String> _email = ValueNotifier('');
  final ValueNotifier<String?> _relationship = ValueNotifier(null);
  final ValueNotifier<String?> _timeKnown = ValueNotifier(null);

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  static const List<String> _relationships = [
    'Friend',
    'Colleague',
    'Manager',
    'Family',
    'Landlord',
    'Other',
  ];

  static const List<String> _timeKnownOptions = [
    'Less than 1 Year',
    '1–2 Years',
    '2–3 Years',
    '3–5 Years',
    '5+ Years',
  ];

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _relationship.dispose();
    _timeKnown.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _isFormValid() {
    return _firstName.value.isNotEmpty && _lastName.value.isNotEmpty;
  }

  void _onNext() {
    if (!_isFormValid()) return;
    Navigator.pushNamed(context, AppRoutes.resumeVehicles);
  }

  void _onSkip() {
    Navigator.pushNamed(context, AppRoutes.resumeVehicles);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40.h,
        titleText: 'References',
        onSkip: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.resumeJobBoard, (route) => false),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  20.verticalSpace,
                  _buildTextField(
                    label: 'First name',
                    hint: 'Enter first name',
                    controller: _firstNameController,
                    notifier: _firstName,
                  ),
                  16.verticalSpace,
                  _buildTextField(
                    label: 'Last name',
                    hint: 'Enter last name',
                    controller: _lastNameController,
                    notifier: _lastName,
                  ),
                  24.verticalSpace,
                  _buildTextField(
                    label: 'Email',
                    hint: 'Enter email',
                    controller: _emailController,
                    notifier: _email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  24.verticalSpace,
                  _buildPhoneField(),
                  24.verticalSpace,
                  _buildDropdownField(
                    label: 'Relationship',
                    hint: 'Select',
                    notifier: _relationship,
                    options: _relationships,
                  ),
                  24.verticalSpace,
                  _buildDropdownField(
                    label: 'Time known',
                    hint: 'Select',
                    notifier: _timeKnown,
                    options: _timeKnownOptions,
                  ),
                  32.verticalSpace,
                ],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
      child: Text(
        text,
        style: AppTextStyleSU.regular16(
          AppColors.secondaryText,
        ).copyWith(letterSpacing: 0.32),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required ValueNotifier<String> notifier,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.fieldBorderColor,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            onChanged: (val) => notifier.value = val,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Phone number'),
        IntlPhoneField(
          controller: _phoneController,
          inputFormatters: [phoneMaskFormatter],
          pickerDialogStyle: PickerDialogStyle(
            backgroundColor: AppColors.textWhiteColor,
            countryCodeStyle: AppTextStyleSU.regular16(AppColors.primaryText),
            countryNameStyle: AppTextStyleSU.regular16(AppColors.primaryText),
            listTileDivider: Container(),
            listTilePadding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 10,
            ),
            searchFieldCursorColor: AppColors.primaryColor,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            searchFieldInputDecoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.fieldBorderColor),
              ),
              hintText: 'Search',
              hintStyle: AppTextStyleSU.regular18(
                AppColors.primaryText.withValues(alpha: 0.3),
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 16.0, bottom: 2),
                child: SvgIcon(
                  assetPath: ImagePath.searchGreyIcon,
                  height: 16.h,
                  width: 16.w,
                ),
              ),
              prefixIconConstraints: BoxConstraints(
                maxWidth: 42,
                minWidth: 38,
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.fieldBorderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.fieldBorderColor),
              ),
            ),
          ),
          disableLengthCheck: true,
          showDropdownIcon: false,
          flagsButtonPadding: EdgeInsets.only(left: 8.w),
          dropdownTextStyle: AppTextStyleSU.regular18(AppColors.primaryText),
          dropdownDecoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          initialCountryCode: 'CA',
          onChanged: (_) {},
          decoration: InputDecoration(
            hintText: '(XXX) XXX-XXXX',
            hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
            contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
          ),
          style: AppTextStyleSU.regular18(AppColors.primaryText),
          validator: (value) => null,
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required ValueNotifier<String?> notifier,
    required List<String> options,
  }) {
    return ValueListenableBuilder<String?>(
      valueListenable: notifier,
      builder: (_, value, __) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel(label),
            CommonDropdown(
              options: options,
              selectedValue: value,
              hintText: hint,
              onChanged: (val) => notifier.value = val,
              height: 50.h,
              spacer: true,
              mainAxisAlignment: MainAxisAlignment.start,
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return ValueListenableBuilder<String>(
      valueListenable: _firstName,
      builder: (_, firstName, __) {
        return ValueListenableBuilder<String>(
          valueListenable: _lastName,
          builder: (_, lastName, __) {
            final isEnabled =
                firstName.isNotEmpty && lastName.isNotEmpty;
            return Container(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _onSkip,
                      child: Container(
                        height: 50.h,
                        alignment: Alignment.center,
                        child: Text(
                          'Skip',
                          style: AppTextStyleSU.semiBold18(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: GestureDetector(
                      onTap: isEnabled ? _onNext : null,
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color:
                              isEnabled
                                  ? AppColors.newPrimaryColor
                                  : AppColors.disableButtonColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Next',
                          style: AppTextStyleSU.semiBold18(
                            isEnabled
                                ? Colors.white
                                : AppColors.disableButtonTextColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
