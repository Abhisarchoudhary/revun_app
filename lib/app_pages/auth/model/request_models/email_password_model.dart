class EmailPasswordModel {
  final String? email;
  final String? password;
  final String? deviceId;
  final String? deviceName;
  final String? deviceType;

  EmailPasswordModel({
    this.email,
    this.password,
    this.deviceId,
    this.deviceName,
    this.deviceType,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{
      'email': email,
      'password': password,
    };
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
