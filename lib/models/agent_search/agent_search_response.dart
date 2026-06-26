/// Response for `GET /api/v2/users?role=LEASING_AGENT` — the agent search /
/// listing used by the "Find Your Agent" screen.
class AgentSearchResponse {
  final bool success;
  final List<AgentItem> agents;

  /// Total number of agents matching the query across all pages
  /// (drives the "N agents found" label).
  final int totalCount;

  AgentSearchResponse({
    required this.success,
    required this.agents,
    required this.totalCount,
  });

  factory AgentSearchResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] as List<dynamic>?;
    final agents = list
            ?.whereType<Map<String, dynamic>>()
            .map(AgentItem.fromJson)
            .toList() ??
        const <AgentItem>[];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    return AgentSearchResponse(
      success: json['success'] == true || json['status'] == true,
      agents: agents,
      // Total across all pages lives in `pagination.total_count`; the
      // legacy top-level `totalCount` is kept as a fallback.
      totalCount: _toInt(pagination?['total_count']) ??
          _toInt(json['totalCount']) ??
          agents.length,
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}

class AgentItem {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String role;
  final bool isActive;

  /// `profile.avatar` — the agent's photo.
  final String? avatar;

  /// From the agent's `profile`. Null/false when the profile is missing or the
  /// field hasn't been filled in server-side.
  final String? brokerageName;
  final double? rating;
  final bool isVerified;
  final bool isRevunBrokerage;
  final int? toursCount;
  final int? listingsCount;

  AgentItem({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.isActive,
    this.avatar,
    this.brokerageName,
    this.rating,
    this.isVerified = false,
    this.isRevunBrokerage = false,
    this.toursCount,
    this.listingsCount,
  });

  String get displayName {
    final name = '$firstName $lastName'.trim();
    if (name.isNotEmpty) return name;
    if (email.isNotEmpty) return email;
    return 'Unknown agent';
  }

  /// Like [displayName] but abbreviates the last name to its first letter,
  /// e.g. "Paramveer Singh" -> "Paramveer S".
  String get displayNameShort {
    final first = firstName.trim();
    final last = lastName.trim();
    if (first.isEmpty && last.isEmpty) {
      return email.isNotEmpty ? email : 'Unknown agent';
    }
    if (last.isEmpty) return first;
    if (first.isEmpty) return last;
    return '$first ${last[0]}';
  }

  bool get hasPhoto => avatar != null && avatar!.isNotEmpty;

  factory AgentItem.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    return AgentItem(
      id: json['id']?.toString() ?? '',
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phone_number'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      isActive: json['is_active'] == true,
      // `profile_photo` is returned by GET /agents/{propertyId}; `profile.avatar` by the list endpoint
      avatar: profile?['avatar']?.toString() ?? json['profile_photo']?.toString(),
      brokerageName: profile?['brokerage_name']?.toString(),
      rating: _toDouble(profile?['rating']),
      isVerified: profile?['is_verified'] == true,
      isRevunBrokerage: profile?['is_revun_brokerage'] == true,
      toursCount: _toInt(json['tours_count']),
      listingsCount: _toInt(json['listings_count']),
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static double? _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}
