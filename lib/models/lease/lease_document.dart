class LeaseDocument {
  final String? id;
  final String? documentType;
  final bool isUploaded;
  final String? imageUrl;
  final String? propertyId;
  final DateTime? createdAt;

  const LeaseDocument({
    this.id,
    this.documentType,
    this.isUploaded = false,
    this.imageUrl,
    this.propertyId,
    this.createdAt,
  });

  factory LeaseDocument.fromJson(Map<String, dynamic> json) => LeaseDocument(
        id: json['id']?.toString(),
        documentType: json['document_type']?.toString(),
        isUploaded: json['is_uploaded'] == true,
        imageUrl: json['image_url']?.toString() ??
            json['file_url']?.toString() ??
            json['url']?.toString(),
        propertyId: json['property_id']?.toString(),
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
            : null,
      );
}
