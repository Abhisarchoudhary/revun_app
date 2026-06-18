class LikedModel {
  int? statusCode;
  bool? success;
  String? message;
  Data? data;

  LikedModel({this.statusCode, this.success, this.message, this.data});

  LikedModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['statusCode'] = this.statusCode;
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? id;
  String? tenantId;
  List<String>? propertyIds;
  List<String>? reelsIds;

  Data({this.id, this.tenantId, this.propertyIds});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    tenantId = json['tenant_id'];
    propertyIds = json['property_ids']?.cast<String>();
    reelsIds = json['reels_ids']?.cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['tenant_id'] = this.tenantId;
    data['property_ids'] = this.propertyIds;
    data['reels_ids'] = this.reelsIds;
    return data;
  }
}
