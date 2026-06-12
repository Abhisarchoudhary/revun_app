import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/common_dropdown.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class ResumePersonalInfo extends StatefulWidget {
  const ResumePersonalInfo({super.key});

  @override
  State<ResumePersonalInfo> createState() => _ResumePersonalInfoState();
}

class _ResumePersonalInfoState extends State<ResumePersonalInfo> {
  final ValueNotifier<String?> _gender = ValueNotifier(null);
  final ValueNotifier<String?> _maritalStatus = ValueNotifier(null);
  final ValueNotifier<DateTime?> _dob = ValueNotifier(null);
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);

  final TextEditingController _dobController = TextEditingController();

  static const List<String> _genderOptions = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];

  static const List<String> _maritalOptions = [
    'Single',
    'Married',
    'Divorced',
    'Widowed',
    'Separated',
  ];

  @override
  void dispose() {
    _gender.dispose();
    _maritalStatus.dispose();
    _dob.dispose();
    _isLoading.dispose();
    _dobController.dispose();
    super.dispose();
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showCustomDatePicker(
      context: context,
      initialDate: _dob.value ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      _dob.value = picked;
      _dobController.text = _formatDate(picked);
    }
  }

  bool _isFormValid() {
    return _gender.value != null &&
        _maritalStatus.value != null &&
        _dob.value != null;
  }

  Future<void> _onNext() async {
    if (!_isFormValid() || _isLoading.value) return;

    _isLoading.value = true;
    final response = await AccountDetailsService.postAccountInfo({
      'type': 'PERSONAL_INFORMATION',
      'data': {
        'gender': _gender.value,
        'marital_status': _maritalStatus.value,
        'age': _calculateAge(_dob.value!),
      },
    }, isShowMessage: false);
    if (!mounted) return;
    _isLoading.value = false;

    if (response == null || response['success'] != true) {
      ShowAppMessage.showToast(
        (response?['message'] as String?) ??
            AppLocalizations.of(context).resumePersonalInfoSaveFailed,
        type: ToastType.error,
      );
      return;
    }

    Navigator.pushNamed(context, AppRoutes.resumeCurrentResidence);
  }

  void _onSkip() {
    Navigator.pushNamed(context, AppRoutes.resumeCurrentResidence);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40.h,
        titleText: AppLocalizations.of(context).resumePersonalInformationTitle,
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
                  _buildGenderDropdown(),
                  24.verticalSpace,
                  _buildMaritalStatusDropdown(),
                  24.verticalSpace,
                  _buildDobField(),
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
            Padding(
              padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
              child: Text(
                label,
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                ).copyWith(letterSpacing: 0.32),
              ),
            ),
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

  Widget _buildGenderDropdown() {
    return _buildDropdownField(
      label: AppLocalizations.of(context).resumePersonalInfoGenderLabel,
      hint: AppLocalizations.of(context).resumePersonalInfoGenderHint,
      notifier: _gender,
      options: _genderOptions,
    );
  }

  Widget _buildMaritalStatusDropdown() {
    return _buildDropdownField(
      label: AppLocalizations.of(context).resumePersonalInfoMaritalStatusLabel,
      hint: AppLocalizations.of(context).resumePersonalInfoMaritalStatusHint,
      notifier: _maritalStatus,
      options: _maritalOptions,
    );
  }

  Widget _buildDobField() {
    return ValueListenableBuilder<DateTime?>(
      valueListenable: _dob,
      builder: (_, selectedDate, __) {
        final int? age =
            selectedDate != null ? _calculateAge(selectedDate) : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
              child: Text(
                AppLocalizations.of(context).resumePersonalInfoDateOfBirthLabel,
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                ).copyWith(letterSpacing: 0.32),
              ),
            ),
            GestureDetector(
              onTap: _pickDateOfBirth,
              child: Container(
                height: 50.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.fieldBorderColor,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedDate != null
                            ? _formatDate(selectedDate)
                            : AppLocalizations.of(context).resumePersonalInfoDateOfBirthHint,
                        style:
                            selectedDate != null
                                ? AppTextStyleSU.regular18(
                                  AppColors.primaryText,
                                )
                                : AppTextStyleSU.regular16(AppColors.lightText),
                      ),
                    ),
                    if (age != null)
                      Container(
                        width: 72.w,
                        height: 28.h,
                        decoration: BoxDecoration(
                          color: AppColors.fieldBorderColor,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        alignment: Alignment.center,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '$age ',
                                style: AppTextStyleSU.regular12(
                                  AppColors.primaryText,
                                ),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(context).resumePersonalInfoYearsSuffix,
                                style: AppTextStyleSU.regular12(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return ValueListenableBuilder<String?>(
      valueListenable: _gender,
      builder: (_, gender, __) {
        return ValueListenableBuilder<String?>(
          valueListenable: _maritalStatus,
          builder: (_, marital, __) {
            return ValueListenableBuilder<DateTime?>(
              valueListenable: _dob,
              builder: (_, dob, __) {
                final isEnabled =
                    gender != null && marital != null && dob != null;
                return Container(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      GestureDetector(
                        onTap: _onSkip,
                        child: Container(
                          width: 167,
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context).resumePersonalInfoSkipButton,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.newPrimaryColor,
                            ),
                          ),
                        ),
                      ),
                      16.horizontalSpace,
                      ValueListenableBuilder<bool>(
                        valueListenable: _isLoading,
                        builder: (_, isLoading, __) {
                          final tappable = isEnabled && !isLoading;
                          return GestureDetector(
                            onTap: tappable ? _onNext : null,
                            child: Container(
                              width: 167.w,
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
                                      AppLocalizations.of(context).resumePersonalInfoNextButton,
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
