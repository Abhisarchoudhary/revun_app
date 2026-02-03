// To parse this JSON data, do
//
//     final sourceOfIncomeModel = sourceOfIncomeModelFromJson(jsonString);

import 'dart:convert';

List<SourceOfIncomeModel> sourceOfIncomeModelFromJson(String str) => List<SourceOfIncomeModel>.from(json.decode(str).map((x) => SourceOfIncomeModel.fromJson(x)));

String sourceOfIncomeModelToJson(List<SourceOfIncomeModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class SourceOfIncomeModel {
  String? id;
  String? tenantId;
  String? sourceOfIncome;
  String? employer;
  String? managerName;
  String? managerPhoneNumber;
  String? countryCode;
  String? managerEmail;
  String? positionTitle;
  String? occupation;
  DateTime? startDate;
  num? monthlyIncome;
  String? serviceProvided;
  dynamic governmentProgram;
  dynamic schoolName;
  DateTime? createdAt;
  DateTime? updatedAt;

  SourceOfIncomeModel({
    this.id,
    this.tenantId,
    this.sourceOfIncome,
    this.employer,
    this.managerName,
    this.managerPhoneNumber,
    this.countryCode,
    this.managerEmail,
    this.positionTitle,
    this.occupation,
    this.startDate,
    this.monthlyIncome,
    this.serviceProvided,
    this.governmentProgram,
    this.schoolName,
    this.createdAt,
    this.updatedAt,
  });

  factory SourceOfIncomeModel.fromJson(Map<String, dynamic> json) => SourceOfIncomeModel(
    id: json["id"],
    tenantId: json["tenant_id"],
    sourceOfIncome: json["source_of_income"],
    employer: json["employer"],
    managerName: json["manager_name"],
    managerPhoneNumber: json["manager_phone_number"],
    countryCode: json["country_code"],
    managerEmail: json["manager_email"],
    positionTitle: json["position_title"],
    occupation: json["occupation"],
    startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
    monthlyIncome: json["monthly_income"],
    serviceProvided: json["service_provided"],
    governmentProgram: json["government_program"],
    schoolName: json["school_name"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "tenant_id": tenantId,
    "source_of_income": sourceOfIncome,
    "employer": employer,
    "manager_name": managerName,
    "manager_phone_number": managerPhoneNumber,
    "country_code": countryCode,
    "manager_email": managerEmail,
    "position_title": positionTitle,
    "occupation": occupation,
    "start_date": startDate?.toIso8601String(),
    "monthly_income": monthlyIncome,
    "service_provided": serviceProvided,
    "government_program": governmentProgram,
    "school_name": schoolName,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
