class RecoveryPhoneStatusModel {
  final bool enabled;
  final String? recoveryPhoneNumber;
  final String? recoveryCountryCode;

  RecoveryPhoneStatusModel({
    this.enabled = false,
    this.recoveryPhoneNumber,
    this.recoveryCountryCode,
  });

  factory RecoveryPhoneStatusModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    if (data is! Map<String, dynamic>) return RecoveryPhoneStatusModel();
    return RecoveryPhoneStatusModel(
      enabled: data['recovery_phone_enabled'] as bool? ?? false,
      recoveryPhoneNumber: data['recovery_phone_number'] as String?,
      recoveryCountryCode: data['recovery_country_code'] as String?,
    );
  }
}
