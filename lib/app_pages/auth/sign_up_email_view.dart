import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/app_pages/auth/services/social_services.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_dialog.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../common_widget/app_common_button.dart';
import '../../common_widget/app_textfield.dart';
import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/image_path.dart';
import '../../utils/navigation.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class SignUpEmailView extends StatefulWidget {
  const SignUpEmailView({super.key});

  @override
  State<SignUpEmailView> createState() => _SignUpEmailViewState();
}

class _SignUpEmailViewState extends State<SignUpEmailView> {
  String currentOtp = '';
  final TextEditingController emailController = TextEditingController();
  final FocusNode emailFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    context.read<AuthCubit>().onEmailChanged("");
    emailFocusNode.addListener(_updateKeyboardVisibility);
    super.initState();
  }

  void _updateKeyboardVisibility() {
    final hasFocus = emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    emailFocusNode.removeListener(_updateKeyboardVisibility);
    emailFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: '',
      ),
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top,
                ),
                child: IntrinsicHeight(
                  child: BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      final isActive = state.isEmailValid;
                      final areEmailPasswordEntered =
                          state.areEmailPasswordEntered;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          24.verticalSpace,
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: AppLocalizations.of(context).signUpEmailTitlePrefix,
                                  style: AppTextStyleSU.semiBold24(
                                    AppColors.primaryText,
                                  ),
                                ),
                                TextSpan(
                                  text: AppLocalizations.of(context).signUpEmailTitleHighlight,
                                  style: AppTextStyleSU.semiBold24(
                                    AppColors.blueSegment,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          32.verticalSpace,
                          Text(
                            AppLocalizations.of(context).signUpEmailFieldLabel,
                            textAlign: TextAlign.left,
                            style: AppTextStyleSU.regular16(
                              AppColors.secondaryText,
                            ),
                          ),
                          8.verticalSpace,
                          SizedBox(
                            height: 50.h,
                            child: AppTextField(
                              focusedColor: AppColors.lightText,
                              controller: emailController,
                              focusNode: emailFocusNode,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) {
                                FocusScope.of(context).unfocus();
                              },
                              hintText: '',
                              hintStyle: AppTextStyleSU.regular16(
                                AppColors.lightText,
                              ),
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                              ),
                              keyboardType: TextInputType.emailAddress,
                              onChanged: (email) {
                                context.read<AuthCubit>().onEmailChanged(email);
                              },
                              borderColor: AppColors.backButtonBorderColor,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            AppLocalizations.of(context).signUpEmailConfirmLater,
                            textAlign: TextAlign.left,
                            style: AppTextStyleSU.regular14(
                              AppColors.lightText,
                            ).copyWith(letterSpacing: 0.38),
                          ),
                          32.verticalSpace,
                          SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: AppCommonButton(
                              text: AppLocalizations.of(context).signUpEmailVerifyButton,
                              isDisabled: !isActive,
                              isLoading: state.isLoading,
                              onPressed: () {
                                if (isActive && !state.isLoading) {
                                  _verify();
                                }
                              },
                              disabledBackgroundColor:
                                  AppColors.lightGrayBorderColor,
                              borderRadius: BorderRadius.circular(16),
                              borderColor: AppColors.lightGrayBorderColor,
                            ),
                          ),
                          40.verticalSpace,
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: AppColors.backButtonBorderColor,
                                  thickness: 1,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  AppLocalizations.of(context).authOrDivider,
                                  style: AppTextStyleSU.regular12(
                                    AppColors.lightText,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: AppColors.backButtonBorderColor,
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),
                          22.verticalSpace,
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (context, state) {
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.0.w,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GestureDetector(
                                      onTap: () async {
                                        if (state.isLoading) return;
                                        context
                                            .read<AuthCubit>()
                                            .updateSocialIndex(0);
                                        context.read<AuthCubit>().setLoading(
                                          true,
                                        );
                                        try {
                                          final authService =
                                              SocialAuthService();
                                          final result =
                                              await authService
                                                  .signInWithGoogle();
                                          if (result != null) {
                                            await apiCalls(
                                              result,
                                              authService,
                                              AuthProviderType.google.name,
                                            );
                                          } else {
                                            context
                                                .read<AuthCubit>()
                                                .setLoading(false);
                                          }
                                        } catch (_) {
                                          context.read<AuthCubit>().setLoading(
                                            false,
                                          );
                                        }
                                      },
                                      child: Container(
                                        child: SvgIcon(
                                          assetPath: ImagePath.googleIcon,
                                          width: 50.w,
                                          height: 50.w,
                                        ),
                                      ),
                                    ),
                                    20.horizontalSpace,
                                    GestureDetector(
                                      onTap: () async {
                                        if (state.isLoading) return;
                                        context
                                            .read<AuthCubit>()
                                            .updateSocialIndex(1);
                                        context.read<AuthCubit>().setLoading(
                                          true,
                                        );
                                        try {
                                          final authService =
                                              SocialAuthService();
                                          final result =
                                              await authService
                                                  .signInWithApple();
                                          if (result != null) {
                                            await apiCalls(
                                              result,
                                              authService,
                                              AuthProviderType.apple.name,
                                            );
                                          } else {
                                            context
                                                .read<AuthCubit>()
                                                .setLoading(false);
                                          }
                                        } catch (_) {
                                          context.read<AuthCubit>().setLoading(
                                            false,
                                          );
                                        }
                                      },
                                      child: Container(
                                        child: SvgIcon(
                                          assetPath: ImagePath.appleIcon,
                                          width: 50.w,
                                          height: 50.w,
                                        ),
                                      ),
                                    ),
                                    20.horizontalSpace,
                                    GestureDetector(
                                      onTap: () async {
                                        context
                                            .read<AuthCubit>()
                                            .updateSocialIndex(2);
                                        if (Platform.isIOS) {
                                          showDialog(
                                            context: NavigationService.context,
                                            builder:
                                                (_) => AlertDialog(
                                                  contentTextStyle:
                                                      AppTextStyleSU.regular14(
                                                        AppColors.primaryText,
                                                      ),
                                                  title: Text(
                                                    AppLocalizations.of(context).signUpEmailFacebookSigninTitle,
                                                  ),
                                                  content: Text(
                                                    AppLocalizations.of(context).signUpEmailFacebookSigninMessage,
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed:
                                                          () =>
                                                              NavigationService
                                                                  .goBack,
                                                      child: Text(AppLocalizations.of(context).ok),
                                                    ),
                                                  ],
                                                ),
                                          );
                                          return;
                                        }
                                        if (state.isLoading) return;
                                        context.read<AuthCubit>().setLoading(
                                          true,
                                        );
                                        try {
                                          final authService =
                                              SocialAuthService();
                                          final result =
                                              await authService
                                                  .signInWithFacebook();
                                          if (result != null) {
                                            await apiCalls(
                                              result,
                                              authService,
                                              AuthProviderType.facebook.name,
                                            );
                                          } else {
                                            context
                                                .read<AuthCubit>()
                                                .setLoading(false);
                                          }
                                        } catch (_) {
                                          context.read<AuthCubit>().setLoading(
                                            false,
                                          );
                                        }
                                      },
                                      child: Container(
                                        child: SvgIcon(
                                          assetPath: ImagePath.facebookIcon,
                                          width: 50.w,
                                          height: 50.w,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          Spacer(),
                          Align(
                            alignment: Alignment.center,
                            child: InkWell(
                              onTap: () {
                                NavigationService.navigateTo(
                                  AppRoutes.chooseLanguageView,
                                );
                              },
                              child: Container(
                                height: 40.h,
                                // width: 165.w,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 7.h,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: AppColors.fieldBorderColor,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      ImagePath.englishLanguageIcon,
                                      height: 24.h,
                                      width: 24.w,
                                    ),
                                    8.horizontalSpace,
                                    Text(
                                      AppLocalizations.of(context).signUpEmailLanguageEnglish,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          98.verticalSpace,
                        ],
                      );
                    },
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
                focusNodes: [emailFocusNode],
                doneLabel: AppLocalizations.of(context).signUpEmailVerifyButton,
                onDone: () {
                  _verify();
                },
              ),
            ),
        ],
      ),
    );
  }

  void showEmailExistsDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // disable outside tap to dismiss
      barrierColor: Colors.black.withOpacity(0.4), // blur bg
      builder:
          (_) => AppCommonDialog(
            title: AppLocalizations.of(context).signUpEmailExistsTitle,
            titleStyle: AppTextStyleSU.semiBold20(
              AppColors.primaryText,
            ).copyWith(height: 1.35),
            description: AppLocalizations.of(context).signUpEmailExistsDescription,
            primaryButtonText: AppLocalizations.of(context).signUpEmailExistsGoToLogin,
            bottomText: AppLocalizations.of(context).close,
            bottomTextStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
            onPrimaryPressed: () {
              Navigator.of(context).pop();
              // NavigationService.navigateTo(AppRoutes.loginView);
              NavigationService.navigateTo(
                AppRoutes.loginWithEmailView,
                // arguments: false
                arguments: {
                  'comingFrom': AuthType.loginWithEmail.name.toString(),
                  'email': emailController.text.trim(),
                },
              );
            },
            isDivider: false,
            onClose: () => Navigator.of(context).pop(),
          ),
    );
  }

  Future<void> apiCalls(
    SocialAuthResult result,
    SocialAuthService authService,
    String provider,
  ) async {
    final userCredential = result.userCredential;
    print('User email: ${userCredential.user!.email}');
    print('Display name: ${userCredential.user!.displayName}');
    await authService.requestNotificationPermission();
    final fcmToken = await authService.getFCMToken();
    print('fcmToken: $fcmToken');

    final model = SignUpModel(
      firstName: userCredential.user?.displayName,
      email: userCredential.user?.email,
      authType: AuthType.googleSignup.name,
      deviceToken: fcmToken,
    );

    context.read<AuthCubit>().onEmailChanged(userCredential.user?.email ?? '');
    context.read<AuthCubit>().setSocialData(
      userCredential.user?.email ?? '',
      provider,
      userCredential.user!.uid,
      userCredential.user?.displayName ?? '',
    );

    context.read<AuthCubit>().setSignUpModel(model);

    await context.read<AuthCubit>().socialLoginApiCall(
      context,
      idToken: result.idToken,
      accessToken: result.accessToken,
    );
  }

  _verify() async {
    // prevent double clicks during loading
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().onEmailChanged(emailController.text);
    final result = await context.read<AuthCubit>().sendOtpApiCall(
      type: 'email',
      checkExists: true,
    );
    if (result.success) {
      NavigationService.navigateTo(
        AppRoutes.otpView,
        arguments: {
          'phoneNumber': '',
          'countryCode': '',
          'email': emailController.text,
          'comingFrom': AuthType.signupWithEmail.name,
        },
      );
    } else {
      showEmailExistsDialog(context);
      // handle failure if needed
    }
  }
}
