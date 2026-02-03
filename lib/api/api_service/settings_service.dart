import 'package:rypm_app/api/api_url.dart';
import 'package:rypm_app/api/base_service.dart';
import 'package:rypm_app/models/settings/notification.dart';

class SettingsService {
  /// Fetch notification settings from API
  static Future<NotificationSettingsResponse?> getSettings() async {
    var data = await BaseService().get(ApiUrl.notificationSettingsUrl);
    if (data != null) {
      return NotificationSettingsResponse.fromJson(data);
    }
    return null;
  }

  /// Update notification settings (PATCH request with partial data)
  static Future<NotificationSettingsResponse?> updateSettings(
    Map<String, dynamic> partialData,
  ) async {
    var data = await BaseService().patch(
      ApiUrl.notificationSettingsUrl,
      data: partialData,
    );
    if (data != null) {
      return NotificationSettingsResponse.fromJson(data);
    }
    return null;
  }
}
