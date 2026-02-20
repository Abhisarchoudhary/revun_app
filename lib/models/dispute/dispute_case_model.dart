/// Dispute case list item (from GET dispute-cases)
class DisputeCaseListItem {
  String? id;
  String? caseNumber;
  String? coreIssue;
  String? status;
  int? incidentCount;
  String? createdAt;
  String? propertyId;
  String? disputedAgainstId;

  DisputeCaseListItem({
    this.id,
    this.caseNumber,
    this.coreIssue,
    this.status,
    this.incidentCount,
    this.createdAt,
    this.propertyId,
    this.disputedAgainstId,
  });

  factory DisputeCaseListItem.fromJson(Map<String, dynamic> json) {
    return DisputeCaseListItem(
      id: json['id'],
      caseNumber: json['case_number'],
      coreIssue: json['core_issue'],
      status: json['status'],
      incidentCount: json['incident_count'],
      createdAt: json['created_at'],
      propertyId: json['property_id'],
      disputedAgainstId: json['disputed_against_id'],
    );
  }

  String get statusDisplay {
    if (status == null || status!.isEmpty) return 'Open';
    switch (status!.toLowerCase()) {
      case 'submitted':
      case 'open':
      case 'in_progress':
        return 'Open';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      default:
        return status!;
    }
  }
}

/// Paginated list response for GET dispute-cases
class DisputeCaseListResponse {
  bool? success;
  String? message;
  List<DisputeCaseListItem>? cases;
  int? page;
  int? limit;
  int? total;

  DisputeCaseListResponse({
    this.success,
    this.message,
    this.cases,
    this.page,
    this.limit,
    this.total,
  });

  factory DisputeCaseListResponse.fromJson(Map<String, dynamic> json) {
    List<DisputeCaseListItem>? list;
    final data = json['data'];
    if (data != null) {
      if (data is List) {
        list = data.map((e) => DisputeCaseListItem.fromJson(e as Map<String, dynamic>)).toList();
      } else if (data is Map<String, dynamic>) {
        final raw = data['cases'] ?? data['data'];
        if (raw is List) {
          list = raw.map((e) => DisputeCaseListItem.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    }
    return DisputeCaseListResponse(
      success: json['success'] ?? json['status'] == true,
      message: json['message'],
      cases: list ?? [],
      page: json['page'] ?? data is Map ? (data as Map)['page'] : null,
      limit: json['limit'] ?? data is Map ? (data as Map)['limit'] : null,
      total: json['total'] ?? json['total_count'] ?? (data is Map ? (data as Map)['total'] : null),
    );
  }
}

/// Single dispute case (GET dispute-cases/:id) - full details
class DisputeCaseDetail {
  String? id;
  String? caseNumber;
  String? coreIssue;
  String? status;
  String? propertyId;
  String? disputedAgainstId;
  List<DisputeIncidentDetail>? incidents;
  Map<String, dynamic>? property;
  Map<String, dynamic>? disputedAgainst;
  Map<String, dynamic>? assignedUser;
  List<dynamic>? timeline;
  String? createdAt;
  String? updatedAt;

  DisputeCaseDetail({
    this.id,
    this.caseNumber,
    this.coreIssue,
    this.status,
    this.propertyId,
    this.disputedAgainstId,
    this.incidents,
    this.property,
    this.disputedAgainst,
    this.assignedUser,
    this.timeline,
    this.createdAt,
    this.updatedAt,
  });

  factory DisputeCaseDetail.fromJson(Map<String, dynamic> json) {
    List<DisputeIncidentDetail>? incidents;
    if (json['incidents'] != null && json['incidents'] is List) {
      incidents = (json['incidents'] as List)
          .map((e) => DisputeIncidentDetail.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return DisputeCaseDetail(
      id: json['id'],
      caseNumber: json['case_number'],
      coreIssue: json['core_issue'],
      status: json['status'],
      propertyId: json['property_id'],
      disputedAgainstId: json['disputed_against_id'],
      incidents: incidents,
      property: json['property'] is Map ? Map<String, dynamic>.from(json['property'] as Map) : null,
      disputedAgainst: json['disputed_against'] is Map ? Map<String, dynamic>.from(json['disputed_against'] as Map) : null,
      assignedUser: json['assigned_user'] is Map ? Map<String, dynamic>.from(json['assigned_user'] as Map) : null,
      timeline: json['timeline'] as List<dynamic>?,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  String get statusDisplay {
    if (status == null || status!.isEmpty) return 'Open';
    switch (status!.toLowerCase()) {
      case 'submitted':
      case 'open':
      case 'in_progress':
        return 'Open';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      default:
        return status!;
    }
  }
}

class DisputeIncidentDetail {
  String? timeline; // ISO date string
  String? description;
  List<String>? evidenceUrls;

  DisputeIncidentDetail({this.timeline, this.description, this.evidenceUrls});

  factory DisputeIncidentDetail.fromJson(Map<String, dynamic> json) {
    List<String>? urls;
    if (json['evidence_urls'] != null && json['evidence_urls'] is List) {
      urls = (json['evidence_urls'] as List).cast<String>();
    } else if (json['evidence'] != null && json['evidence'] is List) {
      urls = (json['evidence'] as List).map((e) => e.toString()).toList();
    }
    return DisputeIncidentDetail(
      timeline: json['timeline']?.toString(),
      description: json['description'],
      evidenceUrls: urls,
    );
  }
}

/// Response for GET dispute-cases/:id
class DisputeCaseDetailResponse {
  bool? success;
  String? message;
  DisputeCaseDetail? data;

  DisputeCaseDetailResponse({this.success, this.message, this.data});

  factory DisputeCaseDetailResponse.fromJson(Map<String, dynamic> json) {
    DisputeCaseDetail? detail;
    final data = json['data'];
    if (data != null && data is Map<String, dynamic>) {
      detail = DisputeCaseDetail.fromJson(data);
    }
    return DisputeCaseDetailResponse(
      success: json['success'] ?? json['status'] == true,
      message: json['message'],
      data: detail,
    );
  }
}

/// Response for POST dispute-cases (create)
class CreateDisputeCaseResponse {
  bool? success;
  String? message;
  CreateDisputeCaseData? data;

  CreateDisputeCaseResponse({this.success, this.message, this.data});

  factory CreateDisputeCaseResponse.fromJson(Map<String, dynamic> json) {
    CreateDisputeCaseData? d;
    final data = json['data'];
    if (data != null && data is Map<String, dynamic>) {
      d = CreateDisputeCaseData.fromJson(data);
    }
    return CreateDisputeCaseResponse(
      success: json['success'] ?? json['status'] == true,
      message: json['message'],
      data: d,
    );
  }
}

class CreateDisputeCaseData {
  String? id;
  String? caseNumber;

  CreateDisputeCaseData({this.id, this.caseNumber});

  factory CreateDisputeCaseData.fromJson(Map<String, dynamic> json) {
    return CreateDisputeCaseData(
      id: json['id']?.toString(),
      caseNumber: json['case_number'],
    );
  }
}
