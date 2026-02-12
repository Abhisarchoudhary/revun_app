import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:rypm_app/api/api_url.dart';
import 'package:rypm_app/api/base_service.dart';
import 'package:rypm_app/models/settings/media_settings.dart';
import 'package:rypm_app/models/settings/notification.dart';
import 'package:rypm_app/models/settings/privacy_security_settings.dart';
import 'package:rypm_app/models/settings/session_model.dart';
import 'package:rypm_app/models/settings/support_ticket_model.dart';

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

  /// Fetch media settings from API
  static Future<MediaSettingsResponse?> getMediaSettings() async {
    var data = await BaseService().get(ApiUrl.mediaSettingsUrl);
    if (data != null) {
      return MediaSettingsResponse.fromJson(data);
    }
    return null;
  }

  /// Update media settings (PATCH request with partial data)
  static Future<MediaSettingsResponse?> updateMediaSettings(
    Map<String, dynamic> partialData,
  ) async {
    var data = await BaseService().patch(
      ApiUrl.mediaSettingsUrl,
      data: partialData,
    );
    if (data != null) {
      return MediaSettingsResponse.fromJson(data);
    }
    return null;
  }

  /// -------------------------  Privacy & Security Settings -------------------------

  /// GET privacy security settings
  static Future<PrivacySecuritySettingsResponse?> getPrivacySecuritySettings() async {
    var data = await BaseService().get(ApiUrl.privacySecuritySettingsUrl);
    if (data != null) {
      return PrivacySecuritySettingsResponse.fromJson(data);
    }
    return null;
  }

  /// PATCH privacy security settings (partial update)
  static Future<PrivacySecuritySettingsResponse?> updatePrivacySecuritySettings(
    Map<String, dynamic> partialData,
  ) async {
    var data = await BaseService().patch(
      ApiUrl.privacySecuritySettingsUrl,
      data: partialData,
    );
    if (data != null) {
      return PrivacySecuritySettingsResponse.fromJson(data);
    }
    return null;
  }

  /// -------------------------  Session / Login Activity -------------------------

  /// GET active sessions (list of devices)
  static Future<SessionsResponse?> getSessions() async {
    var data = await BaseService().get(ApiUrl.authSessionsUrl);
    if (data != null) {
      return SessionsResponse.fromJson(data);
    }
    return null;
  }

  /// DELETE a specific session (remote logout one device)
  static Future<Map<String, dynamic>?> deleteSession(String sessionId) async {
    return BaseService().delete(ApiUrl.authSessionByIdUrl(sessionId));
  }

  /// DELETE all sessions except current (logout all other devices)
  static Future<Map<String, dynamic>?> logoutAllExceptCurrent() async {
    return BaseService().delete(
      ApiUrl.authSessionsUrl,
      data: {'exclude_current': false},
    );
  }

  /// POST logout current device
  static Future<Map<String, dynamic>?> logoutCurrent() async {
    return BaseService().post(ApiUrl.authLogoutUrl, isShowMessage: false);
  }

  /// -------------------------  Support Ticket (User) -------------------------

  /// Create support ticket (multipart: issue_types, description, optional files)
  static Future<SupportTicketResponse?> createSupportTicket({
    required List<String> issueTypes,
    required String description,
    List<String>? filePaths,
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('issue_types', jsonEncode(issueTypes)));
    formData.fields.add(MapEntry('description', description));
    if (filePaths != null && filePaths.isNotEmpty) {
      for (final path in filePaths) {
        formData.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(path, filename: path.split('/').last),
        ));
      }
    }
    final data = await BaseService().postFormData(
      ApiUrl.supportTicketUrl,
      formData: formData,
      isShowMessage: true,
    );
    if (data != null) {
      return SupportTicketResponse.fromJson(data);
    }
    return null;
  }

  /// Get my tickets (paginated, optional status filter)
  static Future<SupportTicketListResponse?> getMyTickets({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final query = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null && status.isNotEmpty) {
      query['status'] = status;
    }
    final data = await BaseService().get(
      ApiUrl.supportTicketUrl,
      queryParameters: query,
    );
    if (data != null) {
      return SupportTicketListResponse.fromJson(data);
    }
    return null;
  }

  /// Get ticket by ID
  static Future<SupportTicketResponse?> getTicketById(String id) async {
    final data = await BaseService().get(ApiUrl.supportTicketByIdUrl(id));
    if (data != null) {
      return SupportTicketResponse.fromJson(data);
    }
    return null;
  }

  /// Cancel ticket
  static Future<SupportTicketResponse?> cancelTicket(String id) async {
    final data = await BaseService().patch(
      ApiUrl.supportTicketCancelUrl(id),
      data: <String, dynamic>{},
      isShowMessage: true,
    );
    if (data != null) {
      return SupportTicketResponse.fromJson(data);
    }
    return null;
  }

  /// Resolve ticket
  static Future<SupportTicketResponse?> resolveTicket(String id) async {
    final data = await BaseService().patch(
      ApiUrl.supportTicketResolveUrl(id),
      data: <String, dynamic>{},
      isShowMessage: true,
    );
    if (data != null) {
      return SupportTicketResponse.fromJson(data);
    }
    return null;
  }
}
