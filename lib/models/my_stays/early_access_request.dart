/// A keys early-access request (Group C). Returned nested inside
/// `/my-stays/reserves` as `early_access_requests[]`, or created via
/// `POST /my-stays/key-access/early-access`.
///
/// Lifecycle: `PENDING → APPROVED | DECLINED`.
class EarlyAccessRequest {
  final String? id;
  final String? tenantStayId;

  /// `PENDING` | `APPROVED` | `DECLINED`.
  final String? status;
  final DateTime? requestedMoveInDate;
  final String? requestedTime;
  final String? reason;
  final String? declineReason;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EarlyAccessRequest({
    this.id,
    this.tenantStayId,
    this.status,
    this.requestedMoveInDate,
    this.requestedTime,
    this.reason,
    this.declineReason,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPending => status?.toUpperCase() == 'PENDING';
  bool get isApproved => status?.toUpperCase() == 'APPROVED';
  bool get isDeclined => status?.toUpperCase() == 'DECLINED';

  factory EarlyAccessRequest.fromJson(Map<String, dynamic> json) =>
      EarlyAccessRequest(
        id: json['id']?.toString(),
        tenantStayId: json['tenant_stay_id']?.toString(),
        status: json['status']?.toString(),
        requestedMoveInDate: _parseDate(json['requested_move_in_date']),
        requestedTime: json['requested_time']?.toString(),
        reason: json['reason']?.toString(),
        declineReason: json['decline_reason']?.toString(),
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
