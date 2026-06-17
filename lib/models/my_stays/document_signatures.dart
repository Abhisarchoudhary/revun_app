/// All signers (and their progress) for a single document.
/// Returned by `GET /my-stays/documents/{documentId}/all-signatures`.
class DocumentSignatures {
  final String? documentId;
  final int totalSigners;
  final int signedCount;
  final String? overallStatus; // PENDING | PARTIALLY_SIGNED | COMPLETED
  final List<DocumentSigner> signatures;

  const DocumentSignatures({
    this.documentId,
    this.totalSigners = 0,
    this.signedCount = 0,
    this.overallStatus,
    this.signatures = const [],
  });

  bool get isCompleted => overallStatus?.toUpperCase() == 'COMPLETED';

  factory DocumentSignatures.fromJson(Map<String, dynamic> json) {
    final list = json['signatures'];
    return DocumentSignatures(
      documentId: json['document_id']?.toString(),
      totalSigners: (json['total_signers'] as num?)?.toInt() ?? 0,
      signedCount: (json['signed_count'] as num?)?.toInt() ?? 0,
      overallStatus: json['overall_status']?.toString(),
      signatures: list is List
          ? list
              .whereType<Map<String, dynamic>>()
              .map(DocumentSigner.fromJson)
              .toList()
          : const [],
    );
  }
}

class DocumentSigner {
  final String? userId;
  final String? signerType; // TENANT | OWNER | OCCUPANT
  final String? name;
  final String? email;
  final String? profilePhoto;
  final String? status; // SIGNED | PENDING
  final String? signatureUrl;
  final String? signatureType; // SIGNATURE | INITIALS
  final String? leaseNumber;
  final String? deviceUsed; // e.g. "Mobile - Web", "Desktop"
  final String? ipAddress;
  final DateTime? receivedAt;
  final DateTime? viewedAt;
  final DateTime? signedAt;
  final SignaturePosition? signaturePosition;

  const DocumentSigner({
    this.userId,
    this.signerType,
    this.name,
    this.email,
    this.profilePhoto,
    this.status,
    this.signatureUrl,
    this.signatureType,
    this.leaseNumber,
    this.deviceUsed,
    this.ipAddress,
    this.receivedAt,
    this.viewedAt,
    this.signedAt,
    this.signaturePosition,
  });

  bool get isSigned => status?.toUpperCase() == 'SIGNED';

  /// Human-readable progress label for the signer, mirroring the audit trail.
  /// Title-cased (first letter capital): a signer who hasn't signed yet shows
  /// "Viewed" once they've opened it, otherwise "Received" (never "PENDING").
  String get progressStatus {
    if (isSigned) return 'Signed';
    if (viewedAt != null) return 'Viewed';
    return 'Received';
  }

  static DateTime? _parseDate(dynamic value) =>
      value != null ? DateTime.tryParse(value.toString()) : null;

  factory DocumentSigner.fromJson(Map<String, dynamic> json) {
    return DocumentSigner(
      userId: json['user_id']?.toString(),
      signerType: json['signer_type']?.toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      profilePhoto: json['profile_photo']?.toString(),
      status: json['status']?.toString(),
      signatureUrl: json['signature_url']?.toString(),
      signatureType: json['signature_type']?.toString(),
      leaseNumber: (json['lease_number'] ?? json['lease_no'])?.toString(),
      deviceUsed: (json['device_used'] ?? json['device'])?.toString(),
      ipAddress: (json['ip_address'] ??
              json['device_ip_address'] ??
              json['device_ip'])
          ?.toString(),
      receivedAt: _parseDate(json['received_at']),
      viewedAt: _parseDate(json['viewed_at']),
      signedAt: _parseDate(json['signed_at']),
      signaturePosition: json['signature_position'] is Map<String, dynamic>
          ? SignaturePosition.fromJson(
              json['signature_position'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

/// Where the signer's signature is placed inside the document.
class SignaturePosition {
  final int page;
  final double x;
  final double y;
  final double width;
  final double height;

  const SignaturePosition({
    this.page = 0,
    this.x = 0,
    this.y = 0,
    this.width = 0,
    this.height = 0,
  });

  factory SignaturePosition.fromJson(Map<String, dynamic> json) {
    return SignaturePosition(
      page: (json['page'] as num?)?.toInt() ?? 0,
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      width: (json['width'] as num?)?.toDouble() ?? 0,
      height: (json['height'] as num?)?.toDouble() ?? 0,
    );
  }
}
