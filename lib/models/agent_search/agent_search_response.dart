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
    return AgentSearchResponse(
      success: json['success'] == true || json['status'] == true,
      agents: agents,
      totalCount: _toInt(json['totalCount']) ?? agents.length,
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

  // ---------------------------------------------------------------------------
  // Not yet provided by the backend. These will be wired once added server-side
  // (pending discussion). For now they stay null/false so the UI shows nothing
  // rather than fake data.
  final String? brokerageName;
  final double? rating;
  final bool isVerified;
  // ---------------------------------------------------------------------------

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
  });

  String get displayName {
    final name = '$firstName $lastName'.trim();
    if (name.isNotEmpty) return name;
    if (email.isNotEmpty) return email;
    return 'Unknown agent';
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
      avatar: profile?['avatar']?.toString(),
    );
  }
}
