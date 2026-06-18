import 'package:revun/models/properties_list_model.dart';
import 'package:revun/models/reels/reel.dart';

class WishlistDetailsModel {
  int? statusCode;
  bool? success;
  String? message;
  WishlistDetailsData? data;

  WishlistDetailsModel(
      {this.statusCode, this.success, this.message, this.data});

  WishlistDetailsModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new WishlistDetailsData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['statusCode'] = statusCode;
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }

  WishlistDetailsModel copyWith({
    int? statusCode,
    bool? success,
    String? message,
    WishlistDetailsData? data,
  }) {
    return WishlistDetailsModel(
      statusCode: statusCode ?? this.statusCode,
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}

class WishlistDetailsData {
  String? id;
  String? name;
  String? tenantId;
  String? createdAt;
  String? updatedAt;
  List<PropertiesListData>? properties;
  List<Reel>? reels;
  int? totalCount;
  int? pageNumber;
  int? pageSize;

  WishlistDetailsData(
      {this.id,
        this.name,
        this.tenantId,
        this.createdAt,
        this.updatedAt,
        this.properties,
        this.reels,
        this.totalCount,
        this.pageNumber,
        this.pageSize});

  WishlistDetailsData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    tenantId = json['tenant_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['properties'] != null) {
      properties = <PropertiesListData>[];
      json['properties'].forEach((v) {
        properties!.add(new PropertiesListData.fromJson(v));
      });
    }
    if (json['reels'] != null) {
      reels = <Reel>[];
      json['reels'].forEach((v) {
        reels!.add(Reel.fromJson(v));
      });
    }
    totalCount = json['total_count'];
    pageNumber = json['page_number'];
    pageSize = json['page_size'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
    data['tenant_id'] = tenantId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (properties != null) {
      data['properties'] = properties!.map((v) => v.toJson()).toList();
    }
    if (reels != null) {
      data['reels'] = reels!.map((v) => v.toJson()).toList();
    }
    data['total_count'] = totalCount;
    data['page_number'] = pageNumber;
    data['page_size'] = pageSize;
    return data;
  }

  WishlistDetailsData copyWith({
    String? id,
    String? name,
    String? tenantId,
    String? createdAt,
    String? updatedAt,
    List<PropertiesListData>? properties,
    List<Reel>? reels,
    int? totalCount,
    int? pageNumber,
    int? pageSize,
  }) {
    return WishlistDetailsData(
      id: id ?? this.id,
      name: name ?? this.name,
      tenantId: tenantId ?? this.tenantId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      properties: properties ?? this.properties,
      reels: reels ?? this.reels,
      totalCount: totalCount ?? this.totalCount,
      pageNumber: pageNumber ?? this.pageNumber,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}

// class PropertiesListData {
//   String? id;
//   String? address;
//   String? bedrooms;
//   num? bathrooms;
//   String? latitude;
//   String? longitude;
//   num? price;
//   dynamic thumbnailUrl;
//
//   PropertiesListData({
//         this.id,
//         this.address,
//         this.bedrooms,
//         this.bathrooms,
//         this.latitude,
//         this.longitude,
//         this.price,
//         this.thumbnailUrl,
//       });
//
//   PropertiesListData.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     address = json['address'];
//     bathrooms = json['bathrooms'];
//     bedrooms = json['bedrooms'];
//     latitude = json['latitude'];
//     longitude = json['longitude'];
//     price = json['price'];
//     thumbnailUrl = json['thumbnail_url'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['address'] = address;
//     data['bathrooms'] = bathrooms;
//     data['bedrooms'] = bedrooms;
//     data['latitude'] = latitude;
//     data['longitude'] = longitude;
//     data['price'] = price;
//     data['thumbnail_url'] = thumbnailUrl;
//     return data;
//   }
//
//   PropertiesListData copyWith({
//     String? id,
//     String? address,
//     String? bedrooms,
//     int? bathrooms,
//     String? latitude,
//     String? longitude,
//     int? price,
//     dynamic thumbnailUrl,
//   }) {
//     return PropertiesListData(
//       id: id ?? this.id,
//       address: address ?? this.address,
//       bedrooms: bedrooms ?? this.bedrooms,
//       bathrooms: bathrooms ?? this.bathrooms,
//       latitude: latitude ?? this.latitude,
//       longitude: longitude ?? this.longitude,
//       price: price ?? this.price,
//       thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
//     );
//   }
// }