import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:rypm_app/app_pages/auth/services/social_services.dart';
import 'package:rypm_app/app_pages/invite_tenant/cubit/add_tentants_cubit.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/add_tenants/personal_information_tetants.dart';
import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_cubit.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../../common_widget/app_bar_common.dart';
import '../../common_widget/app_textfield.dart';
import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/constants.dart' as Constants;
import '../../utils/navigation.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key, this.arguments});
  final Map<String, dynamic>? arguments;

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final phoneController = TextEditingController(text: '');
  final emailController = TextEditingController(text: '');
  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  TextEditingController _otpPhoneController = TextEditingController(text: '');
  TextEditingController _otpEmailController = TextEditingController(text: '');

  // FocusNode controllers for keyboard navigation
  late FocusNode _firstNameFocusNode;
  late FocusNode _lastNameFocusNode;
  late FocusNode _emailFocusNode;
  late FocusNode _phoneFocusNode;
  late FocusNode _otpEmailFocusNode;
  late FocusNode _otpPhoneFocusNode;

  late bool? isFromScheduleTour;

  @override
  void initState() {
    super.initState();
    print("widget.arguments ==> ${widget.arguments}");
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();

    // Initialize FocusNode controllers
    _firstNameFocusNode = FocusNode();
    _lastNameFocusNode = FocusNode();
    _emailFocusNode = FocusNode();
    _phoneFocusNode = FocusNode();
    _otpEmailFocusNode = FocusNode();
    _otpPhoneFocusNode = FocusNode();

    context.read<AuthCubit>().isVerifiedPhone(false);
    context.read<AuthCubit>().isVerifiedEmail(false);
    final authState = context.read<AuthCubit>().state;
    emailController.text = authState.email ?? '';
    isFromScheduleTour =
        widget.arguments?['isFromScheduleTour'] ??
        authState.isFromScheduleTour ??
        false;
    if (isFromScheduleTour == true) {
      final signUpModel = context.read<AuthCubit>().state.signUpModel;
      if (signUpModel?.authType == AuthType.loginWithMobile.name) {
        if (phoneController.text.isEmpty) {
          phoneController.text = signUpModel?.phoneNumber ?? '';
          context.read<AuthCubit>().onPhoneChanged(
            signUpModel?.phoneNumber ?? '',
            countryCode: signUpModel?.countryCode,
            showError: '',
            isButtonEnabled: false,
            countryISOCode: signUpModel?.countryISOCode,
          );
        }
      }
      if (phoneController.text.isEmpty) {
        phoneController.text = authState.userData?.phoneNumber ?? '';
        // we need to format plain text to phone format
        phoneController.value = phoneController.value.copyWith(
          text: phoneMaskFormatter.maskText(phoneController.text),
          selection: TextSelection.collapsed(
            offset: phoneController.text.length,
          ),
        );
        context.read<AuthCubit>().onPhoneChanged(
          phoneController.text,
          countryCode: authState.userData?.countryCode,
          countryISOCode: authState.userData?.countryISOCode,
          showError: '',
          isButtonEnabled: false,
        );
      }
      emailController.text = signUpModel?.email ?? '';
      _firstNameController.text = signUpModel?.firstName ?? '';
      _lastNameController.text = signUpModel?.lastName ?? '';
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final signUpModel = context.read<AuthCubit>().state.signUpModel;
    if (signUpModel != null) {
      if (signUpModel.authType == AuthType.signupWithEmail.name ||
          signUpModel.authType == AuthType.googleSignup.name) {
        if (_firstNameController.text.isEmpty) {
          if (signUpModel.firstName != null &&
              signUpModel.firstName!.isNotEmpty) {
            final nameParts = signUpModel.firstName!.trim().split(" ");
            final firstName = nameParts.isNotEmpty ? nameParts[0] : '';
            final lastName =
                nameParts.length > 1 ? nameParts.sublist(1).join(" ") : '';
            _firstNameController.text = firstName;
            _lastNameController.text = lastName;
            context.read<AuthCubit>().onFirstNameChanged(firstName);
            context.read<AuthCubit>().onLastNameChanged(lastName);
          }
        }
        if (emailController.text.isEmpty) {
          emailController.text = signUpModel.email!;
          context.read<AuthCubit>().onEmailChanged(emailController.text);
        }
      }
      if (signUpModel.authType == AuthType.loginWithMobile.name) {
        if (phoneController.text.isEmpty) {
          phoneController.text = signUpModel.phoneNumber!;
          context.read<AuthCubit>().onPhoneChanged(
            signUpModel.phoneNumber!,
            countryCode: signUpModel.countryCode,
            showError: '',
            isButtonEnabled: false,
            countryISOCode: signUpModel.countryISOCode,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _otpPhoneController.dispose();
    _otpEmailController.dispose();

    // Dispose FocusNode controllers
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _otpEmailFocusNode.dispose();
    _otpPhoneFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signUpModel = context.watch<AuthCubit>().state.signUpModel;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final isActive = state.isButtonEnabled;
        final bool isOtpClickable =
            state.isEmailValid && !state.isResendClicked;
        final Color textColor =
            isOtpClickable ? AppColors.primaryText : AppColors.lightText;
        final hasAgreement = state.toggleAgreement;
        final hasVerification =
            signUpModel?.authType == AuthType.loginWithMobile.name ||
            (state.isVerifyPhoneClicked || state.isVerifyEmailClicked);
        final hasName =
            (state.firstName?.isNotEmpty ?? false) &&
            (state.lastName?.isNotEmpty ?? false);

        bool isVerified = hasAgreement && hasVerification && hasName;

        return Scaffold(
          appBar: AppBarCommon(
            assetPath: ImagePath.backThemeIcon,
            iconHeight: 40,
            titleText: "",
            onBack: () {
              Navigator.pop(context, false);
            },
          ),
          resizeToAvoidBottomInset: true,
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 12.0.w, right: 16.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: state.toggleAgreement,
                      activeColor: AppColors.primaryColor,
                      checkColor: Colors.white,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (value) {
                        if (value != null) {
                          context.read<AuthCubit>().toggleAgreement(value);
                        }
                      },
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 2.h),
                        child: RichText(
                          text: TextSpan(
                            // style: AppTextStyleSU.regular14(
                            //   AppColors.primaryText,
                            //     textHeight: 1.6
                            // ),
                            children: [
                              TextSpan(
                                text: 'By selecting ',
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                  textHeight: 1.6,
                                ),
                              ),
                              TextSpan(
                                text: 'Agree and Continue',
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                  textHeight: 1.6,
                                ),
                              ),
                              TextSpan(
                                text: ', I agree to RYPM’s ',
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                  textHeight: 1.6,
                                ),
                              ),
                              TextSpan(
                                text: 'Terms of Services',
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                  textHeight: 1.6,
                                ),
                                recognizer:
                                    TapGestureRecognizer()..onTap = () {},
                              ),
                              TextSpan(
                                text: ' and ',
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                  textHeight: 1.6,
                                ),
                              ),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                ).copyWith(height: 1.6),
                                recognizer:
                                    TapGestureRecognizer()..onTap = () {},
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              12.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: AppCommonButton(
                  width: double.infinity,
                  height: 50.h,
                  text: 'Agree and continue',
                  // fontStyle: AppTextStyleSU.semiBold18(
                  //   AppColors.textWhiteColor,
                  // ),
                  isLoading: state.isLoading,
                  isDisabled: !isVerified,
                  onPressed: () async {
                    print("widget.arguments ==> hsvffhj${widget.arguments}");
                    if (widget.arguments != null &&
                        widget.arguments!['openingPage'] ==
                            AppRoutes.propertyDetailsView) {
                      context.read<TenantInformationCubit>().init();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddTenantInformation(),
                        ),
                      );
                      return;
                    }
                    if (!isVerified) {
                      ShowAppMessage.showToast(
                        "Please verify and add all details",
                        type: ToastType.error,
                      );
                      return;
                    }
                    if (!state.toggleAgreement) {
                      ShowAppMessage.showToast(
                        "Please accept terms conditions",
                        type: ToastType.error,
                      );
                      return;
                    }

                    final authService = SocialAuthService();
                    await FirebaseMessaging.instance.getAPNSToken();
                    final fcmToken = await authService.getFCMToken();

                    context.read<AuthCubit>().setFCMToken(fcmToken ?? '');
                    final result =
                        await context.read<AuthCubit>().signUpApiCall();
                    if (isFromScheduleTour == true) {
                      Navigator.of(context).popUntil(
                        (route) =>
                            route.settings.name ==
                            (state.openingPage ?? AppRoutes.scheduleTourView),
                      );
                      // if (state.openingPage ==
                      //     AppRoutes.propertyDetailsView) {
                      //   NavigationService.navigateTo(
                      //     AppRoutes.inviteTenantView,
                      //   );
                      // }
                      // return;
                    }
                    if (result.success) {
                      if (state.openingPage == AppRoutes.propertyDetailsView) {
                        context.read<PersonalInformationCubit>().init();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => Scaffold(
                                  appBar: CommonAppbar(
                                    title: "Personal Information",
                                    leading: InkWell(
                                      onTap: () {
                                        NavigationService.goBack;
                                      },
                                      borderRadius: BorderRadius.circular(50),
                                      child: SizedBox(
                                        height: 30.h,
                                        width: 30.w,
                                        child: Center(
                                          child: SvgIcon(
                                            assetPath: ImagePath.backThemeIcon,
                                            height: 30.h,
                                            width: 30.w,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  body: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                    ),
                                    child: Step2PersonalInformation(
                                      showStepIndicator: false,
                                    ),
                                  ),
                                ),
                          ),
                        );
                        // NavigationService.navigateTo(AppRoutes.personalInformationView2);
                      } else {
                        NavigationService.navigateToReplacement(
                          AppRoutes.bottomNavigationBarView,
                          // AppRoutes.turnOnNotifications,
                        );
                      }
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  borderColor: AppColors.lightGrayBorderColor,
                ),
              ),
              state.openingPage != AppRoutes.propertyDetailsView &&
                      isFromScheduleTour == true
                  ? 16.verticalSpace
                  : 42.verticalSpace,
              // 42.verticalSpace,
              Visibility(
                visible:
                    state.openingPage != AppRoutes.propertyDetailsView &&
                    isFromScheduleTour == true,
                child: Padding(
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
                  child: StepIndicator(index: 3, totalSteps: 5),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      24.verticalSpace,
                      // if (isFromScheduleTour == true) ...[
                      //   Text(
                      //     "Schedule tour",
                      //     style: AppTextStyleSU.semiBold14(
                      //       AppColors.lightText,
                      //     ),
                      //   ),
                      //   8.verticalSpace,
                      // ],
                      // if (isFromScheduleTour == true)
                      RichText(
                        text: TextSpan(
                          text: "Help Us Get To",
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                          children: [
                            TextSpan(
                              text: " Know",
                              style: AppTextStyleSU.semiBold24(
                                AppColors.blueSegment2,
                              ),
                            ),
                            TextSpan(text: " You."),
                          ],
                        ),
                      ),
                      // if (isFromScheduleTour != true)
                      //   Text(
                      //     'Almost there!',
                      //     textAlign: TextAlign.left,
                      //     style: AppTextStyleSU.semiBold24(
                      //       AppColors.primaryText,
                      //     ),
                      //   ),
                      32.verticalSpace,
                      Text(
                        'First name (as per ID)',
                        textAlign: TextAlign.left,
                        style: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ).copyWith(letterSpacing: 0.32),
                      ),
                      8.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            final hasValue =
                                _firstNameController.text.isNotEmpty;
                            return AppTextField(
                              controller: _firstNameController,
                              focusNode: _firstNameFocusNode,
                              textInputAction: TextInputAction.next,
                              textCapitalization: TextCapitalization.words,
                              onSubmitted: (value) {
                                _lastNameFocusNode.requestFocus();
                              },
                              onChanged:
                                  (value) => context
                                      .read<AuthCubit>()
                                      .onFirstNameChanged(value),
                              focusedColor: AppColors.lightText,
                              hintText: '',
                              hintStyle: AppTextStyleSU.regular14(
                                AppColors.primaryText,
                              ),
                              borderColor:
                                  hasValue
                                      ? AppColors.lightText
                                      : AppColors.backButtonBorderColor,
                            );
                          },
                        ),
                      ),

                      16.verticalSpace,
                      Text(
                        'Last name (as per ID)',
                        textAlign: TextAlign.left,
                        style: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ).copyWith(letterSpacing: 0.32),
                      ),
                      8.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            final hasValue =
                                _lastNameController.text.isNotEmpty;
                            return AppTextField(
                              controller: _lastNameController,
                              focusNode: _lastNameFocusNode,
                              textInputAction: TextInputAction.next,
                              textCapitalization: TextCapitalization.words,
                              onSubmitted: (value) {
                                _emailFocusNode.requestFocus();
                              },
                              onChanged:
                                  (value) => context
                                      .read<AuthCubit>()
                                      .onLastNameChanged(value),
                              focusedColor: AppColors.lightText,
                              hintText: '',
                              hintStyle: AppTextStyleSU.regular14(
                                AppColors.primaryText,
                              ),
                              borderColor:
                                  hasValue
                                      ? AppColors.lightText
                                      : AppColors.backButtonBorderColor,
                            );
                          },
                        ),
                      ),
                      8.verticalSpace,
                      Text(
                        'Make sure it matches with your government ID name',
                        // textAlign: TextAlign.left,
                        style: AppTextStyleSU.regular14(
                          AppColors.lightText,
                        ).copyWith(letterSpacing: 0.38),
                      ),

                      // 24.verticalSpace,
                      // Text(
                      //   'Email',
                      //   textAlign: TextAlign.left,
                      //   style: AppTextStyleSU.semiBold18(
                      //     AppColors.primaryText,
                      //   ),
                      // ),
                      // 12.verticalSpace,
                      // Text(
                      //   'Valid email ID',
                      //   textAlign: TextAlign.left,
                      //   style: AppTextStyleSU.regular14(AppColors.lightText),
                      // ),
                      // 4.verticalSpace,
                      // Builder(
                      //   builder: (context) {
                      //     bool checkIgnorePointer() {
                      //       if (isFromScheduleTour == true) {
                      //         return false;
                      //       }
                      //       if (signUpModel?.authType ==
                      //           AuthType
                      //               .signupWithEmail
                      //               .name /* &&
                      //           state.isVerifyEmailClicked*/ ) {
                      //         return true;
                      //       } else if (signUpModel?.authType ==
                      //               AuthType.signupWithEmail.name &&
                      //           state.isVerifyEmailClicked) {
                      //         return true;
                      //       } else if (signUpModel?.authType ==
                      //               AuthType.googleSignup.name &&
                      //           state.isVerifyEmailClicked) {
                      //         return true;
                      //       } else if (signUpModel?.authType !=
                      //               AuthType.signupWithEmail.name &&
                      //           signUpModel?.authType !=
                      //               AuthType.googleSignup.name &&
                      //           signUpModel?.authType !=
                      //               AuthType.loginWithMobile.name) {
                      //         return true;
                      //       }
                      //       return false;
                      //     }
                      //
                      //     return IgnorePointer(
                      //       ignoring: checkIgnorePointer(),
                      //       child: ConstrainedBox(
                      //         constraints: BoxConstraints(minHeight: 50.h),
                      //         child: BlocBuilder<AuthCubit, AuthState>(
                      //           builder: (context, state) {
                      //             final hasValue =
                      //                 emailController.text.isNotEmpty;
                      //             return AppTextField(
                      //               controller: emailController,
                      //               focusNode: _emailFocusNode,
                      //               textInputAction: TextInputAction.next,
                      //               onSubmitted: (value) {
                      //                 _phoneFocusNode.requestFocus();
                      //               },
                      //               hintText:
                      //                   ((signUpModel?.authType ==
                      //                               AuthType
                      //                                   .signupWithEmail
                      //                                   .name) ||
                      //                           (signUpModel?.authType ==
                      //                               AuthType
                      //                                   .googleSignup
                      //                                   .name))
                      //                       ? (signUpModel?.email ?? '')
                      //                       : '',
                      //               hintStyle: AppTextStyleSU.regular14(
                      //                 AppColors.lightText,
                      //               ),
                      //               onChanged: (email) {
                      //                 context
                      //                     .read<AuthCubit>()
                      //                     .onEmailChanged(email);
                      //               },
                      //               readOnly:
                      //                   (signUpModel?.authType ==
                      //                           AuthType
                      //                               .signupWithEmail
                      //                               .name ||
                      //                       signUpModel?.authType ==
                      //                           AuthType.googleSignup.name),
                      //               validator: (value) {
                      //                 if (value != null &&
                      //                     value.isNotEmpty &&
                      //                     !Constants.isValidEmail(value)) {
                      //                   return '';
                      //                 }
                      //                 return null;
                      //               },
                      //               filled: true,
                      //               keyboardType: TextInputType.emailAddress,
                      //               fillColor:
                      //                   (signUpModel?.authType ==
                      //                               AuthType
                      //                                   .signupWithEmail
                      //                                   .name ||
                      //                           signUpModel?.authType ==
                      //                               AuthType
                      //                                   .googleSignup
                      //                                   .name)
                      //                       ? AppColors.backButtonBorderColor
                      //                       : AppColors.textWhiteColor,
                      //               borderColor:
                      //                   hasValue
                      //                       ? AppColors.lightText
                      //                       : AppColors.backButtonBorderColor,
                      //
                      //               focusedColor:
                      //                   hasValue
                      //                       ? AppColors.lightText
                      //                       : AppColors.primaryColor,
                      //               suffixIcon:
                      //                   (signUpModel?.authType ==
                      //                               AuthType
                      //                                   .signupWithEmail
                      //                                   .name ||
                      //                           signUpModel?.authType ==
                      //                               AuthType
                      //                                   .googleSignup
                      //                                   .name)
                      //                       ? SizedBox.shrink()
                      //                       : state.isVerifyEmailClicked
                      //                       ? Container(
                      //                         width: 100.w,
                      //                         alignment:
                      //                             Alignment.centerRight,
                      //                         padding: EdgeInsets.all(12.w),
                      //                         child: Row(
                      //                           mainAxisAlignment:
                      //                               MainAxisAlignment.end,
                      //                           children: [
                      //                             Text(
                      //                               'Verified',
                      //                               style:
                      //                                   AppTextStyleSU.semiBold14(
                      //                                     AppColors.lightText,
                      //                                   ),
                      //                             ),
                      //                             4.horizontalSpace,
                      //                             SvgIcon(
                      //                               height: 16.h,
                      //                               width: 16.w,
                      //                               assetPath:
                      //                                   ImagePath
                      //                                       .verifiedIcon,
                      //                             ),
                      //                           ],
                      //                         ),
                      //                       )
                      //                       : GestureDetector(
                      //                         onTap: () async {
                      //                           FocusScope.of(
                      //                             context,
                      //                           ).unfocus();
                      //                           _otpEmailController =
                      //                               TextEditingController(
                      //                                 text: '',
                      //                               );
                      //                           final result = await context
                      //                               .read<AuthCubit>()
                      //                               .sendOtpApiCall(
                      //                                 type: 'email',
                      //                               );
                      //                           if (result.success) {
                      //                             context
                      //                                 .read<AuthCubit>()
                      //                                 .sendOTPEmail(true);
                      //                           }
                      //                         },
                      //                         child: Container(
                      //                           padding: EdgeInsets.only(
                      //                             right: 16.w,
                      //                           ),
                      //                           width: 120.w,
                      //                           child: Align(
                      //                             alignment:
                      //                                 Alignment.centerRight,
                      //                             child:
                      //                                 state.isLoading
                      //                                     ? SizedBox(
                      //                                       width: 24,
                      //                                       height: 24,
                      //                                       child: CircularProgressIndicator(
                      //                                         color:
                      //                                             AppColors
                      //                                                 .primaryColor,
                      //                                         strokeWidth: 2,
                      //                                       ),
                      //                                     )
                      //                                     : Text(
                      //                                       state.isSendOtpClickedEmail
                      //                                           ? 'Re-Send OTP'
                      //                                           : 'Send OTP',
                      //
                      //                                       style:
                      //                                           AppTextStyleSU.semiBold14(
                      //                                             textColor,
                      //                                           ),
                      //                                     ),
                      //                           ),
                      //                         ),
                      //                       ),
                      //             );
                      //           },
                      //         ),
                      //       ),
                      //     );
                      //   },
                      // ),
                      //
                      // Visibility(
                      //   visible: state.isSendOtpClickedEmail,
                      //   // visible: state.isSendOtpClicked cdv,
                      //   child: Column(
                      //     crossAxisAlignment: CrossAxisAlignment.start,
                      //     children: [
                      //       16.verticalSpace,
                      //       Text(
                      //         'OTP for email ID verification',
                      //         textAlign: TextAlign.left,
                      //         style: AppTextStyleSU.regular12(
                      //           AppColors.subHeadingText,
                      //         ),
                      //       ),
                      //       4.verticalSpace,
                      //       SizedBox(
                      //         height: 50.h,
                      //         child: BlocBuilder<AuthCubit, AuthState>(
                      //           builder: (context, state) {
                      //             final hasValue =
                      //                 _otpEmailController.text.isNotEmpty;
                      //             return AppTextField(
                      //               controller: _otpEmailController,
                      //               focusNode: _otpEmailFocusNode,
                      //               textInputAction: TextInputAction.done,
                      //               onSubmitted: (value) {
                      //                 // Close keyboard on OTP field
                      //                 FocusScope.of(context).unfocus();
                      //               },
                      //               hintText: '',
                      //               maxLength: 6,
                      //               onChanged: (otp) {
                      //                 context.read<AuthCubit>().setOtp(otp);
                      //               },
                      //               keyboardType: TextInputType.number,
                      //               hintStyle: AppTextStyleSU.regular14(
                      //                 AppColors.primaryText,
                      //               ),
                      //               borderColor:
                      //                   hasValue
                      //                       ? AppColors.lightText
                      //                       : AppColors.backButtonBorderColor,
                      //
                      //               focusedColor:
                      //                   hasValue
                      //                       ? AppColors.lightText
                      //                       : AppColors.primaryColor,
                      //
                      //               suffixIcon: GestureDetector(
                      //                 onTap: () async {
                      //                   FocusScope.of(context).unfocus();
                      //
                      //                   AuthDataResponseModel?
                      //                   authDataResponseModel = await context
                      //                       .read<AuthCubit>()
                      //                       .verifyOtpApiCall('email');
                      //                   if (authDataResponseModel != null) {
                      //                     context
                      //                         // =======
                      //                         //                                                 4.horizontalSpace,
                      //                         //                                                 SvgIcon(
                      //                         //                                                   height: 16.h,
                      //                         //                                                   width: 16.w,
                      //                         //                                                   assetPath:
                      //                         //                                                       ImagePath.verifiedIcon,
                      //                         //                                                 ),
                      //                         //                                               ],
                      //                         //                                             ),
                      //                         //                                           )
                      //                         //                                           : GestureDetector(
                      //                         //                                             onTap: () async {
                      //                         //                                               FocusScope.of(context).unfocus();
                      //                         //                                               _otpEmailController =
                      //                         //                                                   TextEditingController(
                      //                         //                                                     text: '',
                      //                         //                                                   );
                      //                         //                                               final result = await context
                      //                         // >>>>>>> staging_development
                      //                         .read<AuthCubit>()
                      //                         .isVerifiedEmail(true);
                      //                     context
                      //                         .read<AuthCubit>()
                      //                         .onEmailChanged(
                      //                           emailController.text,
                      //                         );
                      //                     context
                      //                         .read<AuthCubit>()
                      //                         .sendOTPEmail(false);
                      //                   } else {}
                      //                 },
                      //                 child: Container(
                      //                   alignment: Alignment.centerRight,
                      //                   padding: EdgeInsets.only(right: 14.w),
                      //                   width: 70.w,
                      //                   child:
                      //                       state.isLoadingVerify &&
                      //                               state
                      //                                   .isSendOtpClickedEmail
                      //                           ? SizedBox(
                      //                             width: 24,
                      //                             height: 24,
                      //                             child:
                      //                                 CircularProgressIndicator(
                      //                                   color:
                      //                                       AppColors
                      //                                           .primaryColor,
                      //                                   strokeWidth: 2,
                      //                                 ),
                      //                           )
                      //                           : Text(
                      //                             'Verify',
                      //                             style:
                      //                                 AppTextStyleSU.semiBold14(
                      //                                   AppColors.primaryText,
                      //                                 ),
                      //                           ),
                      //                 ),
                      //                 // <<<<<<< auth_ui
                      //               ),
                      //             );
                      //             // =======
                      //             //                                 ),
                      //             //                               ),
                      //             //                             );
                      //             //                           },
                      //             //                         ),
                      //
                      //             //                         Visibility(
                      //             //                           visible: state.isSendOtpClickedEmail,
                      //             //                           // visible: state.isSendOtpClicked cdv,
                      //             //                           child: Column(
                      //             //                             crossAxisAlignment: CrossAxisAlignment.start,
                      //             //                             children: [
                      //             //                               16.verticalSpace,
                      //             //                               Text(
                      //             //                                 'OTP for email verification',
                      //             //                                 textAlign: TextAlign.left,
                      //             //                                 style: AppTextStyleSU.regular12(
                      //             //                                   AppColors.subHeadingText,
                      //             //                                 ),
                      //             //                               ),
                      //             //                               4.verticalSpace,
                      //             //                               SizedBox(
                      //             //                                 height: 50.h,
                      //             //                                 child: AppTextField(
                      //             //                                   controller: _otpEmailController,
                      //             //                                   hintText: '',
                      //             //                                   maxLength: 6,
                      //             //                                   onChanged: (otp) {
                      //             //                                     context.read<AuthCubit>().setOtp(otp);
                      //             //                                   },
                      //             //                                   keyboardType: TextInputType.number,
                      //             //                                   hintStyle: AppTextStyleSU.regular14(
                      //             //                                     AppColors.primaryText,
                      //             //                                   ),
                      //             //                                   focusedColor: AppColors.lightText,
                      //             //                                   borderColor: AppColors.backButtonBorderColor,
                      //             //                                   suffixIcon: GestureDetector(
                      //             //                                     onTap: () async {
                      //             //                                       FocusScope.of(context).unfocus();
                      //
                      //             //                                       AuthDataResponseModel?
                      //             //                                       authDataResponseModel = await context
                      //             //                                           .read<AuthCubit>()
                      //             //                                           .verifyOtpApiCall('email');
                      //             //                                       if (authDataResponseModel != null) {
                      //             //                                         context
                      //             //                                             .read<AuthCubit>()
                      //             //                                             .isVerifiedEmail(true);
                      //             //                                         context
                      //             //                                             .read<AuthCubit>()
                      //             //                                             .onEmailChanged(
                      //             //                                               emailController.text,
                      //             //                                             );
                      //             //                                         context.read<AuthCubit>().sendOTPEmail(
                      //             //                                           false,
                      //             //                                         );
                      //             //                                       } else {}
                      //             // >>>>>>> staging_development
                      //           },
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      32.verticalSpace,
                      Text(
                        'Mobile number',
                        textAlign: TextAlign.left,
                        style: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ).copyWith(letterSpacing: 0.32),
                      ),
                      8.verticalSpace,

                      Builder(
                        builder: (context) {
                          bool checkIgnorePointer() {
                            if (isFromScheduleTour == true) {
                              return false;
                            }
                            print(
                              "signUpModel?.authType ==> ${signUpModel?.authType}",
                            );
                            if (signUpModel?.authType == null) {
                              return false;
                            } else if (signUpModel?.authType ==
                                    AuthType.signupWithEmail.name &&
                                state.isVerifyPhoneClicked) {
                              return true;
                            } else if (signUpModel?.authType ==
                                    AuthType.googleSignup.name &&
                                state.isVerifyPhoneClicked) {
                              return true;
                            } else if (!(signUpModel?.authType ==
                                    AuthType.signupWithEmail.name ||
                                signUpModel?.authType ==
                                    AuthType.googleSignup.name)) {
                              return true;
                            }
                            return false;
                          }

                          // <<<<<<< auth_ui
                          return IgnorePointer(
                            ignoring: checkIgnorePointer(),
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                    (signUpModel?.authType ==
                                                AuthType.signupWithEmail.name ||
                                            signUpModel?.authType ==
                                                AuthType.googleSignup.name)
                                        ? AppColors.textWhiteColor
                                        : AppColors.lightGrayBorderColor
                                            .withOpacity(0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IntlPhoneField(
                                pickerDialogStyle: PickerDialogStyle(
                                  backgroundColor: AppColors.textWhiteColor,
                                  countryCodeStyle: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ),
                                  countryNameStyle: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ),
                                  listTileDivider: Container(),
                                  listTilePadding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 10,
                                  ),
                                  searchFieldCursorColor:
                                      AppColors.primaryColor,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  searchFieldInputDecoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: AppColors.fieldBorderColor,
                                      ),
                                    ),
                                    hintText: 'Search',
                                    hintStyle: AppTextStyleSU.regular18(
                                      AppColors.primaryText.withOpacity(.3),
                                    ),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.only(
                                        left: 16.0,
                                        bottom: 2,
                                      ),
                                      child: SvgIcon(
                                        assetPath: ImagePath.searchGreyIcon,
                                        height: 16.h,
                                        width: 16.w,
                                      ),
                                    ),
                                    prefixIconConstraints: BoxConstraints(
                                      maxWidth: 42,
                                      minWidth: 38,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: AppColors.fieldBorderColor,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: AppColors.fieldBorderColor,
                                      ),
                                    ),
                                  ),
                                ),
                                controller: phoneController,
                                focusNode: _phoneFocusNode,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (value) {
                                  // Close keyboard on last field
                                  FocusScope.of(context).unfocus();
                                },
                                readOnly:
                                    signUpModel?.authType ==
                                    AuthType.loginWithMobile.name,
                                inputFormatters: [phoneMaskFormatter],
                                disableLengthCheck: true,
                                showDropdownIcon: false,
                                flagsButtonPadding: EdgeInsets.only(left: 8.w),
                                dropdownTextStyle: AppTextStyleSU.regular14(
                                  signUpModel?.authType ==
                                          AuthType.loginWithMobile.name
                                      ? AppColors.lightText
                                      : AppColors.primaryColor,
                                ),
                                initialCountryCode:
                                    isFromScheduleTour == true
                                        ? context
                                                .read<AuthCubit>()
                                                .state
                                                .userData
                                                ?.countryISOCode
                                                ?.valueOrNull ??
                                            state.countryISOCode ??
                                            'CA'
                                        : state.countryISOCode,
                                onChanged: (phone) {
                                  final rawNumber =
                                      phoneMaskFormatter.getUnmaskedText();
                                  final isValid = Constants.isValidPhoneNumber(
                                    rawNumber,
                                  );
                                  context.read<AuthCubit>().onPhoneChanged(
                                    phone.number,
                                    isButtonEnabled: isValid,
                                    showError: '',
                                    countryCode: phone.countryCode,
                                    countryISOCode: phone.countryISOCode,
                                  );
                                },
                                decoration: InputDecoration(
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: AppColors.errorTextColor,
                                      width: 1,
                                    ),
                                  ),
                                  hintText: '(XXX) XXX-XXXX',
                                  hintStyle: AppTextStyleSU.regular14(
                                    AppColors.lightText,
                                  ),
                                  // Your custom style
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 16,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: AppColors.backButtonBorderColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: AppColors.backButtonBorderColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: AppColors.lightText,
                                      width: 1.5,
                                    ),
                                  ),
                                  suffixIcon:
                                      ((signUpModel?.authType ==
                                                      AuthType
                                                          .signupWithEmail
                                                          .name &&
                                                  state.isVerifyPhoneClicked) ||
                                              (signUpModel?.authType ==
                                                      AuthType
                                                          .googleSignup
                                                          .name &&
                                                  state.isVerifyPhoneClicked))
                                          ? Container(
                                            width: 120.w,
                                            alignment: Alignment.centerRight,
                                            padding: EdgeInsets.all(12.w),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Text(
                                                  'Verified',
                                                  style:
                                                      AppTextStyleSU.semiBold16(
                                                        AppColors.verifyColor,
                                                      ),
                                                ),
                                                12.horizontalSpace,
                                                SvgIcon(
                                                  height: 16.h,
                                                  width: 16.w,
                                                  assetPath:
                                                      ImagePath.verifiedIcon,
                                                ),
                                                8.horizontalSpace,
                                              ],
                                            ),
                                          )
                                          : (signUpModel?.authType == null ||
                                              signUpModel?.authType ==
                                                  AuthType
                                                      .signupWithEmail
                                                      .name ||
                                              signUpModel?.authType ==
                                                  AuthType.googleSignup.name)
                                          ? GestureDetector(
                                            onTap: () async {
                                              FocusScope.of(context).unfocus();
                                              _otpPhoneController =
                                                  TextEditingController(
                                                    text: '',
                                                  );

                                              final result = await context
                                                  .read<AuthCubit>()
                                                  .sendOtpApiCall(
                                                    type: 'phone',
                                                  );
                                              if (result.success) {
                                                context
                                                    .read<AuthCubit>()
                                                    .sendOTPMobile(true);
                                              }
                                            },
                                            child: Container(
                                              padding: EdgeInsets.only(
                                                right: 16.w,
                                              ),
                                              width: 120.w,
                                              child: Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child:
                                                    state.isLoading
                                                        ? SizedBox(
                                                          width: 24,
                                                          height: 24,
                                                          child: CircularProgressIndicator(
                                                            color:
                                                                AppColors
                                                                    .primaryColor,
                                                            strokeWidth: 2,
                                                          ),
                                                        )
                                                        : Text(
                                                          state.isSendOtpClickedMobile
                                                              ? 'Re-Send'
                                                              : 'Send OTP',
                                                          style: AppTextStyleSU.semiBold14(
                                                            isActive
                                                                ? AppColors
                                                                    .primaryText
                                                                : AppColors
                                                                    .lightText,
                                                          ),
                                                        ),
                                              ),
                                            ),
                                          )
                                          : SizedBox(),
                                ),
                                style: AppTextStyleSU.regular14(
                                  (signUpModel?.authType == null ||
                                          signUpModel?.authType ==
                                              AuthType.signupWithEmail.name ||
                                          signUpModel?.authType ==
                                              AuthType.googleSignup.name)
                                      ? AppColors.primaryText
                                      : AppColors.lightText,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      4.verticalSpace,

                      Visibility(
                        visible:
                            !state.isSendOtpClickedMobile &&
                            !state.isVerifyPhoneClicked,
                        child: Text(
                          'Get your phone number verified',
                          textAlign: TextAlign.left,
                          style: AppTextStyleSU.regular14(
                            AppColors.lightText,
                            textHeight: 1.40,
                          ).copyWith(letterSpacing: 0.38),
                        ),
                      ),

                      Visibility(
                        visible:
                            (state
                                .isSendOtpClickedMobile /* &&
                                signUpModel?.authType ==
                                    AuthType.signupWithEmail.name*/ ) ||
                            (state.isSendOtpClickedMobile &&
                                signUpModel?.authType ==
                                    AuthType.googleSignup.name),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            16.verticalSpace,
                            Text(
                              'Enter OTP',
                              textAlign: TextAlign.left,
                              style: AppTextStyleSU.regular16(
                                AppColors.subHeadingText,
                              ),
                              // <<<<<<< auth_ui
                            ),
                            4.verticalSpace,
                            SizedBox(
                              height: 50.h,
                              child: AppTextField(
                                controller: _otpPhoneController,
                                focusNode: _otpPhoneFocusNode,
                                textInputAction: TextInputAction.done,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  Constants.OtpSpacingFormatter(),
                                ],
                                onSubmitted:
                                    (_) => FocusScope.of(context).unfocus(),
                                hintText: '-   -   -   -   -   -',
                                // maxLength: 11, // because spaces increase count (6 digits + 5*3 spaces)
                                keyboardType: TextInputType.number,
                                hintStyle: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                ),

                                onChanged: (value) {
                                  // backend should receive digits only
                                  final otp = value.replaceAll(" ", "");
                                  context.read<AuthCubit>().setOtp(otp);
                                },
                                focusedColor: AppColors.lightText,
                                borderColor: AppColors.backButtonBorderColor,
                                suffixIcon: GestureDetector(
                                  onTap: () async {
                                    FocusScope.of(context).unfocus();
                                    final model = await context
                                        .read<AuthCubit>()
                                        .verifyOtpApiCall('phone');
                                    if (model != null) {
                                      context.read<AuthCubit>().isVerifiedPhone(
                                        true,
                                      );
                                      context.read<AuthCubit>().sendOTPMobile(
                                        false,
                                      );
                                    }
                                  },
                                  child: Container(
                                    alignment: Alignment.centerRight,
                                    padding: EdgeInsets.only(right: 14.w),
                                    width: 70.w,
                                    child:
                                        state.isLoadingVerify
                                            ? SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                color: AppColors.primaryColor,
                                                strokeWidth: 2,
                                              ),
                                            )
                                            : Text(
                                              'Verify',
                                              style: AppTextStyleSU.semiBold14(
                                                AppColors.primaryText,
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

extension on String? {
  get valueOrNull => null != this && this!.isNotEmpty ? this : null;
}
