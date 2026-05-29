class CreateUserResponseModel {
  int? statusCode;
  bool? status;
  bool? success;
  String? message;
  CreateUserData? data;

  CreateUserResponseModel({
    this.statusCode,
    this.status,
    this.success,
    this.message,
    this.data,
  });

  CreateUserResponseModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    status = json['status'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null
        ? CreateUserData.fromJson(json['data'])
        : null;
  }
}

class CreateUserData {
  String? accessToken;
  CreateUserTenant? tenant;

  CreateUserData({this.accessToken, this.tenant});

  CreateUserData.fromJson(Map<String, dynamic> json) {
    accessToken = json['access_token'];
    tenant = json['tenant'] != null
        ? CreateUserTenant.fromJson(json['tenant'])
        : null;
  }
}

class CreateUserTenant {
  String? id;
  String? firstName;
  String? lastName;
  String? countryCode;
  String? countryISOCode;
  String? email;
  String? phoneNumber;
  String? type;
  String? role;
  bool? isEmailVerified;
  bool? isPhoneVerified;
  bool? notificationsEnabled;
  bool? termsAccepted;
  String? preferredLanguage;
  String? createdAt;
  String? updatedAt;

  CreateUserTenant({
    this.id,
    this.firstName,
    this.lastName,
    this.countryCode,
    this.countryISOCode,
    this.email,
    this.phoneNumber,
    this.type,
    this.role,
    this.isEmailVerified,
    this.isPhoneVerified,
    this.notificationsEnabled,
    this.termsAccepted,
    this.preferredLanguage,
    this.createdAt,
    this.updatedAt,
  });

  CreateUserTenant.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    firstName = json['first_name'];
    lastName = json['last_name'];
    countryCode = json['country_code'];
    countryISOCode = json['country_iso_code'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    type = json['type'];
    role = json['role'];
    isEmailVerified = json['is_email_verified'];
    isPhoneVerified = json['is_phone_verified'];
    notificationsEnabled = json['notifications_enabled'];
    termsAccepted = json['terms_accepted'];
    preferredLanguage = json['preferred_language'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}
