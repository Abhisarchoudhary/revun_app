import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/common_dropdown.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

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
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  String _countryCode = '+1';

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final FocusNode _firstNameFocusNode = FocusNode();
  final FocusNode _lastNameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _firstNameFocusNode.hasFocus ||
        _lastNameFocusNode.hasFocus ||
        _emailFocusNode.hasFocus ||
        _phoneFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _firstNameFocusNode.addListener(_updateKeyboardVisibility);
    _lastNameFocusNode.addListener(_updateKeyboardVisibility);
    _emailFocusNode.addListener(_updateKeyboardVisibility);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);
  }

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
    _isLoading.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    _lastNameFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _phoneFocusNode.removeListener(_updateKeyboardVisibility);
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  bool _isFormValid() {
    return _firstName.value.isNotEmpty && _lastName.value.isNotEmpty;
  }

  Future<void> _onNext() async {
    if (!_isFormValid() || _isLoading.value) return;

    _isLoading.value = true;
    final phoneDigits = phoneMaskFormatter
        .getUnmaskedText()
        .replaceAll(RegExp(r'\D'), '');
    final email = _email.value.trim();
    final response = await AccountDetailsService.postAccountInfo({
      'type': 'REFERENCES',
      'data': {
        'first_name': _firstName.value,
        'last_name': _lastName.value,
        if (email.isNotEmpty) 'email': email,
        if (phoneDigits.isNotEmpty) 'mobile_number': phoneDigits,
        if (phoneDigits.isNotEmpty) 'country_code': _countryCode,
        if (_relationship.value != null) 'relationship': _relationship.value,
      },
    }, isShowMessage: false);
    if (!mounted) return;
    _isLoading.value = false;

    if (response == null || response['success'] != true) {
      ShowAppMessage.showToast(
        (response?['message'] as String?) ??
            AppLocalizations.of(context).signupResumeFailedToSave,
        type: ToastType.error,
      );
      return;
    }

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
        titleText: AppLocalizations.of(context).referencesTitle,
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
                    label: AppLocalizations.of(context).referencesFirstName,
                    hint: AppLocalizations.of(context).referencesEnterFirstName,
                    controller: _firstNameController,
                    notifier: _firstName,
                    focusNode: _firstNameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) {
                      FocusScope.of(context)
                          .requestFocus(_lastNameFocusNode);
                    },
                  ),
                  16.verticalSpace,
                  _buildTextField(
                    label: AppLocalizations.of(context).referencesLastName,
                    hint: AppLocalizations.of(context).referencesEnterLastName,
                    controller: _lastNameController,
                    notifier: _lastName,
                    focusNode: _lastNameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) {
                      FocusScope.of(context).requestFocus(_emailFocusNode);
                    },
                  ),
                  24.verticalSpace,
                  _buildTextField(
                    label: AppLocalizations.of(context).referencesEmail,
                    hint: AppLocalizations.of(context).referencesEnterEmail,
                    controller: _emailController,
                    notifier: _email,
                    keyboardType: TextInputType.emailAddress,
                    focusNode: _emailFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) {
                      FocusScope.of(context).requestFocus(_phoneFocusNode);
                    },
                  ),
                  24.verticalSpace,
                  _buildPhoneField(),
                  24.verticalSpace,
                  _buildDropdownField(
                    label: AppLocalizations.of(context).referencesRelationship,
                    hint: AppLocalizations.of(context).referencesSelect,
                    notifier: _relationship,
                    options: _relationships,
                  ),
                  24.verticalSpace,
                  _buildDropdownField(
                    label: AppLocalizations.of(context).referencesTimeKnown,
                    hint: AppLocalizations.of(context).referencesSelect,
                    notifier: _timeKnown,
                    options: _timeKnownOptions,
                  ),
                  32.verticalSpace,
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [
                _firstNameFocusNode,
                _lastNameFocusNode,
                _emailFocusNode,
                _phoneFocusNode,
              ],
              onDone: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              doneLabel: AppLocalizations.of(context).referencesDone,
            )
          else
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
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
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
            focusNode: focusNode,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            onSubmitted: onSubmitted,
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
        _buildLabel(AppLocalizations.of(context).referencesPhoneNumber),
        IntlPhoneField(
          controller: _phoneController,
          focusNode: _phoneFocusNode,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            FocusManager.instance.primaryFocus?.unfocus();
          },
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
              hintText: AppLocalizations.of(context).referencesSearch,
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
          onCountryChanged: (country) {
            _countryCode = '+${country.dialCode}';
          },
          onChanged: (phone) {
            _countryCode = phone.countryCode;
          },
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
                          AppLocalizations.of(context).referencesSkip,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _isLoading,
                      builder: (_, isLoading, __) {
                        final tappable = isEnabled && !isLoading;
                        return GestureDetector(
                          onTap: tappable ? _onNext : null,
                          child: Container(
                            height: 50.h,
                            decoration: BoxDecoration(
                              color: tappable
                                  ? AppColors.newPrimaryColor
                                  : AppColors.disableButtonColor,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            alignment: Alignment.center,
                            child: isLoading
                                ? SizedBox(
                                    width: 20.w,
                                    height: 20.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    AppLocalizations.of(context).referencesNext,
                                    style: AppTextStyleSU.semiBold18(
                                      tappable
                                          ? Colors.white
                                          : AppColors.disableButtonTextColor,
                                    ),
                                  ),
                          ),
                        );
                      },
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
