// To parse this JSON data, do
//
//     final getAllLikedModel = getAllLikedModelFromJson(jsonString);

import 'dart:convert';

import 'package:rypm_app/models/properties_list_model.dart';

GetAllLikedModel getAllLikedModelFromJson(String str) => GetAllLikedModel.fromJson(json.decode(str));

String getAllLikedModelToJson(GetAllLikedModel data) => json.encode(data.toJson());

class GetAllLikedModel {
  int? statusCode;
  bool? success;
  String? message;
  GetAllLikesData? data;

  GetAllLikedModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory GetAllLikedModel.fromJson(Map<String, dynamic> json) => GetAllLikedModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : GetAllLikesData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class GetAllLikesData {
  String? id;
  List<PropertiesListData>? properties;
  int? totalCount;
  int? pageNumber;
  int? pageSize;

  GetAllLikesData({
    this.id,
    this.properties,
    this.totalCount,
    this.pageNumber,
    this.pageSize,
  });

  factory GetAllLikesData.fromJson(Map<String, dynamic> json) => GetAllLikesData(
    id: json["id"],
    properties: json["properties"] == null ? [] : List<PropertiesListData>.from(json["properties"]!.map((x) => PropertiesListData.fromJson(x))),
    totalCount: json["total_count"],
    pageNumber: json["page_number"],
    pageSize: json["page_size"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "properties": properties == null ? [] : List<dynamic>.from(properties!.map((x) => x.toJson())),
    "total_count": totalCount,
    "page_number": pageNumber,
    "page_size": pageSize,
  };
}
