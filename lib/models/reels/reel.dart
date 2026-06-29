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

  /// Whether the current user has liked this reel (backend `isLiked`).
  final bool isLiked;

  /// Whether the current user has bookmarked/saved this reel (backend
  /// `isBookmarked`). Seeds the filled bookmark icon in the feed.
  final bool isBookmarked;

  final ReelProperty? property;

  const Reel({
    this.id,
    this.type,
    this.status,
    this.url,
    this.thumbnailUrl,
    this.duration,
    this.likeCount,
    this.isLiked = false,
    this.isBookmarked = false,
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
      isLiked: json['isLiked'] as bool? ?? false,
      isBookmarked: json['isBookmarked'] as bool? ?? false,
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
    'isLiked': isLiked,
    'isBookmarked': isBookmarked,
    'property': property?.toJson(),
  };

  Reel copyWith({
    int? likeCount,
    bool? isLiked,
    bool? isBookmarked,
    ReelProperty? property,
  }) {
    return Reel(
      id: id,
      type: type,
      status: status,
      url: url,
      thumbnailUrl: thumbnailUrl,
      duration: duration,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      property: property ?? this.property,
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

  /// Present only when this property already has a scheduled tour. When set,
  /// the reel hides the "Schedule tour" CTA (Reserve only) and surfaces the
  /// assigned [ReelTourScheduled.agent].
  final ReelTourScheduled? tourScheduled;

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
      tourScheduled: json['tour_scheduled'] is Map<String, dynamic>
          ? ReelTourScheduled.fromJson(
              json['tour_scheduled'] as Map<String, dynamic>,
            )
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
    'tour_scheduled': tourScheduled?.toJson(),
  };
}

/// Scheduled tour attached to a [ReelProperty]. Its presence means a tour is
/// already booked for the property, so the reel shows Reserve only.
class ReelTourScheduled {
  final String? id;
  final String? propertyId;
  final String? agentId;
  final DateTime? moveInDate;
  final String? status;
  final ReelAgent? agent;

  const ReelTourScheduled({
    this.id,
    this.propertyId,
    this.agentId,
    this.moveInDate,
    this.status,
    this.agent,
  });

  factory ReelTourScheduled.fromJson(Map<String, dynamic> json) {
    return ReelTourScheduled(
      id: json['id'] as String?,
      propertyId: json['property_id'] as String?,
      agentId: json['agent_id']?.toString(),
      moveInDate: json['move_in_date'] != null
          ? DateTime.tryParse(json['move_in_date'].toString())
          : null,
      status: json['status'] as String?,
      agent: json['agent'] is Map<String, dynamic>
          ? ReelAgent.fromJson(json['agent'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'property_id': propertyId,
    'agent_id': agentId,
    'move_in_date': moveInDate?.toIso8601String(),
    'status': status,
    'agent': agent?.toJson(),
  };
}

/// Agent assigned to a [ReelTourScheduled].
class ReelAgent {
  final String? id;
  final String? name;
  final String? email;
  final String? phoneNumber;
  final String? countryCode;
  final String? image;

  const ReelAgent({
    this.id,
    this.name,
    this.email,
    this.phoneNumber,
    this.countryCode,
    this.image,
  });

  factory ReelAgent.fromJson(Map<String, dynamic> json) {
    return ReelAgent(
      id: json['id']?.toString(),
      name: json['name'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['phone_number']?.toString(),
      countryCode: json['country_code']?.toString(),
      image: json['image'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone_number': phoneNumber,
    'country_code': countryCode,
    'image': image,
  };
}
