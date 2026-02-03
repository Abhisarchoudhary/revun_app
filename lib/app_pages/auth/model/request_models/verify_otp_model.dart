class VerifyOTPModel {
  final String? countryCode;
  final String? countryISOCode;
  final String? phoneNumber;
  final String? email;
  final String type;
  final String? otp;

  VerifyOTPModel({
    this.countryCode,
    this.countryISOCode,
    this.phoneNumber,
    this.email,
    this.otp,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {"type": type};

    if (countryCode != null && countryCode!.isNotEmpty) {
      json["country_code"] = countryCode;
    }
    if (countryISOCode != null && countryISOCode!.isNotEmpty) {
      json["country_iso_code"] = countryISOCode;
    }
    if (phoneNumber != null && phoneNumber!.isNotEmpty) {
      json["phone_number"] = phoneNumber;
    }
    if (email != null && email!.isNotEmpty) {
      json["email"] = email;
    }
    json["otp"] = otp;
    return json;
  }
}
