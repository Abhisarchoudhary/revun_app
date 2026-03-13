import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:rypm_app/api/api_url.dart';
import 'package:rypm_app/api/base_service.dart';
import 'package:rypm_app/models/add_property/add_property_occupancy_request.dart';
import 'package:rypm_app/models/add_property/add_property_occupancy_response.dart';
import 'package:rypm_app/models/add_property/add_property_request.dart';
import 'package:rypm_app/models/add_property/add_tour_schedule_request.dart';
import 'package:rypm_app/models/occupants_list_model.dart';
import 'package:rypm_app/models/occupants_model.dart';
import 'package:rypm_app/models/properties_list_model.dart';
import 'package:rypm_app/models/property/similar_property_response.dart';
import 'package:rypm_app/models/property_details_model.dart';
import 'package:rypm_app/models/rental_preferences_model.dart';
import 'package:rypm_app/models/roommate_preferences_model.dart';
import 'package:rypm_app/models/similar_properties_model.dart';
import 'package:rypm_app/utils/constants.dart';

class PropertyServices {
  static Future<PropertiesListModel?> getPropertiesList({
    required int pageNumber,
    int pageSize = 50,
    String? searchText,
    String? bedroom,
    String? bathroom,
    RangeValues? currentRangeValues,
    String? parking,
    List<String>? propertyType,
    String? moveInDate,
    String? latitude,
    String? longitude,
    String? radius,
  }) async {
    String url = "${ApiUrl.propertiesUrl}?page=$pageNumber&limit=$pageSize";
    if (searchText != null && searchText.isNotEmpty) {
      url = "$url&search=$searchText";
    }
    if (token != null) {
      // if(bedroom != null && bedroom.isNotEmpty) {
      //   url = "$url&bedrooms=$bedroom";
      // }
      // if(bathroom != null && bathroom.isNotEmpty) {
      //   url = "$url&bathrooms=$bathroom";
      // }
      // if(currentRangeValues != null) {
      //   url = "$url&min_price=${currentRangeValues.start}&max_price=${currentRangeValues.end}";
      // }
      // if(parking != null && parking.isNotEmpty) {
      //   url = "$url&parking=$parking";
      // }
      // if(propertyType != null && propertyType.isNotEmpty) {
      //   url = "$url&property_type=$propertyType";
      // }
      // if(moveInDate != null && moveInDate.isNotEmpty) {
      //   url = "$url&move_in_date=$moveInDate";
      // }
    }
    if (latitude != null &&
        latitude.isNotEmpty &&
        longitude != null &&
        longitude.isNotEmpty) {
      url =
          "$url&latitude=$latitude&longitude=$longitude&radius=${radius ?? 150}";
    }
    // "bedrooms=2&bathrooms=1&min_price=1000&max_price=3000"
    var data = await BaseService().get(url);
    if (data != null) {
      if (PropertiesListModel.fromJson(data).data?.isNotEmpty == true) {
        staticPropertyID = PropertiesListModel.fromJson(data).data?.first.id;
      }
      return PropertiesListModel.fromJson(data);
    }
    return null;
  }

  static Future<PropertyDetailsModel?> getPropertyDetails({
    required String propertyId,
  }) async {
    var data = await BaseService().get(
      "${ApiUrl.propertyDetailsUrl}/$propertyId",
    );
    if (data != null) {
      return PropertyDetailsModel.fromJson(data);
    }
    return null;
  }

  static Future<SimilarPropertiesModel?> getSimilarProperties({
    required String propertyId,
  }) async {
    var data = await BaseService().get(
      "${ApiUrl.similarPropertiesUrl}?property_id=$propertyId",
    );
    if (data != null) {
      return SimilarPropertiesModel.fromJson(data);
    }
    return null;
  }

  static Future<RentalPreferencesModel?> setRentalPreferences({
    var bodyData,
  }) async {
    var data = await BaseService().post(
      ApiUrl.rentalPreferencesUrl,
      data: bodyData,
    );
    if (data != null) {
      return RentalPreferencesModel.fromJson(data);
    }
    return null;
  }

  static Future<RentalPreferencesModel?> getRentalPreferences() async {
    var data = await BaseService().get(ApiUrl.rentalPreferencesUrl);
    print("data?['data'] ===> ${data?['data']}");
    if (data?['data'] != null) {
      return RentalPreferencesModel.fromJson(data);
    }
    return null;
  }

  static Future<PropertyDetailsModel?> addToLike({
    required String propertyId,
  }) async {
    var data = await BaseService().get(
      "${ApiUrl.propertyDetailsUrl}/$propertyId",
    );
    if (data != null) {
      return PropertyDetailsModel.fromJson(data);
    }
    return null;
  }

  static Future<SimilarPropertiesResponse?> fetchSimilarProperties({
    required String propertyId,
  }) async {
    var data = await BaseService().get(
      "${ApiUrl.similarPropertiesUrl}?property_id=$propertyId",
    );
    if (data != null) {
      return SimilarPropertiesResponse.fromJson(data);
    }
    return null;
  }

  static Future<Map<String, dynamic>?> saveRoommatePreferences({
    required Map<String, dynamic> preferencesData,
  }) async {
    var data = await BaseService().post(
      ApiUrl.roommatePreferencesUrl,
      data: preferencesData,
    );
    return data;
  }

  /// Get roommate preferences
  static Future<RoommatePreferencesResponse?> getRoommatePreferences() async {
    try {
      print('🌐 Calling GET API: ${ApiUrl.roommatePreferencesUrl}');
      var data = await BaseService().get(ApiUrl.roommatePreferencesUrl);
      print('📦 Raw API data: $data');

      if (data != null) {
        final response = RoommatePreferencesResponse.fromJson(data);
        print('✅ Successfully parsed response: ${response.data.length} items');
        return response;
      }
      print('❌ API returned null data');
      return null;
    } catch (e) {
      print('💥 Error fetching roommate preferences: $e');
      return null;
    }
  }

  /// Save occupants information
  static Future<Map<String, dynamic>?> saveOccupantsInformation(
    OccupantsModel occupantsModel,
  ) async {
    try {
      var data = await BaseService().post(
        ApiUrl.occupantsUrl,
        data: occupantsModel.toJson(),
        isShowMessage: true,
      );
      return data;
    } catch (e) {
      print('Error saving occupants information: $e');
      return null;
    }
  }

  /// Get occupants list
  static Future<OccupantsListResponse?> getOccupantsList() async {
    try {
      var data = await BaseService().get(ApiUrl.occupantsUrl);
      if (data != null) {
        return OccupantsListResponse.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error getting occupants list: $e');
      return null;
    }
  }

  static Future<dynamic> addProperty({
    required AddPropertyRequest request,
  }) async {
    var data = await BaseService().post(
      ApiUrl.propertiesUrl,
      data: request.toJson(),
    );
    return data;
  }

  static Future<AddPropertyOccupancyResponse?> addPropertyOccupancy({
    required AddPropertyOccupancyRequest request,
  }) async {
    var data = await BaseService().post(
      ApiUrl.propertyOccupancyUrl,
      data: request.toJson(),
    );
    if (data == null) return null;
    return AddPropertyOccupancyResponse.fromJson(data);
  }

  static Future<dynamic> saveTourSchedule({
    required AddTourScheduleRequest request,
  }) async {
    var data = await BaseService().post(
      ApiUrl.tourScheduleAvailableDaysUrl,
      data: request.toJson(),
    );
    return data;
  }

  static Future<Map<String, dynamic>?> signDocument({
    required String propertyId,
    required String signatureData,
  }) async {
    var data = await BaseService().post(
      ApiUrl.signDocumentUrl,
      data: {
        "property_id": propertyId,
        "signature_data": signatureData,
        "document_type": "property_listing",
      },
    );
    return data;
  }

  static Future<Map<String, dynamic>?> uploadPropertyImages({
    required List<String> filePaths,
    required String propertyId,
    bool autoClassify = true,
  }) async {
    try {
      if (filePaths.isEmpty) return null;

      List<MultipartFile> files = [];
      for (var path in filePaths) {
        files.add(await MultipartFile.fromFile(path));
      }

      Map<String, dynamic> formDataMap = {
        'files': files,
        'property_id': propertyId,
        'auto_classify': autoClassify,
      };

      var data = await BaseService().postWithFormData(
        ApiUrl.propertyAttachmentsUploadBulkUrl,
        data: formDataMap,
        isShowMessage: true,
      );
      
      return data;
    } catch (e) {
      print('Error uploading property images: $e');
      return null;
    }
  }
}
