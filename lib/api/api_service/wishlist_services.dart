import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/compare_properties_model.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/models/remove_wishlist_model.dart';
import 'package:revun/models/wishlist_details_model.dart';

import '../../models/all_likes_model.dart';
import '../../models/all_wishlist_model.dart';
import '../../models/liked_model.dart';
import '../../models/remove_liked_model.dart';

class WishlistServices {

  static Future<AllWishlistData?> createWishlist(Map<String, dynamic> postData) async {
    var data = await BaseService().post(ApiUrl.wishlistUrl,data: postData);
    if(data != null) {
      return AllWishlistData.fromJson(data["data"]);
    }
    return null;
  }

  static Future<RemoveWishlistModel?> deleteWishlist(Map<String, dynamic> postData) async {
    var data = await BaseService().delete(ApiUrl.wishlistUrl,data: postData);
    if(data != null) {
      return RemoveWishlistModel.fromJson(data);
    }
    return null;
  }

  static Future<LikedModel?> addToLiked(Map<String, dynamic> postData) async {
    var data = await BaseService().post(ApiUrl.addToLikedUrl,data: postData);
    if(data != null) {
      return LikedModel.fromJson(data);
    }
    return null;
  }

  static Future<LikedModel?> addToWishlist(Map<String, dynamic> postData,String wishlistId) async {
    String url = "${ApiUrl.wishlistUrl}/$wishlistId/items";

    print("url--$url");
    var data = await BaseService().post(url, data: postData);
    if(data != null) {
      return LikedModel.fromJson(data);
    }
    return null;
  }

  static Future<RemoveLikedModel?> removeFromLiked(Map<String, dynamic> postData) async {
    var data = await BaseService().delete(ApiUrl.removeFromLikedUrl,data: postData);
    if(data != null) {
      return RemoveLikedModel.fromJson(data);
    }
    return null;
  }

  static Future<GetAllLikedModel?> getAllLiked({int pageNumber = 1,int pageSize = 100, WishlistType? type}) async {
    final typeQuery = type != null ? "&type=${type.name}" : "";
    var data = await BaseService().get("${ApiUrl.getAllLikedUrl}?page_number=$pageNumber&page_size=$pageSize$typeQuery");
    if(data != null) {
      return GetAllLikedModel.fromJson(data);
    }
    return null;
  }

  static Future<GetAllWishlistModel?> getAllWishlist({WishlistType? type}) async {
    final url = type != null ? "${ApiUrl.wishlistUrl}?type=${type.name}" : ApiUrl.wishlistUrl;
    var data = await BaseService().get(url);
    if(data != null) {
      return GetAllWishlistModel.fromJson(data);
    }
    return null;
  }

  static Future<WishlistDetailsModel?> getWishlistDetails({required int pageNumber,int pageSize = 100, required String wishlistId, WishlistType? type}) async {
    String url = "${ApiUrl.wishlistUrl}/$wishlistId?page_number=$pageNumber&page_size=$pageSize";
    if (type != null) url = "$url&type=${type.name}";
    var data = await BaseService().get(url);
    if(data != null) {
      return WishlistDetailsModel.fromJson(data);
    }
    return null;
  }

  static Future<bool> renameWishList({required String wishlistId,required String name}) async {
    var data = await BaseService().put("${ApiUrl.wishlistUrl}/$wishlistId/name",data: {
      "name": name,
    },);
    if(data != null) {
      return true;
    }
    return false;
  }

 static Future<bool> moveWishList({required String fromWishlistId,required String toWishlistId,required List<String> propertyIds, WishlistType? type}) async {
    final Map<String, dynamic> body = {
      "from_wishlist_id": fromWishlistId,
      "to_wishlist_id": toWishlistId,
    };
    if (type != null) body["type"] = type.name;
    body[type == WishlistType.REEL ? "reel_ids" : "property_ids"] = propertyIds;
    var data = await BaseService().post(ApiUrl.moveWishlistUrl, data: body);
    if(data != null) {
      return true;
    }
    return false;
  }

 static Future<bool> deleteWishList({required List<String> propertyIds, required String wishlistId, WishlistType? type}) async {
    final Map<String, dynamic> body = {};
    if (type != null) body["type"] = type.name;
    body[type == WishlistType.REEL ? "reel_ids" : "property_ids"] = propertyIds;
    var data = await BaseService().delete("${ApiUrl.wishlistUrl}/$wishlistId/items", data: body);
    if(data != null) {
      return true;
    }
    return false;
  }

 static Future<List<ComparePropertiesData>> compareProperties({required List<String> propertyIds}) async {
    var data = await BaseService().post(ApiUrl.comparePropertyUrl,data: {
      "property_ids": propertyIds
    },);
    if(data != null) {
      return ComparePropertiesModel.fromJson(data).data ?? [];
    }
    return [];
  }

  // static Future<RegisterModel?> callUserRegister(Map<String, dynamic> postData) async {
  //   var data = await BaseService().postWithFormData(ApiUrl.userRegister, data: postData);
  //   if(data != null) {
  //     return RegisterModel.fromJson(data.details as Map<String, dynamic>);
  //   }
  //   return null;
  // }

  // static Future<PropertyDetailsModel?> getPropertyDetails({required String propertyId}) async {
  //   var data = await BaseService().get("${ApiUrl.propertyDetailsUrl}/5555e353-6b13-4103-a6c3-8794d9d9eb86");
  //   if(data != null) {
  //     return PropertyDetailsModel.fromJson(data);
  //   }
  //   return null;
  // }

}