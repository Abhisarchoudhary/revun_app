import 'package:rypm_app/api/api_url.dart';
import 'package:rypm_app/api/base_service.dart';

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
  static Future<Map<String, dynamic>?> sendChangeEmailOtp(String newEmail) async {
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
      data: {
        'otp': otp,
        'new_email': newEmail,
      },
      isShowMessage: false,
    );
    return data;
  }

  /// Get history of email address changes
  static Future<Map<String, dynamic>?> getEmailHistory() async {
    final data = await BaseService().get(
      ApiUrl.emailHistoryUrl,
    );
    return data;
  }
}
