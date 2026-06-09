class ScreeningResponse {
  final bool success;
  final String message;
  final ScreeningData? data;

  ScreeningResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ScreeningResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return ScreeningResponse(
      success: json['status'] == true || json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: data is Map<String, dynamic>
          ? ScreeningData.fromJson(data)
          : null,
    );
  }
}

class ScreeningData {
  final String id;
  final String? purchaseToken;
  final String? tenantId;
  final String screeningType;
  final String status;
  final String? tenantFormUrl;

  ScreeningData({
    required this.id,
    this.purchaseToken,
    this.tenantId,
    required this.screeningType,
    required this.status,
    this.tenantFormUrl,
  });

  factory ScreeningData.fromJson(Map<String, dynamic> json) {
    return ScreeningData(
      id: json['id']?.toString() ?? '',
      purchaseToken: json['purchase_token']?.toString(),
      tenantId: json['tenant_id']?.toString(),
      screeningType: (json['screening_type'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      tenantFormUrl: json['tenant_form_url']?.toString(),
    );
  }
}
