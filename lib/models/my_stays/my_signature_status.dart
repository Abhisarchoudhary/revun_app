/// The current user's own signature status for a single document.
/// Returned by `GET /my-stays/documents/{documentId}/signature-status`.
class MySignatureStatus {
  final String? documentId;
  final String? status; // PENDING | SIGNED
  final bool hasSignature;
  final String? signatureType; // SIGNATURE | INITIALS
  final DateTime? signedAt;

  const MySignatureStatus({
    this.documentId,
    this.status,
    this.hasSignature = false,
    this.signatureType,
    this.signedAt,
  });

  bool get isSigned =>
      hasSignature || (status?.toUpperCase() == 'SIGNED');

  factory MySignatureStatus.fromJson(Map<String, dynamic> json) {
    final signed = json['signed_at'] ?? json['signedAt'];
    return MySignatureStatus(
      documentId: (json['document_id'] ?? json['documentId'])?.toString(),
      // Backend may key this as `status` or `signature_status`.
      status: (json['status'] ?? json['signature_status'])?.toString(),
      hasSignature:
          json['has_signature'] == true || json['hasSignature'] == true,
      signatureType:
          (json['signature_type'] ?? json['signatureType'])?.toString(),
      signedAt: signed != null ? DateTime.tryParse(signed.toString()) : null,
    );
  }
}
