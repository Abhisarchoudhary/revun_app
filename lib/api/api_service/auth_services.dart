import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:revun/models/me_model.dart';

import '../../app_pages/auth/model/auth_data_response_model.dart';
import '../../app_pages/auth/model/request_models/create_password_model.dart';
import '../../app_pages/auth/model/request_models/email_password_model.dart';
import '../../app_pages/auth/model/request_models/magic_link_request_model.dart';
import '../../app_pages/auth/model/request_models/magic_link_verify_model.dart';
import '../../app_pages/auth/model/request_models/send_otp_model.dart';
import '../../app_pages/auth/model/request_models/signup_model.dart';
import '../../app_pages/auth/model/request_models/social_login_model.dart';
import '../../app_pages/auth/model/request_models/verify_otp_model.dart';
import '../../app_pages/auth/model/create_user_response_model.dart';
import '../../app_pages/auth/model/send_otp_response_model.dart';
import '../../app_pages/auth/model/signup_response_model.dart';
import '../../models/toggle_notification_model.dart';
import '../api_url.dart';
import '../base_service.dart';

class AuthServices {
  /// example of form data
  // static Future<RegisterModel?> callUserRegister(Map<String, dynamic> postData) async {
  //   var data = await BaseService().postWithFormData(ApiUrl.userRegister, data: postData);
  //   if(data != null) {
  //     return RegisterModel.fromJson(data.details as Map<String, dynamic>);
  //   }
  //   return null;
  // }

  /// example of get call
  // static Future<List<RoutesModel>?> callUserRegister() async {
  //   var data = await BaseService().get("${ApiUrl.getHomeRoute}?userId=${userId.value}");
  //   if(data != null) {
  //     return (data.details as List).map((e) => RoutesModel.fromJson(e),).toList();
  //   }
  //   return null;
  // }

  static Future<SendOtpResponseDataModel?> sendOTP(SendOTPModel model) async {
    var data = await BaseService().post(
      ApiUrl.sendOtpUrl,
      data: model,
      isShowMessage: false,
    );
    if (data != null) {
      return SendOtpResponseDataModel.fromJson(data);
    }
    return null;
  }

  static Future<ToggleNotificationModel?> turnOnNotificaitons(
    Map<String, dynamic> postData,
  ) async {
    var data = await BaseService().patch(
      ApiUrl.turnOnNotificationUrl,
      data: postData,
    );
    if (data != null) {
      return ToggleNotificationModel.fromJson(data);
    }
    return null;
  }

  static Future<AuthDataResponseModel?> verifyOTP(VerifyOTPModel model) async {
    var data = await BaseService().post(
      ApiUrl.verifyOtpUrl,
      data: model.toJson(),
      isShowMessage: false,
    );
    if (data != null) {
      return AuthDataResponseModel.fromJson(data);
    }
    return null;
  }

  static Future<AuthDataResponseModel?> socialLogin(
    SocialLoginModel model,
  ) async {
    var data =
        await BaseService().post(ApiUrl.socialLoginUrl, data: model.toJson());
    if (data != null) {
      return AuthDataResponseModel.fromJson(data);
    }
    return null;
  }

  static Future<AuthDataResponseModel?> createPassword(
    CreatePasswordModel model,
  ) async {
    try {
      var data = await BaseService().post(
        ApiUrl.createPasswordUrl,
        data: model,
      );
      if (data != null) {
        return AuthDataResponseModel.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<AuthDataResponseModel?> emailPasswordLogin(
    EmailPasswordModel model,
  ) async {
    try {
      var data = await BaseService().post(
        ApiUrl.emailPasswordLoginUrl,
        data: model.toJson(),
        isShowMessage: false,
      );
      if (data != null) {
        return AuthDataResponseModel.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<AuthDataResponseModel?> magicLinkRequest(
    MagicLinkRequestModel model,
  ) async {
    try {
      var data = await BaseService().post(
        ApiUrl.magicLinkRequestUrl,
        data: model.toJson(),
        isShowMessage: false,
      );
      if (data != null) {
        return AuthDataResponseModel.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<AuthDataResponseModel?> magicLinkVerify(
    MagicLinkVerifyModel model,
  ) async {
    try {
      var data = await BaseService().post(
        ApiUrl.magicLinkVerifyUrl,
        data: model.toJson(),
        isShowMessage: false,
      );
      if (data != null) {
        return AuthDataResponseModel.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<SignUpResponseModel?> signUp(SignUpModel model) async {
    try {
      var data = await BaseService().post(
        ApiUrl.signUpUrl,
        data: model.toJson(),
      );
      if (data != null) {
        return SignUpResponseModel.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<CreateUserResponseModel?> createUser(SignUpModel model) async {
    try {
      var data = await BaseService().post(
        ApiUrl.createUserUrl,
        data: model.toJson(),
      );
      if (data != null) {
        return CreateUserResponseModel.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>?> updateTrrebAgreement() async {
    try {
      return await BaseService().patch(
        ApiUrl.updateProfileUrl,
        data: {'trreb_agreement': true},
        isShowMessage: false,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<MeAPIDataModel?> getMe() async {
    try {
      var data = await BaseService().get(ApiUrl.me);
      if (data != null) {
        return MeAPIDataModel.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch a previously uploaded jobseeker resume by its id. The response
  /// contains `data.parsed_data` with the auto-fill fields.
  static Future<Map<String, dynamic>?> getJobseekerResume(String resumeId) async {
    try {
      return await BaseService().get('${ApiUrl.jobseekerResumeUrl}/$resumeId');
    } catch (e) {
      print('Error fetching jobseeker resume: $e');
      return null;
    }
  }

  /// Submit/apply the jobseeker resume by id with the finalized payload
  /// (first_name, last_name, email, phone, country_code, work_experience,
  /// education).
  static Future<Map<String, dynamic>?> applyJobseekerResume(
    String resumeId,
    Map<String, dynamic> body,
  ) async {
    try {
      return await BaseService().post(
        '${ApiUrl.jobseekerResumeUrl}/$resumeId/apply',
        data: body,
        isShowMessage: false,
      );
    } catch (e) {
      print('Error applying jobseeker resume: $e');
      return null;
    }
  }

  /// Compress image to reduce file size
  static Future<File?> _compressImage(File imageFile) async {
    try {
      // Get file size in MB
      final fileSizeInBytes = await imageFile.length();
      final fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      print('Original file size: ${fileSizeInMB.toStringAsFixed(2)} MB');

      // If file is already under 5MB, return as is
      if (fileSizeInMB <= 5.0) {
        return imageFile;
      }

      // Compress the image with multiple quality levels if needed
      final compressedPath = '${imageFile.path}_compressed.jpg';
      var compressedFile = await FlutterImageCompress.compressAndGetFile(
        imageFile.absolute.path,
        compressedPath,
        quality: 85, // Start with 85% quality
        minWidth: 1024, // Max width
        minHeight: 1024, // Max height
        format: CompressFormat.jpeg, // Convert to JPEG for better compression
      );

      if (compressedFile != null) {
        var compressedSizeInBytes = await File(compressedFile.path).length();
        var compressedSizeInMB = compressedSizeInBytes / (1024 * 1024);
        print(
          'Compressed file size: ${compressedSizeInMB.toStringAsFixed(2)} MB',
        );

        // If still too large, try with lower quality
        if (compressedSizeInMB > 5.0) {
          print('File still too large, trying with lower quality...');
          compressedFile = await FlutterImageCompress.compressAndGetFile(
            imageFile.absolute.path,
            compressedPath,
            quality: 60, // Lower quality
            minWidth: 800, // Smaller dimensions
            minHeight: 800,
            format: CompressFormat.jpeg,
          );

          if (compressedFile != null) {
            compressedSizeInBytes = await File(compressedFile.path).length();
            compressedSizeInMB = compressedSizeInBytes / (1024 * 1024);
            print(
              'Re-compressed file size: ${compressedSizeInMB.toStringAsFixed(2)} MB',
            );
          }
        }

        return File(compressedFile!.path);
      }

      return imageFile; // Fallback to original if compression fails
    } catch (e) {
      print('Error compressing image: $e');
      return imageFile; // Fallback to original if compression fails
    }
  }

  /// Upload jobseeker resume (PDF/DOC/DOCX)
  static Future<Map<String, dynamic>?> uploadJobseekerResume(
    File resumeFile,
  ) async {
    try {
      final fileName = resumeFile.path.split(Platform.pathSeparator).last;
      final lowerName = fileName.toLowerCase();

      String mimeType = 'application/pdf';
      String subType = 'pdf';
      if (lowerName.endsWith('.docx')) {
        mimeType = 'application';
        subType =
            'vnd.openxmlformats-officedocument.wordprocessingml.document';
      } else if (lowerName.endsWith('.doc')) {
        mimeType = 'application';
        subType = 'msword';
      } else {
        mimeType = 'application';
        subType = 'pdf';
      }

      final formData = {
        'file': await MultipartFile.fromFile(
          resumeFile.path,
          filename: fileName,
          contentType: DioMediaType(mimeType, subType),
        ),
      };

      return await BaseService().postWithFormData(
        ApiUrl.jobseekerResumeUrl,
        data: formData,
        isShowMessage: true,
      );
    } catch (e) {
      print('Error uploading resume: $e');
      return null;
    }
  }

  /// Upload profile photo
  static Future<Map<String, dynamic>?> uploadProfilePhoto(
    File imageFile,
  ) async {
    try {
      // Compress image if needed
      final compressedFile = await _compressImage(imageFile);
      if (compressedFile == null) {
        print('Failed to compress image');
        return null;
      }

      // Get file extension and determine content type
      final fileName = compressedFile.path.split('/').last.toLowerCase();
      String mediaType = 'jpeg'; // default

      if (fileName.endsWith('.png')) {
        mediaType = 'png';
      } else if (fileName.endsWith('.gif')) {
        mediaType = 'gif';
      } else if (fileName.endsWith('.webp')) {
        mediaType = 'webp';
      } else if (fileName.endsWith('.jpg') || fileName.endsWith('.jpeg')) {
        mediaType = 'jpeg';
      }

      print('Uploading file: $fileName with content type: image/$mediaType');

      // Prepare form data with MultipartFile
      final formData = {
        'file': await MultipartFile.fromFile(
          compressedFile.path,
          filename: compressedFile.path.split('/').last,
          contentType: DioMediaType('image', mediaType),
        ),
      };

      var data = await BaseService().postWithFormData(
        ApiUrl.profilePhotoUrl,
        data: formData,
        isShowMessage: true,
      );

      // Clean up compressed file if it's different from original
      if (compressedFile.path != imageFile.path) {
        try {
          await compressedFile.delete();
        } catch (e) {
          print('Error deleting compressed file: $e');
        }
      }

      return data;
    } catch (e) {
      print('Error uploading profile photo: $e');
      return null;
    }
  }
}
