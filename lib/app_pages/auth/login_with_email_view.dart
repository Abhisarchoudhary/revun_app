import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_cubit.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_dialog.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../common_widget/app_common_button.dart';
import '../../common_widget/app_textfield.dart';
import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/image_path.dart';
import '../../utils/navigation.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class LoginWithEmailView extends StatefulWidget {
  final String comingFrom;

  const LoginWithEmailView({super.key, required this.comingFrom});

  @override
  State<LoginWithEmailView> createState() => _LoginWithEmailViewState();
}

class _LoginWithEmailViewState extends State<LoginWithEmailView> {
  String currentOtp = '';
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    context.read<AuthCubit>().onLoginPasswordChanged("");
    context.read<AuthCubit>().onLoginEmailChanged("");
    emailFocusNode.addListener(_updateKeyboardVisibility);
    passwordFocusNode.addListener(_updateKeyboardVisibility);
    super.initState();
  }

  void _updateKeyboardVisibility() {
    final hasFocus = emailFocusNode.hasFocus || passwordFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocusNode.removeListener(_updateKeyboardVisibility);
    passwordFocusNode.removeListener(_updateKeyboardVisibility);
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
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
                      final isEmailValid = state.isEmailValid;
                      final areEmailPasswordEntered =
                          state.areEmailPasswordEntered;
                      final isLoginWithEmail =
                          widget.comingFrom == AuthType.loginWithEmail.name;
                      final isWithoutPassword =
                          widget.comingFrom == AuthType.withoutPassword.name;
                      final isButtonEnabled =
                          isEmailValid && areEmailPasswordEntered;
                      Color backgroundColor;
                      if (isLoginWithEmail) {
                        backgroundColor =
                            isButtonEnabled
                                ? AppColors.newPrimaryColor
                                : AppColors.lightGrayBorderColor;
                      } else {
                        backgroundColor =
                            isEmailValid
                                ? AppColors.newPrimaryColor
                                : AppColors.lightGrayBorderColor;
                      }
                      final errorMsg =
                          (state.errorText != null &&
                                  state.errorText!.isNotEmpty)
                              ? state.errorText!
                              : '';
                      final buttonText =
                          isWithoutPassword
                              ? AppLocalizations.of(context).authGetLink
                              : AppLocalizations.of(context).authLogin;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          24.verticalSpace,
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      AppLocalizations.of(
                                        context,
                                      ).authSignInWith,
                                  style: AppTextStyleSU.semiBold24(
                                    AppColors.primaryText,
                                  ),
                                ),
                                TextSpan(
                                  text: AppLocalizations.of(context).authEmail,
                                  style: AppTextStyleSU.semiBold24(
                                    AppColors.newPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          32.verticalSpace,
                          Text(
                            AppLocalizations.of(context).authEmail,
                            style: AppTextStyleSU.regular16(
                              AppColors.secondaryText,
                            ),
                          ),
                          8.verticalSpace,
                          SizedBox(
                            height: 50.h,
                            child: BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, state) {
                                final hasValue =
                                    emailController.text.isNotEmpty;
                                return AppTextField(
                                  borderColor:
                                      hasValue
                                          ? AppColors.lightText
                                          : AppColors.backButtonBorderColor,

                                  focusedColor: AppColors.lightText,
                                  controller: emailController,
                                  focusNode: emailFocusNode,
                                  textInputAction: TextInputAction.next,
                                  onSubmitted: (_) {
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(passwordFocusNode);
                                  },
                                  hintStyle: AppTextStyleSU.regular16(
                                    AppColors.lightText,
                                  ),
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                  onChanged: (email) {
                                    context
                                        .read<AuthCubit>()
                                        .onLoginEmailChanged(email);
                                    context.read<AuthCubit>().onEmailChanged(
                                      email,
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                          Visibility(
                            visible: isWithoutPassword,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                AppLocalizations.of(context).authMagicLinkHint,
                                style: AppTextStyleSU.regular14(
                                  AppColors.secondaryText,
                                ),
                              ),
                            ),
                          ),
                          24.verticalSpace,
                          Visibility(
                            visible: isLoginWithEmail,
                            child: Text(
                              AppLocalizations.of(context).authPasswordLabel,
                              textAlign: TextAlign.left,
                              style: AppTextStyleSU.regular16(
                                AppColors.secondaryText,
                              ),
                            ),
                          ),
                          Visibility(
                            visible: isLoginWithEmail,
                            child: 8.verticalSpace,
                          ),

                          Visibility(
                            visible: isLoginWithEmail,
                            child: SizedBox(
                              height: 50.h,
                              child: BlocBuilder<AuthCubit, AuthState>(
                                builder: (context, state) {
                                  final hasValue =
                                      passwordController.text.isNotEmpty;
                                  return AppTextField(
                                    controller: passwordController,
                                    focusNode: passwordFocusNode,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) {
                                      FocusScope.of(context).unfocus();
                                    },
                                    borderColor:
                                        hasValue
                                            ? AppColors.lightText
                                            : AppColors.backButtonBorderColor,

                                    focusedColor: AppColors.lightText,
                                    hintText: '',
                                    isPassword: true,
                                    hintStyle: AppTextStyleSU.regular14(
                                      AppColors.lightText,
                                    ),
                                    style: AppTextStyleSU.regular14(
                                      AppColors.primaryText,
                                    ),
                                    onChanged: (password) {
                                      context
                                          .read<AuthCubit>()
                                          .onLoginPasswordChanged(password);
                                    },
                                    keyboardType: TextInputType.visiblePassword,
                                    // =======
                                    //                           child: AppTextField(
                                    //                             controller: passwordController,
                                    //                             focusedColor: AppColors.lightText,
                                    //                             hintText: '',
                                    //                             isPassword: true,
                                    //                             hintStyle: AppTextStyleSU.regular14(
                                    //                               AppColors.lightText,
                                    //                             ),
                                    //                             style: AppTextStyleSU.regular16(
                                    //                               AppColors.primaryText,
                                    //                             ),
                                    //                             onChanged: (password) {
                                    //                               print("password ==> $password");
                                    //                               context.read<AuthCubit>().onLoginPasswordChanged(
                                    //                                 password,
                                    // >>>>>>> staging_development
                                  );
                                  print(
                                    "password areEmailPasswordEntered ==> ${state.areEmailPasswordEntered}",
                                  );
                                },
                              ),
                            ),
                          ),
                          Visibility(
                            visible: errorMsg.isNotEmpty,
                            child: Text(
                              errorMsg,
                              textAlign: TextAlign.left,
                              style: AppTextStyleSU.regular14(
                                AppColors.errorTextColor,
                                textHeight: 1.4,
                              ).copyWith(letterSpacing: .38),
                            ),
                          ),
                          isLoginWithEmail
                              ? 32.verticalSpace
                              : 24.verticalSpace,
                          Visibility(
                            visible: isLoginWithEmail,
                            child: Align(
                              alignment: Alignment.center,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  FocusScope.of(context).unfocus();
                                  NavigationService.navigateTo(
                                    AppRoutes.forgotPasswordEmailView,
                                  );
                                },
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).authForgotPassword,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.secondaryText,
                                    ).copyWith(letterSpacing: .32),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          isLoginWithEmail ? 32.verticalSpace : 8.verticalSpace,
                          SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: AppCommonButton(
                              text: buttonText,
                              isLoading: state.isLoading,
                              onPressed: () {
                                _login(isLoginWithEmail, state);
                              },
                              backgroundColor: backgroundColor,
                              disabledBackgroundColor:
                                  AppColors.lightGrayBorderColor,
                              borderRadius: BorderRadius.circular(16),
                              borderColor: AppColors.lightGrayBorderColor,
                              isDisabled:
                                  isLoginWithEmail
                                      ? !state.areEmailPasswordEntered
                                      : isValidEmail(emailController.text) ==
                                          false,
                            ),
                          ),
                          Spacer(),
                          Visibility(
                            visible: !isWithoutPassword,
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 40.h,
                                  child: AppCommonButton(
                                    text:
                                        AppLocalizations.of(
                                          context,
                                        ).authLoginWithoutPassword,
                                    fontStyle: AppTextStyleSU.semiBold16(
                                      AppColors.newPrimaryColor,
                                    ),
                                    onPressed: () {
                                      context
                                          .read<AuthCubit>()
                                          .loginWithoutPassword(true);
                                      Navigator.of(context).pop();
                                      NavigationService.navigateTo(
                                        AppRoutes.loginWithEmailView,
                                        // arguments: false
                                        arguments: {
                                          'comingFrom':
                                              AuthType.withoutPassword.name
                                                  .toString(),
                                          'email': emailController.text,
                                        },
                                      );
                                    },
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 12.h,
                                    ),
                                    disabledBackgroundColor:
                                        AppColors.textWhiteColor,
                                    backgroundColor: AppColors.textWhiteColor,
                                    borderRadius: BorderRadius.circular(16.r),
                                    borderColor: AppColors.newPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          158.verticalSpace,
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          if (_isKeyboardVisible)
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                return Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  child: KeyboardToolbar(
                    focusNodes: [emailFocusNode, passwordFocusNode],
                    doneLabel: AppLocalizations.of(context).authLogin,
                    onDone: () {
                      _login(
                        widget.comingFrom == AuthType.loginWithEmail.name,
                        state,
                      );
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void showLoginWithoutPasswordDialog(BuildContext context, String email) {
    showDialog(
      context: context,
      barrierDismissible: false, // disable outside tap to dismiss
      barrierColor: Colors.black.withOpacity(0.4), // blur bg
      builder:
          (_) => AppCommonDialog(
            title: AppLocalizations.of(context).authTroubleLoggingIn,
            titleStyle: AppTextStyleSU.semiBold22(AppColors.primaryText),
            description: "We sent you link that will log you in at $email",
            primaryButtonText: AppLocalizations.of(context).authOpenEmail,
            bottomText: AppLocalizations.of(context).authTryAnotherPassword,
            isDivider: true,
            bottomTextStyle: AppTextStyleSU.semiBold12(AppColors.primaryText),
            onPrimaryPressed: () {
              context.read<AuthCubit>().loginWithoutPassword(
                true,
              ); // not using this right now
              Navigator.of(context).pop();
              NavigationService.navigateTo(
                AppRoutes.checkYourEmail,
                arguments: email,
              );
            },
            onClose: () => Navigator.of(context).pop(),
          ),
    );
  }

  _login(bool isLoginWithEmail, AuthState state) async {
    if (isValidEmail(emailController.text) == true) {
      if (isLoginWithEmail) {
        final result = await context.read<AuthCubit>().emailPasswordApiCall();
        if (result?.status == true) {
          if (state.isFromScheduleTour != true) {
            if (result?.data?.isOnBoardingCompleted == true) {
              NavigationService.navigateToAndRemoveAll(
                AppRoutes.bottomNavigationBarView,
              );
            } else {
              NavigationService.navigateTo(AppRoutes.signUpView);
            }
          } else {
            Navigator.of(context).popUntil(
              (route) =>
                  route.settings.name ==
                  (state.openingPage ?? AppRoutes.scheduleTourView),
            );
            if (state.openingPage == AppRoutes.propertyDetailsView) {
              NavigationService.navigateTo(
                AppRoutes.inviteTenantView,
                arguments: true,
              );
            }
          }
        }
      } else {
        final result =
            await context.read<AuthCubit>().magicLinkRequestApiCall();
        if (result.success) {
          NavigationService.navigateTo(
            AppRoutes.checkYourEmail,
            arguments: state.email,
          );
        }
      }
    }
  }
}
