import 'package:intl/intl.dart';

/// A leave (move-out) notice returned by `GET /my-stays/leave-notices`.
///
/// The notice carries a [moveOutDate] (the current/latest proposed termination
/// date) plus a [counters] negotiation history (latest first). The [status] is
/// frontend-controlled and walks through PENDING → COUNTERED → ACCEPTED /
/// DECLINED.
class LeaveNotice {
  final String? id;
  final String? tenantId;
  final String? ownerId;
  final String? propertyId;
  final String? tenantStayId;
  final String? status;
  final String? noticeType;
  final String? moveOutDate;
  final String? legalTerminationDate;
  final bool isN9FormSigned;
  final bool isN11FormSigned;
  final int totalSigners;
  final int signedCount;

  /// Negotiation history (latest first). Empty when no counter has been made.
  final List<LeaveNoticeCounter> counters;

  const LeaveNotice({
    this.id,
    this.tenantId,
    this.ownerId,
    this.propertyId,
    this.tenantStayId,
    this.status,
    this.noticeType,
    this.moveOutDate,
    this.legalTerminationDate,
    this.isN9FormSigned = false,
    this.isN11FormSigned = false,
    this.totalSigners = 0,
    this.signedCount = 0,
    this.counters = const [],
  });

  double get signedRatio =>
      totalSigners > 0 ? (signedCount / totalSigners).clamp(0.0, 1.0) : 0.0;

  int get signedPercent => (signedRatio * 100).round();

  String get noticeTypeLabel => noticeType != null ? '$noticeType Form' : 'Form';

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('MMMM d, yyyy').format(parsed);
  }

  String get moveOutDateFormatted => _formatDate(moveOutDate);

  /// The most recent counter offered by the owner (the latest counter-notice
  /// the tenant needs to respond to), or `null` if none.
  LeaveNoticeCounter? get latestOwnerCounter {
    for (final counter in counters) {
      if (ownerId != null && counter.offeredBy == ownerId) return counter;
    }
    return null;
  }

  /// The owner's proposed counter-notice date, formatted for display. Falls
  /// back to the notice's own [moveOutDate] when no owner counter exists.
  String get counterNoticeDateFormatted {
    final owner = latestOwnerCounter;
    if (owner != null) return _formatDate(owner.moveOutDate);
    return _formatDate(moveOutDate);
  }

  /// Returns `"Owner"` / `"Tenant"` for a counter entry by comparing
  /// `offered_by` against this notice's [ownerId] / [tenantId].
  String labelFor(LeaveNoticeCounter counter) {
    if (ownerId != null && counter.offeredBy == ownerId) return 'Owner';
    if (tenantId != null && counter.offeredBy == tenantId) return 'Tenant';
    return '';
  }

  factory LeaveNotice.fromJson(Map<String, dynamic> json) {
    final countersJson = json['counters'];
    return LeaveNotice(
      id: json['id']?.toString(),
      tenantId: json['tenant_id']?.toString(),
      ownerId: json['owner_id']?.toString(),
      propertyId: json['property_id']?.toString(),
      tenantStayId: json['tenant_stay_id']?.toString(),
      status: json['status']?.toString(),
      noticeType: json['notice_type']?.toString(),
      moveOutDate: json['move_out_date']?.toString(),
      legalTerminationDate: json['legal_termination_date']?.toString(),
      isN9FormSigned: json['is_n9_form_signed'] == true,
      isN11FormSigned: json['is_n11_form_signed'] == true,
      totalSigners: (json['total_signers'] as num?)?.toInt() ?? 0,
      signedCount: (json['signed_count'] as num?)?.toInt() ?? 0,
      counters: countersJson is List
          ? countersJson
              .whereType<Map<String, dynamic>>()
              .map(LeaveNoticeCounter.fromJson)
              .toList()
          : const [],
    );
  }
}

/// A single entry in a [LeaveNotice]'s negotiation history.
class LeaveNoticeCounter {
  final String? id;
  final String? moveOutDate;
  final String? legalTerminationDate;
  final String? offeredBy;
  final String? createdAt;

  const LeaveNoticeCounter({
    this.id,
    this.moveOutDate,
    this.legalTerminationDate,
    this.offeredBy,
    this.createdAt,
  });

  factory LeaveNoticeCounter.fromJson(Map<String, dynamic> json) =>
      LeaveNoticeCounter(
        id: json['id']?.toString(),
        moveOutDate: json['move_out_date']?.toString(),
        legalTerminationDate: json['legal_termination_date']?.toString(),
        offeredBy: json['offered_by']?.toString(),
        createdAt: json['created_at']?.toString(),
      );
}
