class RemoveWishlistModel {
  int? statusCode;
  int? deletedCount;
  bool? success;
  String? message;

  RemoveWishlistModel({this.statusCode, this.success, this.message,this.deletedCount});

  RemoveWishlistModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    deletedCount = json['deleted_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['success'] = success;
    data['message'] = message;
    data['deleted_count'] = deletedCount;
    return data;
  }
}
