/// Request body for `POST /my-stays/documents/sign`.
class SignDocumentRequest {
  final String documentId;
  final String documentType; // OFFER_TO_LEASE | LEASE_AGREEMENT
  final String propertyId;
  final String signatureType; // SIGNATURE | INITIALS
  final String signatureData; // data:image/png;base64,...
  final bool isLegallyConfirmed;
  final String? ipAddress;
  final String? userAgent;

  const SignDocumentRequest({
    required this.documentId,
    required this.documentType,
    required this.propertyId,
    required this.signatureType,
    required this.signatureData,
    this.isLegallyConfirmed = true,
    this.ipAddress,
    this.userAgent,
  });

  Map<String, dynamic> toJson() => {
        "document_id": documentId,
        "document_type": documentType,
        "property_id": propertyId,
        "signature_type": signatureType,
        "signature_data": signatureData,
        "is_legally_confirmed": isLegallyConfirmed,
        if (ipAddress != null) "ip_address": ipAddress,
        if (userAgent != null) "user_agent": userAgent,
      };
}
