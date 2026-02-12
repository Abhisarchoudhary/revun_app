/// Single support ticket (API response)
class SupportTicket {
  String? id;
  String? tenantId;
  List<String>? issueTypes;
  String? description;
  /// List of image URLs (API returns "images" as array of strings)
  List<String>? images;
  String? status;
  String? createdAt;
  String? updatedAt;
  int? replyCount;

  SupportTicket({
    this.id,
    this.tenantId,
    this.issueTypes,
    this.description,
    this.images,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.replyCount,
  });

  SupportTicket.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    tenantId = json['tenant_id'];
    if (json['issue_types'] != null) {
      issueTypes = (json['issue_types'] as List).cast<String>();
    }
    description = json['description'];
    if (json['images'] != null) {
      images = (json['images'] as List).cast<String>();
    }
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    replyCount = json['reply_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['tenant_id'] = tenantId;
    data['issue_types'] = issueTypes;
    data['description'] = description;
    data['images'] = images;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['reply_count'] = replyCount;
    return data;
  }

  /// All attachment image URLs (for UI)
  List<String> get imageUrls => images ?? [];

  /// Display label for status (pending -> Open, etc.)
  String get statusDisplay {
    if (status == null || status!.isEmpty) return 'Open';
    switch (status!.toLowerCase()) {
      case 'pending':
      case 'in_progress':
        return 'Open';
      case 'resolved':
        return 'Resolved';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status!;
    }
  }

  /// Whether ticket can be cancelled (not resolved)
  bool get canCancel =>
      status != null &&
      status!.toLowerCase() != 'resolved' &&
      status!.toLowerCase() != 'cancelled';

  /// Whether ticket can be marked resolved
  bool get canResolve =>
      status != null &&
      status!.toLowerCase() != 'resolved' &&
      status!.toLowerCase() != 'cancelled';

  /// First issue type for display (e.g. category)
  String get categoryDisplay =>
      (issueTypes != null && issueTypes!.isNotEmpty)
          ? issueTypes!.first
          : '—';
}

/// Response for create ticket / get ticket by id
class SupportTicketResponse {
  int? statusCode;
  bool? success;
  String? message;
  SupportTicket? data;

  SupportTicketResponse({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  SupportTicketResponse.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null
        ? SupportTicket.fromJson(json['data'] as Map<String, dynamic>)
        : null;
  }
}

/// Response for get my tickets (paginated list)
class SupportTicketListResponse {
  int? statusCode;
  bool? success;
  String? message;
  SupportTicketListData? data;

  SupportTicketListResponse({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  SupportTicketListResponse.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    final rawData = json['data'];
    if (rawData == null) {
      data = null;
    } else if (rawData is List) {
      data = SupportTicketListData(
        tickets: rawData
            .map((e) => SupportTicket.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } else {
      data = SupportTicketListData.fromJson(rawData as Map<String, dynamic>);
    }
  }
}

class SupportTicketListData {
  List<SupportTicket>? tickets;
  int? page;
  int? limit;
  int? total;

  SupportTicketListData({
    this.tickets,
    this.page,
    this.limit,
    this.total,
  });

  SupportTicketListData.fromJson(Map<String, dynamic> json) {
    if (json['tickets'] != null) {
      tickets = (json['tickets'] as List)
          .map((e) => SupportTicket.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    page = json['page'];
    limit = json['limit'];
    total = json['total'];
  }
}
