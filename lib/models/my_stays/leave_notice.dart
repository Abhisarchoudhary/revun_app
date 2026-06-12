import 'package:intl/intl.dart';

class LeaveNotice {
  final String? id;
  final String? tenantId;
  final String? propertyId;
  final String? status;
  final String? noticeType;
  final String? moveOutDate;
  final int totalSigners;
  final int signedCount;
  final String? counterNoticeDate;

  const LeaveNotice({
    this.id,
    this.tenantId,
    this.propertyId,
    this.status,
    this.noticeType,
    this.moveOutDate,
    this.totalSigners = 0,
    this.signedCount = 0,
    this.counterNoticeDate,
  });

  double get signedRatio =>
      totalSigners > 0 ? (signedCount / totalSigners).clamp(0.0, 1.0) : 0.0;

  int get signedPercent => (signedRatio * 100).round();

  String get noticeTypeLabel => noticeType != null ? '$noticeType Form' : 'Form';

  String get counterNoticeDateFormatted {
    if (counterNoticeDate == null) return '—';
    final parsed = DateTime.tryParse(counterNoticeDate!);
    if (parsed == null) return counterNoticeDate!;
    return DateFormat('MMMM d, yyyy').format(parsed);
  }

  factory LeaveNotice.fromJson(Map<String, dynamic> json) {
    return LeaveNotice(
      id: json['id']?.toString(),
      tenantId: json['tenant_id']?.toString(),
      propertyId: json['property_id']?.toString(),
      status: json['status']?.toString(),
      noticeType: json['notice_type']?.toString(),
      moveOutDate: json['move_out_date']?.toString(),
      totalSigners: (json['total_signers'] as num?)?.toInt() ?? 0,
      signedCount: (json['signed_count'] as num?)?.toInt() ?? 0,
      counterNoticeDate: json['counter_notice_date']?.toString(),
    );
  }
}
