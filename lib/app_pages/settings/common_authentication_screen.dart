import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/accounts_detail/reset_password_page.dart';
import 'package:revun/app_pages/settings/cubit/validate_password_cubit.dart';
import 'package:revun/app_pages/settings/cubit/validate_password_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Common authentication screen for password verification.
/// Used before sensitive operations (e.g. change email, change phone).
class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({
    super.key,
    this.title = 'Verification',
    this.titleText,
    this.onPasswordVerified,
    this.onPasswordVerifiedWithPassword,
  });

  final String title;
  final String? titleText;
  /// Called when password is valid (no password passed).
  final VoidCallback? onPasswordVerified;

  /// Called when password is valid with the verified password (e.g. for change-phone send-otp).
  final void Function(String password)? onPasswordVerifiedWithPassword;

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  bool _isPasswordVisible = false;
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _isKeyboardVisible = false;


  @override
  initState() {
    super.initState();
    _passwordController.addListener(() {
      setState(() {});
    });
    _passwordFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _passwordFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _passwordFocusNode.removeListener(_onFocusChanged);
    _passwordFocusNode.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    final password = _passwordController.text.trim();
    final success = await context
        .read<ValidatePasswordCubit>()
        .validatePassword(password);
    if (success && mounted) {
      widget.onPasswordVerifiedWithPassword?.call(password);
      widget.onPasswordVerified?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(title: widget.title),
      body: Stack(
        children: [
          SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
          child: BlocListener<ValidatePasswordCubit, ValidatePasswordState>(
            listener: (context, state) {
              print('state.errorMessage----- ${state.isPasswordLoading}');
              // if (state.errorMessage != null) {
              //   ShowAppMessage.showToast(
              //     state.errorMessage!,
              //     type: ToastType.error,
              //   );
              // }
              print('state.errorMessage----- ${state.isPasswordLoading}');
              // TODO: implement listener
            },
            child: BlocBuilder<ValidatePasswordCubit, ValidatePasswordState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    30.verticalSpace,
                    Text(
                      widget.titleText ??
                          AppLocalizations.of(context).authEnterPassword,
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                    10.verticalSpace,
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextFormField(
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleVerify(),
                        obscureText: !_isPasswordVisible,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.primaryColor,
                          letterSpacing: 2.0,
                        ),
                        decoration: InputDecoration(
                          hintText: '',
                          hintStyle: TextStyle(
                            color: AppColors.subTextColor2.withOpacity(0.5),
                            letterSpacing: 2.0,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.backButtonBorderColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primaryColor,
                            ),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.subTextColor2,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ChangePasswordScreen(),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          AppLocalizations.of(context).authForgotPassword,
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryColor,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const Spacer(),
                    BlocBuilder<ValidatePasswordCubit, ValidatePasswordState>(
                      builder: (context, state) {
                        print(
                          'state.isPasswordLoading----- ${state.isPasswordLoading}',
                        );
                        return Padding(
                          padding: EdgeInsets.fromLTRB(0, 12, 0, 0),
                          child: AppCommonButton(
                            text: AppLocalizations.of(context).authVerify,
                            onPressed: _handleVerify,
                            isDisabled:
                                state.isPasswordLoading ||
                                _passwordController.text.isEmpty,
                            // isDisabled: state.errorMessage != null,
                            isLoading: state.isPasswordLoading,
                            height: 50.h,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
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
                focusNodes: [_passwordFocusNode],
                onDone: _handleVerify,
              ),
            ),
        ],
      ),
    );
  }
}
