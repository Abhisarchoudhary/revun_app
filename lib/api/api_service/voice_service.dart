import 'package:dio/dio.dart';
import 'package:rypm_app/api/api_url.dart';
import 'package:rypm_app/utils/constants.dart';

class VoiceService {
  static Dio _getDio() {
    final dio = Dio();
    dio.options = BaseOptions(
      baseUrl: ApiUrl.voiceBaseUrl,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return dio;
  }

  /// GET /api/voice/token — returns { token, identity }
  static Future<Map<String, dynamic>?> getVoiceToken() async {
    try {
      final response = await _getDio().get('/token');
      final data = response.data as Map<String, dynamic>;
      if (data['status'] == true || data['success'] == true) {
        return data;
      }
      return null;
    } on DioException {
      return null;
    }
  }

  /// POST /api/voice/heartbeat
  static Future<void> sendHeartbeat() async {
    try {
      await _getDio().post('/heartbeat');
    } on DioException {
      // ignore heartbeat errors
    }
  }

  /// POST /api/voice/logout
  static Future<void> logout() async {
    try {
      await _getDio().post('/logout');
    } on DioException {
      // ignore logout errors
    }
  }

  /// GET /api/voice/my-number — returns assigned Twilio phone number
  static Future<String?> getMyNumber() async {
    try {
      final response = await _getDio().get('/my-number');
      final data = response.data as Map<String, dynamic>;
      if (data['status'] == true || data['success'] == true) {
        return data['data']?['phone_number'] as String?;
      }
      return null;
    } on DioException {
      return null;
    }
  }
}
