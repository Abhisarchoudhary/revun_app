class TenantSearchResponse {
  final bool success;
  final List<TenantSearchItem> tenants;

  TenantSearchResponse({required this.success, required this.tenants});

  factory TenantSearchResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    final list = data?['tenants'] as List<dynamic>?;
    return TenantSearchResponse(
      success: json['success'] == true,
      tenants: list
              ?.whereType<Map<String, dynamic>>()
              .map(TenantSearchItem.fromJson)
              .toList() ??
          const [],
    );
  }
}

class TenantSearchItem {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String countryCode;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final String? profilePhoto;

  TenantSearchItem({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.countryCode,
    required this.isEmailVerified,
    required this.isPhoneVerified,
    this.profilePhoto,
  });

  String get displayName {
    final name = '$firstName $lastName'.trim();
    if (name.isNotEmpty) return name;
    if (email.isNotEmpty) return email;
    if (phoneNumber.isNotEmpty) {
      return countryCode.isNotEmpty
          ? '$countryCode $phoneNumber'
          : phoneNumber;
    }
    return 'Unknown user';
  }

  /// Like [displayName] but abbreviates the last name to its first letter,
  /// e.g. "Paramveer Singh" -> "Paramveer S".
  String get displayNameShort {
    final first = firstName.trim();
    final last = lastName.trim();
    if (first.isEmpty && last.isEmpty) return displayName;
    if (last.isEmpty) return first;
    if (first.isEmpty) return last;
    return '$first ${last[0]}';
  }

  bool get isVerified => isEmailVerified || isPhoneVerified;

  factory TenantSearchItem.fromJson(Map<String, dynamic> json) {
    return TenantSearchItem(
      id: json['id']?.toString() ?? '',
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phone_number'] ?? '').toString(),
      countryCode: (json['country_code'] ?? '').toString(),
      isEmailVerified: json['is_email_verified'] == true,
      isPhoneVerified: json['is_phone_verified'] == true,
      profilePhoto: json['profile_photo']?.toString(),
    );
  }
}
