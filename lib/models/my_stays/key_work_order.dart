/// A keys work order (Group D) — either "Order Extra Keys" or "Report an Issue".
/// Returned nested inside `/my-stays/reserves` as `key_work_orders[]`, or
/// created via `POST /my-stays/key-work-orders`.
///
/// Status timelines:
/// - Extra Keys:   `SUBMITTED → PICK_UP → DUPLICATION → DELIVERED`
/// - Report Issue: `SUBMITTED → INSPECT → IN_PROGRESS → COMPLETE`
/// - Any time:     `CANCELLED`
class KeyWorkOrder {
  final String? id;
  final String? tenantStayId;

  /// `ORDER_EXTRA_KEYS` | `REPORT_ISSUE`.
  final String? type;

  /// Only for `REPORT_ISSUE`: `LOCKBOX_EMPTY` | `LOCKBOX_MALFUNCTION` |
  /// `KEY_SNAPPED` | `LOST_KEYS` | `KEYS_MISMATCH`.
  final String? issueType;

  /// Key name (e.g. `front_door`) -> quantity requested (the "Select Keys" step).
  final Map<String, int> requestedKeys;

  /// `LOCKBOX` | `FRONT_DESK` | `TENANT`.
  final String? keyLocation;
  final bool? needsLockbox;
  final String? agentId;
  final DateTime? scheduledDate;
  final String? scheduledTime;
  final String? scopeOfWork;
  final String? status;
  final int? rating;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const KeyWorkOrder({
    this.id,
    this.tenantStayId,
    this.type,
    this.issueType,
    this.requestedKeys = const {},
    this.keyLocation,
    this.needsLockbox,
    this.agentId,
    this.scheduledDate,
    this.scheduledTime,
    this.scopeOfWork,
    this.status,
    this.rating,
    this.createdAt,
    this.updatedAt,
  });

  bool get isExtraKeys => type?.toUpperCase() == 'ORDER_EXTRA_KEYS';
  bool get isReportIssue => type?.toUpperCase() == 'REPORT_ISSUE';
  bool get isCancelled => status?.toUpperCase() == 'CANCELLED';

  /// Total number of keys across all entries in [requestedKeys].
  int get totalKeysRequested =>
      requestedKeys.values.fold(0, (sum, quantity) => sum + quantity);

  factory KeyWorkOrder.fromJson(Map<String, dynamic> json) => KeyWorkOrder(
        id: json['id']?.toString(),
        tenantStayId: json['tenant_stay_id']?.toString(),
        type: json['type']?.toString(),
        issueType: json['issue_type']?.toString(),
        requestedKeys: _parseKeyQuantities(json['requested_keys']),
        keyLocation: json['key_location']?.toString(),
        needsLockbox: json['needs_lockbox'] as bool?,
        agentId: json['agent_id']?.toString(),
        scheduledDate: _parseDate(json['scheduled_date']),
        scheduledTime: json['scheduled_time']?.toString(),
        scopeOfWork: json['scope_of_work']?.toString(),
        status: json['status']?.toString(),
        rating: (json['rating'] as num?)?.toInt(),
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  static Map<String, int> _parseKeyQuantities(dynamic value) {
    final result = <String, int>{};
    if (value is Map<String, dynamic>) {
      value.forEach((key, raw) {
        if (raw is num) {
          result[key] = raw.toInt();
        } else if (raw is Map<String, dynamic>) {
          result[key] = (raw['quantity'] as num?)?.toInt() ?? 0;
        }
      });
    }
    return result;
  }
}
