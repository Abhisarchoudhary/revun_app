// To parse this JSON data, do
//
//     final tourDetailsModel = tourDetailsModelFromJson(jsonString);

import 'dart:convert';

import 'package:revun/utils/constants.dart';

TourDetailsModel tourDetailsModelFromJson(String str) =>
    TourDetailsModel.fromJson(json.decode(str));

String tourDetailsModelToJson(TourDetailsModel data) =>
    json.encode(data.toJson());

class TourDetailsModel {
  int? statusCode;
  bool? success;
  String? message;
  TourDetailsData? data;

  TourDetailsModel({this.statusCode, this.success, this.message, this.data});

  factory TourDetailsModel.fromJson(
    Map<String, dynamic> json,
  ) => TourDetailsModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : TourDetailsData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class TourDetailsData {
  String? id;
  String? propertyId;
  String? tenantId;
  String? agentId;
  DateTime? date;
  DateTime? moveInDate;
  int? monthlyIncome;
  String? creditScore;
  String? sourceOfIncome;
  dynamic occupation;
  String? status;
  String? typeOfTour;
  DateTime? createdAt;
  DateTime? updatedAt;
  TourDetailProperty? property;
  Tenant? tenant;
  String? type;
  Agent? agent;

  String? verificationCode;
  bool? hasAgentArrived;

  PropertyScheduleStatus get propertyScheduleStatus {
    switch (status?.toLowerCase()) {
      case 'pending':
        // Check if date is in the past or less than 4 hours away
        if (date != null) {
          final DateTime now = DateTime.now();
          final Duration timeDifference = date!.difference(now);

          // If date is in the past or less than 4 hours from now
          if (timeDifference.isNegative || timeDifference.inHours < 4) {
            return PropertyScheduleStatus.cancelled;
          }
        }
        return PropertyScheduleStatus.pending;
      case 'confirmed':
        return PropertyScheduleStatus.confirmed;
      case 'started':
        return PropertyScheduleStatus.started;
      case 'completed':
        return PropertyScheduleStatus.completed;
      case 'cancelled':
        return PropertyScheduleStatus.cancelled;
      default:
        return PropertyScheduleStatus.pending;
    }
  }

  TourDetailsData({
    this.id,
    this.propertyId,
    this.tenantId,
    this.agentId,
    this.date,
    this.moveInDate,
    this.monthlyIncome,
    this.creditScore,
    this.sourceOfIncome,
    this.occupation,
    this.status,
    this.typeOfTour,
    this.createdAt,
    this.updatedAt,
    this.property,
    this.tenant,
    this.type,
    this.agent,
    this.verificationCode,
    this.hasAgentArrived,
  });

  factory TourDetailsData.fromJson(
    Map<String, dynamic> json,
  ) => TourDetailsData(
    id: json["id"],
    propertyId: json["property_id"],
    tenantId: json["tenant_id"],
    agentId: json["agent_id"],
    date: json["date"] == null ? null : DateTime.parse(json["date"]),
    moveInDate:
        json["move_in_date"] == null
            ? null
            : DateTime.parse(json["move_in_date"]),
    monthlyIncome: json["monthly_income"],
    creditScore: json["credit_score"],
    sourceOfIncome: json["source_of_income"],
    occupation: json["occupation"],
    status: json["status"],
    typeOfTour: json["type_of_tour"],
    createdAt:
        json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt:
        json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    property:
        json["property"] == null
            ? null
            : TourDetailProperty.fromJson(json["property"]),
    tenant: json["tenant"] == null ? null : Tenant.fromJson(json["tenant"]),
    type: json["type"],
    agent: json["agent"] == null ? null : Agent.fromJson(json["agent"]),
    verificationCode: json["verification_code"],
    hasAgentArrived: json["has_agent_arrived"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "property_id": propertyId,
    "tenant_id": tenantId,
    "agent_id": agentId,
    "date": date?.toIso8601String(),
    "move_in_date": moveInDate?.toIso8601String(),
    "monthly_income": monthlyIncome,
    "credit_score": creditScore,
    "source_of_income": sourceOfIncome,
    "occupation": occupation,
    "status": status,
    "type_of_tour": typeOfTour,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "property": property?.toJson(),
    "tenant": tenant?.toJson(),
    "type": type,
    "agent": agent?.toJson(),
    "verification_code": verificationCode,
    "has_agent_arrived": hasAgentArrived,
  };
}

class Agent {
  String? id;
  String? name;
  String? email;
  dynamic phoneNumber;
  String? profilePhoto;

  /// Agent avatar URL (API `image`).
  String? image;

  /// Whether the agent is verified (API `is_verified`). Drives the blue tick.
  bool? isVerified;

  Agent({
    this.id,
    this.name,
    this.email,
    this.phoneNumber,
    this.profilePhoto,
    this.image,
    this.isVerified,
  });

  factory Agent.fromJson(Map<String, dynamic> json) => Agent(
    id: json["id"],
    name: json["name"],
    email: json["email"],
    phoneNumber: json["phone_number"],
    profilePhoto: json["profile_photo"],
    image: json["image"],
    isVerified: json["is_verified"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "phone_number": phoneNumber,
    "profile_photo": profilePhoto,
    "image": image,
    "is_verified": isVerified,
  };
}

class TourDetailProperty {
  String? id;
  String? address;
  String? city;
  dynamic thumbnailUrl;
  String? latitude;
  String? longitude;

  TourDetailProperty({
    this.id,
    this.address,
    this.city,
    this.thumbnailUrl,
    this.latitude,
    this.longitude,
  });

  factory TourDetailProperty.fromJson(Map<String, dynamic> json) =>
      TourDetailProperty(
        id: json["id"],
        address: json["address"],
        city: json["city"],
        thumbnailUrl: json["thumbnail_url"],
        latitude: json["latitude"],
        longitude: json["longitude"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "address": address,
    "city": city,
    "thumbnail_url": thumbnailUrl,
    "latitude": latitude,
    "longitude": longitude,
  };
}

class Tenant {
  String? id;
  String? firstName;
  String? lastName;
  String? role;
  dynamic profilePhoto;
  String? email;
  String? phoneNumber;

  Tenant({
    this.id,
    this.firstName,
    this.lastName,
    this.role,
    this.profilePhoto,
    this.email,
    this.phoneNumber,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) => Tenant(
    id: json["id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    role: json["role"],
    profilePhoto: json["profile_photo"],
    email: json["email"],
    phoneNumber: json["phone_number"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "role": role,
    "profile_photo": profilePhoto,
    "email": email,
    "phone_number": phoneNumber,
  };
}
