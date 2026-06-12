import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class AddNewUserView extends StatefulWidget {
  final String? tourId;

  const AddNewUserView({super.key, this.tourId});

  @override
  State<AddNewUserView> createState() => _AddNewUserViewState();
}

class _AddNewUserViewState extends State<AddNewUserView> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  final _firstNameFocusNode = FocusNode();
  final _lastNameFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();

  final _phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  String _countryCode = '+1';
  String _countryISOCode = 'CA';

  bool _isKeyboardVisible = false;
  bool _isSubmitting = false;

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

    _firstNameFocusNode.addListener(_updateKeyboardVisibility);
    _lastNameFocusNode.addListener(_updateKeyboardVisibility);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);
    _emailFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _onFieldChanged() => setState(() {});

  void _updateKeyboardVisibility() {
    final hasFocus =
        _firstNameFocusNode.hasFocus ||
        _lastNameFocusNode.hasFocus ||
        _phoneFocusNode.hasFocus ||
        _emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    _lastNameFocusNode.removeListener(_updateKeyboardVisibility);
    _phoneFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).inviteToTourAddNewUser),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: Column(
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
                            label: AppLocalizations.of(context).inviteToTourFirstName,
                            child: AppTextField(
                              controller: _firstNameController,
                              focusNode: _firstNameFocusNode,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) => FocusScope.of(
                                context,
                              ).requestFocus(_lastNameFocusNode),
                              textCapitalization: TextCapitalization.words,
                              borderColor: AppColors.fieldBorderColor,
                              focusedColor: AppColors.fieldBorderColor,
                            ),
                          ),
                          16.verticalSpace,
                          _buildLabeledField(
                            label: AppLocalizations.of(context).inviteToTourLastName,
                            child: AppTextField(
                              controller: _lastNameController,
                              focusNode: _lastNameFocusNode,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) => FocusScope.of(
                                context,
                              ).requestFocus(_phoneFocusNode),
                              textCapitalization: TextCapitalization.words,
                              borderColor: AppColors.fieldBorderColor,
                              focusedColor: AppColors.fieldBorderColor,
                            ),
                          ),
                          40.verticalSpace,
                          _buildLabeledField(
                            label: AppLocalizations.of(context).inviteToTourPhoneNumber,
                            child: _buildPhoneField(),
                          ),
                          16.verticalSpace,
                          _buildLabeledField(
                            label: AppLocalizations.of(context).inviteToTourEmailAddress,
                            child: AppTextField(
                              controller: _emailController,
                              focusNode: _emailFocusNode,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) =>
                                  FocusScope.of(context).unfocus(),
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
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [
                  _firstNameFocusNode,
                  _lastNameFocusNode,
                  _phoneFocusNode,
                  _emailFocusNode,
                ],
              ),
            ),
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
          hintText: AppLocalizations.of(context).inviteToTourSearch,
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
      focusNode: _phoneFocusNode,
      textInputAction: TextInputAction.next,
      onSubmitted: (_) =>
          FocusScope.of(context).requestFocus(_emailFocusNode),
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
        _countryCode = phone.countryCode;
        _onFieldChanged();
      },
      onCountryChanged: (country) {
        _countryISOCode = country.code;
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
          text: _isSubmitting
              ? AppLocalizations.of(context).inviteToTourAdding
              : AppLocalizations.of(context).inviteToTourAddAndInvite,
          isDisabled: !_isFormValid || _isSubmitting,
          backgroundColor: AppColors.newPrimaryColor,
          borderColor: AppColors.newPrimaryColor,
          onPressed: _onSubmit,
          width: double.infinity,
          height: 50.h,
        ),
      ),
    );
  }

  Future<void> _onSubmit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    final tourId = widget.tourId;
    if (tourId == null || tourId.isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).inviteToTourMissingTourReference,
        type: ToastType.error,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final rawPhone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
      final model = SignUpModel(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        countryCode: _countryCode,
        countryISOCode: _countryISOCode,
        phoneNumber: rawPhone,
        platform: Platform.isAndroid ? 'android' : 'ios',
        termsAccepted: true,
        preferredLanguage: 'en',
      );

      final createResponse = await AuthServices.createUser(model);
      if (createResponse?.status != true && createResponse?.success != true) {
        return;
      }

      final guestId = createResponse?.data?.tenant?.id;
      if (guestId == null || guestId.isEmpty) {
        ShowAppMessage.showToast(
          AppLocalizations.of(context).inviteToTourUserIdMissing,
          type: ToastType.error,
        );
        return;
      }

      final invited = await TourAndTaskServices.inviteGuestToTour(
        tourId: tourId,
        guestId: guestId,
      );
      if (!invited) return;

      if (!mounted) return;
      ShowAppMessage.showToast(
        AppLocalizations.of(context).inviteToTourGuestAddedAndInvited,
        type: ToastType.success,
      );
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
