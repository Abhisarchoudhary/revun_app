class AuthDataResponseModel {
  int? statusCode;
  bool? status;
  String? message;
  AuthDataResponseData? data;

  AuthDataResponseModel({
    this.statusCode,
    this.status,
    this.message,
    this.data,
  });

  AuthDataResponseModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    status = json['status'];
    message = json['message'];
    data =
        json['data'] != null
            ? AuthDataResponseData.fromJson(json['data'])
            : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class AuthDataResponseData {
  String? accessToken;
  bool? isNewTenant;
  bool? isOnBoardingCompleted;

  AuthDataResponseData({
    this.accessToken,
    this.isNewTenant,
    this.isOnBoardingCompleted,
  });

  AuthDataResponseData.fromJson(Map<String, dynamic> json) {
    accessToken = json['access_token'];
    isNewTenant = json['is_new_tenant'];
    isOnBoardingCompleted = json['is_onboarding_completed'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['access_token'] = accessToken;
    data['is_new_tenant'] = isNewTenant;
    data['is_onBoarding_completed'] = isOnBoardingCompleted;
    return data;
  }
}
