/// Response of `POST /account-information/identity-verification/persona/start`.
///
/// The backend creates a Persona inquiry and returns the [inquiryId] and
/// [sessionToken] which are passed to the native Persona SDK to launch /
/// resume the verification flow.
class PersonaStartResponse {
  final bool success;
  final String message;
  final PersonaStartData? data;

  PersonaStartResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory PersonaStartResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return PersonaStartResponse(
      success: json['status'] == true || json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: data is Map<String, dynamic> ? PersonaStartData.fromJson(data) : null,
    );
  }
}

class PersonaStartData {
  final String inquiryId;
  final String? sessionToken;
  final String? templateId;

  PersonaStartData({
    required this.inquiryId,
    this.sessionToken,
    this.templateId,
  });

  factory PersonaStartData.fromJson(Map<String, dynamic> json) {
    return PersonaStartData(
      inquiryId: (json['inquiry_id'] ?? '').toString(),
      sessionToken: json['session_token']?.toString(),
      templateId: json['template_id']?.toString(),
    );
  }

  /// True only when we have an inquiry id to hand off to the SDK.
  bool get isValid => inquiryId.isNotEmpty;
}
