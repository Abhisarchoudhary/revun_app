class Occupant {
  final String? id;
  final String? tenantId;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phoneNumber;
  final String? countryCode;
  final String? countryIsoCode;
  final String? profilePhoto;
  final bool isPrimary;

  /// Whether this person is a co-tenant on the lease (came from the reserve's
  /// `tenants` array) as opposed to a plain occupant (the `occupants` array).
  final bool isTenant;

  final bool isVerified;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool notificationsEnabled;

  /// Link type, e.g. MY_STAYS (null for the logged-in tenant).
  final String? type;

  /// Invite / link status: PENDING, ACCEPTED, DECLINED (null for primary tenant).
  final String? status;

  /// ID of the user who added this occupant (from added_by.id).
  final String? addedById;

  /// Display name of the user who added this occupant (first + last).
  final String? addedByName;

  /// Whether the logged-in user is allowed to delete this occupant.
  final bool canDelete;

  /// The reserve/stay this occupant belongs to (tenant_stay_id).
  final String? tenantStayId;

  /// When this occupant was linked to the stay.
  final DateTime? linkedAt;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Extra profile details nested under `personal_informations`.
  final OccupantPersonalInfo? personalInformations;

  const Occupant({
    this.id,
    this.tenantId,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.countryCode,
    this.countryIsoCode,
    this.profilePhoto,
    this.isPrimary = false,
    this.isTenant = false,
    this.isVerified = false,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.notificationsEnabled = false,
    this.type,
    this.status,
    this.addedById,
    this.addedByName,
    this.canDelete = false,
    this.tenantStayId,
    this.linkedAt,
    this.createdAt,
    this.updatedAt,
    this.personalInformations,
  });

  String get displayName {
    final first = firstName?.trim() ?? '';
    final last = lastName?.trim() ?? '';
    if (first.isEmpty && last.isEmpty) return 'Unknown';
    if (last.isEmpty) return first;
    if (first.isEmpty) return last;
    return '$first $last';
  }

  /// Like [displayName] but abbreviates the last name to its first letter,
  /// e.g. "John Doe" -> "John D".
  String get displayNameShort {
    final first = firstName?.trim() ?? '';
    final last = lastName?.trim() ?? '';
    if (first.isEmpty && last.isEmpty) return 'Unknown';
    if (last.isEmpty) return first;
    if (first.isEmpty) return last;
    return '$first ${last[0]}';
  }

  factory Occupant.fromJson(Map<String, dynamic> json) {
    final addedBy = json['added_by'];
    String? addedById;
    String? addedByName;
    if (addedBy is Map<String, dynamic>) {
      addedById = addedBy['id']?.toString();
      final f = addedBy['first_name']?.toString().trim() ?? '';
      final l = addedBy['last_name']?.toString().trim() ?? '';
      addedByName = [f, l].where((s) => s.isNotEmpty).join(' ');
      if (addedByName.isEmpty) addedByName = null;
    }

    return Occupant(
      id: json['id']?.toString(),
      tenantId: json['id']?.toString(),
      firstName: json['first_name']?.toString(),
      lastName: json['last_name']?.toString(),
      email: json['email']?.toString(),
      phoneNumber: json['phone_number']?.toString(),
      countryCode: json['country_code']?.toString(),
      countryIsoCode: json['country_iso_code']?.toString(),
      profilePhoto: json['profile_photo']?.toString(),
      isPrimary: json['is_primary'] == true,
      isTenant: json['is_tenant'] == true,
      isVerified: json['is_verified'] == true,
      isEmailVerified: json['is_email_verified'] == true,
      isPhoneVerified: json['is_phone_verified'] == true,
      notificationsEnabled: json['notifications_enabled'] == true,
      type: json['type']?.toString(),
      status: json['status']?.toString(),
      addedById: addedById,
      addedByName: addedByName,
      canDelete: json['can_delete'] == true,
      tenantStayId: json['tenant_stay_id']?.toString(),
      linkedAt: _parseDate(json['linked_at']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      personalInformations: json['personal_informations'] is Map<String, dynamic>
          ? OccupantPersonalInfo.fromJson(json['personal_informations'])
          : null,
    );
  }

  Occupant copyWith({
    String? id,
    String? tenantId,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? countryCode,
    String? countryIsoCode,
    String? profilePhoto,
    bool? isPrimary,
    bool? isTenant,
    bool? isVerified,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? notificationsEnabled,
    String? type,
    String? status,
    String? addedById,
    String? addedByName,
    bool? canDelete,
    String? tenantStayId,
    DateTime? linkedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    OccupantPersonalInfo? personalInformations,
  }) {
    return Occupant(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,
      countryIsoCode: countryIsoCode ?? this.countryIsoCode,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      isPrimary: isPrimary ?? this.isPrimary,
      isTenant: isTenant ?? this.isTenant,
      isVerified: isVerified ?? this.isVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      type: type ?? this.type,
      status: status ?? this.status,
      addedById: addedById ?? this.addedById,
      addedByName: addedByName ?? this.addedByName,
      canDelete: canDelete ?? this.canDelete,
      tenantStayId: tenantStayId ?? this.tenantStayId,
      linkedAt: linkedAt ?? this.linkedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      personalInformations: personalInformations ?? this.personalInformations,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}

/// The `personal_informations` object attached to an occupant.
class OccupantPersonalInfo {
  final String? firstName;
  final String? middleName;
  final String? surName;
  final String? relationship;
  final DateTime? dateOfBirth;
  final bool hasSourceOfIncome;

  const OccupantPersonalInfo({
    this.firstName,
    this.middleName,
    this.surName,
    this.relationship,
    this.dateOfBirth,
    this.hasSourceOfIncome = false,
  });

  factory OccupantPersonalInfo.fromJson(Map<String, dynamic> json) =>
      OccupantPersonalInfo(
        firstName: json['first_name']?.toString(),
        middleName: json['middle_name']?.toString(),
        surName: json['sur_name']?.toString(),
        relationship: json['relationship']?.toString(),
        dateOfBirth: Occupant._parseDate(json['date_of_birth']),
        hasSourceOfIncome: json['has_source_of_income'] == true,
      );
}
