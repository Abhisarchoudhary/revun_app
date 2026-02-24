class PhoneHistoryModel {
  final String? currentPhone;
  final String? currentCountryCode;
  final List<PhoneHistoryItem> history;

  PhoneHistoryModel({this.currentPhone, this.currentCountryCode, this.history = const []});

  factory PhoneHistoryModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    if (data is! Map<String, dynamic>) return PhoneHistoryModel();
    final historyList = data['history'] as List<dynamic>?;
    return PhoneHistoryModel(
      currentPhone: data['current_phone'] as String?,
      currentCountryCode: data['current_country_code'] as String?,
      history:
          historyList != null
              ? historyList
                  .map(
                    (e) => PhoneHistoryItem.fromJson(e as Map<String, dynamic>),
                  )
                  .toList()
              : [],
    );
  }
}

class PhoneHistoryItem {
  final String? phone;
  final String? countryCode;
  final String? label;
  final String? date;

  PhoneHistoryItem({this.phone, this.countryCode, this.label, this.date});

  factory PhoneHistoryItem.fromJson(Map<String, dynamic> json) {
    return PhoneHistoryItem(
      phone: json['new_phone_number'] as String? ?? json['phone_number'] as String?,
      countryCode: json['country_code'] as String?,
      label: json['label'] as String?,
      date: json['changed_at'] as String?,
    );
  }
}
