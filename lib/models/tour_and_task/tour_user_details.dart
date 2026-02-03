class TourUserDataResponse {
  int? statusCode;
  bool? success;
  String? message;
  TourUserData? data;

  TourUserDataResponse({this.statusCode, this.success, this.message, this.data});

  factory TourUserDataResponse.fromJson(Map<String, dynamic> json) =>
      TourUserDataResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : TourUserData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class TourUserData {
  String? creditScore;
  int? monthlyIncome;
  String? sourceOfIncome;
  String? occupation;
  DateTime? moveInDate;

  TourUserData({
    this.creditScore,
    this.monthlyIncome,
    this.sourceOfIncome,
    this.occupation,
    this.moveInDate,
  });

  factory TourUserData.fromJson(Map<String, dynamic> json) => TourUserData(
    creditScore: json["credit_score"],
    monthlyIncome: json["monthly_income"],
    sourceOfIncome: json["source_of_income"],
    occupation: json["occupation"],
    moveInDate:
        json["move_in_date"] == null
            ? null
            : DateTime.parse(json["move_in_date"]),
  );

  Map<String, dynamic> toJson() => {
    "credit_score": creditScore,
    "monthly_income": monthlyIncome,
    "source_of_income": sourceOfIncome,
    "occupation": occupation,
    "move_in_date": moveInDate?.toIso8601String(),
  };
}
