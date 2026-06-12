import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/tenant_account_service.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' show isValidEmail;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class ForgotPasswordEmailView extends StatefulWidget {
  const ForgotPasswordEmailView({super.key});

  @override
  State<ForgotPasswordEmailView> createState() =>
      _ForgotPasswordEmailViewState();
}

class _ForgotPasswordEmailViewState extends State<ForgotPasswordEmailView> {
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  bool _isLoading = false;
  String _errorText = '';

  @override
  void initState() {
    super.initState();
    _emailFocusNode.addListener(_updateKeyboardVisibility);
    _emailController.addListener(() => setState(() {}));
  }

  void _updateKeyboardVisibility() {
    final hasFocus = _emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    if (!isValidEmail(email)) return;

    setState(() {
      _isLoading = true;
      _errorText = '';
    });

    try {
      final response = await TenantAccountService.forgotPasswordSendOtp(
        email: email,
      );
      final success = response != null &&
          (response['success'] == true || response['status'] == true);
      if (success) {
        if (!mounted) return;
        NavigationService.navigateTo(
          AppRoutes.forgotPasswordOtpView,
          arguments: {'email': email},
        );
      } else {
        setState(() {
          _errorText = (response?['message'] as String?) ??
              AppLocalizations.of(context).forgotPasswordSendOtpFailed;
        });
      }
    } catch (_) {
      setState(() {
        _errorText = AppLocalizations.of(context).somethingWentWrongTryAgain;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = _emailController.text;
    final isEmailValid = isValidEmail(email);
    final backgroundColor = isEmailValid
        ? AppColors.newPrimaryColor
        : AppColors.lightGrayBorderColor;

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
                                  .forgotPasswordTitlePrefix,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryText,
                              ),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context)
                                  .forgotPasswordTitleHighlight,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.newPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      8.verticalSpace,
                      Text(
                        AppLocalizations.of(context).forgotPasswordSubtitle,
                        style: AppTextStyleSU.regular14(
                          AppColors.secondaryText,
                        ),
                      ),
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(context).forgotPasswordEmailLabel,
                        style: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                      ),
                      8.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: AppTextField(
                          borderColor: _emailController.text.isNotEmpty
                              ? AppColors.lightText
                              : AppColors.backButtonBorderColor,
                          focusedColor: AppColors.lightText,
                          controller: _emailController,
                          focusNode: _emailFocusNode,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (isEmailValid && !_isLoading) _sendOtp();
                          },
                          hintStyle: AppTextStyleSU.regular16(
                            AppColors.lightText,
                          ),
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                      Visibility(
                        visible: _errorText.isNotEmpty,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            _errorText,
                            style: AppTextStyleSU.regular14(
                              AppColors.errorTextColor,
                              textHeight: 1.4,
                            ).copyWith(letterSpacing: .38),
                          ),
                        ),
                      ),
                      32.verticalSpace,
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: AppCommonButton(
                          text: AppLocalizations.of(context)
                              .forgotPasswordSendOtpButton,
                          isLoading: _isLoading,
                          onPressed: _sendOtp,
                          backgroundColor: backgroundColor,
                          disabledBackgroundColor:
                              AppColors.lightGrayBorderColor,
                          borderRadius: BorderRadius.circular(16),
                          borderColor: AppColors.lightGrayBorderColor,
                          isDisabled: !isEmailValid,
                        ),
                      ),
                      const Spacer(),
                      158.verticalSpace,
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
              child: KeyboardToolbar(focusNodes: [_emailFocusNode]),
            ),
        ],
      ),
    );
  }
}
