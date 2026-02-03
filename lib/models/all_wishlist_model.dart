import 'package:rypm_app/models/properties_list_model.dart';

class GetAllWishlistModel {
  int? statusCode;
  bool? success;
  String? message;
  List<AllWishlistData>? data;

  GetAllWishlistModel({this.statusCode, this.success, this.message, this.data});

  GetAllWishlistModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <AllWishlistData>[];
      json['data'].forEach((v) {
        data!.add(new AllWishlistData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['statusCode'] = this.statusCode;
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  GetAllWishlistModel copyWith({
    int? statusCode,
    bool? success,
    String? message,
    List<AllWishlistData>? data,
  }) {
    return GetAllWishlistModel(
      statusCode: statusCode ?? this.statusCode,
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}

class AllWishlistData {
  String? id;
  String? name;
  int? count;
  List<PropertiesListData>? properties;

  AllWishlistData({this.id, this.name, this.count, this.properties});

  AllWishlistData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    count = json['count'];
    if (json['properties'] != null) {
      properties = <PropertiesListData>[];
      json['properties'].forEach((v) {
        properties!.add(PropertiesListData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['count'] = this.count;
    if (this.properties != null) {
      data['properties'] = this.properties!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  AllWishlistData copyWith({
    String? id,
    String? name,
    int? count,
    List<PropertiesListData>? properties,
  }) {
    return AllWishlistData(
      id: id ?? this.id,
      name: name ?? this.name,
      count: count ?? this.count,
      properties: properties ?? this.properties,
    );
  }
}
