/// Response model for `GET /singlekey/screening/{id}/report-url`.
///
/// Wraps the screening record plus the nested [reportData], which carries the
/// generated report links ([reportUrl] PDF, [htmlReportUrl] full HTML report).
class ScreeningReportResponse {
  final bool success;
  final String message;
  final ScreeningReportData? data;

  ScreeningReportResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ScreeningReportResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return ScreeningReportResponse(
      success: json['status'] == true || json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: data is Map<String, dynamic>
          ? ScreeningReportData.fromJson(data)
          : null,
    );
  }
}

/// Response model for `GET /singlekey/screenings` (the screenings list).
///
/// Used to poll for a tenant's screenings; the `data` payload may be a raw
/// list or a paginated object, so [fromJson] handles both shapes.
class ScreeningListResponse {
  final bool success;
  final String message;
  final List<ScreeningReportData> items;

  ScreeningListResponse({
    required this.success,
    required this.message,
    required this.items,
  });

  /// The most recently created COMPLETE screening that has an HTML report,
  /// or null while none is ready yet (i.e. still pending).
  ScreeningReportData? get completedWithReport {
    for (final item in items) {
      final url = item.reportData?.htmlReportUrl;
      if (item.status == 'COMPLETE' && url != null && url.isNotEmpty) {
        return item;
      }
    }
    return null;
  }

  /// A not-yet-complete screening that still has a tenant form to fill, or
  /// null. Used to resume the screening form when the user comes back.
  ScreeningReportData? get pendingWithForm {
    for (final item in items) {
      final url = item.tenantFormUrl;
      if (item.status != 'COMPLETE' && url != null && url.isNotEmpty) {
        return item;
      }
    }
    return null;
  }

  factory ScreeningListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    List<dynamic> rawList = const [];
    if (data is List) {
      rawList = data;
    } else if (data is Map<String, dynamic>) {
      for (final key in ['items', 'data', 'screenings', 'results', 'rows']) {
        final value = data[key];
        if (value is List) {
          rawList = value;
          break;
        }
      }
    }
    return ScreeningListResponse(
      success: json['status'] == true || json['success'] == true,
      message: (json['message'] ?? '').toString(),
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(ScreeningReportData.fromJson)
          .toList(),
    );
  }
}

class ScreeningReportData {
  final String id;
  final String? purchaseToken;
  final String? tenantId;
  final String? screeningType;
  final String? status;
  final String? tenantFormUrl;
  final ScreeningReportDetails? reportData;

  ScreeningReportData({
    required this.id,
    this.purchaseToken,
    this.tenantId,
    this.screeningType,
    this.status,
    this.tenantFormUrl,
    this.reportData,
  });

  factory ScreeningReportData.fromJson(Map<String, dynamic> json) {
    final report = json['report_data'];
    return ScreeningReportData(
      id: json['id']?.toString() ?? '',
      purchaseToken: json['purchase_token']?.toString(),
      tenantId: json['tenant_id']?.toString(),
      screeningType: json['screening_type']?.toString(),
      status: json['status']?.toString(),
      tenantFormUrl: json['tenant_form_url']?.toString(),
      reportData: report is Map<String, dynamic>
          ? ScreeningReportDetails.fromJson(report)
          : null,
    );
  }
}

class ScreeningReportDetails {
  final bool success;
  final bool partial;
  final String? currency;
  final int? cost;
  final String? reportUrl;
  final String? htmlReportUrl;
  final bool pdfReportReady;
  final String? dateCreated;
  final String? tenantEmail;
  final String? landlordEmail;
  final num? singlekeyScore;

  ScreeningReportDetails({
    required this.success,
    required this.partial,
    this.currency,
    this.cost,
    this.reportUrl,
    this.htmlReportUrl,
    required this.pdfReportReady,
    this.dateCreated,
    this.tenantEmail,
    this.landlordEmail,
    this.singlekeyScore,
  });

  factory ScreeningReportDetails.fromJson(Map<String, dynamic> json) {
    return ScreeningReportDetails(
      success: json['success'] == true,
      partial: json['partial'] == true,
      currency: json['currency']?.toString(),
      cost: json['cost'] is int ? json['cost'] as int : null,
      reportUrl: json['report_url']?.toString(),
      htmlReportUrl: json['html_report_url']?.toString(),
      pdfReportReady: json['pdf_report_ready'] == true,
      dateCreated: json['date_created']?.toString(),
      tenantEmail: json['tenant_email']?.toString(),
      landlordEmail: json['landlord_email']?.toString(),
      singlekeyScore: json['singlekey_score'] is num
          ? json['singlekey_score'] as num
          : null,
    );
  }
}
