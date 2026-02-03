class SendOTPModel {
  final String? countryCode;
  final String? countryISOCode;
  final String? phoneNumber;
  final String? email;
  final bool? checkExists;
  final String type;

  SendOTPModel({
    this.countryCode,
    this.countryISOCode,
    this.phoneNumber,
    this.email,
    this.checkExists,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {"type": type};
    if (checkExists != null) {
      json["check_exists"] = checkExists;
    }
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

    return json;
  }
}
