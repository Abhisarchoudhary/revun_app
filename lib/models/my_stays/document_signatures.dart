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
  final DateTime? signedAt;

  const DocumentSigner({
    this.userId,
    this.signerType,
    this.name,
    this.email,
    this.profilePhoto,
    this.status,
    this.signatureUrl,
    this.signatureType,
    this.signedAt,
  });

  bool get isSigned => status?.toUpperCase() == 'SIGNED';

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
      signedAt: json['signed_at'] != null
          ? DateTime.tryParse(json['signed_at'].toString())
          : null,
    );
  }
}
