import 'dart:convert';

/// Root model
class AccountInfoResponse {
  final int? statusCode;
  final bool? success;
  final String? message;
  final AccountData? data;

  AccountInfoResponse({this.statusCode, this.success, this.message, this.data});

  factory AccountInfoResponse.fromJson(Map<String, dynamic> json) {
    return AccountInfoResponse(
      statusCode: json['statusCode'] as int?,
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? AccountData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'statusCode': statusCode,
    'success': success,
    'message': message,
    'data': data?.toJson(),
  };
}

/// Data
class AccountData {
  final PersonalInformation? personalInformation;
  final CurrentResidence? currentResidence;
  final List<dynamic>? sourceOfIncome;
  final List<dynamic>? pets;
  final List<dynamic>? vehicles;
  final List<dynamic>? documents;
  final BankDetails? bankDetails; // Nullable field

  AccountData({
    this.personalInformation,
    this.currentResidence,
    this.sourceOfIncome,
    this.pets,
    this.vehicles,
    this.documents,
    this.bankDetails,
  });

  factory AccountData.fromJson(Map<String, dynamic> json) {
    return AccountData(
      personalInformation:
          json['personal_information'] != null
              ? PersonalInformation.fromJson(json['personal_information'])
              : null,
      currentResidence:
          json['current_residence'] != null
              ? CurrentResidence.fromJson(json['current_residence'])
              : null,
      sourceOfIncome: json['source_of_income'] ?? [],
      pets: json['pets'] ?? [],
      vehicles: json['vehicles'] ?? [],
      documents: json['documents'] ?? [],
      bankDetails:
          json['bank_details'] != null
              ? BankDetails.fromJson(json['bank_details'])
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'personal_information': personalInformation?.toJson(),
    'current_residence': currentResidence?.toJson(),
    'source_of_income': sourceOfIncome,
    'pets': pets,
    'vehicles': vehicles,
    'documents': documents,
    'bank_details': bankDetails?.toJson(),
  };
}

/// Personal Information
class PersonalInformation {
  final String? id;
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
  final String? createdAt;
  final String? updatedAt;

  PersonalInformation({
    this.id,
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
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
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
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

/// Current Residence
class CurrentResidence {
  final String? id;
  final String? tenantId;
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
  final num? paymentObligation;
  final int? bedroom;
  final int? bathroom;
  final String? createdAt;
  final String? updatedAt;

  CurrentResidence({
    this.id,
    this.tenantId,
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
    this.createdAt,
    this.updatedAt,
  });

  factory CurrentResidence.fromJson(Map<String, dynamic> json) {
    return CurrentResidence(
      id: json['id'] as String?,
      tenantId: json['tenant_id'] as String?,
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
      paymentObligation: json['payment_obligation'] as num?,
      bedroom: json['bedroom'] as int?,
      bathroom: json['bathroom'] as int?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'tenant_id': tenantId,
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
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

/// Bank Details (currently null in response, but model is ready)
class BankDetails {
  final String? accountNumber;
  final String? bankName;
  final String? ifscCode;

  BankDetails({this.accountNumber, this.bankName, this.ifscCode});

  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      accountNumber: json['account_number'] as String?,
      bankName: json['bank_name'] as String?,
      ifscCode: json['ifsc_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'account_number': accountNumber,
    'bank_name': bankName,
    'ifsc_code': ifscCode,
  };
}

/// Helper for parsing
AccountInfoResponse accountInfoResponseFromJson(String str) =>
    AccountInfoResponse.fromJson(json.decode(str));

String accountInfoResponseToJson(AccountInfoResponse data) =>
    json.encode(data.toJson());
