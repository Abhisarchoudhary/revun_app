class OccupantsListResponse {
  final int statusCode;
  final bool success;
  final String message;
  final List<OccupantData> data;

  OccupantsListResponse({
    required this.statusCode,
    required this.success,
    required this.message,
    required this.data,
  });

  factory OccupantsListResponse.fromJson(Map<String, dynamic> json) {
    return OccupantsListResponse(
      statusCode: json['statusCode'] ?? 0,
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map((item) => OccupantData.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'success': success,
      'message': message,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class OccupantData {
  final String id;
  final String tenantId;
  final String? ownerId;
  final String firstName;
  final String middleName;
  final String surName;
  final String email;
  final String phoneNumber;
  final String countryCode;
  final String? gender;
  final String? maritalStatus;
  final String? creditScore;
  final String? governmentIdNumber;
  final String? socialInsuranceNumber;
  final String? profilePicture;
  final String? residenceType;
  final String? relationship;
  final String? title;
  final String? sourceOfIncome;
  final String? employmentType;
  final String? occupation;
  final String? currentRole;
  final int? monthlyIncome;
  final String? whoYouWorkFor;
  final String? startDate;
  final String? managerName;
  final String? managerPhoneNumber;
  final String? managerCountryCode;
  final String? managerEmail;
  final String? rentContribution;
  final String createdAt;
  final String updatedAt;
  final TenantInfo? tenant;

  OccupantData({
    required this.id,
    required this.tenantId,
    this.ownerId,
    required this.firstName,
    required this.middleName,
    required this.surName,
    required this.email,
    required this.phoneNumber,
    required this.countryCode,
    this.gender,
    this.maritalStatus,
    this.creditScore,
    this.governmentIdNumber,
    this.socialInsuranceNumber,
    this.profilePicture,
    this.residenceType,
    this.relationship,
    this.title,
    this.sourceOfIncome,
    this.employmentType,
    this.occupation,
    this.currentRole,
    this.monthlyIncome,
    this.whoYouWorkFor,
    this.startDate,
    this.managerName,
    this.managerPhoneNumber,
    this.managerCountryCode,
    this.managerEmail,
    this.rentContribution,
    required this.createdAt,
    required this.updatedAt,
    this.tenant,
  });

  factory OccupantData.fromJson(Map<String, dynamic> json) {
    return OccupantData(
      id: json['id'] ?? '',
      tenantId: json['tenant_id'] ?? '',
      ownerId: json['owner_id'],
      firstName: json['first_name'] ?? '',
      middleName: json['middle_name'] ?? '',
      surName: json['sur_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      countryCode: json['country_code'] ?? '',
      gender: json['gender'],
      maritalStatus: json['marital_status'],
      creditScore: json['credit_score'],
      governmentIdNumber: json['government_id_number'],
      socialInsuranceNumber: json['social_insurance_number'],
      profilePicture: json['profile_picture'],
      residenceType: json['residence_type'],
      relationship: json['relationship'],
      title: json['title'],
      sourceOfIncome: json['source_of_income'],
      employmentType: json['employment_type'],
      occupation: json['occupation'],
      currentRole: json['current_role'],
      monthlyIncome: json['monthly_income'],
      whoYouWorkFor: json['who_you_work_for'],
      startDate: json['start_date'],
      managerName: json['manager_name'],
      managerPhoneNumber: json['manager_phone_number'],
      managerCountryCode: json['manager_country_code'],
      managerEmail: json['manager_email'],
      rentContribution: json['rent_contribution'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      tenant:
          json['tenant'] != null ? TenantInfo.fromJson(json['tenant']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenant_id': tenantId,
      'owner_id': ownerId,
      'first_name': firstName,
      'middle_name': middleName,
      'sur_name': surName,
      'email': email,
      'phone_number': phoneNumber,
      'country_code': countryCode,
      'gender': gender,
      'marital_status': maritalStatus,
      'credit_score': creditScore,
      'government_id_number': governmentIdNumber,
      'social_insurance_number': socialInsuranceNumber,
      'profile_picture': profilePicture,
      'residence_type': residenceType,
      'relationship': relationship,
      'title': title,
      'source_of_income': sourceOfIncome,
      'employment_type': employmentType,
      'occupation': occupation,
      'current_role': currentRole,
      'monthly_income': monthlyIncome,
      'who_you_work_for': whoYouWorkFor,
      'start_date': startDate,
      'manager_name': managerName,
      'manager_phone_number': managerPhoneNumber,
      'manager_country_code': managerCountryCode,
      'manager_email': managerEmail,
      'rent_contribution': rentContribution,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'tenant': tenant?.toJson(),
    };
  }

  String get fullName => '$firstName $middleName $surName'.trim();
}

class TenantInfo {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? profilePhoto;

  TenantInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.profilePhoto,
  });

  factory TenantInfo.fromJson(Map<String, dynamic> json) {
    return TenantInfo(
      id: json['id'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      profilePhoto: json['profile_photo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone_number': phoneNumber,
      'profile_photo': profilePhoto,
    };
  }

  String get fullName => '$firstName $lastName'.trim();
}
