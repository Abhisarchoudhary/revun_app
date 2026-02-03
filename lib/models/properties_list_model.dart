// To parse this JSON data, do
//
//     final propertiesListModel = propertiesListModelFromJson(jsonString);

import 'dart:convert';

import 'package:rypm_app/utils/constants.dart';

PropertiesListModel propertiesListModelFromJson(String str) => PropertiesListModel.fromJson(json.decode(str));

String propertiesListModelToJson(PropertiesListModel data) => json.encode(data.toJson());

class PropertiesListModel {
  int? statusCode;
  bool? success;
  String? message;
  List<PropertiesListData>? data;
  int? totalCount;
  int? pageNumber;
  int? pageSize;

  PropertiesListModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
    this.totalCount,
    this.pageNumber,
    this.pageSize,
  });

  factory PropertiesListModel.fromJson(Map<String, dynamic> json) => PropertiesListModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? [] : List<PropertiesListData>.from(json["data"]!.map((x) => PropertiesListData.fromJson(x))),
    totalCount: json["total_count"],
    pageNumber: json["page_number"],
    pageSize: json["page_size"],
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    "total_count": totalCount,
    "page_number": pageNumber,
    "page_size": pageSize,
  };
}

class PropertiesListData {
  String? id;
  String? address;
  String? bedrooms;
  String? bathrooms;
  DateTime? updatedAt;
  String? latitude;
  String? longitude;
  num? price;
  dynamic thumbnailUrl;
  String? propertyType;
  String? city;
  String? province;
  String? postalCode;
  int? parkingGarage;
  int? squareFeet;
  String? propertyCondition;
  DateTime? availableDate;
  String? propertyStatus;
  bool? liked;
  bool? isNewProperty;

  PropertiesListData({
    this.id,
    this.address,
    this.bedrooms,
    this.bathrooms,
    this.updatedAt,
    this.latitude,
    this.longitude,
    this.price,
    this.thumbnailUrl,
    this.propertyType,
    this.city,
    this.province,
    this.postalCode,
    this.parkingGarage,
    this.squareFeet,
    this.propertyCondition,
    this.availableDate,
    this.propertyStatus,
    this.liked,
    this.isNewProperty,
  });

  factory PropertiesListData.fromJson(Map<String, dynamic> json) => PropertiesListData(
    id: json["id"],
    address: json["address"],
    bedrooms: json["bedrooms"],
    bathrooms: json["bathrooms"].toString(),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    latitude: json["latitude"],
    longitude: json["longitude"],
    price: json["price"]??0,
    // thumbnailUrl: tempImage[getRandomBedUpTo3()],
    thumbnailUrl: json["thumbnail_url"],
    propertyType: json["property_type"],
    city: json["city"],
    province: json["province"],
    postalCode: json["postal_code"],
    parkingGarage: json["parking_garage"],
    squareFeet: json["square_feet"],
    propertyCondition: json["property_condition"],
    availableDate: json["available_date"] == null ? null : DateTime.parse(json["available_date"]),
    propertyStatus: json["property_status"],
    liked: json["liked"],
    isNewProperty: json["is_new_property"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "address": address,
    "bedrooms": bedrooms,
    "bathrooms": bathrooms,
    "updated_at": updatedAt?.toIso8601String(),
    "latitude": latitude,
    "longitude": longitude,
    "price": price,
    "thumbnail_url": thumbnailUrl,
    "property_type": propertyType,
    "city": city,
    "province": province,
    "postal_code": postalCode,
    "parking_garage": parkingGarage,
    "square_feet": squareFeet,
    "property_condition": propertyCondition,
    "available_date": availableDate?.toIso8601String(),
    "property_status": propertyStatus,
    "liked": liked,
    "is_new_property": isNewProperty,
  };
}
