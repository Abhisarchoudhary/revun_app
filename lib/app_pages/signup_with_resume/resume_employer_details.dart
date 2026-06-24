import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/app_pages/signup_with_resume/resume_parsed_data_store.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ResumeEmployerDetails extends StatefulWidget {
  const ResumeEmployerDetails({super.key});

  @override
  State<ResumeEmployerDetails> createState() => _ResumeEmployerDetailsState();
}

class _ResumeEmployerDetailsState extends State<ResumeEmployerDetails> {
  final ValueNotifier<String> _employer = ValueNotifier('');
  final ValueNotifier<String> _managerName = ValueNotifier('');
  final ValueNotifier<String> _managerPhone = ValueNotifier('');
  final ValueNotifier<String> _managerEmail = ValueNotifier('');
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  String _managerCountryCode = '+1';

  final TextEditingController _employerController = TextEditingController();
  final TextEditingController _managerNameController = TextEditingController();
  final TextEditingController _managerPhoneController = TextEditingController();
  final TextEditingController _managerEmailController = TextEditingController();

  final FocusNode _employerFocusNode = FocusNode();
  final FocusNode _managerNameFocusNode = FocusNode();
  final FocusNode _managerPhoneFocusNode = FocusNode();
  final FocusNode _managerEmailFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _employerFocusNode.hasFocus ||
        _managerNameFocusNode.hasFocus ||
        _managerPhoneFocusNode.hasFocus ||
        _managerEmailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _employerFocusNode.addListener(_updateKeyboardVisibility);
    _managerNameFocusNode.addListener(_updateKeyboardVisibility);
    _managerPhoneFocusNode.addListener(_updateKeyboardVisibility);
    _managerEmailFocusNode.addListener(_updateKeyboardVisibility);

    final experiences = ResumeParsedDataStore.data?.workExperience ?? const [];
    if (experiences.isNotEmpty) {
      final company = experiences.first.company;
      if (company.isNotEmpty) {
        _employerController.text = company;
        _employer.value = company;
      }
    }
  }

  @override
  void dispose() {
    _employer.dispose();
    _managerName.dispose();
    _managerPhone.dispose();
    _managerEmail.dispose();
    _isLoading.dispose();
    _employerController.dispose();
    _managerNameController.dispose();
    _managerPhoneController.dispose();
    _managerEmailController.dispose();

    _employerFocusNode.removeListener(_updateKeyboardVisibility);
    _managerNameFocusNode.removeListener(_updateKeyboardVisibility);
    _managerPhoneFocusNode.removeListener(_updateKeyboardVisibility);
    _managerEmailFocusNode.removeListener(_updateKeyboardVisibility);
    _employerFocusNode.dispose();
    _managerNameFocusNode.dispose();
    _managerPhoneFocusNode.dispose();
    _managerEmailFocusNode.dispose();
    super.dispose();
  }

  bool _isFormValid() {
    return _employer.value.isNotEmpty &&
        _managerName.value.isNotEmpty &&
        _managerEmail.value.isNotEmpty;
  }

  Future<void> _onNext() async {
    if (!_isFormValid() || _isLoading.value) return;

    _isLoading.value = true;
    final managerPhoneDigits = phoneMaskFormatter.getUnmaskedText().replaceAll(
      RegExp(r'\D'),
      '',
    );
    final response = await AccountDetailsService.postAccountInfo({
      'type': 'SOURCE_OF_INCOME',
      'data': [
        {
          'source_of_income': 'Employed',
          'employer': _employer.value,
          'manager_name': _managerName.value,
          if (managerPhoneDigits.isNotEmpty)
            'manager_phone_number': managerPhoneDigits,
          if (managerPhoneDigits.isNotEmpty)
            'country_code': _managerCountryCode,
          'manager_email': _managerEmail.value,
        },
      ],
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

    Navigator.pushNamed(context, AppRoutes.resumeEducationHistory);
  }

  void _onSkip() {
    Navigator.pushNamed(context, AppRoutes.resumeEducationHistory);
  }

  void _onAddEmployment() {
    // TODO: Add another employment entry
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40.h,
        titleText: AppLocalizations.of(context).personalInformationTitle,
        onSkip:
            () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.resumeJobBoard,
              (route) => false,
            ),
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
                    label: AppLocalizations.of(context).resumeEmployerLabel,
                    hint: AppLocalizations.of(context).resumeEmployerHint,
                    controller: _employerController,
                    notifier: _employer,
                    focusNode: _employerFocusNode,
                    textInputAction: TextInputAction.next,

                    onSubmitted:
                        (_) => FocusScope.of(
                          context,
                        ).requestFocus(_managerNameFocusNode),
                  ),
                  24.verticalSpace,
                  _buildTextField(
                    label: AppLocalizations.of(context).resumeManagerNameLabel,
                    hint: AppLocalizations.of(context).resumeManagerNameHint,
                    controller: _managerNameController,
                    notifier: _managerName,
                    focusNode: _managerNameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted:
                        (_) => FocusScope.of(
                          context,
                        ).requestFocus(_managerPhoneFocusNode),
                  ),
                  24.verticalSpace,
                  _buildManagerPhoneField(),
                  24.verticalSpace,
                  _buildTextField(
                    label: AppLocalizations.of(context).resumeManagerEmailLabel,
                    hint: AppLocalizations.of(context).resumeManagerEmailHint,
                    controller: _managerEmailController,
                    notifier: _managerEmail,
                    keyboardType: TextInputType.emailAddress,
                    focusNode: _managerEmailFocusNode,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                  ),
                  32.verticalSpace,
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [
                _employerFocusNode,
                _managerNameFocusNode,
                _managerPhoneFocusNode,
                _managerEmailFocusNode,
              ],
              onDone: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              doneLabel: AppLocalizations.of(context).commonDone,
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
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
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

  Widget _buildManagerPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(AppLocalizations.of(context).resumeManagerPhoneLabel),
        IntlPhoneField(
          controller: _managerPhoneController,
          focusNode: _managerPhoneFocusNode,
          textInputAction: TextInputAction.next,
          onSubmitted:
              (_) =>
                  FocusScope.of(context).requestFocus(_managerEmailFocusNode),
          inputFormatters: [phoneMaskFormatter],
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
              hintText: AppLocalizations.of(context).commonSearch,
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
            _managerCountryCode = '+${country.dialCode}';
          },
          onChanged: (phone) {
            _managerPhone.value = phone.completeNumber;
            _managerCountryCode = phone.countryCode;
          },
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context).resumeManagerPhoneHint,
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

  Widget _buildAddEmploymentButton() {
    return Center(
      child: GestureDetector(
        onTap: _onAddEmployment,
        child: Container(
          height: 40.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.newPrimaryColor, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 5V19" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5 12H19" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                width: 24.w,
                height: 24.h,
              ),
              10.horizontalSpace,
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Text(
                  AppLocalizations.of(context).resumeAddEmployment,
                  style: AppTextStyleSU.semiBold14(AppColors.newPrimaryColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return ValueListenableBuilder<String>(
      valueListenable: _employer,
      builder: (_, employer, __) {
        return ValueListenableBuilder<String>(
          valueListenable: _managerName,
          builder: (_, managerName, __) {
            return ValueListenableBuilder<String>(
              valueListenable: _managerEmail,
              builder: (_, managerEmail, __) {
                final isEnabled =
                    employer.isNotEmpty &&
                    managerName.isNotEmpty &&
                    managerEmail.isNotEmpty;
                return Container(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isEnabled) ...[
                        _buildAddEmploymentButton(),
                        16.verticalSpace,
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: _onSkip,
                              child: Container(
                                height: 50.h,
                                alignment: Alignment.center,
                                child: Text(
                                  AppLocalizations.of(context).commonSkip,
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
                                      color:
                                          tappable
                                              ? AppColors.newPrimaryColor
                                              : AppColors.disableButtonColor,
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    alignment: Alignment.center,
                                    child:
                                        isLoading
                                            ? SizedBox(
                                              width: 20.w,
                                              height: 20.w,
                                              child:
                                                  const CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                          Color
                                                        >(Colors.white),
                                                  ),
                                            )
                                            : Text(
                                              AppLocalizations.of(
                                                context,
                                              ).commonNext,
                                              style: AppTextStyleSU.semiBold18(
                                                tappable
                                                    ? Colors.white
                                                    : AppColors
                                                        .disableButtonTextColor,
                                              ),
                                            ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
