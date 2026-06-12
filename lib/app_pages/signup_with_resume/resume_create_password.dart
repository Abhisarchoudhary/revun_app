import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/app_pages/auth/model/request_models/create_password_model.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class ResumeCreatePassword extends StatefulWidget {
  final String flow;
  final String email;

  const ResumeCreatePassword({super.key, this.flow = 'resume', this.email = ''});

  @override
  State<ResumeCreatePassword> createState() => _ResumeCreatePasswordState();
}

class _ResumeCreatePasswordState extends State<ResumeCreatePassword> {
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  final ValueNotifier<String> _password = ValueNotifier('');
  final ValueNotifier<String> _confirmPassword = ValueNotifier('');
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);

  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _passwordFocusNode.hasFocus || _confirmPasswordFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _passwordFocusNode.addListener(_updateKeyboardVisibility);
    _confirmPasswordFocusNode.addListener(_updateKeyboardVisibility);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _isLoading.dispose();
    _passwordFocusNode.removeListener(_updateKeyboardVisibility);
    _confirmPasswordFocusNode.removeListener(_updateKeyboardVisibility);
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  bool _hasLength(String pw) => pw.length >= 8 && pw.length <= 25;

  bool _hasNumber(String pw) => pw.contains(RegExp(r'[0-9]'));

  bool _hasUppercase(String pw) => pw.contains(RegExp(r'[A-Z]'));

  bool _hasSpecialChar(String pw) =>
      pw.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]'));

  bool _hasNoSpace(String pw) => !pw.contains(' ');

  bool _hasLowercase(String pw) => pw.contains(RegExp(r'[a-z]'));

  bool _allRulesPass(String pw) {
    return _hasLength(pw) &&
        _hasNumber(pw) &&
        _hasUppercase(pw) &&
        _hasSpecialChar(pw) &&
        _hasNoSpace(pw) &&
        _hasLowercase(pw);
  }

  Future<void> _onNext() async {
    final pw = _passwordController.text;
    final cpw = _confirmPasswordController.text;
    if (_password.value != pw) _password.value = pw;
    if (_confirmPassword.value != cpw) _confirmPassword.value = cpw;
    if (!_allRulesPass(pw) || pw != cpw || pw.isEmpty) return;
    if (_isLoading.value) return;

    _isLoading.value = true;
    try {
      final response = await AuthServices.createPassword(
        CreatePasswordModel(password: pw, confirmPassword: cpw),
      );

      if (!mounted) return;
      if (response?.status != true) return;

      if (widget.flow == 'manual') {
        Navigator.pushNamed(
          context,
          AppRoutes.manualPersonalDetails,
          arguments: {'email': widget.email},
        );
      } else {
        Navigator.pushNamed(context, AppRoutes.resumePersonalDetails);
      }
    } finally {
      if (mounted) _isLoading.value = false;
    }
  }

  void _handleFormSubmit() {
    FocusManager.instance.primaryFocus?.unfocus();
    _onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: '',
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    _buildTitle(),
                    32.verticalSpace,
                    _buildNewPasswordField(),
                    16.verticalSpace,
                    _buildValidationRules(),
                    24.verticalSpace,
                    _buildConfirmPasswordField(),
                  ],
                ),
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [_passwordFocusNode, _confirmPasswordFocusNode],
              onDone: _handleFormSubmit,
              doneLabel: AppLocalizations.of(context).accountDetailsDone,
            )
          else
            _buildNextButton(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: AppLocalizations.of(context).accountDetailsCreateNewTitlePart1,
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
          ),
          TextSpan(
            text: AppLocalizations.of(context).accountDetailsCreateNewTitlePassword,
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildNewPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).accountDetailsNewPassword,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
        8.verticalSpace,
        AppTextField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            FocusScope.of(context).requestFocus(_confirmPasswordFocusNode);
          },
          isPassword: true,
          hintText: AppLocalizations.of(context).accountDetailsEnterNewPassword,
          borderColor: AppColors.fieldBorderColor,
          focusedColor: AppColors.fieldBorderColor,
          borderRadius: 8.r,
          onChanged: (value) => _password.value = value,
        ),
      ],
    );
  }

  Widget _buildValidationRules() {
    return ValueListenableBuilder<String>(
      valueListenable: _password,
      builder: (_, pw, __) {
        final rules = <_PasswordRule>[
          _PasswordRule(
            label: AppLocalizations.of(context).accountDetailsPasswordRuleCharacters,
            passed: _hasLength(pw),
          ),
          _PasswordRule(
            label: AppLocalizations.of(context).accountDetailsPasswordRuleOneNumber,
            passed: _hasNumber(pw),
          ),
          _PasswordRule(
            label: AppLocalizations.of(context).accountDetailsPasswordRuleOneUppercase,
            passed: _hasUppercase(pw),
          ),
          _PasswordRule(
            label: AppLocalizations.of(context).accountDetailsPasswordRuleSpecialCharacter,
            passed: _hasSpecialChar(pw),
          ),
          _PasswordRule(
            label: AppLocalizations.of(context).accountDetailsPasswordRuleNoSpace,
            passed: _hasNoSpace(pw) && pw.isNotEmpty,
          ),
          _PasswordRule(
            label: AppLocalizations.of(context).accountDetailsPasswordRuleOneLowercase,
            passed: _hasLowercase(pw),
          ),
        ];

        return Wrap(
          spacing: 8.w,
          runSpacing: 12.h,
          children: rules.map((rule) => _buildRuleChip(rule)).toList(),
        );
      },
    );
  }

  Widget _buildRuleChip(_PasswordRule rule) {
    const Color greenColor = Color(0xFF5EA500);
    final color = rule.passed ? greenColor : AppColors.subTextColor;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(rule.label, style: AppTextStyleSU.regular14(color)),
        if (rule.passed) ...[
          4.horizontalSpace,
          SvgPicture.string(
            '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13.3346 4L6.0013 11.3333L2.66797 8" stroke="#5EA500" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          ),
        ],
      ],
    );
  }

  Widget _buildConfirmPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).accountDetailsConfirmPassword,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
        8.verticalSpace,
        AppTextField(
          controller: _confirmPasswordController,
          focusNode: _confirmPasswordFocusNode,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleFormSubmit(),
          isPassword: true,
          hintText: AppLocalizations.of(context).accountDetailsConfirmYourPassword,
          borderColor: AppColors.fieldBorderColor,
          focusedColor: AppColors.fieldBorderColor,
          borderRadius: 8.r,
          onChanged: (value) => _confirmPassword.value = value,
        ),
      ],
    );
  }

  Widget _buildNextButton() {
    return ValueListenableBuilder<String>(
      valueListenable: _password,
      builder: (_, pw, __) {
        return ValueListenableBuilder<String>(
          valueListenable: _confirmPassword,
          builder: (_, cpw, __) {
            return ValueListenableBuilder<bool>(
              valueListenable: _isLoading,
              builder: (_, isLoading, __) {
                final enabled =
                    _allRulesPass(pw) && pw == cpw && pw.isNotEmpty && !isLoading;

                return Container(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                  color: Colors.white,
                  child: GestureDetector(
                    onTap: enabled ? _onNext : null,
                    child: Container(
                      width: double.infinity,
                      height: 50.h,
                      decoration: BoxDecoration(
                        color: enabled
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
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              AppLocalizations.of(context).accountDetailsNext,
                              style: AppTextStyleSU.semiBold18(
                                enabled
                                    ? Colors.white
                                    : AppColors.disableButtonTextColor,
                              ),
                            ),
                    ),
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

class _PasswordRule {
  final String label;
  final bool passed;

  const _PasswordRule({required this.label, required this.passed});
}
