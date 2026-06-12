import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/app_pages/signup_with_resume/resume_parsed_data_store.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/common_dropdown.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class ResumeEmploymentHistory extends StatefulWidget {
  const ResumeEmploymentHistory({super.key});

  @override
  State<ResumeEmploymentHistory> createState() =>
      _ResumeEmploymentHistoryState();
}

class _ResumeEmploymentHistoryState extends State<ResumeEmploymentHistory> {
  final ValueNotifier<String?> _employmentStatus = ValueNotifier(null);
  final ValueNotifier<String?> _occupation = ValueNotifier(null);
  final ValueNotifier<DateTime?> _startDate = ValueNotifier(null);
  final ValueNotifier<DateTime?> _endDate = ValueNotifier(null);
  final ValueNotifier<String> _position = ValueNotifier('');
  final ValueNotifier<String> _income = ValueNotifier('');
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);

  final TextEditingController _positionController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _incomeController = TextEditingController();

  final FocusNode _positionFocusNode = FocusNode();
  final FocusNode _incomeFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _positionFocusNode.hasFocus || _incomeFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _positionFocusNode.addListener(_updateKeyboardVisibility);
    _incomeFocusNode.addListener(_updateKeyboardVisibility);

    final experiences = ResumeParsedDataStore.data?.workExperience ?? const [];
    if (experiences.isNotEmpty) {
      final first = experiences.first;
      if (first.title.isNotEmpty) {
        _positionController.text = first.title;
        _position.value = first.title;
      }
      final parsedStart = _parseDate(first.startDate);
      if (parsedStart != null) {
        _startDate.value = parsedStart;
        _startDateController.text = _formatDate(parsedStart);
      }
      final parsedEnd = _parseDate(first.endDate);
      if (parsedEnd != null) {
        _endDate.value = parsedEnd;
        _endDateController.text = _formatDate(parsedEnd);
      }
    }
  }

  DateTime? _parseDate(String raw) {
    if (raw.isEmpty) return null;
    final trimmed = raw.trim();
    if (trimmed.toLowerCase() == 'present' ||
        trimmed.toLowerCase() == 'current' ||
        trimmed.toUpperCase() == 'YYYY') {
      return null;
    }
    final yearOnly = RegExp(r'^\d{4}$');
    if (yearOnly.hasMatch(trimmed)) {
      return DateTime(int.parse(trimmed), 1, 1);
    }
    return DateTime.tryParse(trimmed);
  }

  static const List<String> _statusOptions = [
    'Employed',
    'Self-employed',
    'Unemployed',
    'Student',
    'Retired',
  ];

  static const List<String> _occupationOptions = [
    'Account Management Manager',
    'Software Engineer',
    'Teacher',
    'Other',
  ];

  @override
  void dispose() {
    _employmentStatus.dispose();
    _occupation.dispose();
    _startDate.dispose();
    _endDate.dispose();
    _position.dispose();
    _income.dispose();
    _isLoading.dispose();
    _positionController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _incomeController.dispose();
    _positionFocusNode.removeListener(_updateKeyboardVisibility);
    _incomeFocusNode.removeListener(_updateKeyboardVisibility);
    _positionFocusNode.dispose();
    _incomeFocusNode.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showCustomDatePicker(
      context: context,
      initialDate: _startDate.value ?? now,
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked != null) {
      _startDate.value = picked;
      _startDateController.text = _formatDate(picked);
    }
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final picked = await showCustomDatePicker(
      context: context,
      initialDate: _endDate.value ?? now,
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked != null) {
      _endDate.value = picked;
      _endDateController.text = _formatDate(picked);
    }
  }

  bool _isFormValid() {
    return _employmentStatus.value != null &&
        _occupation.value != null &&
        _position.value.isNotEmpty;
  }

  String? _isoDate(DateTime? date) =>
      date?.toIso8601String().split('T').first;

  Future<void> _onNext() async {
    if (!_isFormValid() || _isLoading.value) return;

    _isLoading.value = true;
    final startIso = _isoDate(_startDate.value);
    final endIso = _isoDate(_endDate.value);
    final income = _income.value.trim();
    final incomeValue = income.isNotEmpty
        ? (double.tryParse(income) ??
            double.tryParse(income.replaceAll(RegExp(r'[^\d.]'), '')))
        : null;
    final response = await AccountDetailsService.postAccountInfo({
      'type': 'SOURCE_OF_INCOME',
      'data': [
        {
          'source_of_income': _employmentStatus.value,
          'occupation': _occupation.value,
          'position': _position.value,
          if (startIso != null) 'start_date': startIso,
          if (endIso != null) 'end_date': endIso,
          if (incomeValue != null) 'monthly_income': incomeValue,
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

    Navigator.pushNamed(context, AppRoutes.resumeEmployerDetails);
  }

  void _onSkip() {
    Navigator.pushNamed(context, AppRoutes.resumeEmployerDetails);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40.h,
        titleText: AppLocalizations.of(context).resumeEmploymentHistoryTitle,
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
                  _buildEmploymentStatusDropdown(),
                  24.verticalSpace,
                  _buildOccupationDropdown(),
                  24.verticalSpace,
                  _buildPositionField(),
                  24.verticalSpace,
                  _buildDateRow(),
                  24.verticalSpace,
                  _buildIncomeField(),
                  32.verticalSpace,
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [_positionFocusNode, _incomeFocusNode],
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

  Widget _buildEmploymentStatusDropdown() {
    return _buildDropdownField(
      label: AppLocalizations.of(context).resumeEmploymentStatusLabel,
      hint: AppLocalizations.of(context).resumeEmploymentStatusHint,
      notifier: _employmentStatus,
      options: _statusOptions,
    );
  }

  Widget _buildOccupationDropdown() {
    return _buildDropdownField(
      label: AppLocalizations.of(context).resumeOccupationLabel,
      hint: AppLocalizations.of(context).resumeOccupationHint,
      notifier: _occupation,
      options: _occupationOptions,
    );
  }

  Widget _buildPositionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(AppLocalizations.of(context).resumePositionTitleLabel),
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TextField(
            controller: _positionController,
            focusNode: _positionFocusNode,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) {
              FocusScope.of(context).requestFocus(_incomeFocusNode);
            },
            onChanged: (val) => _position.value = val,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).resumePositionTitleHint,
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

  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(label),
          GestureDetector(
            onTap: onTap,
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
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (_, value, __) {
                        return Text(
                          value.text.isNotEmpty
                              ? value.text
                              : AppLocalizations.of(context).commonDateFormatHint,
                          style:
                              value.text.isNotEmpty
                                  ? AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  )
                                  : AppTextStyleSU.regular16(
                                    AppColors.lightText,
                                  ),
                        );
                      },
                    ),
                  ),
                  SvgPicture.string(
                    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_1053_3542)">
<path d="M17.5 7.33464H2.5M17.5 7.33464V14.3346C17.5 15.7348 17.5 16.4348 17.2275 16.9696C16.9878 17.44 16.6054 17.8225 16.135 18.0622C15.6002 18.3346 14.9001 18.3346 13.5 18.3346H6.5C5.09987 18.3346 4.3998 18.3346 3.86502 18.0622C3.39462 17.8225 3.01217 17.44 2.77248 16.9696C2.5 16.4348 2.5 15.7348 2.5 14.3346V7.33464M17.5 7.33464C17.5 5.9345 17.5 5.23444 17.2275 4.69966C16.9878 4.22925 16.6054 3.8468 16.135 3.60712C15.6002 3.33464 14.9001 3.33464 13.5 3.33464H6.5C5.09987 3.33464 4.3998 3.33464 3.86502 3.60712C3.39462 3.8468 3.01217 4.22925 2.77248 4.69966C2.5 5.23444 2.5 5.9345 2.5 7.33464M13.3333 1.66797V3.33464M6.66667 1.66797V3.33464" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.83301 10.417C5.96213 10.417 6.0538 10.4558 6.13379 10.5352C6.21207 10.6129 6.25084 10.702 6.25 10.8301C6.24906 10.9625 6.20833 11.0552 6.12988 11.1348C6.05479 11.2109 5.96651 11.2506 5.83496 11.25H5.83301C5.70232 11.2499 5.61246 11.2103 5.53516 11.1328C5.45692 11.0543 5.4173 10.9629 5.41699 10.832C5.41675 10.7029 5.45577 10.6133 5.53418 10.5352C5.61342 10.4562 5.70392 10.4171 5.83301 10.417Z" stroke="#001D3D" stroke-width="0.833333"/>
<path d="M9.99902 10.417C10.1282 10.417 10.2198 10.4558 10.2998 10.5352C10.3781 10.6129 10.4169 10.702 10.416 10.8301C10.4151 10.9625 10.3743 11.0552 10.2959 11.1348C10.2208 11.2109 10.1325 11.2506 10.001 11.25H9.99902C9.86834 11.2499 9.77848 11.2103 9.70117 11.1328C9.62294 11.0543 9.58332 10.9629 9.58301 10.832C9.58277 10.7029 9.62178 10.6133 9.7002 10.5352C9.77943 10.4562 9.86994 10.4171 9.99902 10.417Z" stroke="#001D3D" stroke-width="0.833333"/>
<path d="M14.167 10.417C14.2961 10.417 14.3878 10.4558 14.4678 10.5352C14.5461 10.6129 14.5848 10.702 14.584 10.8301C14.583 10.9625 14.5423 11.0552 14.4639 11.1348C14.3888 11.2109 14.3005 11.2506 14.1689 11.25H14.167C14.0363 11.2499 13.9464 11.2103 13.8691 11.1328C13.7909 11.0543 13.7513 10.9629 13.751 10.832C13.7507 10.7029 13.7898 10.6133 13.8682 10.5352C13.9474 10.4562 14.0379 10.4171 14.167 10.417Z" stroke="#001D3D" stroke-width="0.833333"/>
</g>
<defs>
<clipPath id="clip0_1053_3542">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>''',
                    width: 20.w,
                    height: 20.h,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateField(
          label: AppLocalizations.of(context).resumeStartDateLabel,
          controller: _startDateController,
          onTap: _pickStartDate,
        ),
        16.horizontalSpace,
        _buildDateField(
          label: AppLocalizations.of(context).resumeEndDateLabel,
          controller: _endDateController,
          onTap: _pickEndDate,
        ),
      ],
    );
  }

  Widget _buildIncomeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(AppLocalizations.of(context).resumeMonthlyIncomeLabel),
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TextField(
            controller: _incomeController,
            focusNode: _incomeFocusNode,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (val) => _income.value = val,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).resumeIncomeHint,
              hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
              prefixText: '\$',
              prefixStyle: AppTextStyleSU.regular18(AppColors.primaryText),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              border: InputBorder.none,
            ),
          ),
        ),
        4.verticalSpace,
        Padding(
          padding: EdgeInsets.only(left: 4.w),
          child: Text(
            AppLocalizations.of(context).resumeGrossIncomeNote,
            style: AppTextStyleSU.regular14(
              AppColors.secondaryText,
            ).copyWith(letterSpacing: 0.384),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return ValueListenableBuilder<String?>(
      valueListenable: _employmentStatus,
      builder: (_, status, __) {
        return ValueListenableBuilder<String?>(
          valueListenable: _occupation,
          builder: (_, occupation, __) {
            return ValueListenableBuilder<String>(
              valueListenable: _position,
              builder: (_, position, __) {
                final isEnabled =
                    status != null && occupation != null && position.isNotEmpty;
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
                                        child:
                                            const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        AppLocalizations.of(context).commonNext,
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
                );
              },
            );
          },
        );
      },
    );
  }
}
