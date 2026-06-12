import 'package:flutter/material.dart';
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

class ResumeEducationHistory extends StatefulWidget {
  const ResumeEducationHistory({super.key});

  @override
  State<ResumeEducationHistory> createState() => _ResumeEducationHistoryState();
}

class _ResumeEducationHistoryState extends State<ResumeEducationHistory> {
  final ValueNotifier<String> _degreeName = ValueNotifier('');
  final ValueNotifier<String?> _degreeType = ValueNotifier(null);
  final ValueNotifier<String> _university = ValueNotifier('');
  final ValueNotifier<DateTime?> _startDate = ValueNotifier(null);
  final ValueNotifier<DateTime?> _endDate = ValueNotifier(null);
  final ValueNotifier<String> _grade = ValueNotifier('');
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);

  final TextEditingController _degreeNameController = TextEditingController();
  final TextEditingController _universityController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _gradeController = TextEditingController();

  final FocusNode _degreeNameFocusNode = FocusNode();
  final FocusNode _universityFocusNode = FocusNode();
  final FocusNode _gradeFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _degreeNameFocusNode.hasFocus ||
        _universityFocusNode.hasFocus ||
        _gradeFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  static const List<String> _degreeTypes = [
    "Bachelor's degree",
    "Master's degree",
    'PhD',
    'Diploma',
    'Certificate',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _degreeNameFocusNode.addListener(_updateKeyboardVisibility);
    _universityFocusNode.addListener(_updateKeyboardVisibility);
    _gradeFocusNode.addListener(_updateKeyboardVisibility);

    final entries = ResumeParsedDataStore.data?.education ?? const [];
    if (entries.isNotEmpty) {
      final first = entries.first;
      if (first.degree.isNotEmpty) {
        _degreeNameController.text = first.degree;
        _degreeName.value = first.degree;
        _degreeType.value = _matchDegreeType(first.degree);
      }
      if (first.school.isNotEmpty) {
        _universityController.text = first.school;
        _university.value = first.school;
      }
      final parsedStart = _parseEducationDate(first.startDate);
      if (parsedStart != null) {
        _startDate.value = parsedStart;
        _startDateController.text = _formatDate(parsedStart);
      }
      final parsedEnd = _parseEducationDate(first.endDate);
      if (parsedEnd != null) {
        _endDate.value = parsedEnd;
        _endDateController.text = _formatDate(parsedEnd);
      }
      final numericGrade = _extractGrade(first.grade);
      if (numericGrade.isNotEmpty) {
        _gradeController.text = numericGrade;
        _grade.value = numericGrade;
      }
    }
  }

  String? _matchDegreeType(String degree) {
    final lower = degree.toLowerCase();
    if (lower.contains('phd') || lower.contains('doctor')) return 'PhD';
    if (lower.contains('master')) return "Master's degree";
    if (lower.contains('bachelor')) return "Bachelor's degree";
    if (lower.contains('diploma')) return 'Diploma';
    if (lower.contains('certificate')) return 'Certificate';
    return null;
  }

  DateTime? _parseEducationDate(String raw) {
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

  String _extractGrade(String raw) {
    if (raw.isEmpty) return '';
    final match = RegExp(r'\d+(\.\d+)?').firstMatch(raw);
    return match?.group(0) ?? '';
  }

  @override
  void dispose() {
    _degreeName.dispose();
    _degreeType.dispose();
    _university.dispose();
    _startDate.dispose();
    _endDate.dispose();
    _grade.dispose();
    _isLoading.dispose();
    _degreeNameController.dispose();
    _universityController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _gradeController.dispose();

    _degreeNameFocusNode.removeListener(_updateKeyboardVisibility);
    _universityFocusNode.removeListener(_updateKeyboardVisibility);
    _gradeFocusNode.removeListener(_updateKeyboardVisibility);
    _degreeNameFocusNode.dispose();
    _universityFocusNode.dispose();
    _gradeFocusNode.dispose();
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
      lastDate: DateTime(2050),
    );
    if (picked != null) {
      _endDate.value = picked;
      _endDateController.text = _formatDate(picked);
    }
  }

  bool _isFormValid() {
    return _degreeName.value.isNotEmpty &&
        _degreeType.value != null &&
        _university.value.isNotEmpty;
  }

  String? _isoDate(DateTime? date) =>
      date?.toIso8601String().split('T').first;

  Future<void> _onNext() async {
    if (!_isFormValid() || _isLoading.value) return;

    _isLoading.value = true;
    final startIso = _isoDate(_startDate.value);
    final endIso = _isoDate(_endDate.value);
    final grade = _grade.value.trim();
    final response = await AccountDetailsService.postAccountInfo({
      'type': 'EDUCATION_HISTORY',
      'data': [
        {
          'degree_name': _degreeName.value,
          'degree_type': _degreeType.value,
          'university': _university.value,
          if (startIso != null) 'start_date': startIso,
          if (endIso != null) 'end_date': endIso,
          if (grade.isNotEmpty) 'grade': grade,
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

    Navigator.pushNamed(context, AppRoutes.resumeReferences);
  }

  void _onSkip() {
    Navigator.pushNamed(context, AppRoutes.resumeReferences);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40.h,
        titleText: AppLocalizations.of(context).signupResumeEducationHistoryTitle,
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
                    label: AppLocalizations.of(context).signupResumeDegreeNameLabel,
                    hint: AppLocalizations.of(context).signupResumeDegreeNameHint,
                    controller: _degreeNameController,
                    notifier: _degreeName,
                    focusNode: _degreeNameFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => FocusScope.of(
                      context,
                    ).requestFocus(_universityFocusNode),
                  ),
                  24.verticalSpace,
                  _buildDegreeTypeDropdown(),
                  24.verticalSpace,
                  _buildTextField(
                    label: AppLocalizations.of(context).signupResumeUniversityLabel,
                    hint: AppLocalizations.of(context).signupResumeUniversityHint,
                    controller: _universityController,
                    notifier: _university,
                    focusNode: _universityFocusNode,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => FocusScope.of(
                      context,
                    ).requestFocus(_gradeFocusNode),
                  ),
                  24.verticalSpace,
                  _buildDateRow(),
                  24.verticalSpace,
                  _buildGradeField(),
                  32.verticalSpace,
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [
                _degreeNameFocusNode,
                _universityFocusNode,
                _gradeFocusNode,
              ],
              onDone: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              doneLabel: AppLocalizations.of(context).signupResumeDone,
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

  Widget _buildDegreeTypeDropdown() {
    return ValueListenableBuilder<String?>(
      valueListenable: _degreeType,
      builder: (_, value, __) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel(AppLocalizations.of(context).signupResumeDegreeTypeLabel),
            CommonDropdown(
              options: _degreeTypes,
              selectedValue: value,
              hintText: AppLocalizations.of(context).signupResumeSelect,
              onChanged: (val) => _degreeType.value = val,
              height: 50.h,
              spacer: true,
              mainAxisAlignment: MainAxisAlignment.start,
            ),
          ],
        );
      },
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
                              : AppLocalizations.of(context).signupResumeDatePlaceholder,
                          style: value.text.isNotEmpty
                              ? AppTextStyleSU.regular18(AppColors.primaryText)
                              : AppTextStyleSU.regular16(AppColors.lightText),
                        );
                      },
                    ),
                  ),
                  SvgPicture.string(
                    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="2.5" y="3.33203" width="15" height="13.3333" rx="2" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.332 1.66797V5.0013" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6.66797 1.66797V5.0013" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M2.5 8.33203H17.5" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<rect x="5" y="11.668" width="1.66667" height="1.66667" rx="0.5" fill="#001D3D"/>
<rect x="9.16797" y="11.668" width="1.66667" height="1.66667" rx="0.5" fill="#001D3D"/>
<rect x="13.332" y="11.668" width="1.66667" height="1.66667" rx="0.5" fill="#001D3D"/>
</svg>
''',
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
          label: AppLocalizations.of(context).signupResumeStartDateLabel,
          controller: _startDateController,
          onTap: _pickStartDate,
        ),
        16.horizontalSpace,
        _buildDateField(
          label: AppLocalizations.of(context).signupResumeEndDateLabel,
          controller: _endDateController,
          onTap: _pickEndDate,
        ),
      ],
    );
  }

  Widget _buildGradeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(AppLocalizations.of(context).signupResumeGradeLabel),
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
            controller: _gradeController,
            focusNode: _gradeFocusNode,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
            onChanged: (val) => _grade.value = val,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
            decoration: InputDecoration(
              hintText: '0.0',
              hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        4.verticalSpace,
        Padding(
          padding: EdgeInsets.only(left: 4.w),
          child: Text(
            AppLocalizations.of(context).signupResumeGradeInGpa,
            style: AppTextStyleSU.regular14(
              AppColors.secondaryText,
            ).copyWith(letterSpacing: 0.384),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return ValueListenableBuilder<String>(
      valueListenable: _degreeName,
      builder: (_, degreeName, __) {
        return ValueListenableBuilder<String?>(
          valueListenable: _degreeType,
          builder: (_, degreeType, __) {
            return ValueListenableBuilder<String>(
              valueListenable: _university,
              builder: (_, university, __) {
                final isEnabled =
                    degreeName.isNotEmpty &&
                    degreeType != null &&
                    university.isNotEmpty;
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
                              AppLocalizations.of(context).signupResumeSkip,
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
                                        AppLocalizations.of(context).signupResumeNext,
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
