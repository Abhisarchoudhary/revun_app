class VerifyOTPModel {
  final String? countryCode;
  final String? countryISOCode;
  final String? phoneNumber;
  final String? email;
  final String type;
  final String? otp;
  final String? deviceId;
  final String? deviceName;
  final String? deviceType;
  final String? role;

  VerifyOTPModel({
    this.countryCode,
    this.countryISOCode,
    this.phoneNumber,
    this.email,
    this.otp,
    required this.type,
    this.deviceId,
    this.deviceName,
    this.deviceType,
    this.role,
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
    if (deviceId != null && deviceId!.isNotEmpty) {
      json["device_id"] = deviceId;
    }
    if (deviceName != null && deviceName!.isNotEmpty) {
      json["device_name"] = deviceName;
    }
    if (deviceType != null && deviceType!.isNotEmpty) {
      json["device_type"] = deviceType;
    }
    if (role != null && role!.isNotEmpty) {
      json["role"] = role;
    }
    return json;
  }
}
