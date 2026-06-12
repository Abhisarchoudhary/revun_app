import 'package:flutter/foundation.dart';
import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';

class NotificationService {
  /// Fire-and-forget registration of the device's FCM token with the backend.
  ///
  /// `POST /notifications/device-token  { "token": "<fcm>", "platform": "android|ios|web" }`
  ///
  /// Response body is intentionally ignored — we only care that it returns 200.
  /// Uses the configured Dio (base URL + Bearer JWT) directly so a non-success
  /// body never surfaces an error toast. All failures are swallowed.
  static Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {
    try {
      final response = await BaseService().getDio().post(
        ApiUrl.deviceTokenUrl,
        data: {
          'token': token,
          'platform': platform,
        },
      );
      debugPrint('device-token register status: ${response.statusCode}');
    } catch (e) {
      debugPrint('device-token register failed (ignored): $e');
    }
  }
}
