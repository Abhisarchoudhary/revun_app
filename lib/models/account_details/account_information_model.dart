import 'dart:convert';

import 'package:revun/models/source_of_income_model.dart';

/// Root model
class AccountInfoResponse {
  final int? statusCode;
  final bool? success;
  final String? message;
  final bool? isUserFaceVerified;
  final AccountData? data;

  AccountInfoResponse({
    this.statusCode,
    this.success,
    this.message,
    this.isUserFaceVerified,
    this.data,
  });

  factory AccountInfoResponse.fromJson(Map<String, dynamic> json) {
    // `isUserFaceVerified` may arrive at the root or inside `data`.
    final dynamic faceVerified =
        json['isUserFaceVerified'] ?? json['data']?['isUserFaceVerified'];
    return AccountInfoResponse(
      statusCode: json['statusCode'] as int?,
      success: json['success'] as bool?,
      message: json['message'] as String?,
      isUserFaceVerified: faceVerified as bool?,
      data: json['data'] != null ? AccountData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'statusCode': statusCode,
    'success': success,
    'message': message,
    'isUserFaceVerified': isUserFaceVerified,
    'data': data?.toJson(),
  };
}

/// Data
class AccountData {
  final PersonalInformation? personalInformation;

  /// The API now returns `current_residence` as a list of residences.
  /// Each entry may be flagged with `is_current`.
  final List<CurrentResidence> currentResidences;
  final List<SourceOfIncomeModel>? sourceOfIncome;
  final List<dynamic>? pets;
  final List<dynamic>? vehicles;
  final List<dynamic>? documents;
  final BankDetails? bankDetails; // Nullable field
  final Reference? references;
  final EmergencyContact? emergencyContact;
  final List<IntroductoryVideo>? introductoryVideo; // <-- new

  /// User-level identity verified flag (API `data.is_verified`). Drives the
  /// blue verification tick on the profile screen.
  final bool? isVerified;

  AccountData({
    this.personalInformation,
    this.currentResidences = const [],
    this.sourceOfIncome,
    this.pets,
    this.vehicles,
    this.documents,
    this.bankDetails,
    this.references,
    this.emergencyContact,
    this.introductoryVideo,
    this.isVerified,
  });

  /// Convenience accessor for the single "active" residence used across the
  /// app. Picks the entry flagged `is_current`, falling back to the first one
  /// (or null when the list is empty).
  CurrentResidence? get currentResidence {
    if (currentResidences.isEmpty) return null;
    return currentResidences.firstWhere(
      (r) => r.isCurrent == true,
      orElse: () => currentResidences.first,
    );
  }

  factory AccountData.fromJson(Map<String, dynamic> json) {
    return AccountData(
      personalInformation:
          json['personal_information'] != null
              ? PersonalInformation.fromJson(json['personal_information'])
              : null,
      currentResidences: () {
        final raw = json['current_residence'];
        if (raw is List) {
          return raw
              .map((e) => CurrentResidence.fromJson(e))
              .toList();
        }
        // Backward-compat: API used to return a single object.
        if (raw is Map<String, dynamic>) {
          return [CurrentResidence.fromJson(raw)];
        }
        return <CurrentResidence>[];
      }(),
      sourceOfIncome:
          json['source_of_income'] != null
              ? (json['source_of_income'] as List)
                  .map((e) => SourceOfIncomeModel.fromJson(e))
                  .toList()
              : [],
      pets: json['pets'] ?? [],
      vehicles: json['vehicles'] ?? [],
      documents: json['documents'] ?? [],
      bankDetails:
          json['bank_details'] != null
              ? BankDetails.fromJson(json['bank_details'])
              : null,
      references:
          json['references'] != null
              ? Reference.fromJson(json['references'])
              : null,
      emergencyContact:
          json['emergency_contact'] != null
              ? EmergencyContact.fromJson(json['emergency_contact'])
              : null,
      introductoryVideo:
          json['introductory_video'] != null
              ? (json['introductory_video'] as List)
                  .map((e) => IntroductoryVideo.fromJson(e))
                  .toList()
              : [],
      isVerified: json['is_verified'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
    'personal_information': personalInformation?.toJson(),
    'current_residence': currentResidences.map((e) => e.toJson()).toList(),
    'source_of_income': sourceOfIncome?.map((e) => e.toJson()).toList(),
    'pets': pets,
    'vehicles': vehicles,
    'documents': documents,
    'bank_details': bankDetails?.toJson(),
    'references': references?.toJson(),
    'emergency_contact': emergencyContact?.toJson(),
    'introductory_video': introductoryVideo?.map((e) => e.toJson()).toList(),
    'is_verified': isVerified,
  };
}

/// Personal Information
class PersonalInformation {
  final String? id;
  final String? uniqueId;
  final String? tenantId;
  final String? firstName;
  final String? middleName;
  final String? surName;
  final String? email;
  final String? mobileNumber;
  final String? countryCode;
  final String? gender;
  final String? maritalStatus;
  final String? creditScore;
  final String? governmentIdName;
  final String? governmentIdNumber;
  final String? socialInsuranceNumber;
  final String? dateOfBirth;
  final String? createdAt;
  final String? updatedAt;

  PersonalInformation({
    this.id,
    this.uniqueId,
    this.tenantId,
    this.firstName,
    this.middleName,
    this.surName,
    this.email,
    this.mobileNumber,
    this.countryCode,
    this.gender,
    this.maritalStatus,
    this.creditScore,
    this.governmentIdName,
    this.governmentIdNumber,
    this.socialInsuranceNumber,
    this.dateOfBirth,
    this.createdAt,
    this.updatedAt,
  });

  factory PersonalInformation.fromJson(Map<String, dynamic> json) {
    return PersonalInformation(
      id: json['id'] as String?,
      tenantId: json['tenant_id'] as String?,
      firstName: json['first_name'] as String?,
      middleName: json['middle_name'] as String?,
      surName: json['sur_name'] as String?,
      email: json['email'] as String?,
      mobileNumber: json['mobile_number'] as String?,
      countryCode: json['country_code'] as String?,
      gender: json['gender'] as String?,
      maritalStatus: json['marital_status'] as String?,
      creditScore: json['credit_score'] as String?,
      governmentIdName: json['government_id_name'] as String?,
      governmentIdNumber: json['government_id_number'] as String?,
      socialInsuranceNumber: json['social_insurance_number'] as String?,
      dateOfBirth: json['date_of_birth'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      uniqueId: json['unique_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'tenant_id': tenantId,
    'first_name': firstName,
    'middle_name': middleName,
    'sur_name': surName,
    'email': email,
    'mobile_number': mobileNumber,
    'country_code': countryCode,
    'gender': gender,
    'marital_status': maritalStatus,
    'credit_score': creditScore,
    'government_id_name': governmentIdName,
    'government_id_number': governmentIdNumber,
    'social_insurance_number': socialInsuranceNumber,
    'date_of_birth': dateOfBirth,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'unique_id': uniqueId,
  };
}

/// Current Residence
class CurrentResidence {
  final String? id;
  final String? tenantId;
  final bool? isCurrent;
  final String? housingStatus;
  final String? livingSince;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? country;
  final String? landlordFirstName;
  final String? landlordLastName;
  final String? landlordPhoneNumber;
  final String? landlordCountryCode;
  final String? landlordEmail;
  final num? rentAmount;
  final num? mortgageAmount;
  final bool? paymentObligation;
  final int? bedroom;
  final int? bathroom;
  final String? propertyType;
  final String? houseType;
  final String? createdAt;
  final String? updatedAt;

  CurrentResidence({
    this.id,
    this.tenantId,
    this.isCurrent,
    this.housingStatus,
    this.livingSince,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    this.landlordFirstName,
    this.landlordLastName,
    this.landlordPhoneNumber,
    this.landlordCountryCode,
    this.landlordEmail,
    this.rentAmount,
    this.mortgageAmount,
    this.paymentObligation,
    this.bedroom,
    this.bathroom,
    this.propertyType,
    this.houseType,
    this.createdAt,
    this.updatedAt,
  });

  factory CurrentResidence.fromJson(Map<String, dynamic> json) {
    return CurrentResidence(
      id: json['id'] as String?,
      tenantId: json['tenant_id'] as String?,
      isCurrent: json['is_current'] as bool?,
      housingStatus: json['housing_status'] as String?,
      livingSince: json['living_since'] as String?,
      addressLine1: json['address_line_1'] as String?,
      addressLine2: json['address_line_2'] as String?,
      city: json['city'] as String?,
      province: json['province'] as String?,
      postalCode: json['postal_code'] as String?,
      country: json['country'] as String?,
      landlordFirstName: json['landlord_first_name'] as String?,
      landlordLastName: json['landlord_Last_name'] as String?,
      landlordPhoneNumber: json['landlord_phone_number'] as String?,
      landlordCountryCode: json['landlord_country_code'] as String?,
      landlordEmail: json['landlord_email'] as String?,
      rentAmount: json['rent_amount'] as num?,
      mortgageAmount: json['mortgage_amount'] as num?,
      paymentObligation: json['payment_obligation'] as bool?,
      bedroom: json['bedroom'] as int?,
      bathroom: json['bathroom'] as int?,
      propertyType: json['property_type'] as String?,
      houseType: json['house_type'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'tenant_id': tenantId,
    'is_current': isCurrent,
    'housing_status': housingStatus,
    'living_since': livingSince,
    'address_line_1': addressLine1,
    'address_line_2': addressLine2,
    'city': city,
    'province': province,
    'postal_code': postalCode,
    'country': country,
    'landlord_first_name': landlordFirstName,
    'landlord_Last_name': landlordLastName,
    'landlord_phone_number': landlordPhoneNumber,
    'landlord_country_code': landlordCountryCode,
    'landlord_email': landlordEmail,
    'rent_amount': rentAmount,
    'mortgage_amount': mortgageAmount,
    'payment_obligation': paymentObligation,
    'bedroom': bedroom,
    'bathroom': bathroom,
    'property_type': propertyType,
    'house_type': houseType,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

/// Bank Details (currently null in response, but model is ready)
class BankDetails {
  final String? accountHolderName;
  final String? bankName;
  final String? institutionNumber;
  final String? transitNumber;
  final String? accountNumber;
  final String? directDepositForm;
  final String? branchAddress;

  BankDetails({
    this.accountHolderName,
    this.bankName,
    this.institutionNumber,
    this.transitNumber,
    this.accountNumber,
    this.directDepositForm,
    this.branchAddress,
  });

  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      accountHolderName: json['account_holder_name'] as String?,
      bankName: json['bank_name'] as String?,
      institutionNumber: json['institution_number'] as String?,
      transitNumber: json['transit_number'] as String?,
      accountNumber: json['account_number'] as String?,
      directDepositForm: json['direct_deposit_form'] as String?,
      branchAddress: json['branch_address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'account_holder_name': accountHolderName,
      'bank_name': bankName,
      'institution_number': institutionNumber,
      'transit_number': transitNumber,
      'account_number': accountNumber,
      'direct_deposit_form': directDepositForm,
      'branch_address': branchAddress,
    };
  }
}

class Reference {
  final String? id;
  final String? tenantId;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobileNumber;
  final String? countryCode;
  final String? relationship;
  final String? timeKnown;
  final String? createdAt;
  final String? updatedAt;

  Reference({
    this.id,
    this.tenantId,
    this.firstName,
    this.lastName,
    this.email,
    this.mobileNumber,
    this.countryCode,
    this.relationship,
    this.timeKnown,
    this.createdAt,
    this.updatedAt,
  });

  factory Reference.fromJson(Map<String, dynamic> json) {
    return Reference(
      id: json['id'] as String?,
      tenantId: json['tenant_id'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: json['email'] as String?,
      mobileNumber: json['mobile_number'] as String?,
      countryCode: json['country_code'] as String?,
      relationship: json['relationship'] as String?,
      timeKnown: json['time_known'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenant_id': tenantId,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'mobile_number': mobileNumber,
      'country_code': countryCode,
      'relationship': relationship,
      'time_known': timeKnown,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

class EmergencyContact {
  final String? id;
  final String? tenantId;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobileNumber;
  final String? countryCode;
  final String? relationship;
  final String? timeKnown;
  final String? createdAt;
  final String? updatedAt;

  EmergencyContact({
    this.id,
    this.tenantId,
    this.firstName,
    this.lastName,
    this.email,
    this.mobileNumber,
    this.countryCode,
    this.relationship,
    this.timeKnown,
    this.createdAt,
    this.updatedAt,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] as String?,
      tenantId: json['tenant_id'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: json['email'] as String?,
      mobileNumber: json['mobile_number'] as String?,
      countryCode: json['country_code'] as String?,
      relationship: json['relationship'] as String?,
      timeKnown: json['time_known'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'tenant_id': tenantId,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'mobile_number': mobileNumber,
    'country_code': countryCode,
    'relationship': relationship,
    'time_known': timeKnown,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

class IntroductoryVideo {
  final String? id;
  final String? tenantId;
  final String? url; // <-- match API
  final String? fileName; // <-- match API
  final String? status; // <-- match API
  final String? uploadedAt; // <-- match API

  IntroductoryVideo({
    this.id,
    this.tenantId,
    this.url,
    this.fileName,
    this.status,
    this.uploadedAt,
  });

  factory IntroductoryVideo.fromJson(Map<String, dynamic> json) {
    return IntroductoryVideo(
      id: json['id'] as String?,
      tenantId: json['tenant_id'] as String?,
      url: json['url'] as String?,
      // <-- correct key
      fileName: json['file_name'] as String?,
      // <-- correct key
      status: json['status'] as String?,
      uploadedAt: json['uploaded_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'tenant_id': tenantId,
    'url': url,
    'file_name': fileName,
    'status': status,
    'uploaded_at': uploadedAt,
  };
}

/// Helper for parsing
AccountInfoResponse accountInfoResponseFromJson(String str) =>
    AccountInfoResponse.fromJson(json.decode(str));

String accountInfoResponseToJson(AccountInfoResponse data) =>
    json.encode(data.toJson());