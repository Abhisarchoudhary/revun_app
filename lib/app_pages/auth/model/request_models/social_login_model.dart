class SocialLoginModel {
  final String? provider;
  final String? providerId;
  final String? idToken;
  final String? accessToken;
  final String? deviceId;
  final String? deviceName;
  final String? deviceType;
  final String? role;

  SocialLoginModel({
    this.provider,
    this.providerId,
    this.idToken,
    this.accessToken,
    this.deviceId,
    this.deviceName,
    this.deviceType,
    this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      "provider": provider,
      "provider_id": providerId,
      "id_token": idToken,
      "access_token": accessToken,
      "device_id": deviceId,
      "device_name": deviceName,
      "device_type": deviceType,
      "role": role,
    };
  }
}
