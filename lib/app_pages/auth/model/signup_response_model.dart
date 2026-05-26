class SignUpResponseModel {
  int? statusCode;
  bool? status;
  String? message;
  Data? data;

  SignUpResponseModel({this.statusCode, this.status, this.message, this.data});

  SignUpResponseModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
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

class Data {
  String? accessToken;
  String? id;

  Data({this.accessToken, this.id});

  Data.fromJson(Map<String, dynamic> json) {
    accessToken = json['access_token'];
    id = (json['tenant_id'] ?? json['id'] ?? json['user_id'])?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['access_token'] = this.accessToken;
    if (this.id != null) data['id'] = this.id;
    return data;
  }
}
