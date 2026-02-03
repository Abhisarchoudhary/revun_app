import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_cubit.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_dialog.dart';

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

  @override
  void initState() {
    context.read<AuthCubit>().onLoginPasswordChanged("");
    context.read<AuthCubit>().onLoginEmailChanged("");
    super.initState();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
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
      resizeToAvoidBottomInset: true,
      body: Padding(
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
                  final areEmailPasswordEntered = state.areEmailPasswordEntered;

                  final authType = widget.comingFrom;
                  print("authType ==> ${authType}");
                  final isLoginWithEmail =
                      authType == AuthType.loginWithEmail.name;
                  final isWithoutPassword =
                      authType == AuthType.withoutPassword.name;
                  final isButtonEnabled =
                      isEmailValid && areEmailPasswordEntered;
                  Color backgroundColor;
                  if (isLoginWithEmail) {
                    backgroundColor =
                        isButtonEnabled
                            ? AppColors.primaryColor
                            : AppColors.lightGrayBorderColor;
                  } else {
                    backgroundColor =
                        isEmailValid
                            ? AppColors.primaryColor
                            : AppColors.lightGrayBorderColor;
                  }
                  final errorMsg =
                      (state.errorText != null && state.errorText!.isNotEmpty)
                          ? state.errorText!
                          : '';
                  final buttonText = isWithoutPassword ? 'Get Link' : 'Login';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      24.verticalSpace,
                      // Text(
                      //   'What’s your email address?',
                      //   textAlign: TextAlign.left,
                      //   style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      // ),
                      RichText(text: TextSpan(children: [
                        TextSpan(text: 'Login with ', style: AppTextStyleSU.semiBold24(AppColors.primaryText)),
                        TextSpan(text: 'Email', style: AppTextStyleSU.semiBold24(AppColors.blueSegment)),
                          ],
                        ),
                      ),
                      32.verticalSpace,
                      Text("Email",style: AppTextStyleSU.regular16(AppColors.secondaryText),),
                      8.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            final hasValue = emailController.text.isNotEmpty;
                            return AppTextField(
                              borderColor:
                                  hasValue
                                      ? AppColors.lightText
                                      : AppColors.backButtonBorderColor,

                              focusedColor: AppColors.lightText,
                              controller: emailController,
                              hintStyle: AppTextStyleSU.regular16(
                                AppColors.lightText,
                              ),
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                              ),
                              keyboardType: TextInputType.emailAddress,
                              onChanged: (email) {
                                context.read<AuthCubit>().onLoginEmailChanged(
                                  email,
                                );
                                context.read<AuthCubit>().onEmailChanged(email);
                              },
                            );
                          },
                        ),
                      ),
                      Visibility(
                        visible: isWithoutPassword,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text("We'll email you a link to log in instantly.",style: AppTextStyleSU.regular14(AppColors.secondaryText),),
                        ),
                      ),
                      24.verticalSpace,
                      Visibility(
                        visible: isLoginWithEmail,
                        child: Text(
                          'Password',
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
                              print("password areEmailPasswordEntered ==> ${state.areEmailPasswordEntered}");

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
                            textHeight: 1.4
                          ).copyWith(letterSpacing: .38),
                        ),
                      ),
                      isLoginWithEmail ? 32.verticalSpace : 24.verticalSpace,
                      Visibility(visible: isLoginWithEmail,child: Align(alignment: Alignment.center,child: Text("Forgot Password?",style: AppTextStyleSU.regular16(AppColors.secondaryText).copyWith(letterSpacing: .32),))),
                      isLoginWithEmail ? 32.verticalSpace : 8.verticalSpace,
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: AppCommonButton(
                          text: buttonText,
                          isLoading: state.isLoading,
                          // fontStyle: AppTextStyleSU.semiBold18(
                          //   AppColors.textWhiteColor,
                          // ),
                          onPressed: () async {
                            print(
                              "isLoginWithEmail ==> ${isLoginWithEmail} bininun ==> $isButtonEnabled",
                            );
                            if (isValidEmail(emailController.text) == true) {
                              if (isLoginWithEmail) {
                                final result =
                                    await context
                                        .read<AuthCubit>()
                                        .emailPasswordApiCall();
                                if (result?.status == true) {
                                  if (state.isFromScheduleTour != true) {
                                    if (result?.data?.isOnBoardingCompleted ==
                                        true) {
                                      NavigationService.navigateToAndRemoveAll(
                                        AppRoutes.bottomNavigationBarView,
                                      );
                                    } else {
                                      NavigationService.navigateTo(
                                        AppRoutes.signUpView,
                                      );
                                    }
                                  } else {
                                    Navigator.of(context).popUntil(
                                      (route) =>
                                          route.settings.name ==
                                          (state.openingPage ??
                                              AppRoutes.scheduleTourView),
                                    );
                                    if (state.openingPage ==
                                        AppRoutes.propertyDetailsView) {
                                      NavigationService.navigateTo(
                                        AppRoutes.inviteTenantView,
                                        arguments: true
                                      );
                                    }
                                  }
                                }
                              } else {
                                NavigationService.navigateTo(
                                  AppRoutes.checkYourEmail,
                                  arguments: state.email,
                                );
                              }
                            }
                          },
                          backgroundColor: backgroundColor,
                          disabledBackgroundColor:
                              AppColors.lightGrayBorderColor,
                          borderRadius: BorderRadius.circular(16),
                          borderColor: AppColors.lightGrayBorderColor,
                          isDisabled:
                              isLoginWithEmail
                                  ? !state.areEmailPasswordEntered
                                  : isValidEmail(emailController.text) == false,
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
                                text: 'Log in without password',
                                fontStyle: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                                onPressed: () {
                                  context
                                      .read<AuthCubit>()
                                      .loginWithoutPassword(true);
                                  Navigator.of(context).pop();
                                  // NavigationService.navigateTo(
                                  //   AppRoutes.checkYourEmail,
                                  //   arguments: state.email,
                                  // );
                                  NavigationService.navigateTo(
                                    AppRoutes.loginWithEmailView,
                                    // arguments: false
                                    arguments: {
                                      'comingFrom': AuthType.withoutPassword.name.toString(),
                                      'email': emailController.text,
                                    },
                                  );
                                  // showLoginWithoutPasswordDialog(
                                  //   context,
                                  //   state.email ?? '',
                                  // );
                                },
                                padding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 12.h),
                                disabledBackgroundColor:
                                    AppColors.textWhiteColor,
                                backgroundColor: AppColors.textWhiteColor,
                                borderRadius: BorderRadius.circular(16.r),
                                borderColor: AppColors.primaryText,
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
    );
  }

  void showLoginWithoutPasswordDialog(BuildContext context, String email) {
    showDialog(
      context: context,
      barrierDismissible: false, // disable outside tap to dismiss
      barrierColor: Colors.black.withOpacity(0.4), // blur bg
      builder:
          (_) => AppCommonDialog(
            title: "Having trouble logging in?",
            titleStyle: AppTextStyleSU.semiBold22(AppColors.primaryText),
            description: "We sent you link that will log you in at $email",
            primaryButtonText: "Open email",
            bottomText: 'Try another password',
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
}
