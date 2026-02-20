/// Tenant item from GET auth/public/tenants (for "disputed against" picker)
class TenantListItem {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? profilePhotoUrl;

  TenantListItem({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.profilePhotoUrl,
  });

  factory TenantListItem.fromJson(Map<String, dynamic> json) {
    return TenantListItem(
      id: json['id']?.toString(),
      firstName: json['first_name'] ?? json['firstName'],
      lastName: json['last_name'] ?? json['lastName'],
      email: json['email'],
      profilePhotoUrl: json['profile_photo_url'] ?? json['profilePhotoUrl'] ?? json['avatar_url'],
    );
  }

  String get displayName {
    final first = firstName?.trim() ?? '';
    final last = lastName?.trim() ?? '';
    if (first.isEmpty && last.isEmpty) return email ?? '—';
    return '$first $last'.trim();
  }
}

/// Paginated response for GET auth/public/tenants
class TenantListResponse {
  bool? success;
  String? message;
  List<TenantListItem>? data;
  int? page;
  int? limit;
  int? total;

  TenantListResponse({
    this.success,
    this.message,
    this.data,
    this.page,
    this.limit,
    this.total,
  });

  factory TenantListResponse.fromJson(Map<String, dynamic> json) {
    List<TenantListItem>? list;
    final raw = json['data'];
    if (raw != null && raw is List) {
      list = raw.map((e) => TenantListItem.fromJson(e as Map<String, dynamic>)).toList();
    }
    final meta = json['meta'] is Map ? json['meta'] as Map<String, dynamic> : null;
    return TenantListResponse(
      success: json['success'] ?? json['status'] == true,
      message: json['message'],
      data: list ?? [],
      page: json['page'] ?? meta?['page'],
      limit: json['limit'] ?? meta?['limit'],
      total: json['total'] ?? json['total_count'] ?? meta?['total'],
    );
  }
}
