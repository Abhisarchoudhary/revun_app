import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/tenant_account_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.currentPassword});

  /// When opened after verifying password, the verified current password.
  final String? currentPassword;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _newPassCtrl = TextEditingController();
  final TextEditingController _confirmPassCtrl = TextEditingController();

  final FocusNode _newPassFocusNode = FocusNode();
  final FocusNode _confirmPassFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  bool _obscureNew = true;
  bool _obscureConfirm = true;

  // Validation States
  bool _lengthValid = false;
  bool _numberValid = false;
  bool _upperValid = false;
  bool _specialValid = false;
  bool _noSpaceValid = false; // Starts false (Red) per Image 1
  bool _lowerValid = false;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _newPassCtrl.addListener(_validatePassword);
    _confirmPassCtrl.addListener(() => setState(() {}));
    _newPassFocusNode.addListener(_updateKeyboardVisibility);
    _confirmPassFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _newPassFocusNode.hasFocus || _confirmPassFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _newPassFocusNode.removeListener(_updateKeyboardVisibility);
    _confirmPassFocusNode.removeListener(_updateKeyboardVisibility);
    _newPassFocusNode.dispose();
    _confirmPassFocusNode.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  void _validatePassword() {
    String val = _newPassCtrl.text;
    setState(() {
      // Logic: If empty, everything is false (Red) to match Image 1
      if (val.isEmpty) {
        _lengthValid = false;
        _numberValid = false;
        _upperValid = false;
        _specialValid = false;
        _noSpaceValid = false;
        _lowerValid = false;
        return;
      }

      _lengthValid = val.length >= 8 && val.length <= 25;
      _numberValid = val.contains(RegExp(r'[0-9]'));
      _upperValid = val.contains(RegExp(r'[A-Z]'));
      _specialValid = val.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
      _noSpaceValid = !val.contains(' ');
      _lowerValid = val.contains(RegExp(r'[a-z]'));
    });
  }

  bool get _isFormValid {
    return _lengthValid &&
        _numberValid &&
        _upperValid &&
        _specialValid &&
        _noSpaceValid &&
        _lowerValid &&
        _newPassCtrl.text.isNotEmpty &&
        _newPassCtrl.text == _confirmPassCtrl.text;
  }

  Future<void> _submit() async {
    if (!_isFormValid || _isSubmitting) return;
    setState(() {
      _isSubmitting = true;
    });
    try {
      final response = await TenantAccountService.changePassword(
        currentPassword: widget.currentPassword ?? '',
        newPassword: _newPassCtrl.text.trim(),
      );
      final success =
          response != null &&
          (response['success'] == true || response['status'] == true);
      if (success) {
        if (mounted) {
          try {
            final authCubit = context.read<AuthCubit>();
            // Update local auth state immediately so UI reacts in real-time.
            authCubit.markHasPasswordSet();
            // Optionally refresh from API to keep user data fully in sync.
            authCubit.getMeData();
          } catch (_) {}
          ShowAppMessage.showToast(
            AppLocalizations.of(context).resetPasswordChangedSuccess,
          );
          Navigator.pop(context);
        }
      } else {
        final message =
            response?['message'] as String? ??
            AppLocalizations.of(context).resetPasswordChangeFailed;
        ShowAppMessage.showToast(message, type: ToastType.error);
      }
    } catch (_) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).resetPasswordSomethingWentWrong,
        type: ToastType.error,
      );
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
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).resetPasswordChangePassword,
      ),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 30.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- New Password ---
                        Text(
                          AppLocalizations.of(context).resetPasswordNewPassword,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),
                        8.verticalSpace,
                        _buildPasswordField(
                          controller: _newPassCtrl,
                          obscure: _obscureNew,
                          onToggle:
                              () => setState(() => _obscureNew = !_obscureNew),
                          focusNode: _newPassFocusNode,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) {
                            FocusScope.of(
                              context,
                            ).requestFocus(_confirmPassFocusNode);
                          },
                        ),

                        12.verticalSpace,

                        // --- VALIDATION WRAP ---
                        // Items flow naturally to the next line
                        Wrap(
                          spacing: 12.0, // Horizontal gap
                          runSpacing: 8.0, // Vertical gap
                          children: [
                            _buildValidationTag(
                              AppLocalizations.of(
                                context,
                              ).resetPasswordRuleLength,
                              _lengthValid,
                            ),
                            _buildValidationTag(
                              AppLocalizations.of(
                                context,
                              ).resetPasswordRuleNumber,
                              _numberValid,
                            ),
                            _buildValidationTag(
                              AppLocalizations.of(
                                context,
                              ).resetPasswordRuleUppercase,
                              _upperValid,
                            ),
                            _buildValidationTag(
                              AppLocalizations.of(
                                context,
                              ).resetPasswordRuleSpecial,
                              _specialValid,
                            ),
                            _buildValidationTag(
                              AppLocalizations.of(
                                context,
                              ).resetPasswordRuleNoSpace,
                              _noSpaceValid,
                            ),
                            _buildValidationTag(
                              AppLocalizations.of(
                                context,
                              ).resetPasswordRuleLowercase,
                              _lowerValid,
                            ),
                          ],
                        ),

                        24.verticalSpace,

                        // --- Confirm Password ---
                        Text(
                          AppLocalizations.of(
                            context,
                          ).resetPasswordConfirmPassword,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),
                        8.verticalSpace,
                        _buildPasswordField(
                          controller: _confirmPassCtrl,
                          obscure: _obscureConfirm,
                          onToggle:
                              () => setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              ),
                          focusNode: _confirmPassFocusNode,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                        ),
                      ],
                    ),
                  ),
                ),

                if (_isKeyboardVisible)
                  KeyboardToolbar(
                    focusNodes: [_newPassFocusNode, _confirmPassFocusNode],
                    onDone: () {
                      if (_isFormValid && !_isSubmitting) _submit();
                    },
                  )
                else
                  Padding(
                    padding: EdgeInsets.all(24.w),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton(
                        onPressed:
                            _isFormValid && !_isSubmitting ? _submit : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.newPrimaryColor,
                          disabledBackgroundColor:
                              AppColors.lightGrayBorderColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),

                        child:
                            _isSubmitting
                                ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.textWhiteColor,
                                    ),
                                  ),
                                )
                                : Text(
                                  AppLocalizations.of(
                                    context,
                                  ).resetPasswordSetNewPassword,
                                  style: AppTextStyleSU.semiBold16(
                                    _isFormValid
                                        ? AppColors.textWhiteColor
                                        : AppColors.buttonDisabledColor,
                                  ),
                                ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [_newPassFocusNode, _confirmPassFocusNode],
                onDone: () {
                  if (_isFormValid && !_isSubmitting) _submit();
                },
              ),
            ),
        ],
      ),
    );
  }

  // --- HELPERS ---

  Widget _buildPasswordField({
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      obscureText: obscure,
      // Use bold, larger dots for password
      style:
          obscure
              ? AppTextStyleSU.semiBold16(AppColors.primaryText)
              : AppTextStyleSU.semiBold16(AppColors.primaryText).copyWith(
                fontSize: 16,
                fontWeight: FontWeight.normal,
                letterSpacing: 0,
              ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightGrayBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryColor),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: AppColors.activeBorderColor,
            size: 20,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }

  Widget _buildValidationTag(String text, bool isValid) {
    final Color color =
        isValid ? AppColors.verifyColor : AppColors.errorTextColor;
    // Icon on the RIGHT side as per image
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: AppTextStyleSU.regular14(color)),
        4.horizontalSpace,
        // Circle Icon
        !isValid
            ? Container(
              width: 14.w,
              height: 14.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1),
              ),
              child: Center(
                child: Icon(
                  isValid
                      ? Icons.check
                      : Icons.priority_high, // Check or Exclamation
                  size: 10.h,
                  color: color,
                ),
              ),
            )
            : Icon(
              Icons.check, // Check or Exclamation
              size: 14.h,
              color: color,
            ),
      ],
    );
  }
}
