class MagicLinkVerifyModel {
  final String? token;
  final String? deviceId;
  final String? deviceName;
  final String? deviceType;

  MagicLinkVerifyModel({
    this.token,
    this.deviceId,
    this.deviceName,
    this.deviceType,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (token != null && token!.isNotEmpty) {
      data['token'] = token;
    }
    if (deviceId != null && deviceId!.isNotEmpty) {
      data['device_id'] = deviceId;
    }
    if (deviceName != null && deviceName!.isNotEmpty) {
      data['device_name'] = deviceName;
    }
    if (deviceType != null && deviceType!.isNotEmpty) {
      data['device_type'] = deviceType;
    }
    return data;
  }
}
