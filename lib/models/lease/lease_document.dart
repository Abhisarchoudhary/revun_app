class LeaseDocument {
  final String? id;
  final String? documentType;
  final bool isUploaded;
  final String? imageUrl;
  final String? propertyId;
  final String? tenantStayId;
  final String? tenantId;
  final DateTime? createdAt;

  const LeaseDocument({
    this.id,
    this.documentType,
    this.isUploaded = false,
    this.imageUrl,
    this.propertyId,
    this.tenantStayId,
    this.tenantId,
    this.createdAt,
  });

  factory LeaseDocument.fromJson(Map<String, dynamic> json) {
    final url = json['image_url']?.toString() ??
        json['file_url']?.toString() ??
        json['file']?.toString() ??
        json['url']?.toString();
    return LeaseDocument(
      id: json['id']?.toString(),
      documentType: json['document_type']?.toString(),
      // Treat the document as uploaded when the backend says so, or whenever a
      // file URL is present (the reserves `documents[]` payload has no flag).
      isUploaded:
          json['is_uploaded'] == true || (url != null && url.isNotEmpty),
      imageUrl: url,
      propertyId: json['property_id']?.toString(),
      tenantStayId: json['tenant_stay_id']?.toString(),
      tenantId: json['tenant_id']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
          : null,
    );
  }
}
