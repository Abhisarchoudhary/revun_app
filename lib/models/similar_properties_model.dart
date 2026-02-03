// To parse this JSON data, do
//
//     final similarPropertiesModel = similarPropertiesModelFromJson(jsonString);

import 'dart:convert';

import 'package:rypm_app/models/properties_list_model.dart';

SimilarPropertiesModel similarPropertiesModelFromJson(String str) => SimilarPropertiesModel.fromJson(json.decode(str));

String similarPropertiesModelToJson(SimilarPropertiesModel data) => json.encode(data.toJson());

class SimilarPropertiesModel {
  num? statusCode;
  bool? success;
  String? message;
  SimilarPropertiesData? data;

  SimilarPropertiesModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory SimilarPropertiesModel.fromJson(Map<String, dynamic> json) => SimilarPropertiesModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : SimilarPropertiesData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class SimilarPropertiesData {
  PropertiesListData? referenceProperty;
  List<PropertiesListData>? similarProperties;
  num? totalFound;
  SearchCriteria? searchCriteria;

  SimilarPropertiesData({
    this.referenceProperty,
    this.similarProperties,
    this.totalFound,
    this.searchCriteria,
  });

  factory SimilarPropertiesData.fromJson(Map<String, dynamic> json) => SimilarPropertiesData(
    referenceProperty: json["reference_property"] == null ? null : PropertiesListData.fromJson(json["reference_property"]),
    similarProperties: json["similar_properties"] == null ? [] : List<PropertiesListData>.from(json["similar_properties"]!.map((x) => PropertiesListData.fromJson(x))),
    totalFound: json["total_found"],
    searchCriteria: json["search_criteria"] == null ? null : SearchCriteria.fromJson(json["search_criteria"]),
  );

  Map<String, dynamic> toJson() => {
    "reference_property": referenceProperty?.toJson(),
    "similar_properties": similarProperties == null ? [] : List<dynamic>.from(similarProperties!.map((x) => x.toJson())),
    "total_found": totalFound,
    "search_criteria": searchCriteria?.toJson(),
  };
}

// class Property {
//   String? id;
//   String? propertyType;
//   num? price;
//   num? squareFeet;
//   String? bedrooms;
//   num? bathrooms;
//   String? latitude;
//   String? longitude;
//   String? city;
//   String? address;
//   dynamic thumbnailUrl;
//   num? parkingGarage;
//   num? similarityScore;
//   CommuteTimes? commuteTimes;
//
//   Property({
//     this.id,
//     this.propertyType,
//     this.price,
//     this.squareFeet,
//     this.bedrooms,
//     this.bathrooms,
//     this.latitude,
//     this.longitude,
//     this.city,
//     this.address,
//     this.thumbnailUrl,
//     this.parkingGarage,
//     this.similarityScore,
//     this.commuteTimes,
//   });
//
//   factory Property.fromJson(Map<String, dynamic> json) => Property(
//     id: json["id"],
//     propertyType: json["property_type"],
//     price: json["price"],
//     squareFeet: json["square_feet"],
//     bedrooms: json["bedrooms"],
//     bathrooms: json["bathrooms"],
//     latitude: json["latitude"],
//     longitude: json["longitude"],
//     city: json["city"],
//     address: json["address"],
//     thumbnailUrl: json["thumbnail_url"],
//     parkingGarage: json["parking_garage"],
//     similarityScore: json["similarity_score"],
//     commuteTimes: json["commute_times"] == null ? null : CommuteTimes.fromJson(json["commute_times"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "property_type": propertyType,
//     "price": price,
//     "square_feet": squareFeet,
//     "bedrooms": bedrooms,
//     "bathrooms": bathrooms,
//     "latitude": latitude,
//     "longitude": longitude,
//     "city": city,
//     "address": address,
//     "thumbnail_url": thumbnailUrl,
//     "parking_garage": parkingGarage,
//     "similarity_score": similarityScore,
//     "commute_times": commuteTimes?.toJson(),
//   };
// }
//
// class CommuteTimes {
//   num? walking;
//   num? driving;
//   num? transit;
//
//   CommuteTimes({
//     this.walking,
//     this.driving,
//     this.transit,
//   });
//
//   factory CommuteTimes.fromJson(Map<String, dynamic> json) => CommuteTimes(
//     walking: json["walking"],
//     driving: json["driving"],
//     transit: json["transit"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "walking": walking,
//     "driving": driving,
//     "transit": transit,
//   };
// }

class SearchCriteria {
  num? radiusKm;
  num? limit;

  SearchCriteria({
    this.radiusKm,
    this.limit,
  });

  factory SearchCriteria.fromJson(Map<String, dynamic> json) => SearchCriteria(
    radiusKm: json["radius_km"],
    limit: json["limit"],
  );

  Map<String, dynamic> toJson() => {
    "radius_km": radiusKm,
    "limit": limit,
  };
}
