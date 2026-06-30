import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/models/account_details/account_information_model.dart';
import 'package:revun/models/account_details/current_residence_model.dart';
import 'package:revun/models/account_details/personal_information_step1_model.dart';
import 'package:revun/models/account_details/personal_information_step2_model.dart';
import 'package:revun/models/all_account_detail_model.dart';
import 'package:revun/utils/constants.dart';

import '../../models/account_details/bank_details_model.dart';
import '../../models/account_details/emergency_contact_model.dart';
import '../../models/account_details/pets_model.dart';
import '../../models/account_details/refereance_model.dart';
import '../../models/account_details/vehicle_model.dart';

class AccountDetailsService {
  /// Generic helper for POSTs to `/api/v2/account-information` used by the
  /// resume signup flow. Pass the full request body (must include `type` and
  /// `data`). Returns the raw decoded JSON map.
  static Future<Map<String, dynamic>?> postAccountInfo(
    Map<String, dynamic> body, {
    bool isShowMessage = true,
  }) async {
    try {
      return await BaseService().post(
        ApiUrl.getAccountDetails,
        data: body,
        isShowMessage: isShowMessage,
      );
    } catch (e) {
      log('Error posting account-information: $e');
      return null;
    }
  }

  static Future<GetAllAccountDeatils?> getAccountDetails(
    PersonalInformationStep1Model model,
  ) async {
    var data = await BaseService().post(
      ApiUrl.getAccountDetails,
      data: model.toJson(),
    );
    if (data != null) {
      return GetAllAccountDeatils.fromJson(data);
    }
    return null;
  }

  /// Save personal information step 2 data
  static Future<Map<String, dynamic>?> savePersonalInformationStep2(
    PersonalInformationStep2Model model,
  ) async {
    try {
      var data = await BaseService().post(
        ApiUrl.getAccountDetails,
        data: model.toJson(),
        isShowMessage: true,
      );

      if (data != null) {
        return data;
      }
      return null;
    } catch (e) {
      print('Error saving personal information step 2: $e');
      return null;
    }
  }

  /// Save current residence data
  static Future<Map<String, dynamic>?> saveCurrentResidence(
    CurrentResidenceModel model,
  ) async {
    try {
      var data = await BaseService().post(
        ApiUrl.getAccountDetails,
        data: model.toJson(),
        isShowMessage: true,
      );

      if (data != null) {
        return data;
      }
      return null;
    } catch (e) {
      print('Error saving current residence: $e');
      return null;
    }
  }

  /// Update an existing current residence — same `/account-information` endpoint
  /// as create, but PUT. The model's `data[].id` tells the backend which record
  /// to edit instead of inserting a new one.
  static Future<Map<String, dynamic>?> updateCurrentResidence(
    CurrentResidenceModel model,
  ) async {
    try {
      var data = await BaseService().put(
        ApiUrl.getAccountDetails,
        data: model.toJson(),
        isShowMessage: true,
      );

      if (data != null) {
        return data;
      }
      return null;
    } catch (e) {
      print('Error updating current residence: $e');
      return null;
    }
  }

  /// Load dropdown options for credit score
  static Future<List<String>?> getCreditScoreOptions() async {
    try {
      // For now, return the static list. In the future, this can be replaced with an API call
      return [
        '350 - 399',
        '400 - 449',
        '450 - 499',
        '500 - 549',
        '550 - 599',
        '600 - 649',
        '650 - 699',
        '700 - 749',
        '750 - 799',
        '800+',
      ];
    } catch (e) {
      print('Error loading credit score options: $e');
      return null;
    }
  }

  /// Get account information progress.
  /// Pass [tenantId] to fetch a specific tenant's account information
  /// (`GET /account-information?tenant_id=<id>`).
  static Future<AccountInfoResponse?> getAccountInformation({
    String? tenantId,
  }) async {
    try {
      var data = await BaseService().get(
        ApiUrl.getAccountDetails,
        queryParameters: tenantId != null ? {'tenant_id': tenantId} : null,
      );
      log('Account information data: $data');

      if (data != null) {
        return AccountInfoResponse.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error getting account information: $e');
      return null;
    }
  }

  /// Best-effort refresh of the global [isUserFaceVerified] from the API.
  ///
  /// The bearer token identifies the user, so no tenant id is needed. Mirrors
  /// the invite-tenant rule: only ever UPGRADE the flag to `true` — never let an
  /// API `false` downgrade a locally-verified user. Skips the network call when
  /// logged out or already verified locally. Returns the resulting flag value.
  /// Never throws — callers can await it inline without guarding.
  static Future<bool> syncFaceVerificationStatus() async {
    if (token == null || token!.isEmpty) return isUserFaceVerified;
    if (isUserFaceVerified) return true;
    try {
      final response = await getAccountInformation();
      if (response?.isVerified == true) {
        isUserFaceVerified = true;
        await PreferencesManager.setBool(
          PreferencesKeys.isUserFaceVerified,
          true,
        );
      }
    } catch (_) {
      // Keep the existing value on any failure.
    }
    return isUserFaceVerified;
  }

  static Future<GetAllAccountDeatils?> saveReferenceDetails(
    ReferenceModel model,
  ) async {
    var data = await BaseService().post(
      ApiUrl.getAccountDetails,
      data: model.toJson(),
    );

    if (data != null) {
      return GetAllAccountDeatils.fromJson(data);
    }
    return null;
  }

  static Future<GetAllAccountDeatils?> saveEmergencyContactDetails(
    EmergencyContactModel model,
  ) async {
    var data = await BaseService().post(
      ApiUrl.getAccountDetails,
      data: model.toJson(),
    );

    if (data != null) {
      return GetAllAccountDeatils.fromJson(data);
    }
    return null;
  }

  static Future<dynamic> saveBankDetails(BankDetailsModel model) async {
    final data = await BaseService().post(
      ApiUrl.getAccountDetails,
      data: model.toJson(),
    );
    if (data != null) {
      return data; // you can wrap in response model if needed
    }
    return null;
  }

  static Future<Map<String, dynamic>?> savePets(PetsModel model) async {
    try {
      final data = await BaseService().post(
        ApiUrl.getAccountDetails, // same endpoint: /api/v2/account-information
        data: model.toJson(),
        isShowMessage: true,
      );

      if (data != null) {
        return data;
      }
      return null;
    } catch (e) {
      log("Error saving pets: $e");
      return null;
    }
  }

  /// Save source of income
  static Future<Map<String, dynamic>?> saveSourceOfIncome(
    List<Map<String, dynamic>> saveData,
  ) async {
    try {
      final data = await BaseService().post(
        ApiUrl.getAccountDetails, // same endpoint: /api/v2/account-information
        data: {"type": "SOURCE_OF_INCOME", "data": saveData},
        isShowMessage: true,
      );

      if (data != null) {
        return data;
      }
      return null;
    } catch (e) {
      log("Error saving pets: $e");
      return null;
    }
  }

  /// Save roommate personal information data

  static Future<Map<String, dynamic>?> saveVehicles(VehiclesModel model) async {
    try {
      final data = await BaseService().post(
        ApiUrl.getAccountDetails, // /api/v2/account-information
        data: model.toJson(),
        isShowMessage: true,
      );

      if (data != null) {
        return data;
      }
      return null;
    } catch (e) {
      log("Error saving vehicles: $e");
      return null;
    }
  }

  static Future<Map<String, dynamic>?> uploadIntroductoryVideo(
    File videoFile, {
    String name = 'Introductory Video',
  }) async {
    // Backend expects the multipart field name 'file' plus a text 'name' field.
    // Use a clean, short filename — the raw image_picker temp name is very long
    // and can break server-side file handling.
    final formData = {
      'file': await MultipartFile.fromFile(
        videoFile.path,
        filename: 'introductory_video.mp4',
        contentType: DioMediaType('video', 'mp4'),
      ),
      'name': name,
    };

    return await BaseService().postWithFormData(
      ApiUrl.introductoryVideo,
      data: formData,
    );
  }

  /// Uploads a pet's photo to the dedicated pets endpoint. The backend ties the
  /// image to the pet via the multipart 'pet_id' field (the saved pet's id).
  static Future<Map<String, dynamic>?> uploadPetImage({
    required String petId,
    required String filePath,
  }) async {
    try {
      final Map<String, dynamic> dataMap = {
        'pet_id': petId,
        'file': await MultipartFile.fromFile(
          filePath,
          filename: filePath.split('/').last,
        ),
      };

      return await BaseService().postWithFormData(
        ApiUrl.uploadPetImage,
        data: dataMap,
      );
    } catch (e) {
      print('Error uploading pet image: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> uploadGovernmentDocuments({
    required String filePath,
    required String type,
    required String subType,
  }) async {
    try {
      final Map<String, dynamic> dataMap = {
        'type': type,
        'sub_type': subType,
        'file': await MultipartFile.fromFile(
          filePath,
          filename: filePath.split('/').last,
        ),
      };

      print(
        'Uploading: type=$type, sub_type=$subType, file=${filePath.split('/').last}',
      );

      // Make API call using your existing BaseService
      return await BaseService().postWithFormData(
        ApiUrl.uploadDocuments,
        data: dataMap,
      );
    } catch (e) {
      print('Error uploading document: $e');
      return null;
    }
  }
}
