import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:revun/api/api_url.dart';
import 'package:revun/api/custom_pretty_dio_logger.dart';
import 'package:revun/common_widget/show_app_message.dart';

import '../utils/constants.dart';

class BaseService {
  // final Dio _dio = Dio();

  Dio getDio() {
    Dio dio = Dio();
    dio.interceptors.add(
        CustomPrettyDioLogger(
          convertFormData: true,
          showCUrl: true,
          requestHeader: false,
          queryParameters: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
          showProcessingTime: true,
          canShowLog: kDebugMode,
        )
    );
    dio.options = BaseOptions(
        baseUrl: ApiUrl.baseUrl,
        headers: {
          "Content-Type": "application/json",
          if(token != null) "Authorization": "Bearer $token",
        }
    );
    return dio;
  }

  Future<Map<String, dynamic>?> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    bool skipEnvelopeCheck = false,
  }) async {
    Dio dio = getDio();
    try {
      final Response response = await dio.get(url, queryParameters: queryParameters);
      if (skipEnvelopeCheck) {
        return response.data as Map<String, dynamic>?;
      }
      return _handleResponse(response, isShowMessage: false);
    } on DioException catch(ex) {
      return _handleError(ex);
    }
  }

  Future<Map<String, dynamic>?> post(String url, {dynamic data, bool isShowMessage = true}) async {
    Dio dio = getDio();
    try {
      final Response response = await dio.post(url, data: data);
      return _handleResponse(response, isShowMessage: isShowMessage);
    } on DioException catch(ex) {
      return _handleError(ex);
    }
  }

  Future<Map<String, dynamic>?> patch(String url, {dynamic data, bool isShowMessage = true}) async {
    Dio dio = getDio();
    try {
      final Response response = await dio.patch(url, data: data);
      return _handleResponse(response, isShowMessage: isShowMessage);
    } on DioException catch(ex) {
      return _handleError(ex);
    }
  }


  Future<Map<String, dynamic>?> postWithFormData(
      String url, {
        required Map<String, dynamic> data,
        bool isShowMessage = true,
      }) async {
    Dio dio = getDio();

    try {
      final Response response = await dio.post(
        url,
        data: FormData.fromMap(data),
        options: Options(
          headers: {
            "Content-Type": "multipart/form-data",
            if (token != null) "Authorization": "Bearer $token",
          },
        ),
      );
      return _handleResponse(response, isShowMessage: isShowMessage);
    } on DioException catch (ex) {
      return _handleError(ex);
    }
  }

  /// Post with FormData (for multiple files with same key, etc.)
  Future<Map<String, dynamic>?> postFormData(
    String url, {
    required FormData formData,
    bool isShowMessage = true,
  }) async {
    Dio dio = getDio();
    try {
      final Response response = await dio.post(
        url,
        data: formData,
        options: Options(
          headers: {
            "Content-Type": "multipart/form-data",
            if (token != null) "Authorization": "Bearer $token",
          },
        ),
      );
      return _handleResponse(response, isShowMessage: isShowMessage);
    } on DioException catch (ex) {
      return _handleError(ex);
    }
  }


  Future<Map<String, dynamic>?> put(String url, {dynamic data, bool isShowMessage = true}) async {
    Dio dio = getDio();
    try {
      final Response response = await dio.put(url, data: data);
      return _handleResponse(response, isShowMessage: isShowMessage);
    } on DioException catch(ex) {
      return _handleError(ex);
    }
  }

  Future<Map<String, dynamic>?> delete(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    Dio dio = getDio();
    try {
      final Response response = await dio.delete(
        url,
        data: data,
        queryParameters: queryParameters,
      );
      return _handleResponse(response);
    } on DioException catch(ex) {
      return _handleError(ex);
    }
  }

  Map<String, dynamic>? _handleResponse(Response response, {bool isShowMessage = true}) {
    final responseData = response.data as Map<String, dynamic>;

    // Some endpoints (e.g. /my-stays/documents/*) signal success only via a
    // 2xx `statusCode` field instead of a `status`/`success` flag.
    final statusCode = responseData['statusCode'];
    final isStatusCodeSuccess = responseData['status'] == null &&
        responseData['success'] == null &&
        statusCode is int &&
        statusCode >= 200 &&
        statusCode < 300;

    if (responseData['status'] == true ||
        responseData['success'] == true ||
        isStatusCodeSuccess) {
      if (isShowMessage && responseData['message'] != null) {
        // ShowAppMessage.showToast(responseData['message'].toString(), type: ToastType.success);
      }
      return responseData;
    } else {
      final errorMessage = responseData['message']?.toString() ?? 'Operation failed';
      ShowAppMessage.showToast(errorMessage, type: ToastType.error);
      return null;
    }
  }

  Map<String, dynamic>? _handleError(DioException ex) {
    if (ex.response != null) {
      final responseData = ex.response!.data;
      if (responseData is Map<String, dynamic> && responseData['message'] != null) {
        ShowAppMessage.showToast(responseData['message'].toString(), type: ToastType.error);
      } else {
        ShowAppMessage.showToast('An error occurred', type: ToastType.error);
      }
      return responseData;
    }

    String errorMessage = DioExceptionHandler.handleError(ex);
    ShowAppMessage.showToast(errorMessage, type: ToastType.error);
    return null;
  }
}

class DioExceptionHandler {
  static String handleError(dynamic error) {
    String errorDescription = '';
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.cancel:
          errorDescription = 'Request to API server was canceled';
          break;
        case DioExceptionType.connectionTimeout:
          errorDescription = 'Connection timeout with API server';
          break;
        case DioExceptionType.unknown:
          errorDescription = 'Unknown error occurred';
          break;
        case DioExceptionType.receiveTimeout:
          errorDescription = 'Receive timeout in connection with API server';
          break;
        case DioExceptionType.badResponse:
          errorDescription =
              _handleResponseError(error.response?.statusCode!);
          break;
        case DioExceptionType.sendTimeout:
          errorDescription = 'Send timeout in connection with API server';
          break;
        case DioExceptionType.badCertificate:
          errorDescription = 'Bad Certificate error occurred';
          break;
        case DioExceptionType.connectionError:
          errorDescription = 'Connection error occurred';
          break;
      }
    } else {
      errorDescription = 'Unexpected error occurred';
    }

    return errorDescription;
  }

  static String _handleResponseError(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 404:
        return 'Not found';
      case 500:
        return 'Internal server error';
      default:
        return 'Received invalid status code: $statusCode';
    }
  }
}


// Dio error handle function
// if (ex.type == DioErrorType.connectTimeout) {
//   // It occurs when url is opened timeout.
//   print("Connection Timeout Exception");
// } else if (ex.type == DioErrorType.sendTimeout) {
//   // It occurs when url is sent timeout.
//   print("Send Timeout Exception");
// } else if (ex.type == DioErrorType.receiveTimeout) {
//   //It occurs when receiving timeout
//   print("Receive Timeout Exception");
// } else if (ex.type == DioErrorType.response) {
//   // When the server response, but with a incorrect status, such as 404, 503...
//   print("Response Error Exception");
// } else if (ex.type == DioErrorType.cancel) {
//   // When the request is cancelled, dio will throw a error with this type.
//   print("Request Cancelled Exception");
// } else {
//   //DEFAULT Default error type, Some other Error. In this case, you can read the DioError.error if it is not null.
//   print("Default Error Exception");
// }

// Dio error handle function
// if (ex.type == DioErrorType.connectTimeout) {
//   // It occurs when url is opened timeout.
//   print("Connection Timeout Exception");
// } else if (ex.type == DioErrorType.sendTimeout) {
//   // It occurs when url is sent timeout.
//   print("Send Timeout Exception");
// } else if (ex.type == DioErrorType.receiveTimeout) {
//   //It occurs when receiving timeout
//   print("Receive Timeout Exception");
// } else if (ex.type == DioErrorType.response) {
//   // When the server response, but with a incorrect status, such as 404, 503...
//   print("Response Error Exception");
// } else if (ex.type == DioErrorType.cancel) {
//   // When the request is cancelled, dio will throw a error with this type.
//   print("Request Cancelled Exception");
// } else {
//   //DEFAULT Default error type, Some other Error. In this case, you can read the DioError.error if it is not null.
//   print("Default Error Exception");
// }