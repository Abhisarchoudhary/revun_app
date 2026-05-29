class SignUpModel {
  String? firstName;
  String? lastName;
  String? email;
  String? countryCode;
  String? countryISOCode; // Added for country ISO code
  String? phoneNumber;
  String? platform;
  String? deviceToken;
  String? authType;
  bool? termsAccepted;
  String? preferredLanguage;

  SignUpModel({
    this.firstName,
    this.lastName,
    this.email,
    this.countryCode,
    this.countryISOCode, // Initialize country ISO code
    this.phoneNumber,
    this.platform,
    this.authType,
    this.deviceToken,
    this.termsAccepted,
    this.preferredLanguage,
  });

  SignUpModel.fromJson(Map<String, dynamic> json) {
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    countryCode = json['country_code'];
    countryISOCode = json['country_iso_code']; // Parse country ISO code
    phoneNumber = json['phone_number'];
    platform = json['platform'];
    deviceToken = json['device_token'];
    authType = json['auth_type'];
    termsAccepted = json['terms_accepted'];
    preferredLanguage = json['preferred_language'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    if (email != null && email!.isNotEmpty) {
      data['email'] = email;
    }
    data['country_code'] = countryCode;
    if (countryISOCode != null) {
      data['country_iso_code'] = countryISOCode; // Include country ISO code
    }
    data['phone_number'] = phoneNumber;
    data['platform'] = platform;
    data['device_token'] = deviceToken;
    if (authType != null && authType!.isNotEmpty) {
      data['auth_type'] = authType;
    }
    if (termsAccepted != null) {
      data['terms_accepted'] = termsAccepted;
    }
    if (preferredLanguage != null) {
      data['preferred_language'] = preferredLanguage;
    }
    return data;
  }
}
