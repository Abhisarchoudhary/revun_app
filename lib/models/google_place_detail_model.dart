class GooglePlaceDetailsModel {
  final String? placeId;
  final String name;
  final String? photoReference;
  final double? rating;
  final String? vicinity;

  GooglePlaceDetailsModel({
    this.placeId,
    required this.name,
    this.photoReference,
    this.rating,
    this.vicinity,
  });

  factory GooglePlaceDetailsModel.fromJson(Map<String, dynamic> json) {
    return GooglePlaceDetailsModel(
      placeId: json['place_id'],
      name: json['name'] ?? 'Unknown',
      photoReference: (json['photos'] != null && json['photos'].isNotEmpty)
          ? json['photos'][0]['photo_reference']
          : null,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      vicinity: json['vicinity'],
    );
  }
}
