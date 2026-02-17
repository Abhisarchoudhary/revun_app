class EmailHistoryModel {
  final String? currentEmail;
  final List<EmailHistoryItem> history;

  EmailHistoryModel({this.currentEmail, this.history = const []});

  factory EmailHistoryModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data == null) return EmailHistoryModel();
    final historyList = data['history'] as List<dynamic>?;
    return EmailHistoryModel(
      currentEmail: data['current_email'] as String?,
      history:
          historyList != null
              ? historyList
                  .map(
                    (e) => EmailHistoryItem.fromJson(e as Map<String, dynamic>),
                  )
                  .toList()
              : [],
    );
  }
}

class EmailHistoryItem {
  final String? email;
  final String? label;
  final String? date;

  EmailHistoryItem({this.email, this.label, this.date});

  factory EmailHistoryItem.fromJson(Map<String, dynamic> json) {
    return EmailHistoryItem(
      email: json['new_email'] as String?,
      label: json['label'] as String?,
      date: json['changed_at'] as String?,
    );
  }
}
