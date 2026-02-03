class SendOtpResponseDataModel {
  final bool status;
  final String message;
  final int statusCode;


  SendOtpResponseDataModel({
    required this.status,
    required this.message,
    required this.statusCode,
  });

  factory SendOtpResponseDataModel.fromJson(Map<String, dynamic> json) {
    return SendOtpResponseDataModel(
      status: json['status'],
      message: json['message'],
      statusCode: json['statusCode'],
      // videoToken: VideoToken.fromJson(json['videoToken']),
    );
  }
}

