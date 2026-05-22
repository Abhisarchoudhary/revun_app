import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';

class TenantAccountService {
  /// Validate tenant's current password. Used before moving to next screen.
  static Future<Map<String, dynamic>?> validatePassword(String password) async {
    final data = await BaseService().post(
      ApiUrl.validatePasswordUrl,
      data: {'password': password},
      isShowMessage: false,
    );
    return data;
  }

  /// Send OTP to new email address for email change
  static Future<Map<String, dynamic>?> sendChangeEmailOtp(
    String newEmail,
  ) async {
    final data = await BaseService().post(
      ApiUrl.changeEmailSendOtpUrl,
      data: {'new_email': newEmail},
      isShowMessage: false,
    );
    return data;
  }

  /// Verify OTP and update email address
  static Future<Map<String, dynamic>?> verifyChangeEmailOtp({
    required String otp,
    required String newEmail,
  }) async {
    final data = await BaseService().post(
      ApiUrl.changeEmailVerifyOtpUrl,
      data: {'otp': otp, 'new_email': newEmail},
      isShowMessage: false,
    );
    return data;
  }

  /// Get history of email address changes
  static Future<Map<String, dynamic>?> getEmailHistory() async {
    final data = await BaseService().get(ApiUrl.emailHistoryUrl);
    return data;
  }

  /// --- Change registered phone number ---
  /// Step 1: Send OTP to new phone (validates password)
  static Future<Map<String, dynamic>?> sendChangePhoneOtp({
    required String password,
    required String newPhoneNumber,
    required String countryCode,
    required String countryIsoCode,
  }) async {
    final data = await BaseService().post(
      ApiUrl.changePhoneSendOtpUrl,
      data: {
        'password': password,
        'new_phone_number': newPhoneNumber,
        'country_code': countryCode,
        'country_iso_code': countryIsoCode,
      },
      isShowMessage: false,
    );
    return data;
  }

  /// Step 2: Verify OTP and update phone
  static Future<Map<String, dynamic>?> verifyChangePhoneOtp({
    required String otp,
    required String newPhoneNumber,
    required String countryCode,
    required String countryIsoCode,
  }) async {
    final data = await BaseService().post(
      ApiUrl.changePhoneVerifyOtpUrl,
      data: {
        'otp': otp,
        'new_phone_number': newPhoneNumber,
        'country_code': countryCode,
        'country_iso_code': countryIsoCode,
      },
      isShowMessage: false,
    );
    return data;
  }

  /// --- Recovery phone ---
  static Future<Map<String, dynamic>?> toggleRecoveryPhone(bool enabled) async {
    final data = await BaseService().post(
      ApiUrl.recoveryPhoneToggleUrl,
      data: {'enabled': enabled},
      isShowMessage: false,
    );
    return data;
  }

  static Future<Map<String, dynamic>?> getRecoveryPhoneStatus() async {
    final data = await BaseService().get(ApiUrl.recoveryPhoneStatusUrl);
    return data;
  }

  static Future<Map<String, dynamic>?> sendChangeRecoveryPhoneOtp({
    required String newRecoveryPhone,
    required String recoveryCountryCode,
    required String recoveryCountryIsoCode,
  }) async {
    final data = await BaseService().post(
      ApiUrl.changeRecoveryPhoneSendOtpUrl,
      data: {
        'new_recovery_phone': newRecoveryPhone,
        'recovery_country_code': recoveryCountryCode,
        'recovery_country_iso_code': recoveryCountryIsoCode,
      },
      isShowMessage: false,
    );
    return data;
  }

  static Future<Map<String, dynamic>?> verifyChangeRecoveryPhoneOtp({
    required String otp,
    required String newRecoveryPhone,
    required String recoveryCountryCode,
    required String recoveryCountryIsoCode,
  }) async {
    final data = await BaseService().post(
      ApiUrl.changeRecoveryPhoneVerifyOtpUrl,
      data: {
        'otp': otp,
        'new_recovery_phone': newRecoveryPhone,
        'recovery_country_code': recoveryCountryCode,
        'recovery_country_iso_code': recoveryCountryIsoCode,
      },
      isShowMessage: false,
    );
    return data;
  }

  /// --- History ---
  static Future<Map<String, dynamic>?> getPhoneHistory() async {
    final data = await BaseService().get(ApiUrl.phoneHistoryUrl);
    return data;
  }

  static Future<Map<String, dynamic>?> getRecoveryPhoneHistory() async {
    final data = await BaseService().get(ApiUrl.recoveryPhoneHistoryUrl);
    return data;
  }

  /// Change password
  static Future<Map<String, dynamic>?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await BaseService().post(
      ApiUrl.changePasswordUrl,
      data: {'current_password': currentPassword, 'new_password': newPassword},
      isShowMessage: false,
    );
    return data;
  }

  /// --- Forgot password ---
  /// Step 1: Send OTP to email
  static Future<Map<String, dynamic>?> forgotPasswordSendOtp({
    required String email,
  }) async {
    final data = await BaseService().post(
      ApiUrl.forgotPasswordSendOtpUrl,
      data: {'email': email},
      isShowMessage: false,
    );
    return data;
  }

  /// Step 2: Verify OTP, returns reset_token in response data
  static Future<Map<String, dynamic>?> forgotPasswordVerifyOtp({
    required String email,
    required String otp,
  }) async {
    final data = await BaseService().post(
      ApiUrl.forgotPasswordVerifyOtpUrl,
      data: {'email': email, 'otp': otp},
      isShowMessage: false,
    );
    return data;
  }

  /// Step 3: Reset password with reset_token
  static Future<Map<String, dynamic>?> forgotPasswordReset({
    required String resetToken,
    required String newPassword,
  }) async {
    final data = await BaseService().post(
      ApiUrl.forgotPasswordResetUrl,
      data: {'reset_token': resetToken, 'new_password': newPassword},
      isShowMessage: false,
    );
    return data;
  }

  /// Request export of my data. Returns success/error; download link sent to user email.
  static Future<Map<String, dynamic>?> exportMyData({
    required String from,
    required String to,
    required List<String> include,
  }) async {
    final data = await BaseService().post(
      ApiUrl.myDataExportUrl,
      data: {'from': from, 'to': to, 'include': include},
      isShowMessage: false,
    );
    return data;
  }
}
