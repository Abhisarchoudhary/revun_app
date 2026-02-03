// To parse this JSON data, do
//
//     final comparePropertiesModel = comparePropertiesModelFromJson(jsonString);

import 'dart:convert';

import 'package:rypm_app/models/property_details_model.dart';

ComparePropertiesModel comparePropertiesModelFromJson(String str) => ComparePropertiesModel.fromJson(json.decode(str));

String comparePropertiesModelToJson(ComparePropertiesModel data) => json.encode(data.toJson());

class ComparePropertiesModel {
  int? statusCode;
  bool? success;
  String? message;
  List<ComparePropertiesData>? data;

  ComparePropertiesModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory ComparePropertiesModel.fromJson(Map<String, dynamic> json) => ComparePropertiesModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? [] : List<ComparePropertiesData>.from(json["data"]!.map((x) => ComparePropertiesData.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class ComparePropertiesData {
  String? id;
  String? ownerId;
  String? zcrmId;
  String? territoryId;
  String? propertyType;
  String? houseType;
  String? address;
  String? streetAddress;
  String? city;
  String? province;
  String? postalCode;
  String? country;
  String? latitude;
  String? longitude;
  DateTime? availableDate;
  String? bedrooms;
  num? bathrooms;
  num? parkingGarage;
  num? lockerStorage;
  num? squareFeet;
  String? propertyCondition;
  dynamic description;
  num? price;
  dynamic thumbnailUrl;
  String? currency;
  String? propertyStatus;
  dynamic propertyAssessmentSetting;
  String? tourSetting;
  dynamic imageSetting;
  DateTime? createdAt;
  DateTime? updatedAt;
  PropertyDetails2? propertyDetails2;

  ComparePropertiesData({
    this.id,
    this.ownerId,
    this.zcrmId,
    this.territoryId,
    this.propertyType,
    this.houseType,
    this.address,
    this.streetAddress,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    this.latitude,
    this.longitude,
    this.availableDate,
    this.bedrooms,
    this.bathrooms,
    this.parkingGarage,
    this.lockerStorage,
    this.squareFeet,
    this.propertyCondition,
    this.description,
    this.price,
    this.thumbnailUrl,
    this.currency,
    this.propertyStatus,
    this.propertyAssessmentSetting,
    this.tourSetting,
    this.imageSetting,
    this.createdAt,
    this.updatedAt,
    this.propertyDetails2,
  });

  factory ComparePropertiesData.fromJson(Map<String, dynamic> json) => ComparePropertiesData(
    id: json["id"],
    ownerId: json["owner_id"],
    zcrmId: json["zcrm_id"],
    territoryId: json["territory_id"],
    propertyType: json["property_type"],
    houseType: json["house_type"],
    address: json["address"],
    streetAddress: json["street_address"],
    city: json["city"],
    province: json["province"],
    postalCode: json["postal_code"],
    country: json["country"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    availableDate: json["available_date"] == null ? null : DateTime.parse(json["available_date"]),
    bedrooms: json["bedrooms"],
    bathrooms: json["bathrooms"],
    parkingGarage: json["parking_garage"],
    lockerStorage: json["locker_storage"],
    squareFeet: json["square_feet"],
    propertyCondition: json["property_condition"],
    description: json["description"],
    price: json["price"],
    thumbnailUrl: json["thumbnail_url"],
    currency: json["currency"],
    propertyStatus: json["property_status"],
    propertyAssessmentSetting: json["property_assessment_setting"],
    tourSetting: json["tour_setting"],
    imageSetting: json["image_setting"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    propertyDetails2: json["property_details2"] == null ? null : PropertyDetails2.fromJson(json["property_details2"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "owner_id": ownerId,
    "zcrm_id": zcrmId,
    "territory_id": territoryId,
    "property_type": propertyType,
    "house_type": houseType,
    "address": address,
    "street_address": streetAddress,
    "city": city,
    "province": province,
    "postal_code": postalCode,
    "country": country,
    "latitude": latitude,
    "longitude": longitude,
    "available_date": availableDate?.toIso8601String(),
    "bedrooms": bedrooms,
    "bathrooms": bathrooms,
    "parking_garage": parkingGarage,
    "locker_storage": lockerStorage,
    "square_feet": squareFeet,
    "property_condition": propertyCondition,
    "description": description,
    "price": price,
    "thumbnail_url": thumbnailUrl,
    "currency": currency,
    "property_status": propertyStatus,
    "property_assessment_setting": propertyAssessmentSetting,
    "tour_setting": tourSetting,
    "image_setting": imageSetting,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "property_details2": propertyDetails2?.toJson(),
  };
}
