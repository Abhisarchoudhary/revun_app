class ChatTokenResponseModel {
  final bool status;
  final String message;
  final int statusCode;
  final TokenData? tokenData;

  ChatTokenResponseModel({
    required this.status,
    required this.message,
    required this.statusCode,
    this.tokenData,
  });

  factory ChatTokenResponseModel.fromJson(Map<String, dynamic> json) {
    return ChatTokenResponseModel(
      status: json['success'],
      message: json['message'],
      statusCode: json['statusCode'],
      tokenData: json['data'] != null ? TokenData.fromJson(json['data']) : null,
    );
  }
}

class TokenData {
  final String token;
  final String userId;
  final DateTime expiresAt;
  final String apiKey;

  TokenData({
    required this.token,
    required this.userId,
    required this.expiresAt,
    required this.apiKey,
  });

  factory TokenData.fromJson(Map<String, dynamic> json) {
    return TokenData(
      token: json['token'],
      userId: json['userId'],
      expiresAt: DateTime.parse(json['expiresAt']),
      apiKey: json['apiKey'],
    );
  }
}
