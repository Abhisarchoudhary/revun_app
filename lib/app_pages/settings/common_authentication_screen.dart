import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/cubit/validate_password_cubit.dart';
import 'package:rypm_app/app_pages/settings/cubit/validate_password_state.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

/// Common authentication screen for password verification.
/// Used before sensitive operations (e.g. change email, change phone).
class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({
    super.key,
    this.title = 'Verification',
    this.onPasswordVerified,
  });

  final String title;
  final VoidCallback? onPasswordVerified;

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  bool _isPasswordVisible = false;
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    final password = _passwordController.text.trim();
    final success = await context.read<ValidatePasswordCubit>().validatePassword(password);
    if (success && mounted) {
      widget.onPasswordVerified?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ValidatePasswordCubit(),
      child: Scaffold(
        appBar: CommonAppbar(title: widget.title),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
            child: BlocConsumer<ValidatePasswordCubit, ValidatePasswordState>(
              listenWhen: (prev, curr) =>
                  curr.errorMessage != prev.errorMessage &&
                  curr.errorMessage != null,
              listener: (context, state) {
                if (state.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: Colors.red,
                    ),
                  );
                  context.read<ValidatePasswordCubit>().clearError();
                }
              },
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    30.verticalSpace,
                    Text(
                      'Enter password',
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                    10.verticalSpace,
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextFormField(
                        controller: _passwordController,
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
                          // Handle forgot password
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Forgot password?',
                          style: AppTextStyleSU.regular14(AppColors.primaryColor)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: EdgeInsets.fromLTRB(0, 12, 0, 10),
                      child: AppCommonButtonContainer(
                        text: 'Verify',
                        onPressed: _handleVerify,
                        isDisabled: state.isLoading,
                        isLoading: state.isLoading,
                        height: 50.h,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
