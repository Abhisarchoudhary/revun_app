import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/app_pages/auth/services/social_services.dart';
import 'package:revun/common_widget/app_common_dialog.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class ManualEmailSignup extends StatefulWidget {
  const ManualEmailSignup({super.key});

  @override
  State<ManualEmailSignup> createState() => _ManualEmailSignupState();
}

class _ManualEmailSignupState extends State<ManualEmailSignup> {
  late final TextEditingController _emailController;
  final ValueNotifier<String> _emailNotifier = ValueNotifier('');
  final ValueNotifier<bool> _showDialog = ValueNotifier(false);

  final FocusNode _emailFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _emailController.addListener(() {
      _emailNotifier.value = _emailController.text;
    });
    _emailFocusNode.addListener(_updateKeyboardVisibility);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailNotifier.dispose();
    _showDialog.dispose();
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.dispose();
    super.dispose();
  }

  Future<void> _onVerify() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isLoading) return;

    FocusScope.of(context).unfocus();
    authCubit.onEmailChanged(email);

    final result = await authCubit.sendOtpApiCall(
      type: 'email',
      checkExists: true,
    );

    if (!mounted) return;

    if (result.success) {
      Navigator.pushNamed(
        context,
        AppRoutes.resumeEmailOtp,
        arguments: {'email': email, 'flow': "manual"},
      );
    } else {
      _showEmailExistsDialog(email);
    }
  }

  void _showEmailExistsDialog(String email) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (_) => AppCommonDialog(
        title: AppLocalizations.of(context).signupResumeEmailAlreadyConnected,
        titleStyle: AppTextStyleSU.semiBold20(
          AppColors.primaryText,
        ).copyWith(height: 1.35),
        description: AppLocalizations.of(context).signupResumeWantToLoginInstead,
        primaryButtonText: AppLocalizations.of(context).signupResumeGoToLogin,
        bottomText: AppLocalizations.of(context).signupResumeClose,
        bottomTextStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
        onPrimaryPressed: () {
          Navigator.of(context).pop();
          NavigationService.navigateTo(
            AppRoutes.loginWithEmailView,
            arguments: {
              'comingFrom': AuthType.loginWithEmail.name.toString(),
              'email': email,
            },
          );
        },
        isDivider: false,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _onSocialLogin(AuthProviderType provider) async {
    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isLoading) return;

    if (provider == AuthProviderType.facebook && Platform.isIOS) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          contentTextStyle: AppTextStyleSU.regular14(AppColors.primaryText),
          title: Text(AppLocalizations.of(context).signupResumeFacebookSignin),
          content: Text(
            AppLocalizations.of(context).signupResumeFacebookFeatureLive,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context).signupResumeOk),
            ),
          ],
        ),
      );
      return;
    }

    authCubit.updateSocialIndex(provider.index);
    authCubit.setLoading(true);

    final authService = SocialAuthService();
    try {
      SocialAuthResult? result;
      switch (provider) {
        case AuthProviderType.google:
          result = await authService.signInWithGoogle();
          break;
        case AuthProviderType.apple:
          result = await authService.signInWithApple();
          break;
        case AuthProviderType.facebook:
          result = await authService.signInWithFacebook();
          break;
      }

      if (!mounted) return;

      if (result == null) {
        authCubit.setLoading(false);
        return;
      }

      await _runSocialApiCalls(result, authService, provider);
    } catch (_) {
      if (mounted) authCubit.setLoading(false);
    }
  }

  Future<void> _runSocialApiCalls(
    SocialAuthResult result,
    SocialAuthService authService,
    AuthProviderType provider,
  ) async {
    final user = result.userCredential.user;
    await authService.requestNotificationPermission();
    final fcmToken = await authService.getFCMToken();

    if (!mounted) return;
    final authCubit = context.read<AuthCubit>();

    final model = SignUpModel(
      firstName: user?.displayName,
      email: user?.email,
      authType: AuthType.googleSignup.name,
      deviceToken: fcmToken,
    );

    authCubit.onEmailChanged(user?.email ?? '');
    authCubit.setSocialData(
      user?.email ?? '',
      provider.name,
      user?.uid ?? '',
      user?.displayName ?? '',
    );
    authCubit.setSignUpModel(model);

    await authCubit.socialLoginApiCall(
      context,
      idToken: result.idToken,
      accessToken: result.accessToken,
    );
  }

  void _onSignIn() {
    _showDialog.value = false;
    Navigator.pushNamed(context, AppRoutes.loginView);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: AppColors.primaryText,
                size: 24.sp,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          20.verticalSpace,
                          _buildTitle(),
                          32.verticalSpace,
                          _buildEmailField(),
                          32.verticalSpace,
                          _buildVerifyButton(),
                          32.verticalSpace,
                          _buildOrDivider(),
                          32.verticalSpace,
                          _buildSocialLoginRow(),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_isKeyboardVisible)
                  KeyboardToolbar(
                    focusNodes: [_emailFocusNode],
                    onDone: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    doneLabel: AppLocalizations.of(context).signupResumeDone,
                  )
                else
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      children: [
                        _buildLanguageSelector(),
                        16.verticalSpace,
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        _buildDialogOverlay(),
      ],
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: AppLocalizations.of(context).signupResumeSignUpWith,
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
          ),
          TextSpan(
            text: AppLocalizations.of(context).signupResumeEmail,
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
          child: Text(
            AppLocalizations.of(context).signupResumeEmail,
            style: AppTextStyleSU.regular16(
              AppColors.secondaryText,
            ).copyWith(letterSpacing: 0.32),
          ),
        ),
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
          ),
          alignment: Alignment.center,
          child: TextField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
            style: AppTextStyleSU.regular16(AppColors.primaryText),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).signupResumeEnterYourEmail,
              hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
            ),
          ),
        ),
        8.verticalSpace,
        Padding(
          padding: EdgeInsets.only(left: 4.w),
          child: Text(
            AppLocalizations.of(context).signupResumeSendCodeToVerifyEmail,
            style: AppTextStyleSU.regular14(AppColors.secondaryText),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifyButton() {
    return ValueListenableBuilder<String>(
      valueListenable: _emailNotifier,
      builder: (_, email, __) {
        final bool enabled = email.trim().isNotEmpty;
        return BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (p, c) => p.isLoading != c.isLoading,
          builder: (context, state) {
            final bool tappable = enabled && !state.isLoading;
            return GestureDetector(
              onTap: tappable ? _onVerify : null,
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
                child: state.isLoading
                    ? SizedBox(
                        width: 24.w,
                        height: 24.w,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        AppLocalizations.of(context).signupResumeVerify,
                        style: AppTextStyleSU.semiBold18(
                          enabled
                              ? Colors.white
                              : AppColors.disableButtonTextColor,
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOrDivider() {
    return Row(
      children: [
        Expanded(
          child: Divider(color: AppColors.fieldBorderColor, thickness: 1),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            AppLocalizations.of(context).signupResumeOr,
            style: AppTextStyleSU.regular14(AppColors.secondaryText),
          ),
        ),
        Expanded(
          child: Divider(color: AppColors.fieldBorderColor, thickness: 1),
        ),
      ],
    );
  }

  Widget _buildSocialLoginRow() {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (p, c) => p.isLoading != c.isLoading,
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _socialButton(
              onTap: () => _onSocialLogin(AuthProviderType.google),
              child: SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M37.7277 21.2581H36.6V21.2H24V26.8H31.9121C30.7578 30.0599 27.6561 32.4 24 32.4C19.3611 32.4 15.6 28.6389 15.6 24C15.6 19.3611 19.3611 15.6 24 15.6C26.1413 15.6 28.0894 16.4078 29.5727 17.7273L33.5326 13.7674C31.0322 11.4371 27.6876 10 24 10C16.2685 10 10 16.2685 10 24C10 31.7315 16.2685 38 24 38C31.7315 38 38 31.7315 38 24C38 23.0613 37.9034 22.145 37.7277 21.2581Z" fill="#FFC107"/>
<path d="M11.6172 17.4837L16.2169 20.857C17.4615 17.7756 20.4757 15.6 24.003 15.6C26.1443 15.6 28.0924 16.4078 29.5757 17.7273L33.5356 13.7674C31.0352 11.4371 27.6906 10 24.003 10C18.6256 10 13.9622 13.0359 11.6172 17.4837Z" fill="#FF3D00"/>
<path d="M23.9987 37.9981C27.6149 37.9981 30.9007 36.6142 33.385 34.3637L29.052 30.6971C27.5994 31.8025 25.824 32.4001 23.9987 32.3981C20.3573 32.3981 17.2654 30.0762 16.1006 26.8359L11.5352 30.3534C13.8522 34.8873 18.5576 37.9981 23.9987 37.9981Z" fill="#4CAF50"/>
<path d="M37.7277 21.2573H36.6V21.1992H24V26.7992H31.9121C31.3599 28.3507 30.3653 29.7064 29.0512 30.6989L29.0533 30.6975L33.3863 34.3641C33.0797 34.6427 38 30.9992 38 23.9992C38 23.0605 37.9034 22.1442 37.7277 21.2573Z" fill="#1976D2"/>
</svg>
''',
              ),
            ),
            32.horizontalSpace,
            _socialButton(
              onTap: () => _onSocialLogin(AuthProviderType.apple),
              child: SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M31.6634 36.8766C30.1773 38.3542 28.5547 38.1209 26.9928 37.421C25.3398 36.7055 23.8234 36.6744 22.0795 37.421C19.8958 38.3853 18.7433 38.1053 17.4392 36.8766C10.0389 29.0532 11.1308 17.1391 19.5319 16.7036C21.5791 16.8125 23.0045 17.8546 24.2025 17.9479C25.9919 17.5746 27.7055 16.5014 29.6162 16.6414C31.906 16.828 33.6348 17.7612 34.7721 19.441C30.0408 22.3496 31.163 28.7421 35.5 30.5307C34.6356 32.8638 33.5135 35.1813 31.6482 36.8922L31.6634 36.8766ZM24.0509 16.6103C23.8234 13.1418 26.5682 10.28 29.7224 10C30.1621 14.0128 26.1739 16.9991 24.0509 16.6103Z" fill="#1D1D1D"/>
</svg>
''',
              ),
            ),
            32.horizontalSpace,
            _socialButton(
              onTap: () => _onSocialLogin(AuthProviderType.facebook),
              child: SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_208_21525)">
<path d="M38 24C38 16.2681 31.7319 10 24 10C16.2681 10 10 16.2681 10 24C10 30.9877 15.1196 36.7797 21.8125 37.8299V28.0469H18.2578V24H21.8125V20.9156C21.8125 17.4069 23.9027 15.4687 27.1006 15.4687C28.6322 15.4687 30.2344 15.7422 30.2344 15.7422V19.1875H28.4691C26.7299 19.1875 26.1875 20.2667 26.1875 21.3739V24H30.0703L29.4496 28.0469H26.1875V37.8299C32.8804 36.7797 38 30.9879 38 24Z" fill="#1877F2"/>
</g>
<defs>
<clipPath id="clip0_208_21525">
<rect width="28" height="28" fill="white" transform="translate(10 10)"/>
</clipPath>
</defs>
</svg>
''',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _socialButton({required VoidCallback onTap, required Widget child}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (context.read<AuthCubit>().state.isLoading) return;
        onTap();
      },
      child: child,
    );
  }

  Widget _buildLanguageSelector() {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.backButtonBorderColor, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(ImagePath.englishLanguageIcon, width: 24, height: 24),
            8.horizontalSpace,
            Text(
              AppLocalizations.of(context).signupResumeEnglish,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogOverlay() {
    return ValueListenableBuilder<bool>(
      valueListenable: _showDialog,
      builder: (_, show, __) {
        if (!show) return const SizedBox.shrink();
        return GestureDetector(
          onTap: () => _showDialog.value = false,
          child: Container(
            color: Colors.black.withValues(alpha: 0.5),
            width: double.infinity,
            height: double.infinity,
            alignment: Alignment.center,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 32.w),
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context).signupResumeEmailAlreadyConnected,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    Text(
                      AppLocalizations.of(context).signupResumeWantToSignInInstead,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    GestureDetector(
                      onTap: _onSignIn,
                      child: Container(
                        width: double.infinity,
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: AppColors.newPrimaryColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          AppLocalizations.of(context).signupResumeSignIn,
                          style: AppTextStyleSU.semiBold18(Colors.white),
                        ),
                      ),
                    ),
                    24.verticalSpace,
                    GestureDetector(
                      onTap: () => _showDialog.value = false,
                      child: Text(
                        AppLocalizations.of(context).signupResumeClose,
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
