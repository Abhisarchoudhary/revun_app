class PhoneHistoryModel {
  final String? currentPhone;
  final List<PhoneHistoryItem> history;

  PhoneHistoryModel({this.currentPhone, this.history = const []});

  factory PhoneHistoryModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    if (data is! Map<String, dynamic>) return PhoneHistoryModel();
    final historyList = data['history'] as List<dynamic>?;
    return PhoneHistoryModel(
      currentPhone: data['current_phone'] as String?,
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
  final String? label;
  final String? date;

  PhoneHistoryItem({this.phone, this.label, this.date});

  factory PhoneHistoryItem.fromJson(Map<String, dynamic> json) {
    return PhoneHistoryItem(
      phone: json['new_phone'] as String? ?? json['phone_number'] as String?,
      label: json['label'] as String?,
      date: json['changed_at'] as String?,
    );
  }
}
