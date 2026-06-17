/// A single reel in the reels feed returned by `GET /api/v2/reels`.
///
/// Every field is nullable on purpose: the backend may return `null` for
/// several columns, so parsing must never assume a value is present.
class Reel {
  final String? id;
  final String? type;
  final String? status;
  final String? url;
  final String? thumbnailUrl;
  final int? duration;
  final int? likeCount;
  final ReelProperty? property;

  const Reel({
    this.id,
    this.type,
    this.status,
    this.url,
    this.thumbnailUrl,
    this.duration,
    this.likeCount,
    this.property,
  });

  factory Reel.fromJson(Map<String, dynamic> json) {
    return Reel(
      id: json['id'] as String?,
      type: json['type'] as String?,
      status: json['status'] as String?,
      url: json['url'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      duration: (json['duration'] as num?)?.toInt(),
      likeCount: (json['like_count'] as num?)?.toInt(),
      property: json['property'] is Map<String, dynamic>
          ? ReelProperty.fromJson(json['property'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'status': status,
    'url': url,
    'thumbnail_url': thumbnailUrl,
    'duration': duration,
    'like_count': likeCount,
    'property': property?.toJson(),
  };

  Reel copyWith({int? likeCount}) {
    return Reel(
      id: id,
      type: type,
      status: status,
      url: url,
      thumbnailUrl: thumbnailUrl,
      duration: duration,
      likeCount: likeCount ?? this.likeCount,
      property: property,
    );
  }
}

/// Property summary attached to a [Reel].
class ReelProperty {
  final String? id;
  final String? address;
  final String? city;
  final String? province;
  final String? bedrooms;
  final num? bathrooms;
  final num? price;
  final String? currency;
  final String? propertyType;
  final String? thumbnailUrl;
  final DateTime? tourScheduled;

  const ReelProperty({
    this.id,
    this.address,
    this.city,
    this.province,
    this.bedrooms,
    this.bathrooms,
    this.price,
    this.currency,
    this.propertyType,
    this.thumbnailUrl,
    this.tourScheduled,
  });

  factory ReelProperty.fromJson(Map<String, dynamic> json) {
    return ReelProperty(
      id: json['id'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      province: json['province'] as String?,
      bedrooms: json['bedrooms']?.toString(),
      bathrooms: json['bathrooms'] as num?,
      price: json['price'] as num?,
      currency: json['currency'] as String?,
      propertyType: json['property_type'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      tourScheduled: json['tour_scheduled'] != null
          ? DateTime.tryParse(json['tour_scheduled'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'address': address,
    'city': city,
    'province': province,
    'bedrooms': bedrooms,
    'bathrooms': bathrooms,
    'price': price,
    'currency': currency,
    'property_type': propertyType,
    'thumbnail_url': thumbnailUrl,
    'tour_scheduled': tourScheduled?.toIso8601String(),
  };
}
