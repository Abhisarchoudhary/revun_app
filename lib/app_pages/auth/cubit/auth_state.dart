import 'package:flutter/material.dart';
import 'package:rypm_app/app_pages/auth/model/request_models/signup_model.dart';
import 'package:rypm_app/models/me_model.dart';

import '../../../theme/app_colors.dart';

enum AuthType {
  loginWithMobile,
  signupWithEmail,
  loginWithEmail,
  googleSignup,
  withoutPassword,
}

enum AuthProviderType { google, apple, facebook }

class AuthState {
  final bool? isFromScheduleTour;
  final String? openingPage;
  final bool isLoading;
  final bool isLoadingVerify;
  final String? provider;
  final String? providerId;
  final int? resendTimerSeconds;
  final int? socialSelectionIndex;
  final bool isResendButtonEnabled;
  final String fcmToken;
  final String accessToken;
  final String phoneNumber;
  final String countryCode;
  final String countryISOCode;
  final String otp;
  final bool isButtonEnabled;
  final bool isOtpButtonEnabled;
  final bool toggleAgreement;
  final bool isSendOtpClickedEmail;
  final bool isResendClicked;
  final bool isSendOtpClickedMobile;
  final bool isVerifyEmailClicked;
  final bool isVerifyPhoneClicked;
  final bool isEmailValid;
  final bool withoutPassword;
  final bool areEmailPasswordEntered;
  final String? phoneErrorText;
  final String? errorText;
  final Color? otpTextColor;
  final String otpMessage;
  final String? email;
  final String password;
  final String confirmPassword;
  final AuthType authType;
  final String? firstName;
  final String? lastName;
  final SignUpModel? signUpModel;
  final MeData? userData;

  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasNumber;
  final bool hasNoSpace;
  final bool hasValidLength;
  final bool hasSpecialCharacter;
  final bool isMatch;

  AuthState({
    this.isFromScheduleTour,
    this.openingPage,
    this.otpTextColor = AppColors.primaryColor,
    this.otpMessage = '',
    this.phoneNumber = '',
    this.fcmToken = '',
    this.provider = '',
    this.providerId = '',
    this.accessToken = '',
    this.countryCode = '',
    this.countryISOCode = 'CA',
    this.otp = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.firstName = '',
    this.lastName = '',
    this.authType = AuthType.loginWithMobile,
    this.isButtonEnabled = false,
    this.isLoading = false,
    this.isLoadingVerify = false,
    this.isOtpButtonEnabled = false,
    this.toggleAgreement = false,
    this.isSendOtpClickedEmail = false,
    this.isResendClicked = false,
    this.isSendOtpClickedMobile = false,
    this.isVerifyEmailClicked = false,
    this.isVerifyPhoneClicked = false,
    this.isEmailValid = false,
    this.withoutPassword = false,
    this.areEmailPasswordEntered = false,
    this.phoneErrorText = '',
    this.errorText = '',
    this.signUpModel,
    this.resendTimerSeconds,
    this.socialSelectionIndex,
    this.isResendButtonEnabled = false,
    this.hasUppercase = false,
    this.hasLowercase = false,
    this.hasNumber = false,
    this.hasNoSpace = false,
    this.hasValidLength = false,
    this.hasSpecialCharacter = false,
    this.isMatch = true,
    this.userData,
  });

  bool get isValid =>
      hasUppercase && hasLowercase && hasNumber && hasNoSpace && hasValidLength && hasSpecialCharacter;

  bool get showMismatchError {
    if (confirmPassword.isEmpty) return false;
    if (!password.startsWith(confirmPassword)) return true;
    return false;
  }

  AuthState copyWith({
    bool? isFromScheduleTour,
    String? openingPage,
    Color? otpTextColor,
    String? phoneNumber,
    String? otpMessage,
    String? fcmToken,
    String? provider,
    String? providerId,
    String? accessToken,
    String? countryCode,
    String? countryISOCode,
    String? otp,
    String? email,
    String? emailauthType,
    String? password,
    String? confirmPassword,
    String? firstName,
    String? lastName,
    bool? isButtonEnabled,
    bool? isLoading,
    bool? isLoadingVerify,
    bool? isOtpButtonEnabled,
    bool? toggleAgreement,
    bool? isSendOtpClickedEmail,
    bool? isResendClicked,
    bool? isSendOtpClickedMobile,
    bool? isVerifyEmailClicked,
    bool? isVerifyPhoneClicked,
    bool? isEmailValid,
    bool? withoutPassword,
    bool? areEmailPasswordEntered,
    String? phoneErrorText,
    String? errorText,
    AuthType? authType,
    SignUpModel? signUpModel,
    int? resendTimerSeconds,
    int? socialSelectionIndex,
    bool? isResendButtonEnabled,
    bool? hasUppercase,
    bool? hasLowercase,
    bool? hasNumber,
    bool? hasNoSpace,
    bool? hasValidLength,
    bool? hasSpecialCharacter,
    bool? isMatch,
    MeData? userData,
  }) {
    return AuthState(
      isFromScheduleTour: isFromScheduleTour ?? this.isFromScheduleTour,
      openingPage: openingPage ?? this.openingPage,
      otpMessage: otpMessage ?? this.otpMessage,
      otpTextColor: otpTextColor ?? this.otpTextColor,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      fcmToken: fcmToken ?? this.fcmToken,
      provider: provider ?? this.provider,
      providerId: providerId ?? this.providerId,
      accessToken: accessToken ?? this.accessToken,
      countryCode: countryCode ?? this.countryCode,
      countryISOCode: countryISOCode ?? this.countryISOCode,
      otp: otp ?? this.otp,
      isButtonEnabled: isButtonEnabled ?? this.isButtonEnabled,
      isLoading: isLoading ?? this.isLoading,
      isLoadingVerify: isLoadingVerify ?? this.isLoadingVerify,
      email: email ?? this.email,
      authType: authType ?? this.authType,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      lastName: lastName ?? this.lastName,
      firstName: firstName ?? this.firstName,
      isOtpButtonEnabled: isOtpButtonEnabled ?? this.isOtpButtonEnabled,
      toggleAgreement: toggleAgreement ?? this.toggleAgreement,
      isSendOtpClickedEmail:
          isSendOtpClickedEmail ?? this.isSendOtpClickedEmail,
      isResendClicked: isResendClicked ?? this.isResendClicked,
      isSendOtpClickedMobile:
          isSendOtpClickedMobile ?? this.isSendOtpClickedMobile,
      isVerifyEmailClicked: isVerifyEmailClicked ?? this.isVerifyEmailClicked,
      isVerifyPhoneClicked: isVerifyPhoneClicked ?? this.isVerifyPhoneClicked,
      isEmailValid: isEmailValid ?? this.isEmailValid,
      withoutPassword: withoutPassword ?? this.withoutPassword,
      areEmailPasswordEntered:
          areEmailPasswordEntered ?? this.areEmailPasswordEntered,
      signUpModel: signUpModel ?? this.signUpModel,
      resendTimerSeconds: resendTimerSeconds ?? this.resendTimerSeconds,
      socialSelectionIndex: socialSelectionIndex ?? this.socialSelectionIndex,
      isResendButtonEnabled:
          isResendButtonEnabled ?? this.isResendButtonEnabled,
      phoneErrorText: phoneErrorText,
      errorText: errorText,
      hasUppercase: hasUppercase ?? this.hasUppercase,
      hasLowercase: hasLowercase ?? this.hasLowercase,
      hasNumber: hasNumber ?? this.hasNumber,
      hasNoSpace: hasNoSpace ?? this.hasNoSpace,
      hasValidLength: hasValidLength ?? this.hasValidLength,
      hasSpecialCharacter: hasSpecialCharacter ?? this.hasSpecialCharacter,
      isMatch: isMatch ?? this.isMatch,
      userData: userData ?? this.userData,
    );
  }
}
