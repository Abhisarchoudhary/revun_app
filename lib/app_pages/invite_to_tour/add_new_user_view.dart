import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_textfield.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class AddNewUserView extends StatefulWidget {
  const AddNewUserView({super.key});

  @override
  State<AddNewUserView> createState() => _AddNewUserViewState();
}

class _AddNewUserViewState extends State<AddNewUserView> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  final _phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  bool get _isFormValid =>
      _firstNameController.text.isNotEmpty &&
      _lastNameController.text.isNotEmpty &&
      _phoneController.text.isNotEmpty &&
      _emailController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _firstNameController.addListener(_onFieldChanged);
    _lastNameController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() => setState(() {});

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'Add New User'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    24.verticalSpace,
                    _buildLabeledField(
                      label: 'First name',
                      child: AppTextField(
                        controller: _firstNameController,
                        textCapitalization: TextCapitalization.words,
                        borderColor: AppColors.fieldBorderColor,
                        focusedColor: AppColors.fieldBorderColor,
                      ),
                    ),
                    16.verticalSpace,
                    _buildLabeledField(
                      label: 'Last name',
                      child: AppTextField(
                        controller: _lastNameController,
                        textCapitalization: TextCapitalization.words,
                        borderColor: AppColors.fieldBorderColor,
                        focusedColor: AppColors.fieldBorderColor,
                      ),
                    ),
                    40.verticalSpace,
                    _buildLabeledField(
                      label: 'Phone number',
                      child: _buildPhoneField(),
                    ),
                    16.verticalSpace,
                    _buildLabeledField(
                      label: 'Email Address',
                      child: AppTextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        borderColor: AppColors.fieldBorderColor,
                        focusedColor: AppColors.fieldBorderColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildLabeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w),
          child: Text(
            label,
            style: AppTextStyleSU.regular16(AppColors.textSecondary),
          ),
        ),
        8.verticalSpace,
        child,
      ],
    );
  }

  Widget _buildPhoneField() {
    return IntlPhoneField(
      pickerDialogStyle: PickerDialogStyle(
        backgroundColor: AppColors.textWhiteColor,
        countryCodeStyle: AppTextStyleSU.regular16(AppColors.primaryText),
        countryNameStyle: AppTextStyleSU.regular16(AppColors.primaryText),
        listTileDivider: Container(),
        listTilePadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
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
          prefixIconConstraints: BoxConstraints(maxWidth: 42, minWidth: 38),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.fieldBorderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.fieldBorderColor),
          ),
        ),
      ),
      autovalidateMode: AutovalidateMode.disabled,
      controller: _phoneController,
      inputFormatters: [_phoneMaskFormatter],
      disableLengthCheck: true,
      showDropdownIcon: false,
      flagsButtonPadding: EdgeInsets.only(left: 8.w),
      dropdownTextStyle: AppTextStyleSU.regular18(AppColors.primaryText),
      dropdownDecoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      initialCountryCode: 'CA',
      onChanged: (phone) {
        _onFieldChanged();
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.textWhiteColor,
        hintText: '(XXX) XXX-XXXX',
        hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
        contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.fieldBorderColor, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.lightText, width: 1.5),
        ),
      ),
      style: AppTextStyleSU.regular18(AppColors.primaryText),
      validator: (value) => null,
    );
  }

  Widget _buildSubmitButton() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: AppCommonButton(
          text: 'Add & Invite',
          isDisabled: !_isFormValid,
          backgroundColor: AppColors.newPrimaryColor,
          borderColor: AppColors.newPrimaryColor,
          onPressed: () {
            Navigator.pop(context);
          },
          width: double.infinity,
          height: 50.h,
        ),
      ),
    );
  }
}
