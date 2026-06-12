/// A single document the current user still needs to sign.
/// Returned as a list item by `GET /my-stays/documents/for-signing`.
class SigningDocument {
  final String? id;
  final String? documentType; // OFFER_TO_LEASE | LEASE_AGREEMENT
  final String? propertyId;
  final String? tenantId;
  final SigningDocumentProperty? property;
  final String? signatureStatus; // PENDING | SIGNED
  final bool hasSignature;
  final DateTime? signedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? imageUrl;

  const SigningDocument({
    this.id,
    this.documentType,
    this.propertyId,
    this.tenantId,
    this.property,
    this.signatureStatus,
    this.hasSignature = false,
    this.signedAt,
    this.createdAt,
    this.updatedAt,
    this.imageUrl,
  });

  bool get isSigned => signatureStatus?.toUpperCase() == 'SIGNED';

  factory SigningDocument.fromJson(Map<String, dynamic> json) {
    return SigningDocument(
      id: json['id']?.toString(),
      documentType: json['document_type']?.toString(),
      propertyId: json['property_id']?.toString(),
      tenantId: json['tenant_id']?.toString(),
      property: json['property'] is Map<String, dynamic>
          ? SigningDocumentProperty.fromJson(json['property'])
          : null,
      signatureStatus: json['signature_status']?.toString(),
      hasSignature: json['has_signature'] == true,
      signedAt: json['signed_at'] != null
          ? DateTime.tryParse(json['signed_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      imageUrl: json['image_url']?.toString(),
    );
  }
}

class SigningDocumentProperty {
  final String? address;
  final String? city;

  const SigningDocumentProperty({this.address, this.city});

  factory SigningDocumentProperty.fromJson(Map<String, dynamic> json) {
    return SigningDocumentProperty(
      address: json['address']?.toString(),
      city: json['city']?.toString(),
    );
  }
}
