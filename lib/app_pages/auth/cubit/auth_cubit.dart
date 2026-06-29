import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/app_pages/auth/model/request_models/email_password_model.dart';
import 'package:revun/app_pages/auth/model/request_models/magic_link_request_model.dart';
import 'package:revun/app_pages/auth/model/request_models/magic_link_verify_model.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/models/account_details/personal_information_step1_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/constants.dart' show token;

import '../../../models/me_model.dart';
import '../../../models/toggle_notification_model.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/navigation.dart';
import '../model/api_result.dart';
import '../model/auth_data_response_model.dart';
import '../model/request_models/create_password_model.dart';
import '../model/request_models/send_otp_model.dart';
import '../model/request_models/social_login_model.dart';
import '../model/request_models/verify_otp_model.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthState());
  Timer? _resendTimer;

  updateSocialIndex(int index) {
    emit(state.copyWith(socialSelectionIndex: index));
  }

  void setLoading(bool value) {
    emit(state.copyWith(isLoading: value));
  }

  void setSignUpModel(SignUpModel model) {
    emit(state.copyWith(signUpModel: model));
  }

  Future<ApiResult> signUpAuthApiCall() async {
    emit(state.copyWith(phoneErrorText: null, isLoading: true));

    try {
      final model = SignUpModel(
        firstName: state.firstName,
        lastName: state.lastName,
        email: state.email,
        countryCode: state.countryCode,
        countryISOCode: state.countryISOCode,
        platform: Platform.isAndroid ? 'android' : 'ios',
        phoneNumber: formatPhoneNumber(state.phoneNumber),
        deviceToken: state.fcmToken,
        termsAccepted: state.toggleAgreement,
      );

      final response = await AuthServices.signUp(model);
      debugPrint("SignUp /auth/complete-onboarding Response----- ${response?.message}");

      if (response?.status == true) {
        final localToken = response?.data?.accessToken;
        if (localToken != null && localToken.isNotEmpty) {
          token = localToken;
          PreferencesManager.saveAccessToken(localToken);
        }
        emit(state.copyWith(isLoading: false));
        return ApiResult(success: true, message: response!.message ?? '');
      } else {
        emit(
          state.copyWith(phoneErrorText: response?.message, isLoading: false),
        );
        return ApiResult(
          success: false,
          message: response?.message ?? 'Signup failed',
        );
      }
    } catch (e) {
      debugPrint("e----- ${e.toString()}");
      emit(
        state.copyWith(
          phoneErrorText: 'Something went wrong. Please try again.',
          isLoading: false,
        ),
      );
      return ApiResult(
        success: false,
        message: 'Something went wrong. Please try again.',
      );
    }
  }

  Future<ApiResult> signUpApiCall() async {
    emit(state.copyWith(phoneErrorText: null, isLoading: true));

    try {
      final model = SignUpModel(
        firstName: state.firstName,
        lastName: state.lastName,
        email: state.email,
        countryCode: state.countryCode,
        countryISOCode: state.countryISOCode,
        platform: Platform.isAndroid ? 'android' : 'ios',
        phoneNumber: formatPhoneNumber(state.phoneNumber),
        deviceToken: state.fcmToken,
        termsAccepted: true,
        preferredLanguage: PreferencesManager.getPreferredLanguage() ?? 'en',
      );

      debugPrint("Response state.firstName----- ${state.firstName}");

      final response = await AuthServices.signUp(model);
      debugPrint("Response----- ${response?.message}");

      if (response?.status == true) {
        // Persist the issued token so the authenticated account-information
        // POST below carries the Bearer header.
        final localToken = response?.data?.accessToken;
        if (localToken != null && localToken.isNotEmpty) {
          token = localToken;
          PreferencesManager.saveAccessToken(localToken);
        }
        // Mirror PersonalInformationView: store the data filled during signup
        // (name/email/phone) on the user account via the same endpoint.
        await _savePersonalInformationFromSignup();
        return ApiResult(success: true, message: response!.message!);
      } else {
        emit(
          state.copyWith(phoneErrorText: response?.message, isLoading: false),
        );
        return ApiResult(success: false, message: response!.message!);
      }
    } catch (e) {
      debugPrint("e----- ${e.toString()}");
      emit(
        state.copyWith(
          phoneErrorText: 'Something went wrong. Please try again.',
          isLoading: false,
        ),
      );
      return ApiResult(
        success: false,
        message: 'Something went wrong. Please try again.',
      );
    } finally {
      emit(state.copyWith(isLoading: false));
    }
  }

  /// Save the data filled during signup (name/email/phone) onto the user
  /// account using the SAME endpoint PersonalInformationView uses
  /// (`POST /account-information`, type `PERSONAL_INFORMATION`). Best-effort:
  /// a failure here must not block signup, so errors are only logged.
  Future<void> _savePersonalInformationFromSignup() async {
    try {
      final model = PersonalInformationStep1Model(
        type: "PERSONAL_INFORMATION",
        data: PersonalInformationData(
          firstName: state.firstName,
          surName: state.lastName,
          email: state.email,
          mobileNumber: formatPhoneNumber(state.phoneNumber),
          countryCode: state.countryCode,
        ),
      );
      debugPrint("Saving personal info after signup: ${model.toJson()}");
      await AccountDetailsService.getAccountDetails(model);
    } catch (e) {
      debugPrint("Personal info save after signup failed: $e");
    }
  }

  Future<ApiResult> sendOtpApiCall({
    required String type,
    bool checkExists = false,
  }) async {
    final isEmail = type == 'email';

    void setLoading(bool loading) {
      emit(
        state.copyWith(
          isSendOtpClickedEmail:
              isEmail ? loading : state.isSendOtpClickedEmail,
          isSendOtpClickedMobile:
              !isEmail ? loading : state.isSendOtpClickedMobile,
          phoneErrorText: null,
          isLoading: loading,
        ),
      );
    }

    void setError(String? message) {
      emit(state.copyWith(phoneErrorText: message, isLoading: false));
    }

    setLoading(true);
    try {
      final model = SendOTPModel(
        type: type,
        email: isEmail ? state.email : null,
        phoneNumber: !isEmail ? formatPhoneNumber(state.phoneNumber) : null,
        countryCode: !isEmail ? state.countryCode : null,
        countryISOCode: !isEmail ? state.countryISOCode : null,
        checkExists: checkExists ? true : null,
      );
      debugPrint("Request----- ${model.toJson()}");
      final response = await AuthServices.sendOTP(model);
      debugPrint("Response----- ${response?.message}");

      if (response?.status == true) {
        setLoading(false);
        return ApiResult(success: true, message: response!.message);
      } else {
        setLoading(true);
        setError(response?.message);
        setLoading(true); // keep loading button disabled
        return ApiResult(success: false, message: response!.message);
      }
    } catch (e) {
      debugPrint("e----- ${e.toString()}");
      setError('Something went wrong. Please try again.');
      setLoading(false);
      return ApiResult(
        success: false,
        message: 'Something went wrong. Please try again.',
      );
    }
  }

  /// Role chosen by the user on the ChooseUserType screen, stored in prefs as
  /// the lowercase enum name ('tenant'/'owner'/'realtor'). Returns the backend
  /// value ('TENANT'/'OWNER'/'REALTOR'), defaulting to 'TENANT'.
  static String getSelectedRole() {
    final savedRole = PreferencesManager.getString('userRole');
    return (savedRole != null && savedRole.isNotEmpty)
        ? savedRole.toUpperCase()
        : 'TENANT';
  }

  /// Fetches device_id, device_name, device_type for verify-OTP / session.
  static Future<({String deviceId, String deviceName, String deviceType})>
  getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      final ios = await deviceInfo.iosInfo;
      final id =
          ios.identifierForVendor ??
          'ios-${DateTime.now().millisecondsSinceEpoch}';
      final name =
          ios.utsname.machine.isNotEmpty
              ? _iosDeviceName(ios.utsname.machine)
              : 'iOS Device';
      return (deviceId: id, deviceName: name, deviceType: 'ios');
    } else {
      final android = await deviceInfo.androidInfo;
      final id = android.id;
      final name = android.model.isNotEmpty ? android.model : 'Android Device';
      return (deviceId: id, deviceName: name, deviceType: 'android');
    }
  }

  static String _iosDeviceName(String machine) {
    const map = {
      'iPhone17,1': 'iPhone 16 Pro',
      'iPhone17,2': 'iPhone 16 Pro Max',
      'iPhone17,3': 'iPhone 16',
      'iPhone17,4': 'iPhone 16 Plus',
      'iPhone16,1': 'iPhone 15 Pro',
      'iPhone16,2': 'iPhone 15 Pro Max',
      'iPhone16,3': 'iPhone 15',
      'iPhone16,4': 'iPhone 15 Plus',
      'iPhone15,2': 'iPhone 14 Pro',
      'iPhone15,3': 'iPhone 14 Pro Max',
      'iPhone15,4': 'iPhone 15',
      'iPhone15,5': 'iPhone 15 Plus',
      'iPhone14,2': 'iPhone 13 Pro',
      'iPhone14,3': 'iPhone 13 Pro Max',
      'iPhone14,4': 'iPhone 13 mini',
      'iPhone14,5': 'iPhone 13',
      'iPhone13,1': 'iPhone 12 mini',
      'iPhone13,2': 'iPhone 12',
      'iPhone13,3': 'iPhone 12 Pro',
      'iPhone13,4': 'iPhone 12 Pro Max',
      'iPhone12,1': 'iPhone 11',
      'iPhone12,3': 'iPhone 11 Pro',
      'iPhone12,5': 'iPhone 11 Pro Max',
      'iPhone11,2': 'iPhone XS',
      'iPhone11,4': 'iPhone XS Max',
      'iPhone11,6': 'iPhone XS Max',
      'iPhone10,3': 'iPhone X',
      'iPhone10,6': 'iPhone X',
      'iPhone14,7': 'iPhone 14',
      'iPhone14,8': 'iPhone 14 Plus',
    };
    return map[machine] ??
        (machine.startsWith('iPhone') ? 'iPhone' : 'iOS Device');
  }

  Future<AuthDataResponseModel?> verifyOtpApiCall(String type) async {
    emit(state.copyWith(phoneErrorText: null, isLoadingVerify: true));
    try {
      final device = await getDeviceInfo();
      final isEmail = type == 'email';
      final model = VerifyOTPModel(
        otp: state.otp,
        type: type,
        email: isEmail ? state.email : null,
        phoneNumber: !isEmail ? formatPhoneNumber(state.phoneNumber) : null,
        countryISOCode: !isEmail ? state.countryISOCode : null,
        countryCode: !isEmail ? state.countryCode : null,
        deviceId: device.deviceId,
        deviceName: device.deviceName,
        deviceType: device.deviceType,
        role: getSelectedRole(),
      );

      AuthDataResponseModel? authDataResponseModel =
          await AuthServices.verifyOTP(model);
      debugPrint("Response----- ${authDataResponseModel?.message}");

      if (authDataResponseModel?.status == true) {
        final localToken = authDataResponseModel?.data?.accessToken;
        if (localToken != null && localToken.isNotEmpty) {
          token = localToken;
          PreferencesManager.saveAccessToken(localToken);
        }
        emit(state.copyWith(otpMessage: '', isLoadingVerify: false));
        return authDataResponseModel;
      } else {
        emit(
          state.copyWith(
            phoneErrorText: authDataResponseModel?.message,
            otpTextColor: AppColors.errorTextColor,
            isLoadingVerify: false,
            otpMessage: 'This code is invalid. Please check and try again.',
          ),
        );
        return null;
      }
    } catch (e) {
      debugPrint("e----- ${e.toString()}");
      emit(
        state.copyWith(
          isLoading: false,
          isLoadingVerify: false,
          phoneErrorText: 'Something went wrong. Please try again.',
        ),
      );
      return null;
    }
  }

  Future<AuthDataResponseModel?> socialLoginApiCall(
    BuildContext context, {
    String? idToken,
    String? accessToken,
  }) async {
    emit(state.copyWith(isLoading: true, errorText: null));

    try {
      final device = await getDeviceInfo();
      final model = SocialLoginModel(
        provider: state.provider,
        providerId: state.providerId,
        idToken: idToken,
        accessToken: accessToken,
        deviceId: device.deviceId,
        deviceName: device.deviceName,
        deviceType: device.deviceType,
        role: getSelectedRole(),
      );

      AuthDataResponseModel? property = await AuthServices.socialLogin(model);
      debugPrint("property----- ${property?.toJson()}");
      if (property != null) {
        final localToken = property.data?.accessToken;
        if (localToken != null && localToken.isNotEmpty) {
          token = localToken;
          PreferencesManager.saveAccessToken(localToken);
        }
        if (property.data?.isOnBoardingCompleted == false) {
          NavigationService.navigateTo(AppRoutes.signUpView);
        } else {
          if (state.isFromScheduleTour != true) {
            NavigationService.navigateToAndRemoveAll(
              AppRoutes.bottomNavigationBarView,
            );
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
        emit(state.copyWith(isLoading: false, otpMessage: ''));
      }
    } catch (e) {
      debugPrint("e----- ${e.toString()}");
      emit(
        state.copyWith(
          isLoading: false,
          errorText: 'Something went wrong. Please try again.',
        ),
      );
      return null;
    }
    return null;
  }

  void updatePassword(String value) {
    final isMatch = value == state.confirmPassword;
    emit(
      state.copyWith(
        password: value,
        hasUppercase: value.contains(RegExp(r'[A-Z]')),
        hasLowercase: value.contains(RegExp(r'[a-z]')),
        hasNumber: value.contains(RegExp(r'[0-9]')),
        hasNoSpace: !value.contains(' '),
        hasValidLength: value.length >= 8 && value.length <= 25,
        hasSpecialCharacter: value.contains(RegExp(r'[^\w\s]')),
        isMatch: isMatch,
      ),
    );
  }

  void updateConfirmPassword(String value) {
    final isMatch = value == state.password;
    emit(state.copyWith(confirmPassword: value, isMatch: isMatch));
  }

  void setPasswords(String password, String confirmPassword, String email) {
    emit(
      state.copyWith(
        password: password,
        confirmPassword: confirmPassword,
        email: email,
      ),
    );
  }

  Future<AuthDataResponseModel?> createPasswordApiCall() async {
    emit(state.copyWith(isLoading: true, errorText: null));
    try {
      final model = CreatePasswordModel(
        password: state.password,
        confirmPassword: state.confirmPassword,
      );
      AuthDataResponseModel? response = await AuthServices.createPassword(
        model,
      );
      debugPrint("Response----- ${response?.message}");

      if (response?.status == true) {
        emit(state.copyWith(isLoading: false));

        final model = SignUpModel(
          phoneNumber: '',
          authType: AuthType.signupWithEmail.name,
          deviceToken: '',
          countryCode: '',
          email: state.email,
        );
        debugPrint("Response state.email----- ${state.email}");
        emit(state.copyWith(signUpModel: model));
        NavigationService.navigateTo(
          AppRoutes.signUpView,
          arguments: model.toJson(),
        );
        // NavigationService.navigateTo(AppRoutes.signUpView);
        // showDialog(
        //   context: NavigationService.context,
        //   builder: (context) => AccountCreatedDialogWidget(),
        // );
      } else {
        emit(state.copyWith(isLoading: false, errorText: response?.message));
        return null;
      }
    } catch (e) {
      debugPrint("e----- ${e.toString()}");
      emit(
        state.copyWith(
          isLoading: false,
          errorText: 'Something went wrong. Please try again.',
        ),
      );
      return null;
    }
    return null;
  }

  Future<AuthDataResponseModel?> emailPasswordApiCall() async {
    emit(state.copyWith(isLoading: true, errorText: null));

    try {
      final device = await getDeviceInfo();
      final model = EmailPasswordModel(
        password: state.password,
        email: state.email,
        deviceId: device.deviceId,
        deviceName: device.deviceName,
        deviceType: device.deviceType,
      );

      final response = await AuthServices.emailPasswordLogin(model);
      debugPrint("Response----- ${response?.message}");

      if (response?.status == true) {
        final localToken = response?.data?.accessToken;
        if (localToken != null && localToken.isNotEmpty) {
          token = localToken;
          PreferencesManager.saveAccessToken(localToken);
        }
        final model = SignUpModel(
          phoneNumber: '',
          authType: AuthType.signupWithEmail.name,
          deviceToken: state.fcmToken,
          countryCode: '',
          email: state.email,
        );
        emit(state.copyWith(isLoading: false, signUpModel: model));
        return response;
      } else {
        emit(state.copyWith(isLoading: false, errorText: response?.message));
        return null;
      }
    } catch (e) {
      debugPrint("e----- ${e.toString()}");
      emit(state.copyWith(isLoading: false, errorText: e.toString()));
      return null;
    }
  }

  Future<ApiResult> magicLinkRequestApiCall({String? role}) async {
    emit(state.copyWith(isLoading: true, errorText: null));
    try {
      final model = MagicLinkRequestModel(
        email: state.email,
        role: role ?? getSelectedRole(),
      );
      final response = await AuthServices.magicLinkRequest(model);
      debugPrint("magicLinkRequest response----- ${response?.message}");

      if (response?.status == true) {
        emit(state.copyWith(isLoading: false));
        return ApiResult(success: true, message: response?.message ?? '');
      } else {
        emit(state.copyWith(isLoading: false, errorText: response?.message));
        return ApiResult(success: false, message: response?.message ?? '');
      }
    } catch (e) {
      debugPrint("magicLinkRequest e----- ${e.toString()}");
      emit(
        state.copyWith(
          isLoading: false,
          errorText: 'Something went wrong. Please try again.',
        ),
      );
      return ApiResult(
        success: false,
        message: 'Something went wrong. Please try again.',
      );
    }
  }

  Future<AuthDataResponseModel?> magicLinkVerifyApiCall(String magicToken) async {
    emit(state.copyWith(isLoading: true, errorText: null));
    try {
      final device = await getDeviceInfo();
      final model = MagicLinkVerifyModel(
        token: magicToken,
        deviceId: device.deviceId,
        deviceName: device.deviceName,
        deviceType: device.deviceType,
      );

      final response = await AuthServices.magicLinkVerify(model);
      debugPrint("magicLinkVerify response----- ${response?.message}");

      if (response?.status == true) {
        final localToken = response?.data?.accessToken;
        if (localToken != null && localToken.isNotEmpty) {
          token = localToken;
          PreferencesManager.saveAccessToken(localToken);
        }
        emit(state.copyWith(isLoading: false));
        return response;
      } else {
        emit(state.copyWith(isLoading: false, errorText: response?.message));
        return null;
      }
    } catch (e) {
      debugPrint("magicLinkVerify e----- ${e.toString()}");
      emit(
        state.copyWith(
          isLoading: false,
          errorText: 'Something went wrong. Please try again.',
        ),
      );
      return null;
    }
  }

  void onPhoneChanged(
    String phoneNumber, {
    required bool isButtonEnabled,
    required String? showError,
    required String? countryCode,
    required String? countryISOCode,
  }) {
    emit(
      state.copyWith(
        phoneNumber: phoneNumber,
        isButtonEnabled: isButtonEnabled,
        phoneErrorText: showError,
        countryCode: countryCode,
        countryISOCode: countryISOCode,
      ),
    );
  }

  void setOtpButtonEnabled(bool value) {
    emit(
      state.copyWith(
        isOtpButtonEnabled: value,
        otpTextColor: AppColors.primaryText,
        otpMessage: '',
      ),
    );
  }

  void onEmailChanged(String email) {
    final isValid = _isValidEmail(email);
    emit(state.copyWith(email: email, isEmailValid: isValid));
  }

  void setSocialData(
    String email,
    String provider,
    String providerId,
    String displayName,
  ) {
    String firstName = '';
    String lastName = '';
    if (displayName.isNotEmpty) {
      final nameParts = displayName.trim().split(" ");
      firstName = nameParts.isNotEmpty ? nameParts[0] : '';
      lastName = nameParts.length > 1 ? nameParts.sublist(1).join(" ") : '';
    }
    emit(
      state.copyWith(
        email: email,
        provider: provider,
        providerId: providerId,
        firstName: firstName,
        lastName: lastName,
      ),
    );
  }

  void onLoginEmailChanged(String value) {
    final newState = state.copyWith(email: value);
    emit(newState.copyWith(areEmailPasswordEntered: _validate(newState)));
  }

  void onLoginPasswordChanged(String value) {
    final newState = state.copyWith(password: value);
    emit(newState.copyWith(areEmailPasswordEntered: _validate(newState)));
  }

  bool _validate(AuthState state) {
    return state.email!.trim().isNotEmpty &&
        state.password.trim().isNotEmpty &&
        state.email!.trim().length > 4 &&
        state.password.trim().length > 4;
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.+]+@([\w-]+\.)+[\w-]{2,}$');
    return emailRegex.hasMatch(email);
  }

  void setFCMToken(String value) {
    emit(state.copyWith(fcmToken: value));
  }

  void toggleAgreement(bool value) {
    emit(state.copyWith(toggleAgreement: value));
  }

  //
  // void sendOTP(bool isFirstClick) {
  //   if (isFirstClick) {
  //     emit(state.copyWith(isSendOtpClicked: true));
  //   } else {
  //     emit(state.copyWith(isResendClicked: true));
  //   }
  // }

  void sendOTPMobile(bool value) {
    emit(state.copyWith(isSendOtpClickedMobile: value));
  }

  void sendOTPEmail(bool value) {
    emit(state.copyWith(isSendOtpClickedEmail: value));
  }

  void isVerifiedEmail(bool value) {
    emit(state.copyWith(isVerifyEmailClicked: value));
  }

  void isVerifiedPhone(bool value) {
    emit(state.copyWith(isVerifyPhoneClicked: value));
  }

  void setOtp(String value) {
    emit(state.copyWith(otp: value));
  }

  String formatPhoneNumber(String phoneNumber) {
    String formattedNumber = phoneNumber.replaceAll(RegExp(r'\D'), '');
    debugPrint("Formatted phone_number: $formattedNumber");
    return formattedNumber;
  }

  loginWithMobile() {
    emit(state.copyWith(authType: AuthType.loginWithMobile));
  }

  signupWithEmail() {
    emit(state.copyWith(authType: AuthType.signupWithEmail));
  }

  signupWithGoogle() {
    emit(state.copyWith(authType: AuthType.googleSignup));
  }

  void onFirstNameChanged(String value) {
    emit(state.copyWith(firstName: value));
  }

  void onLastNameChanged(String value) {
    emit(state.copyWith(lastName: value));
  }

  void loginWithoutPassword(bool value) {
    emit(state.copyWith(withoutPassword: value));
  }

  void setPhoneNumber(String number) {
    emit(state.copyWith(phoneNumber: number));
  }

  void setIsFromScheduleTour(bool value) {
    emit(state.copyWith(isFromScheduleTour: value));
  }

  void setOtpVerificationParams(
    String number,
    String otp,
    String counttryCode,
  ) {
    emit(
      state.copyWith(phoneNumber: number, countryCode: counttryCode, otp: otp),
    );
  }

  void clearPhoneNumber() {
    emit(state.copyWith(phoneNumber: ''));
  }

  void startResendOtpTimer() {
    _resendTimer?.cancel();
    int seconds = 30;
    emit(
      state.copyWith(resendTimerSeconds: seconds, isResendButtonEnabled: false),
    );

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      seconds--;
      emit(state.copyWith(resendTimerSeconds: seconds));
      if (seconds <= 0) {
        timer.cancel();
        emit(state.copyWith(isResendButtonEnabled: true));
      }
    });
  }

  Future<void> resendOtp(
    BuildContext context,
    String type,
    bool checkExists,
  ) async {
    emit(state.copyWith(isSendOtpClickedMobile: true, otp: ''));
    final result = await sendOtpApiCall(type: type, checkExists: checkExists);
    emit(state.copyWith(isSendOtpClickedMobile: false));
    if (result.success) {
      startResendOtpTimer(); // restart countdown
    }
  }

  turnOnNotificationApi(bool type) async {
    Map<String, dynamic> postData = {'notifications_enabled': type};

    ToggleNotificationModel? preferenceData =
        await AuthServices.turnOnNotificaitons(postData);
    if (preferenceData != null) {
      NavigationService.navigateToAndRemoveAll(
        AppRoutes.bottomNavigationBarView,
      );
    }
  }

  void init({Map<String, dynamic>? args}) {
    final isFromScheduleTour = args?['isFromScheduleTour'] as bool?;
    final openingPage = args?['openingPage'] as String?;
    emit(
      state.copyWith(
        isFromScheduleTour: isFromScheduleTour,
        openingPage: openingPage,
      ),
    );
  }

  Future<void> getMeData() async {
    if (token == null) {
      return;
    }
    final response = await AuthServices.getMe();
    if (response != null) {
      emit(state.copyWith(userData: response.data));
    }
  }

  /// Marks that the current user has a password set in local state so
  /// UI depending on `userData.hasPassword` updates immediately.
  void markHasPasswordSet() {
    final current = state.userData;
    if (current == null) return;
    emit(state.copyWith(userData: current.copyWith(hasPassword: true)));
  }

  /// Updates the profile photo URL in shared user state so it replaces
  /// everywhere (bottom tab, profile page, account details) immediately.
  void setProfilePhoto(String url) {
    final current = state.userData ?? MeData();
    emit(state.copyWith(userData: current.copyWith(profilePhoto: url)));
  }

  /// Updates the user's name in shared state so it reflects everywhere
  /// (profile page, bottom tab) immediately after an edit.
  void setName({String? firstName, String? lastName}) {
    final current = state.userData ?? MeData();
    emit(
      state.copyWith(
        userData: current.copyWith(
          firstName: firstName ?? current.firstName,
          lastName: lastName ?? current.lastName,
        ),
      ),
    );
  }
}
