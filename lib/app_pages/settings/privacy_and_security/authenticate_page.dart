import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/tenant_account_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/reset_password_page.dart';
import 'package:revun/app_pages/settings/cubit/validate_password_cubit.dart';
import 'package:revun/app_pages/settings/cubit/validate_password_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({
    super.key,
    this.exportFrom,
    this.exportTo,
    this.exportInclude,
  });

  /// When set, after password verification the export API is called and user is notified.
  final String? exportFrom;
  final String? exportTo;
  final List<String>? exportInclude;

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  bool _isPasswordVisible = false;
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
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

  bool get _isPasswordEmpty => _passwordController.text.trim().isEmpty;

  Future<void> _handleExport() async {
    final password = _passwordController.text.trim();
    final cubit = context.read<ValidatePasswordCubit>();
    final success = await cubit.validatePassword(password);
    print('success----- $success');
    if (!success || !mounted) return;

    final from = widget.exportFrom;
    final to = widget.exportTo;
    final include = widget.exportInclude;
    final isExportFlow =
        from != null && to != null && include != null && include.isNotEmpty;
    print('isExportFlow----- $include');
    if (isExportFlow) {
      try {
        final response = await TenantAccountService.exportMyData(
          from: from,
          to: to,
          include: include,
        );
        // if (!mounted) return;
        print('response----- $response');
        if (response != null && response['success'] == true) {
          ShowAppMessage.showToast(
            AppLocalizations.of(context).authDataExportInProcess,
          );
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        } else {
          final message =
              response?['message'] as String? ??
              AppLocalizations.of(context).authFailedToStartExport;
          ShowAppMessage.showToast(message, type: ToastType.error);
        }
      } catch (e) {
        if (mounted) {
          ShowAppMessage.showToast(
            AppLocalizations.of(context).authSomethingWentWrongTryAgain,
            type: ToastType.error,
          );
        }
      }
    } else {
      if (mounted) Navigator.of(context).pop();
    }
  }

  String _getDisplayEmail() {
    try {
      final accountCubit = context.read<AuthCubit>();
      final info = accountCubit.state.userData?.email;
      if (info != null && info.isNotEmpty) return info;
    } catch (_) {}
    return AppLocalizations.of(context).authYourRegisteredEmail;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(title: AppLocalizations.of(context).authExportData),
      body: Stack(
        children: [
          SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 16.0, top: 30.h, right: 16),
          child: BlocListener<ValidatePasswordCubit, ValidatePasswordState>(
            listener: (context, state) {
              if (state.errorMessage != null &&
                  state.errorMessage!.isNotEmpty) {
                ShowAppMessage.showToast(
                  state.errorMessage!,
                  type: ToastType.error,
                );
                context.read<ValidatePasswordCubit>().clearError();
              }
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).authAuthentication,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                ),
                16.verticalSpace,
                RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.3),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context).authSecurityConfirmPassword,
                      ),
                      TextSpan(
                        text: _getDisplayEmail(),
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor2,
                        ).copyWith(
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: AppColors.subTextColor2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  AppLocalizations.of(context).authEnterPassword,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextFormField(
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleExport(),
                    obscureText: !_isPasswordVisible,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.primaryColor,
                      letterSpacing: 2.0,
                    ),
                    decoration: InputDecoration(
                      hintText: '•••••••••',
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
                    return Padding(
                      padding: EdgeInsets.fromLTRB(0, 12, 0, 12),
                      child: AppCommonButton(
                        text: AppLocalizations.of(context).authExport,
                        onPressed: _handleExport,
                        isLoading: state.isPasswordLoading,
                        isDisabled: _isPasswordEmpty,
                        height: 50.h,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    );
                  },
                ),
              ],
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
                onDone: _handleExport,
              ),
            ),
        ],
      ),
    );
  }
}
