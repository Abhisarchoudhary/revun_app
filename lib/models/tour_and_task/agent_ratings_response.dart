class AgentRatingsResponse {
  final AgentRatingsData? data;

  AgentRatingsResponse({this.data});

  factory AgentRatingsResponse.fromJson(Map<String, dynamic> json) {
    return AgentRatingsResponse(
      data:
          json['data'] is Map<String, dynamic>
              ? AgentRatingsData.fromJson(json['data'])
              : null,
    );
  }
}

class AgentRatingsData {
  final RatedAgent? agent;
  final double averageRating;
  final int totalRatings;
  final int toursCount;
  final int listingsCount;
  final List<AgentReview> reviews;
  final int totalCount;
  final int pageNumber;
  final int pageSize;

  AgentRatingsData({
    this.agent,
    this.averageRating = 0,
    this.totalRatings = 0,
    this.toursCount = 0,
    this.listingsCount = 0,
    this.reviews = const [],
    this.totalCount = 0,
    this.pageNumber = 1,
    this.pageSize = 10,
  });

  factory AgentRatingsData.fromJson(Map<String, dynamic> json) {
    return AgentRatingsData(
      agent:
          json['agent'] is Map<String, dynamic>
              ? RatedAgent.fromJson(json['agent'])
              : null,
      averageRating: _toDouble(json['average_rating']),
      totalRatings: _toInt(json['total_ratings']),
      toursCount: _toInt(json['tours_count']),
      listingsCount: _toInt(json['listings_count']),
      reviews:
          (json['reviews'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(AgentReview.fromJson)
              .toList() ??
          const [],
      totalCount: _toInt(json['total_count']),
      pageNumber: _toInt(json['page_number'], fallback: 1),
      pageSize: _toInt(json['page_size'], fallback: 10),
    );
  }
}

class RatedAgent {
  final String id;
  final String firstName;
  final String lastName;
  final String? email;
  final String? role;
  final String? introductionVideo;
  final AgentProfile? profile;

  RatedAgent({
    required this.id,
    this.firstName = '',
    this.lastName = '',
    this.email,
    this.role,
    this.introductionVideo,
    this.profile,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory RatedAgent.fromJson(Map<String, dynamic> json) {
    return RatedAgent(
      id: json['id']?.toString() ?? '',
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      email: json['email']?.toString(),
      role: json['role']?.toString(),
      introductionVideo: json['introduction_video']?.toString(),
      profile:
          json['profile'] is Map<String, dynamic>
              ? AgentProfile.fromJson(json['profile'])
              : null,
    );
  }
}

class AgentProfile {
  final String? avatar;
  final String? bio;
  final String? brokerageName;
  final double rating;
  final bool isVerified;
  final bool isRevunBrokerage;

  AgentProfile({
    this.avatar,
    this.bio,
    this.brokerageName,
    this.rating = 0,
    this.isVerified = false,
    this.isRevunBrokerage = false,
  });

  factory AgentProfile.fromJson(Map<String, dynamic> json) {
    return AgentProfile(
      avatar: json['avatar']?.toString(),
      bio: json['bio']?.toString(),
      brokerageName: json['brokerage_name']?.toString(),
      rating: _toDouble(json['rating']),
      isVerified: json['is_verified'] == true,
      isRevunBrokerage: json['is_revun_brokerage'] == true,
    );
  }
}

class AgentReview {
  final String id;
  final int rating;
  final String? comment;
  final ReviewTenant? tenant;
  final DateTime? createdAt;

  AgentReview({
    required this.id,
    this.rating = 0,
    this.comment,
    this.tenant,
    this.createdAt,
  });

  factory AgentReview.fromJson(Map<String, dynamic> json) {
    return AgentReview(
      id: json['id']?.toString() ?? '',
      rating: _toInt(json['rating']),
      comment: json['comment']?.toString(),
      tenant:
          json['tenant'] is Map<String, dynamic>
              ? ReviewTenant.fromJson(json['tenant'])
              : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }
}

class ReviewTenant {
  final String id;
  final String firstName;
  final String lastName;
  final String? profilePhoto;

  ReviewTenant({
    required this.id,
    this.firstName = '',
    this.lastName = '',
    this.profilePhoto,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory ReviewTenant.fromJson(Map<String, dynamic> json) {
    return ReviewTenant(
      id: json['id']?.toString() ?? '',
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      profilePhoto: json['profile_photo']?.toString(),
    );
  }
}

double _toDouble(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
