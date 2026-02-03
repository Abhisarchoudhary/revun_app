class ToggleNotificationModel {
  int? statusCode;
  bool? status;
  String? message;
  ToggleNotificationData? data;

  ToggleNotificationModel(
      {this.statusCode, this.status, this.message, this.data});

  ToggleNotificationModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new ToggleNotificationData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['statusCode'] = this.statusCode;
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ToggleNotificationData {
  bool? notificationsEnabled;

  ToggleNotificationData({this.notificationsEnabled});

  ToggleNotificationData.fromJson(Map<String, dynamic> json) {
    notificationsEnabled = json['notifications_enabled'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['notifications_enabled'] = this.notificationsEnabled;
    return data;
  }
}
