import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/tenant_account_service.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class ForgotPasswordNewPasswordView extends StatefulWidget {
  final String resetToken;

  const ForgotPasswordNewPasswordView({super.key, required this.resetToken});

  @override
  State<ForgotPasswordNewPasswordView> createState() =>
      _ForgotPasswordNewPasswordViewState();
}

class _ForgotPasswordNewPasswordViewState
    extends State<ForgotPasswordNewPasswordView> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  bool _isKeyboardVisible = false;
  bool _isSubmitting = false;
  String _errorText = '';

  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _hasNumber = false;
  bool _hasNoSpace = false;
  bool _hasValidLength = false;
  bool _hasSpecialCharacter = false;

  @override
  void initState() {
    super.initState();
    _passwordFocusNode.addListener(_updateKeyboardVisibility);
    _confirmPasswordFocusNode.addListener(_updateKeyboardVisibility);
    _passwordController.addListener(_onPasswordChanged);
    _confirmPasswordController.addListener(() => setState(() {}));
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _passwordFocusNode.hasFocus || _confirmPasswordFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  void _onPasswordChanged() {
    final value = _passwordController.text;
    setState(() {
      _hasUppercase = value.contains(RegExp(r'[A-Z]'));
      _hasLowercase = value.contains(RegExp(r'[a-z]'));
      _hasNumber = value.contains(RegExp(r'[0-9]'));
      _hasNoSpace = value.isNotEmpty && !value.contains(' ');
      _hasValidLength = value.length >= 8 && value.length <= 25;
      _hasSpecialCharacter = value.contains(RegExp(r'[^\w\s]'));
      _errorText = '';
    });
  }

  bool get _isValid =>
      _hasUppercase &&
      _hasLowercase &&
      _hasNumber &&
      _hasNoSpace &&
      _hasValidLength &&
      _hasSpecialCharacter;

  bool get _isMatch =>
      _passwordController.text.isNotEmpty &&
      _passwordController.text == _confirmPasswordController.text;

  bool get _showMismatchError {
    final confirm = _confirmPasswordController.text;
    if (confirm.isEmpty) return false;
    if (!_passwordController.text.startsWith(confirm)) return true;
    return false;
  }

  @override
  void dispose() {
    _passwordFocusNode.removeListener(_updateKeyboardVisibility);
    _confirmPasswordFocusNode.removeListener(_updateKeyboardVisibility);
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_isValid || !_isMatch || _isSubmitting) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorText = '';
    });
    try {
      final response = await TenantAccountService.forgotPasswordReset(
        resetToken: widget.resetToken,
        newPassword: _passwordController.text.trim(),
      );
      final success = response != null &&
          (response['success'] == true || response['status'] == true);
      if (success) {
        if (!mounted) return;
        ShowAppMessage.showToast(
          AppLocalizations.of(context).forgotPasswordResetSuccess,
        );
        NavigationService.navigateToAndRemoveAll(AppRoutes.loginView);
      } else {
        setState(() {
          _errorText = (response?['message'] as String?) ??
              AppLocalizations.of(context).forgotPasswordResetFailed;
        });
      }
    } catch (_) {
      setState(() {
        _errorText = AppLocalizations.of(context).somethingWentWrongTryAgain;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: '',
      ),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      24.verticalSpace,
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(context)
                                  .createNewPasswordTitlePrefix,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryText,
                              ),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context)
                                  .createNewPasswordTitleHighlight,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.blueSegment,
                              ),
                            ),
                          ],
                        ),
                      ),
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(context).newPasswordLabel,
                        style: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                      ),
                      8.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: AppTextField(
                          controller: _passwordController,
                          focusNode: _passwordFocusNode,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) {
                            FocusScope.of(context)
                                .requestFocus(_confirmPasswordFocusNode);
                          },
                          focusedColor: AppColors.lightText,
                          hintText: '',
                          isPassword: true,
                          hintStyle: AppTextStyleSU.regular14(
                            AppColors.lightText,
                          ),
                          keyboardType: TextInputType.visiblePassword,
                          borderColor: AppColors.backButtonBorderColor,
                        ),
                      ),
                      16.verticalSpace,
                      Wrap(
                        spacing: 0,
                        runSpacing: 8.h,
                        children: [
                          _buildValidationRow(
                            AppLocalizations.of(context)
                                .passwordRuleCharacters,
                            _hasValidLength,
                            _passwordController.text.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).passwordRuleNumber,
                            _hasNumber,
                            _passwordController.text.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).passwordRuleUppercase,
                            _hasUppercase,
                            _passwordController.text.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context)
                                .passwordRuleSpecialCharacter,
                            _hasSpecialCharacter,
                            _passwordController.text.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).passwordRuleNoSpace,
                            _hasNoSpace,
                            _passwordController.text.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).passwordRuleLowercase,
                            _hasLowercase,
                            _passwordController.text.isNotEmpty,
                          ),
                        ],
                      ),
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(context).confirmPasswordLabel,
                        style: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                      ),
                      8.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: AppTextField(
                          controller: _confirmPasswordController,
                          focusNode: _confirmPasswordFocusNode,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            FocusScope.of(context).unfocus();
                            if (_isValid && _isMatch) _submit();
                          },
                          focusedColor: AppColors.lightText,
                          hintText: '',
                          isPassword: true,
                          hintStyle: AppTextStyleSU.regular14(
                            AppColors.lightText,
                          ),
                          keyboardType: TextInputType.visiblePassword,
                          borderColor: AppColors.backButtonBorderColor,
                        ),
                      ),
                      Visibility(
                        visible: _showMismatchError,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            AppLocalizations.of(context)
                                .passwordsDoNotMatch,
                            textAlign: TextAlign.left,
                            style: AppTextStyleSU.regular14(
                              AppColors.errorTextColor,
                              textHeight: 1.40,
                            ).copyWith(letterSpacing: .38),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: _errorText.isNotEmpty,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            _errorText,
                            textAlign: TextAlign.left,
                            style: AppTextStyleSU.regular14(
                              AppColors.errorTextColor,
                              textHeight: 1.40,
                            ).copyWith(letterSpacing: .38),
                          ),
                        ),
                      ),
                      40.verticalSpace,
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: AppCommonButton(
                          text: AppLocalizations.of(context).confirmButton,
                          isLoading: _isSubmitting,
                          onPressed: _submit,
                          isDisabled: !(_isValid && _isMatch),
                          borderRadius: BorderRadius.circular(16),
                          borderColor: AppColors.lightGrayBorderColor,
                        ),
                      ),
                      24.verticalSpace,
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [_passwordFocusNode, _confirmPasswordFocusNode],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildValidationRow(String label, bool isValid, bool hasTyped) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyleSU.regular13(
            isValid
                ? AppColors.verifyColor
                : hasTyped
                    ? AppColors.errorColor
                    : AppColors.lightText,
          ),
        ),
        4.horizontalSpace,
        Visibility(
          visible: hasTyped,
          child: Icon(
            isValid ? Icons.check : Icons.error_outline,
            color: isValid ? Colors.green : Colors.red,
            size: 16,
          ),
        ),
        12.horizontalSpace,
      ],
    );
  }
}
